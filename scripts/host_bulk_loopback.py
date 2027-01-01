#!/usr/bin/env python3
"""Host-side smoke test for the default Vendor Bulk mode.

This mode requires ENABLE_CDC=0 (PID 0x605A); the optional ENABLE_CDC=1 CDC-ACM
device uses scripts/host_cdc_loopback.py. Requires pyusb and libusb.
"""

import argparse
import time

import usb.core
import usb.util

VID = 0x1D50
PID = 0x605A
EP_IN = 0x81
EP_OUT = 0x02


def find_device():
    dev = usb.core.find(idVendor=VID, idProduct=PID)
    if dev is None:
        raise SystemExit("USB device 1d50:605a not found (is the bitstream loaded?)")
    return dev


def prepare_device(dev):
    try:
        if dev.is_kernel_driver_active(0):
            dev.detach_kernel_driver(0)
    except NotImplementedError:
        pass

    try:
        dev.get_active_configuration()
    except usb.core.USBError:
        dev.set_configuration()


def test_transfer(dev, size):
    pattern = bytes(((i * 37) ^ (i >> 3)) & 0xFF for i in range(size))
    start = time.perf_counter()
    written = dev.write(EP_OUT, pattern, timeout=2000)
    received = dev.read(EP_IN, size, timeout=2000)
    elapsed = time.perf_counter() - start

    if written != size:
        raise AssertionError(f"short write: {written} of {size} bytes")
    if bytes(received) != pattern:
        raise AssertionError(f"loopback data mismatch for {size} bytes")

    mbps = (size / 1_000_000) / elapsed if elapsed > 0 else 0
    print(f"  {size:5d} bytes: PASS ({mbps:6.2f} MB/s round-trip)")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--size",
        type=int,
        default=4096,
        help="transfer size in bytes (default: 4096)",
    )
    parser.add_argument(
        "--count",
        type=int,
        default=100,
        help="number of consecutive loopback transfers (default: 100)",
    )
    args = parser.parse_args()

    if args.size <= 0 or args.size % 4 != 0:
        raise SystemExit("--size must be a positive multiple of 4")

    dev = find_device()
    prepare_device(dev)
    print(f"Device {VID:04x}:{PID:04x}, loopback {args.size} bytes x {args.count}")

    for index in range(args.count):
        test_transfer(dev, args.size)

    print("[PASS] Bulk loopback completed.")


if __name__ == "__main__":
    main()
