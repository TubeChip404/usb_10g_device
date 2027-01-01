"""Mock WinUSB one-way tests; no device discovery or hardware access."""
import contextlib
import ctypes as c
import io
import struct
import sys
import unittest
from unittest.mock import Mock, patch

if sys.platform == 'win32':
    from scripts import host_winusb_stream as stream


@unittest.skipUnless(sys.platform == 'win32', 'requires Windows ctypes')
class StreamTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.body = b''.join(struct.pack('<II', n, 0xffffffff - n) for n in range(1, 131072))

    def setUp(self):
        self.dev = Mock(husb=1)
        self.api, self.kernel = Mock(), Mock()
        self.kernel.CreateEventW.side_effect = iter(range(1, 100))
        self.kernel.WaitForSingleObject.return_value = 0
        self.api.WinUsb_ControlTransfer.side_effect = self.control
        self.api.WinUsb_ReadPipe.side_effect = self.submit
        self.api.WinUsb_WritePipe.side_effect = self.submit
        self.api.WinUsb_GetOverlappedResult.side_effect = self.finish
        self.dev._cancel_and_drain.side_effect = lambda ov: self.pending.pop(ov.hEvent)
        self.pending = {}
        self.position = 0xfffe0000  # Cross the 32-bit counter wrap immediately.
        self.magic, self.flags, self.size = 0x31444e55, 1, 16
        self.error = None
        self.calls = 0

    def control(self, handle, setup, buf, size, got, ov):
        self.assertEqual(bytes(setup), bytes.fromhex('c0 b0 00 00 00 00 10 00'))
        self.assertFalse(self.pending)
        self.calls += 1
        pos = self.position
        if self.calls > 1:
            if self.error == 'sticky':
                self.flags |= 2
            if self.error == 'count' or (self.error == 'delay' and self.calls == 2):
                pos -= 1
            if self.error == 'skip':
                self.position += 131072
        struct.pack_into('<IIII', buf, 0, self.magic, self.flags, pos & 0xffffffff, 123)
        got._obj.value = self.size
        return True

    def submit(self, handle, pipe, buf, size, transferred, ov):
        self.assertGreater(self.calls, 0)
        self.assertEqual(size, 1048576)
        event = ov._obj.hEvent
        self.assertNotIn(event, self.pending)
        if self.error == 'submit' and event == 2:
            c.set_last_error(31)
            return False
        pos = self.position
        data = struct.pack('<II', pos, 0xffffffff - pos) + self.body
        if pipe == 0x81:
            c.memmove(buf, data, size)
            if isinstance(self.error, int):
                buf[self.error] ^= 1
        else:
            self.assertEqual(pipe, 2)
            self.assertTrue(bytes(buf) == data)
        self.position = (pos + 131072) & 0xffffffff
        self.pending[event] = pos
        c.set_last_error(997)
        return False

    def finish(self, handle, ov, got, wait):
        self.pending.pop(ov._obj.hEvent)
        got._obj.value = 12 if self.error == 'short' else 1048576
        return True

    def invoke(self, direction, *options):
        text = io.StringIO()
        with patch.multiple(stream.usb, winusb=self.api, kernel32=self.kernel,
                            WinUsbDevice=Mock(return_value=self.dev), find_winusb_path=Mock(return_value='mock')), \
                patch.object(stream.time, 'perf_counter', side_effect=[1, 1.005, 2, 2.005]), \
                patch.object(stream.time, 'monotonic', side_effect=[0, 0.1, 1, 2]), \
                contextlib.redirect_stdout(text), contextlib.redirect_stderr(text):
            code = stream.main(['--direction', direction, '--mib', '5', '--queue', '3', *options])
        self.assertFalse(self.pending)
        self.assertEqual(self.kernel.CloseHandle.call_count, self.kernel.CreateEventW.call_count)
        self.dev.close.assert_called_once()
        return code, text.getvalue()

    def test_in_reopen_wrap_and_reuse(self):
        code, text = self.invoke('in', '--rounds', '2')
        self.assertEqual(code, 0, text)
        self.assertEqual(text.count('1048.58 MB/s'), 2)
        self.assertEqual(self.api.WinUsb_ReadPipe.call_count, 10)
        self.api.WinUsb_WritePipe.assert_not_called()

    def test_gen1_stream(self):
        self.flags = 4
        code, text = self.invoke('in', '--gen', '1')
        self.assertEqual(code, 0, text)
        self.assertIn('Gen 1 source/sink', text)
        self.assertIn('target 300 MB/s', text)

    def test_wrong_generation_or_sticky_error(self):
        for gen, flags in [(1, 0), (1, 1), (2, 4), (1, 5), (2, 5), (1, 6)]:
            with self.subTest(gen=gen, flags=flags):
                self.setUp()
                self.flags = flags
                self.assertEqual(self.invoke('out', '--gen', str(gen))[0], 2)
                self.api.WinUsb_WritePipe.assert_not_called()

    def test_out_delayed_consumption(self):
        self.error = 'delay'
        self.assertEqual(self.invoke('out')[0], 0)
        self.assertEqual(self.calls, 3)
        self.api.WinUsb_ReadPipe.assert_not_called()

    def test_below_target(self):
        code, text = self.invoke('out', '--target', '1050')
        self.assertEqual(code, 1)
        self.assertIn('BELOW TARGET', text)

    def test_rejections(self):
        for attr, val in [('magic', 0), ('size', 8), ('flags', 0), ('flags', 3), ('position', 1)]:
            with self.subTest(attr=attr, val=val):
                self.setUp()
                setattr(self, attr, val)
                self.assertEqual(self.invoke('out')[0], 2)
                self.api.WinUsb_WritePipe.assert_not_called()

    def test_no_false_pass(self):
        for error in ['sticky', 'count', 'submit', 'short', 'timeout', 0, 7, 1048575]:
            with self.subTest(error=error):
                self.setUp()
                self.error = error
                if error == 'timeout':
                    self.kernel.WaitForSingleObject.return_value = 258
                code, text = self.invoke('out' if error in ('sticky', 'count') else 'in')
                self.assertEqual(code, 2, text)
                self.assertNotIn('[PASS]', text)

    def test_cross_round_discontinuity(self):
        self.error = 'skip'
        code, text = self.invoke('in', '--rounds', '2')
        self.assertEqual(code, 2, text)
        self.assertIn('sequence mismatch', text)
