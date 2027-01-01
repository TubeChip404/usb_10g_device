"""Windows-only host tests. No USB device is opened or accessed."""
import contextlib
import ctypes
import io
import queue
import struct
import sys
import unittest
from unittest.mock import patch

if sys.platform == 'win32':
    from scripts import host_winusb_bench as bench


@unittest.skipUnless(sys.platform == 'win32', 'WinUSB requires Windows')
class WinUsbBenchTest(unittest.TestCase):
    def setUp(self):
        self.dev = object.__new__(bench.WinUsbDevice)
        self.dev.husb = 1
        self.pending = {}
        self.packets = queue.Queue()
        self.corrupt = False

    def test_verify(self):
        body = bytes(range(256)) * 4
        buf = (ctypes.c_ubyte * (len(body) + 8)).from_buffer_copy(struct.pack('<Q', 9) + body)
        bench.verify_chunk(buf, 9, body)
        with self.assertRaisesRegex(ValueError, 'sequence mismatch'):
            bench.verify_chunk(buf, 10, body)
        for offset in (8, 521, len(buf) - 1):
            buf[offset] ^= 1
            with self.assertRaisesRegex(ValueError, f'byte {offset}:'):
                bench.verify_chunk(buf, 9, body)
            buf[offset] ^= 1

    def submit(self, handle, pipe, buf, size, transferred, ov):
        event = ov._obj.hEvent
        self.assertNotIn(event, self.pending)
        self.pending[event] = (pipe, buf)
        if pipe == bench.EP_OUT:
            self.packets.put(bytes(buf))
        ctypes.set_last_error(bench.ERROR_IO_PENDING)
        return False

    def result(self, handle, ov, transferred, wait):
        pipe, buf = self.pending.pop(ov._obj.hEvent)
        if pipe == bench.EP_IN:
            buf[:] = self.packets.get(timeout=1)
            if self.corrupt:
                buf[-1] ^= 1
        transferred._obj.value = len(buf)
        return True

    def run_loopback(self, timeout=False):
        with patch.object(bench, 'winusb') as api, patch.object(bench, 'kernel32') as kernel, \
                patch.object(self.dev, '_cancel_and_drain', side_effect=lambda ov: self.pending.pop(ov.hEvent)), \
                contextlib.redirect_stdout(io.StringIO()) as output:
            kernel.CreateEventW.side_effect = range(1, 9)
            kernel.WaitForSingleObject.return_value = 258 if timeout else 0
            kernel.ResetEvent.return_value = True
            api.WinUsb_ReadPipe.side_effect = self.submit
            api.WinUsb_WritePipe.side_effect = self.submit
            api.WinUsb_GetOverlappedResult.side_effect = self.result
            try:
                self.dev.bench_async(1024, 4, 0.021)
            finally:
                self.assertFalse(self.pending)
                self.assertCountEqual([c.args[0] for c in kernel.CloseHandle.call_args_list], range(1, 9))
            self.assertIn('(verified)', output.getvalue())
            self.assertEqual(api.WinUsb_WritePipe.call_count, 20)
            self.assertEqual(api.WinUsb_ReadPipe.call_count, 20)

    def test_reuse_slots(self):
        self.run_loopback()

    def test_corrupt_and_drain(self):
        self.corrupt = True
        with self.assertRaisesRegex(RuntimeError, 'Data mismatch at chunk 0, byte 1023'):
            self.run_loopback()

    def test_timeout_and_drain(self):
        with self.assertRaisesRegex(RuntimeError, 'timeout at chunk 0/20'):
            self.run_loopback(timeout=True)

    def test_partial_event_allocation(self):
        with patch.object(bench, 'kernel32') as kernel:
            kernel.CreateEventW.side_effect = [1, 2, None]
            with self.assertRaises(OSError):
                self.dev.bench_async(1024, 4, 0.021)
            self.assertCountEqual([c.args[0] for c in kernel.CloseHandle.call_args_list], [1, 2])
