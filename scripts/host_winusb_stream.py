#!/usr/bin/env python3
"""Verified one-way Gen 1 / Gen 2 WinUSB benchmark for the independent source/sink image."""
import argparse
import ctypes as c
from ctypes import wintypes as wt
import math
import struct
import sys
import time

if __package__:
    from . import host_winusb_bench as usb
else:
    import host_winusb_bench as usb

MIB = 1 << 20
BEATS = MIB // 8
MASK = 0xffffffff
TIMEOUT_MS = 3000


class SetupPacket(c.LittleEndianStructure):
    _pack_ = 1
    _fields_ = [('RequestType', c.c_ubyte), ('Request', c.c_ubyte),
                ('Value', wt.WORD), ('Index', wt.WORD), ('Length', wt.WORD)]


usb.winusb.WinUsb_ControlTransfer.argtypes = [wt.HANDLE, SetupPacket, c.c_void_p,
    wt.ULONG, c.POINTER(wt.ULONG), c.POINTER(usb.OVERLAPPED)]
usb.winusb.WinUsb_ControlTransfer.restype = wt.BOOL


def status(dev, gen=2):
    packet = SetupPacket(0xc0, 0xb0, 0, 0, 16)
    data, got = (c.c_ubyte * 16)(), wt.ULONG()
    if not usb.winusb.WinUsb_ControlTransfer(dev.husb, packet, data, 16, c.byref(got), None):
        raise OSError(c.get_last_error(), 'EP0 B0 failed; check source/sink firmware')
    magic, flags, consumed, generated = struct.unpack('<IIII', data)
    if got.value != 16 or magic != 0x31444e55:
        raise RuntimeError('Not the independent source/sink firmware (wrong status length or magic)')
    # Only dual-rate firmware sets bit 2 on Gen 1. A legacy Gen 2
    # image on a 5 Gbps port reports neither flag and gates its data path.
    if (flags & 0x5) != {1: 4, 2: 1}[gen]:
        raise RuntimeError(f'Expected Gen {gen} source/sink, got B0 flags={flags:#x}')
    if flags & 2:
        raise RuntimeError(f'FPGA OUT data error (sticky), consumed={consumed}; reset before retry')
    return consumed, generated


def transfer(dev, reading, count, depth, index, body):
    """Transfer count MiB in issue order, even if completions arrive out of order."""
    pipe = usb.EP_IN if reading else usb.EP_OUT
    operation = usb.winusb.WinUsb_ReadPipe if reading else usb.winusb.WinUsb_WritePipe
    buffers = [(c.c_ubyte * MIB)() for _ in range(depth)]
    if not reading:
        for buf in buffers:
            c.memmove(c.addressof(buf) + 8, body, len(body))
    ovs = [usb.OVERLAPPED() for _ in range(depth)]
    active = [False] * depth
    got = wt.ULONG()

    def submit(n):
        slot = n % depth
        buf, ov = buffers[slot], ovs[slot]
        if not reading:
            w = (index + n * BEATS) & MASK
            struct.pack_into('<II', buf, 0, w, MASK ^ w)
        if n >= depth and not usb.kernel32.ResetEvent(ov.hEvent):
            raise c.WinError(c.get_last_error())
        active[slot] = True
        if not operation(dev.husb, pipe, buf, MIB, None, c.byref(ov)):
            err = c.get_last_error()
            if err != usb.ERROR_IO_PENDING:
                active[slot] = False
                raise OSError(err, f'submit failed at MiB {n}')

    try:
        for ov in ovs:
            ov.hEvent = usb.kernel32.CreateEventW(None, True, False, None)
            if not ov.hEvent:
                raise c.WinError(c.get_last_error())
        start = time.perf_counter()
        for n in range(depth):
            submit(n)
        for n in range(count):
            slot = n % depth
            buf, ov = buffers[slot], ovs[slot]
            wait = usb.kernel32.WaitForSingleObject(ov.hEvent, TIMEOUT_MS)
            if wait != usb.WAIT_OBJECT_0:
                raise TimeoutError(f'wait={wait} at MiB {n}')
            if not usb.winusb.WinUsb_GetOverlappedResult(dev.husb, c.byref(ov), c.byref(got), False):
                raise OSError(c.get_last_error(), f'completion failed at MiB {n}')
            active[slot] = False
            if got.value != MIB:
                raise RuntimeError(f'short transfer at MiB {n}: {got.value}/{MIB}')
            if reading:
                # FPGA can prefetch into the endpoint. Only the first received
                # header, never the generator counter, establishes our position.
                if index is None:
                    index, = struct.unpack_from('<I', buf)
                    if index % BEATS:
                        raise RuntimeError(f'IN stream not MiB-aligned: {index}')
                w = (index + n * BEATS) & MASK
                usb.verify_chunk(buf, w | ((MASK ^ w) << 32), body)
            if n + depth < count:
                submit(n + depth)
        elapsed = time.perf_counter() - start
        return (index + count * BEATS) & MASK, elapsed
    finally:
        for ov, pending in zip(ovs, active):
            if pending:
                dev._cancel_and_drain(ov)
            if ov.hEvent:
                usb.kernel32.CloseHandle(ov.hEvent)


