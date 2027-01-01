"""Offline checks for USB stability measurements."""
import contextlib
import io
import sys
import unittest
from unittest.mock import patch

if sys.platform == 'win32':
    from scripts import host_winusb_stability as soak


@unittest.skipUnless(sys.platform == 'win32', 'requires Windows ctypes')
class StabilityTest(unittest.TestCase):
    def test_plan(self):
        requests = [row for _, plan in soak.stages() for row in plan]
        self.assertEqual(len(requests), 54)
        for direction in ('IN', 'OUT'):
            self.assertEqual(sum(mib for side, mib, _ in requests if side == direction), 82304)

    def test_counter_wrap_and_mismatch(self):
        beats = soak.stream.BEATS
        with patch.object(soak.stream, 'status', return_value=(0, soak.PREFETCH)) as status:
            expected = soak.counters(None, 1)
            self.assertEqual(expected, {'IN': 0, 'OUT': 0})
            status.return_value = (0, (soak.PREFETCH - beats) & soak.stream.MASK)
            expected = soak.counters(None, 2)
            self.assertEqual(expected['IN'], 2**32 - beats)
            status.return_value = (0, soak.PREFETCH)
            with patch.object(soak.time, 'monotonic', side_effect=[0, 1]):
                with self.assertRaisesRegex(RuntimeError, 'Counter mismatch'):
                    soak.counters(None, 2, expected)
            expected['IN'] = (expected['IN'] + beats) & soak.stream.MASK
            soak.counters(None, 2, expected)
            status.return_value = (1, soak.PREFETCH)
            with self.assertRaisesRegex(RuntimeError, 'Unaligned'):
                soak.counters(None, 1)

    def test_rate_mismatch_and_reenumeration(self):
        with patch.object(soak.port, 'connection', return_value=('hub', 2)), \
                patch.object(soak.port, 'arrival', return_value=123) as arrival, \
                patch.object(soak.port, 'speed', return_value=(1, 11)), \
                contextlib.redirect_stdout(io.StringIO()):
            monitor = soak.Monitor(2)
            with self.assertRaisesRegex(RuntimeError, 'negotiated Gen 1'):
                monitor.check_speed()
            arrival.return_value = 124
            monitor.stop.set()
            monitor.watch(io.StringIO())
            arrival.return_value = 123
            with self.assertRaisesRegex(RuntimeError, 're-enumerated'):
                monitor.check()
