"""Verified WinUSB soak test for the AX7325 dual-rate Stream image.

Run once per physical port. A link change, I/O failure or mismatch ends the
test without a pipe reset or retry. Only complete rounds enter rounds.csv.
"""
import argparse
import contextlib
import csv
import datetime
from pathlib import Path
import struct
import sys
import threading
import time
import traceback

if __package__:
    from . import host_usb_port as port, host_winusb_stream as stream
else:
    import host_usb_port as port
    import host_winusb_stream as stream

usb = stream.usb
PREFETCH = 2048  # two bursts of 16 x 1024 bytes, in 64-bit beats


def stamp():
    return datetime.datetime.now().astimezone().isoformat(timespec='milliseconds')


def stages():
    def pairs(mib, queues):
        return [(side, mib, q) for q in queues for side in ('IN', 'OUT')]

    yield 'start', pairs(128, [4, 8, 16])
    yield 'read', [('IN', 8192, 8)] * 8
    yield 'write', [('OUT', 8192, 8)] * 8
    yield 'switch', pairs(1024, [4, 8, 16] * 5)
    yield 'resume', pairs(1024, [8])


class Monitor:
    def __init__(self, gen):
        self.gen = gen
        self.hub, self.port = port.connection()
        self.initial = self.sample()
        self.stop = threading.Event()
        self.fault = threading.Event()
        self.samples = 0

    def sample(self):
        return port.arrival(port.DEVICE), port.arrival(self.hub)

    def check(self):
        if self.fault.is_set() or self.sample() != self.initial:
            raise RuntimeError('USB device/hub missing or re-enumerated')

    def check_speed(self):
        self.check()
        gen, flags = port.speed(self.hub, self.port)
        print(stamp(), self.hub, 'port', self.port, 'flags', hex(flags), 'Gen', gen)
        if gen != self.gen:
            raise RuntimeError(f'Expected Gen {self.gen}, negotiated Gen {gen}')

    def watch(self, log):
        try:
            self._record(log)
        except Exception:
            self.fault.set()
            raise

    def _record(self, log):
        previous = None
        while True:
            try:
                state = self.sample()
            except Exception as exc:
                state = str(exc)
            if state != self.initial:
                self.fault.set()
            if state != previous:
                print(stamp(), state, file=log, flush=True)
                previous = state
            self.samples += 1
            if self.stop.wait(.1):
                break
        print(stamp(), 'samples', self.samples, 'changed_or_missing', self.fault.is_set(), file=log)


def counters(dev, gen, expected=None):
    deadline = time.monotonic() + .5
    while True:
        consumed, generated = stream.status(dev, gen)
        if expected is None:
            if consumed % stream.BEATS or (generated - PREFETCH) % stream.BEATS:
                raise RuntimeError(f'Unaligned stream counters {consumed}, {generated}')
            return {'IN': (generated - PREFETCH) & stream.MASK, 'OUT': consumed}
        if (consumed, generated) == (expected['OUT'], (expected['IN'] + PREFETCH) & stream.MASK):
            return consumed, generated
        if time.monotonic() > deadline:
            raise RuntimeError(f'Counter mismatch {expected}, actual OUT={consumed}, IN={generated}')
        time.sleep(.005)


def exercise(monitor, data):
    writer = csv.writer(data, lineterminator='\n')
    writer.writerow('gen,stage,round,start,end,direction,MiB,queue,seconds,MBps,OUT_consumed,IN_generated'.split(','))
    body = b''.join(struct.pack('<II', i, stream.MASK ^ i) for i in range(1, stream.BEATS))
    expected = None
    gen = monitor.gen
    for stage, plan in stages():
        if stage == 'resume':
            print(stamp(), 'IDLE 60 seconds, WinUSB handles closed')
            monitor.fault.wait(60)
        monitor.check_speed()
        path = usb.find_winusb_path()
        if port.DEVICE.replace('\\', '#').lower() + '#' not in path.lower():
            raise RuntimeError('WinUSB path does not match monitored device')
        with contextlib.closing(usb.WinUsbDevice(path)) as dev:
            if expected is None:
                expected = counters(dev, gen)
                print(stamp(), 'Starting beat indices', expected)
            else:
                counters(dev, gen, expected)
            for ep in (usb.EP_IN, usb.EP_OUT):
                dev.set_policy(ep, usb.POLICY_PIPE_TRANSFER_TIMEOUT, stream.TIMEOUT_MS, stream.wt.ULONG)
            dev.set_policy(usb.EP_IN, usb.POLICY_RAW_IO, 1)
            for n, (side, mib, queue) in enumerate(plan, 1):
                monitor.check()
                start = stamp()
                print(start, stage, n, side, mib, 'MiB q', queue)
                expected[side], seconds = stream.transfer(dev, side == 'IN', mib, queue, expected[side], body)
                consumed, generated = counters(dev, gen, expected)
                monitor.check()
                speed = mib * stream.MIB / seconds / 1e6
                writer.writerow([gen, stage, n, start, stamp(), side, mib, queue, f'{seconds:.9f}',
                                 f'{speed:.3f}', consumed, generated])
                data.flush()
                print(stamp(), 'VERIFIED', side, f'{speed:.3f} MB/s', consumed, generated)
    monitor.check_speed()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--gen', type=int, required=True, choices=(1, 2))
    parser.add_argument('--output', type=Path, required=True, help='new results directory')
    args = parser.parse_args()
    folder = args.output
    folder.mkdir(parents=True, exist_ok=False)
    with (folder / 'run.txt').open('x', buffering=1) as log, contextlib.redirect_stdout(log), \
            (folder / 'pnp.txt').open('x') as pnp, (folder / 'rounds.csv').open('x', newline='') as data:
        try:
            monitor = Monitor(args.gen)
            print(stamp(), 'Gen', args.gen, 'device and hub arrival FILETIME', monitor.initial)
            worker = threading.Thread(target=monitor.watch, args=(pnp,))
            worker.start()
            try:
                exercise(monitor, data)
            except Exception:
                print(stamp(), 'FAILED, observing PnP for two more seconds')
                traceback.print_exc(file=log)
                time.sleep(2)
                return 2
            finally:
                monitor.stop.set()
                worker.join()
            monitor.check()
            print(stamp(), 'PASS', monitor.samples, 'PnP samples')
            return 0
        except Exception:
            traceback.print_exc(file=log)
            return 2


if __name__ == '__main__':
    code = main()
    print('PASS' if code == 0 else 'FAIL - see run.txt and pnp.txt')
    sys.exit(code)