def run(dev, args):
    reading = args.direction == 'in'
    consumed, generated = status(dev, args.gen)
    index = None if reading else consumed
    if not reading and consumed % BEATS:
        raise RuntimeError(f'OUT stream not MiB-aligned: {consumed}')
    print(f'Gen {args.gen} source/sink: OUT consumed={consumed}, IN generated={generated} beats')
    pipe = usb.EP_IN if reading else usb.EP_OUT
    dev.set_policy(pipe, usb.POLICY_PIPE_TRANSFER_TIMEOUT, TIMEOUT_MS, wt.ULONG)
    if reading:
        dev.set_policy(pipe, usb.POLICY_RAW_IO, 1)
    body = b''.join(struct.pack('<II', i, MASK ^ i) for i in range(1, BEATS))
    depth = min(args.queue, args.mib)
    passed = True
    for r in range(1, args.rounds + 1):
        index, elapsed = transfer(dev, reading, args.mib, depth, index, body)
        # The OUT ACK can precede application consumption. Final status reads
        # are outside the data timer, but mandatory before reporting a rate.
        deadline = time.monotonic() + 0.5
        while True:
            consumed, generated = status(dev, args.gen)
            if reading or consumed == index:
                break
            if time.monotonic() >= deadline:
                raise RuntimeError(f'OUT count mismatch: expected {index}, consumed {consumed}')
            time.sleep(0.005)
        rate = args.mib * MIB / elapsed / 1e6
        passed &= rate >= args.target
        print(f"[{'PASS' if rate >= args.target else 'BELOW TARGET'}] {args.direction.upper()} "
              f'round {r}/{args.rounds} {args.mib} MiB q={depth} in {elapsed:.6f} s: '
              f'{rate:.2f} MB/s (verified, target {args.target:g} MB/s)', flush=True)
    return 0 if passed else 1


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--gen', type=int, choices=(1, 2), default=2, help='required USB generation (default: 2)')
    parser.add_argument('--direction', required=True, choices=('in', 'out'), help='in: FPGA to host; out: host to FPGA')
    parser.add_argument('--queue', type=int, default=8, help='outstanding 1 MiB transfers')
    parser.add_argument('--mib', type=int, default=512, help='MiB per round')
    parser.add_argument('--rounds', type=int, default=1)
    parser.add_argument('--target', type=float, help='minimum MB/s per round (default: Gen 1 300, Gen 2 800)')
    args = parser.parse_args(argv)
    if args.target is None:
        args.target = 300 if args.gen == 1 else 800
    if min(args.queue, args.mib, args.rounds) < 1 or not math.isfinite(args.target) or args.target <= 0:
        parser.error('queue, mib, rounds and target must be positive and finite')
    try:
        dev = usb.WinUsbDevice(usb.find_winusb_path())
        try:
            return run(dev, args)
        finally:
            dev.close()
    except (OSError, ValueError, RuntimeError) as exc:
        print(f'[FAIL] {exc}', file=sys.stderr)
        return 2


if __name__ == '__main__':
    sys.exit(main())
