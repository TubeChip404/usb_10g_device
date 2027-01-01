#!/usr/bin/env python3
"""Host-side standalone USB3 CDC-ACM serial loopback test for the FPGA."""

import argparse
import threading
import time

import serial
import serial.tools.list_ports

VID = 0x1D50
PID = 0x605C


def find_cdc_port():
    for port in serial.tools.list_ports.comports():
        if port.vid == VID and port.pid == PID:
            return port.device
    raise SystemExit(
        f"USB3 CDC-ACM device {VID:04x}:{PID:04x} not found; specify --port explicitly"
    )


def run_loopback(ser, size, count):
    pat = bytes(((i * 37 + 0x5A) & 0xFF) for i in range(size))
    total = size * count
    rx_err = [None]
    tx_err = [None]
    # Keep in-flight bytes bounded below Windows usbser.sys's RX ring buffer so
    # the host driver never drops unread Bulk IN bytes on multi-hundred-MB runs.
    if hasattr(ser, "set_buffer_size"):
        try:
            ser.set_buffer_size(rx_size=4 * 1024 * 1024, tx_size=1 * 1024 * 1024)
        except Exception:
            pass
    inflight = threading.Semaphore(max(2, (512 * 1024) // max(size, 1)))

    def reader():
        try:
            for idx in range(count):
                got = bytearray()
                while len(got) < size:
                    chunk = ser.read(size - len(got))
                    if not chunk:
                        rx_err[0] = f"Read timeout at transfer {idx} ({len(got)}/{size}B)"
                        inflight.release()
                        return
                    got.extend(chunk)
                inflight.release()
                if bytes(got) != pat:
                    rx_err[0] = f"Data mismatch at transfer {idx}"
                    inflight.release()
                    return
        except Exception as exc:
            rx_err[0] = repr(exc)
            inflight.release()

    def writer():
        try:
            for _ in range(count):
                while not inflight.acquire(timeout=0.5):
                    if rx_err[0] is not None:
                        return
                if rx_err[0] is not None:
                    return
                ser.write(pat)
            ser.flush()
        except Exception as exc:
            tx_err[0] = repr(exc)

    t0 = time.perf_counter()
    tr = threading.Thread(target=reader)
    tw = threading.Thread(target=writer)
    tr.start()
    tw.start()
    tw.join()
    tr.join()
    dt = time.perf_counter() - t0

    if tx_err[0] is not None:
        raise RuntimeError(f"TX error: {tx_err[0]}")
    if rx_err[0] is not None:
        raise RuntimeError(f"RX error: {rx_err[0]}")

    rate = (total / 1e6) / dt
    print(
        f"[PASS] {ser.name}: {count} x {size} B ({total / 1e6:.2f} MB each way) "
        f"verified in {dt:.3f} s -> {rate:.2f} MB/s per dir ({2 * rate:.2f} MB/s bidir)"
    )


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--port", default=None, help="Serial port (default: auto-detect 1d50:605c)")
    parser.add_argument("--baud", type=int, default=115200, help="Nominal baud rate")
    parser.add_argument("--size", type=int, default=16384, help="Transfer block size in bytes")
    parser.add_argument("--count", type=int, default=256, help="Number of transfers")
    args = parser.parse_args()

    port = args.port or find_cdc_port()
    with serial.Serial(port, baudrate=args.baud, timeout=2.0, write_timeout=2.0) as ser:
        ser.dtr = True
        ser.rts = True
        # Quick smoke test on non-aligned & ZLP boundaries.
        for sz in (1, 7, 64, 1024, 2048):
            msg = bytes(((i * 19 + sz) & 0xFF) for i in range(sz))
            ser.write(msg)
            ser.flush()
            got = ser.read(sz)
            if got != msg:
                raise RuntimeError(f"Smoke mismatch at {sz}B: got {len(got)}B")
        run_loopback(ser, args.size, args.count)


if __name__ == "__main__":
    main()
