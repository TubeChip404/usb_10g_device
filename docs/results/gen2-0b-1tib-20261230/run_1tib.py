"""AX7325 single-image 1 TiB experiment on the SuperSpeedPlus port.

Start with a newly configured board. Alternate 8 GiB IN and OUT. A failed
batch is never credited. With --continue-in31, only a known IN completion
error may start a new segment, after a separate recovery check. Any failed
batch makes the continuous result FAIL even if all 128 batches are reached.
"""
import argparse
import contextlib
import csv
from pathlib import Path
import re
import struct
import sys
import threading
import time

sys.path.insert(0, str(Path(__file__).resolve().parents[3]))
from scripts import host_winusb_stability as bench

s, usb = bench.stream, bench.usb
PLAN = ('IN', 'OUT') * 64
MIB, Q = 8192, 8


def log(*args):
    print(bench.stamp(), *args, flush=True)


def device():
    path = usb.find_winusb_path()
    if bench.port.DEVICE.replace('\\', '#').lower() + '#' not in path.lower():
        raise RuntimeError('Unexpected WinUSB device')
    return contextlib.closing(usb.WinUsbDevice(path))


def recover(monitor, expected, index):
    """Probe just the tail predicted by the IN generator count and prefetch."""
    monitor.check_speed()
    with device() as dev:
        out, gen = s.status(dev, 2)
        delta = (gen - bench.PREFETCH - expected['IN']) & s.MASK
        offset = delta % s.BEATS
        log('IN completion error 31, index', index, 'B0 OUT IN', out, gen,
            'advanced bytes', delta*8, 'offset bytes', offset*8)
        if out != expected['OUT'] or not index*s.BEATS <= delta <= (index+Q)*s.BEATS:
            raise RuntimeError('Counters outside the outstanding queue')
        dev.set_policy(usb.EP_IN, usb.POLICY_PIPE_TRANSFER_TIMEOUT, s.TIMEOUT_MS, s.wt.ULONG)
        dev.set_policy(usb.EP_IN, usb.POLICY_RAW_IO, 1)
        tail = b''.join(struct.pack('<II', i, s.MASK ^ i)
                        for i in range(offset, s.BEATS)) if offset else b''

        def read_tail():
            buf = (s.c.c_ubyte*len(tail))()
            got = dev.sync_xfer(usb.EP_IN, buf, s.TIMEOUT_MS)
            if got != len(tail) or bytes(buf) != tail:
                raise RuntimeError('Tail length or payload mismatch')
            log('Verified IN tail bytes', got)

        reset = not offset
        if offset:
            try:
                read_tail()
            except (TimeoutError, OSError) as exc:
                log('Reopen probe failed', repr(exc))
                reset = True
        if reset:
            monitor.check()
            if s.status(dev, 2) != (out, gen):
                raise RuntimeError('Counters changed during probe')
            if not usb.winusb.WinUsb_ResetPipe(dev.husb, usb.EP_IN):
                raise s.c.WinError(s.c.get_last_error())
            log('ResetPipe(0x81) success')
            if s.status(dev, 2) != (out, gen):
                raise RuntimeError('Counters changed during pipe reset')
            if offset:
                read_tail()
        expected['IN'] = (gen - bench.PREFETCH + len(tail)//8) & s.MASK
        log('Recovered B0 OUT IN', *bench.counters(dev, 2, expected))
        monitor.check()


def run(monitor, folder, allow_recovery):
    monitor.check_speed()
    expected = {'IN': 0, 'OUT': 0}
    count = failures = consecutive = 0
    while count < len(PLAN):
        monitor.check()
        with device() as dev:
            bench.counters(dev, 2, expected)
        part = folder / f'part-{failures+1:02d}'
        part.mkdir()
        log('BEGIN', part.name, 'verified GiB', count*8, 'expected', expected)
        # Same exercise and transfer implementation as the original 03 run.
        bench.stages = lambda: [('1TiB', [(side, MIB, Q) for side in PLAN[count:]])]
        failure = None
        with (part/'rounds.csv').open('x', newline='') as data:
            try:
                bench.exercise(monitor, data)
            except OSError as exc:
                failure = exc
                log('FAILED', repr(exc))
        rows = list(csv.DictReader((part/'rounds.csv').open()))
        for row in rows:
            side = PLAN[count]
            if side != row['direction']:
                raise RuntimeError('Direction changed')
            expected[side] = (expected[side] + MIB*s.BEATS) & s.MASK
            if (int(row['OUT_consumed']), int(row['IN_generated'])) != (
                    expected['OUT'], (expected['IN']+bench.PREFETCH) & s.MASK):
                raise RuntimeError('Unexpected round counters')
            count += 1
        if failure is None:
            if count != len(PLAN):
                raise RuntimeError('Unexpected number of rounds')
            break
        failures += 1
        consecutive = 0 if rows else consecutive + 1
        log('STOP segment', part.name, 'total verified GiB', count*8, 'failures', failures)
        time.sleep(2)
        match = re.fullmatch(r'completion failed at MiB (\d+)', failure.strerror or '')
        if (not allow_recovery or failure.errno != 31 or not match or
                count >= len(PLAN) or PLAN[count] != 'IN' or consecutive >= 2):
            raise failure
        recover(monitor, expected, int(match[1]))
    monitor.check_speed()
    with device() as dev:
        log('Final B0 OUT IN', *bench.counters(dev, 2, expected))
    log('COMPLETE batches', count, 'verified GiB', count*8, 'failures', failures)
    return failures


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--output', required=True, type=Path)
    parser.add_argument('--continue-in31', action='store_true')
    args = parser.parse_args()
    args.output.mkdir(parents=True, exist_ok=False)
    with (args.output/'run.txt').open('x', buffering=1) as f, \
            (args.output/'pnp.txt').open('x') as pnp, \
            contextlib.redirect_stdout(f), contextlib.redirect_stderr(f):
        monitor = bench.Monitor(2)
        log('Device/hub arrival', monitor.initial, 'continue-in31', args.continue_in31)
        th = threading.Thread(target=monitor.watch, args=(pnp,))
        th.start()
        try:
            failures = run(monitor, args.output, args.continue_in31)
        except Exception:
            import traceback
            traceback.print_exc()
            time.sleep(2)
            return 2
        finally:
            monitor.stop.set()
            th.join()
        monitor.check()
        log('Continuous result', 'FAIL' if failures else 'PASS', 'samples', monitor.samples)
        return int(bool(failures))


if __name__ == '__main__':
    sys.exit(main())
