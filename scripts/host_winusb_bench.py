#!/usr/bin/env python3
"""Windows native WinUSB (winusb.dll) async OVERLAPPED + RAW_IO=1 full-duplex
Bulk loopback benchmark for usb_10g_device (VID=0x1D50, PID=0x605A).

Matches the benchmark methodology of usb3_g5_device/docs/BENCHMARK.md:
- Enumerates the WinUSB device interface via SetupAPI (setupapi.dll)
- Opens handle with FILE_FLAG_OVERLAPPED
- Enables RAW_IO on EP_IN (0x81) only for packet-aligned reads
- Runs smoke verification (4B..16KB) + async multi-URB full-duplex throughput test
"""

import argparse
import ctypes
from ctypes import wintypes
import random
import struct
import threading
import time
import uuid

VID_PID = "vid_1d50&pid_605a"
EP_IN = 0x81
EP_OUT = 0x02

GENERIC_READ = 0x80000000
GENERIC_WRITE = 0x40000000
FILE_SHARE_READ = 1
FILE_SHARE_WRITE = 2
OPEN_EXISTING = 3
FILE_ATTRIBUTE_NORMAL = 0x80
FILE_FLAG_OVERLAPPED = 0x40000000
INVALID_HANDLE_VALUE = wintypes.HANDLE(-1).value

DIGCF_PRESENT = 0x02
DIGCF_DEVICEINTERFACE = 0x10
ERROR_IO_PENDING = 997
WAIT_OBJECT_0 = 0

POLICY_AUTO_CLEAR_STALL = 0x02
POLICY_PIPE_TRANSFER_TIMEOUT = 0x03
POLICY_RAW_IO = 0x07


class GUID(ctypes.Structure):
    _fields_ = [
        ("Data1", wintypes.DWORD),
        ("Data2", wintypes.WORD),
        ("Data3", wintypes.WORD),
        ("Data4", ctypes.c_ubyte * 8),
    ]

    @classmethod
    def from_str(cls, s):
        u = uuid.UUID(s)
        d = u.bytes_le
        g = cls()
        ctypes.memmove(ctypes.byref(g), d, 16)
        return g


class SP_DEVICE_INTERFACE_DATA(ctypes.Structure):
    _fields_ = [
        ("cbSize", wintypes.DWORD),
        ("InterfaceClassGuid", GUID),
        ("Flags", wintypes.DWORD),
        ("Reserved", ctypes.POINTER(wintypes.ULONG)),
    ]


class OVERLAPPED(ctypes.Structure):
    _fields_ = [
        ("Internal", ctypes.c_void_p),
        ("InternalHigh", ctypes.c_void_p),
        ("Offset", wintypes.DWORD),
        ("OffsetHigh", wintypes.DWORD),
        ("hEvent", wintypes.HANDLE),
    ]


kernel32 = ctypes.WinDLL("kernel32", use_last_error=True)
setupapi = ctypes.WinDLL("setupapi", use_last_error=True)
winusb = ctypes.WinDLL("winusb", use_last_error=True)

# Compare the completed RX buffer in place. c_char_p points at the immutable
# bytes object; memcmp uses the supplied length, including embedded zeroes.
_memcmp = ctypes.CDLL("msvcrt").memcmp
_memcmp.argtypes = [ctypes.c_void_p, ctypes.c_char_p, ctypes.c_size_t]
_memcmp.restype = ctypes.c_int


def verify_chunk(buf, expected_seq, body):
    if len(buf) != len(body) + 8:
        raise ValueError("Invalid chunk buffer length")
    seq, = struct.unpack_from('<Q', buf)
    if seq != expected_seq:
        raise ValueError(f"Chunk sequence mismatch: expected {expected_seq}, received {seq}")
    if _memcmp(ctypes.addressof(buf) + 8, body, len(body)):
        # Only pay for the byte-level diagnostic on a failed transfer.
        off = next(i for i, value in enumerate(body) if buf[i + 8] != value)
        raise ValueError(f"Data mismatch at chunk {seq}, byte {off + 8}: "
                         f"got {buf[off + 8]:02x}, expected {body[off]:02x}")

setupapi.SetupDiGetClassDevsW.argtypes = [ctypes.POINTER(GUID), wintypes.LPCWSTR, wintypes.HWND, wintypes.DWORD]
setupapi.SetupDiGetClassDevsW.restype = wintypes.HANDLE
setupapi.SetupDiEnumDeviceInterfaces.argtypes = [
    wintypes.HANDLE, ctypes.c_void_p, ctypes.POINTER(GUID), wintypes.DWORD, ctypes.POINTER(SP_DEVICE_INTERFACE_DATA)
]
setupapi.SetupDiEnumDeviceInterfaces.restype = wintypes.BOOL
setupapi.SetupDiGetDeviceInterfaceDetailW.argtypes = [
    wintypes.HANDLE, ctypes.POINTER(SP_DEVICE_INTERFACE_DATA), ctypes.c_void_p,
    wintypes.DWORD, ctypes.POINTER(wintypes.DWORD), ctypes.c_void_p
]
setupapi.SetupDiGetDeviceInterfaceDetailW.restype = wintypes.BOOL
setupapi.SetupDiDestroyDeviceInfoList.argtypes = [wintypes.HANDLE]
setupapi.SetupDiDestroyDeviceInfoList.restype = wintypes.BOOL

kernel32.CreateFileW.argtypes = [
    wintypes.LPCWSTR, wintypes.DWORD, wintypes.DWORD, ctypes.c_void_p,
    wintypes.DWORD, wintypes.DWORD, wintypes.HANDLE
]
kernel32.CreateFileW.restype = wintypes.HANDLE
kernel32.CloseHandle.argtypes = [wintypes.HANDLE]
kernel32.CloseHandle.restype = wintypes.BOOL
kernel32.CreateEventW.argtypes = [ctypes.c_void_p, wintypes.BOOL, wintypes.BOOL, wintypes.LPCWSTR]
kernel32.CreateEventW.restype = wintypes.HANDLE
kernel32.WaitForSingleObject.argtypes = [wintypes.HANDLE, wintypes.DWORD]
kernel32.WaitForSingleObject.restype = wintypes.DWORD
kernel32.ResetEvent.argtypes = [wintypes.HANDLE]
kernel32.ResetEvent.restype = wintypes.BOOL
kernel32.CancelIoEx.argtypes = [wintypes.HANDLE, ctypes.POINTER(OVERLAPPED)]
kernel32.CancelIoEx.restype = wintypes.BOOL

winusb.WinUsb_Initialize.argtypes = [wintypes.HANDLE, ctypes.POINTER(wintypes.HANDLE)]
winusb.WinUsb_Initialize.restype = wintypes.BOOL
winusb.WinUsb_Free.argtypes = [wintypes.HANDLE]
winusb.WinUsb_Free.restype = wintypes.BOOL
winusb.WinUsb_SetPipePolicy.argtypes = [wintypes.HANDLE, ctypes.c_ubyte, wintypes.ULONG, wintypes.ULONG, ctypes.c_void_p]
winusb.WinUsb_SetPipePolicy.restype = wintypes.BOOL
winusb.WinUsb_ResetPipe.argtypes = [wintypes.HANDLE, ctypes.c_ubyte]
winusb.WinUsb_ResetPipe.restype = wintypes.BOOL
winusb.WinUsb_ReadPipe.argtypes = [
    wintypes.HANDLE, ctypes.c_ubyte, ctypes.c_void_p, wintypes.ULONG,
    ctypes.POINTER(wintypes.ULONG), ctypes.POINTER(OVERLAPPED)
]
winusb.WinUsb_ReadPipe.restype = wintypes.BOOL
winusb.WinUsb_WritePipe.argtypes = [
    wintypes.HANDLE, ctypes.c_ubyte, ctypes.c_void_p, wintypes.ULONG,
    ctypes.POINTER(wintypes.ULONG), ctypes.POINTER(OVERLAPPED)
]
winusb.WinUsb_WritePipe.restype = wintypes.BOOL
winusb.WinUsb_GetOverlappedResult.argtypes = [
    wintypes.HANDLE, ctypes.POINTER(OVERLAPPED), ctypes.POINTER(wintypes.ULONG), wintypes.BOOL
]
winusb.WinUsb_GetOverlappedResult.restype = wintypes.BOOL
winusb.WinUsb_QueryDeviceInformation.argtypes = [
    wintypes.HANDLE, wintypes.ULONG, ctypes.POINTER(wintypes.ULONG), ctypes.c_void_p
]
winusb.WinUsb_QueryDeviceInformation.restype = wintypes.BOOL


def find_winusb_path():
    # Scan registry for DeviceInterfaceGUIDs registered on VID_1D50&PID_605A, plus common Zadig/WinUSB GUIDs.
    import winreg
    guids = []
    try:
        base = r"SYSTEM\CurrentControlSet\Enum\USB\VID_1D50&PID_605A"
        with winreg.OpenKey(winreg.HKEY_LOCAL_MACHINE, base) as k:
            i = 0
            while True:
                try:
                    sub = winreg.EnumKey(k, i)
                    i += 1
                except OSError:
                    break
                try:
                    with winreg.OpenKey(k, sub + r"\Device Parameters") as dp:
                        for vname in ("DeviceInterfaceGUIDs", "DeviceInterfaceGUID"):
                            try:
                                val, _ = winreg.QueryValueEx(dp, vname)
                                if isinstance(val, list):
                                    guids.extend(val)
                                elif isinstance(val, str):
                                    guids.append(val)
                            except OSError:
                                pass
                except OSError:
                    pass
    except OSError:
        pass
    guids.append("{A5DCBF10-6530-11D2-901F-00C04FB951ED}")  # GUID_DEVINTERFACE_USB_DEVICE
    seen = set()
    for gstr in guids:
        gstr = gstr.strip()
        if not gstr or gstr in seen:
            continue
        seen.add(gstr)
        try:
            guid = GUID.from_str(gstr)
        except Exception:
            continue
        hinfo = setupapi.SetupDiGetClassDevsW(ctypes.byref(guid), None, None, DIGCF_PRESENT | DIGCF_DEVICEINTERFACE)
        if hinfo == INVALID_HANDLE_VALUE:
            continue
        try:
            idx = 0
            while True:
                idata = SP_DEVICE_INTERFACE_DATA()
                idata.cbSize = ctypes.sizeof(idata)
                if not setupapi.SetupDiEnumDeviceInterfaces(hinfo, None, ctypes.byref(guid), idx, ctypes.byref(idata)):
                    break
                idx += 1
                req = wintypes.DWORD(0)
                setupapi.SetupDiGetDeviceInterfaceDetailW(hinfo, ctypes.byref(idata), None, 0, ctypes.byref(req), None)
                if req.value == 0:
                    continue
                buf = ctypes.create_string_buffer(req.value)
                cb = 8 if ctypes.sizeof(ctypes.c_void_p) == 8 else 6
                ctypes.memmove(buf, ctypes.byref(wintypes.DWORD(cb)), 4)
                if setupapi.SetupDiGetDeviceInterfaceDetailW(hinfo, ctypes.byref(idata), buf, req.value, None, None):
                    path = ctypes.wstring_at(ctypes.addressof(buf) + 4)
                    if VID_PID in path.lower():
                        return path
        finally:
            setupapi.SetupDiDestroyDeviceInfoList(hinfo)
    raise RuntimeError("WinUSB device VID_1D50&PID_605A not found")


class WinUsbDevice:
    def __init__(self, path):
        self.hfile = kernel32.CreateFileW(
            path,
            GENERIC_READ | GENERIC_WRITE,
            FILE_SHARE_READ | FILE_SHARE_WRITE,
            None,
            OPEN_EXISTING,
            FILE_ATTRIBUTE_NORMAL | FILE_FLAG_OVERLAPPED,
            None,
        )
        if self.hfile == INVALID_HANDLE_VALUE:
            raise OSError(ctypes.get_last_error(), f"CreateFileW failed for {path}")
        self.husb = wintypes.HANDLE()
        if not winusb.WinUsb_Initialize(self.hfile, ctypes.byref(self.husb)):
            err = ctypes.get_last_error()
            kernel32.CloseHandle(self.hfile)
            raise OSError(err, "WinUsb_Initialize failed")

    def close(self):
        if self.husb:
            winusb.WinUsb_Free(self.husb)
            self.husb = None
        if self.hfile:
            kernel32.CloseHandle(self.hfile)
            self.hfile = None

    def speed_str(self):
        spd = ctypes.c_ubyte(0)
        ln = wintypes.ULONG(1)
        if winusb.WinUsb_QueryDeviceInformation(self.husb, 1, ctypes.byref(ln), ctypes.byref(spd)):
            # DEVICE_SPEED is not a Gen 1 vs Gen 2 negotiation indicator.
            return f"WinUSB code={spd.value}; check hub or LTSSM for negotiated rate"
        return "unknown"

    def set_policy(self, pipe, policy, val, ctype=ctypes.c_ubyte):
        v = ctype(val)
        if not winusb.WinUsb_SetPipePolicy(self.husb, pipe, policy, ctypes.sizeof(v), ctypes.byref(v)):
            raise OSError(ctypes.get_last_error(), f"WinUsb_SetPipePolicy pipe=0x{pipe:02x} pol={policy}")

    def _cancel_and_drain(self, ov):
        # Keep OVERLAPPED, its event and data buffer alive until completion,
        # even when the device disappears or the operation just completed.
        kernel32.CancelIoEx(self.hfile, ctypes.byref(ov))
        done = wintypes.ULONG()
        winusb.WinUsb_GetOverlappedResult(self.husb, ctypes.byref(ov), ctypes.byref(done), True)

    def sync_xfer(self, pipe, buf, timeout_ms=2000):
        ev = kernel32.CreateEventW(None, True, False, None)
        if not ev:
            raise ctypes.WinError(ctypes.get_last_error())
        ov = OVERLAPPED()
        ov.hEvent = ev
        try:
            got = wintypes.ULONG(0)
            fn = winusb.WinUsb_ReadPipe if (pipe & 0x80) else winusb.WinUsb_WritePipe
            ok = fn(self.husb, pipe, buf, len(buf), ctypes.byref(got), ctypes.byref(ov))
            if not ok:
                err = ctypes.get_last_error()
                if err != ERROR_IO_PENDING:
                    raise OSError(err, f"Pipe 0x{pipe:02x} failed immediately")
                w = kernel32.WaitForSingleObject(ev, timeout_ms)
                if w != WAIT_OBJECT_0:
                    self._cancel_and_drain(ov)
                    raise TimeoutError(f"Pipe 0x{pipe:02x} wait={w}")
                if not winusb.WinUsb_GetOverlappedResult(self.husb, ctypes.byref(ov), ctypes.byref(got), False):
                    raise OSError(ctypes.get_last_error(), f"GetOverlappedResult pipe=0x{pipe:02x}")
            return got.value
        finally:
            kernel32.CloseHandle(ev)

    def bench_async(self, chunk_size, queue_depth, total_mb, verify=True, timeout_ms=3000):
        if chunk_size <= 0 or chunk_size % 1024 or queue_depth < 1 or total_mb <= 0:
            raise ValueError("Use a positive multiple of 1024 bytes and positive queue depth / MB")
        n_chunks = max(queue_depth, int((total_mb * 1_000_000) // chunk_size))
        # The old pattern repeated every 256 B and silently accepted dropped,
        # duplicated or reordered 1024-byte packets. Keep a distinct body per
        # slot and a monotonic sequence number per submission. Never compare
        # against a TX buffer that the concurrent writer might already reuse.
        rng = random.Random(0x7325)
        bodies = [rng.randbytes(chunk_size - 8) for _ in range(queue_depth)]
        tx_bufs = [(ctypes.c_ubyte * chunk_size).from_buffer_copy(struct.pack('<Q', i) + body)
                   for i, body in enumerate(bodies)]
        rx_bufs = [(ctypes.c_ubyte * chunk_size)() for _ in range(queue_depth)]
        tx_ovs = [OVERLAPPED() for _ in range(queue_depth)]
        rx_ovs = [OVERLAPPED() for _ in range(queue_depth)]

        rx_err = [None]
        tx_err = [None]
        rx_bytes = [0]
        tx_bytes = [0]

        rx_pending = [False] * queue_depth
        tx_pending = [False] * queue_depth
        stop = threading.Event()

        def rx_thread():
            try:
                submitted = 0
                completed = 0
                pending = rx_pending
                # Pre-submit full RX queue before TX starts!
                for i in range(queue_depth):
                    if stop.is_set():
                        return
                    got = wintypes.ULONG(0)
                    ok = winusb.WinUsb_ReadPipe(self.husb, EP_IN, rx_bufs[i], chunk_size, ctypes.byref(got), ctypes.byref(rx_ovs[i]))
                    if not ok:
                        err = ctypes.get_last_error()
                        if err != ERROR_IO_PENDING:
                            rx_err[0] = f"RX submit {i} err={err}"
                            return
                    pending[i] = True
                    submitted += 1
                rx_ready.set()
                while completed < n_chunks and not stop.is_set():
                    slot = completed % queue_depth
                    w = kernel32.WaitForSingleObject(rx_ovs[slot].hEvent, timeout_ms)
                    if w != WAIT_OBJECT_0:
                        rx_err[0] = f"RX timeout at chunk {completed}/{n_chunks} (wait={w})"
                        return
                    got = wintypes.ULONG(0)
                    if not winusb.WinUsb_GetOverlappedResult(self.husb, ctypes.byref(rx_ovs[slot]), ctypes.byref(got), False):
                        rx_err[0] = f"RX result err={ctypes.get_last_error()} at chunk {completed}"
                        return
                    pending[slot] = False
                    if got.value != chunk_size:
                        rx_err[0] = f"RX short read {got.value}/{chunk_size} at chunk {completed}"
                        return
                    if verify:
                        verify_chunk(rx_bufs[slot], completed, bodies[slot])
                    rx_bytes[0] += got.value
                    completed += 1
                    if submitted < n_chunks and not stop.is_set():
                        if not kernel32.ResetEvent(rx_ovs[slot].hEvent):
                            raise ctypes.WinError(ctypes.get_last_error())
                        got2 = wintypes.ULONG(0)
                        ok = winusb.WinUsb_ReadPipe(self.husb, EP_IN, rx_bufs[slot], chunk_size, ctypes.byref(got2), ctypes.byref(rx_ovs[slot]))
                        if not ok:
                            err = ctypes.get_last_error()
                            if err != ERROR_IO_PENDING:
                                rx_err[0] = f"RX resubmit {submitted} err={err}"
                                return
                        pending[slot] = True
                        submitted += 1
            except Exception as e:
                rx_err[0] = repr(e)
            finally:
                if rx_err[0]:
                    stop.set()
                rx_ready.set()

        def tx_thread():
            try:
                rx_ready.wait()
                if stop.is_set():
                    return
                submitted = 0
                completed = 0
                pending = tx_pending
                for i in range(queue_depth):
                    if stop.is_set():
                        return
                    sent = wintypes.ULONG(0)
                    ok = winusb.WinUsb_WritePipe(self.husb, EP_OUT, tx_bufs[i], chunk_size, ctypes.byref(sent), ctypes.byref(tx_ovs[i]))
                    if not ok:
                        err = ctypes.get_last_error()
                        if err != ERROR_IO_PENDING:
                            tx_err[0] = f"TX submit {i} err={err}"
                            return
                    pending[i] = True
                    submitted += 1
                while completed < n_chunks and not stop.is_set():
                    slot = completed % queue_depth
                    w = kernel32.WaitForSingleObject(tx_ovs[slot].hEvent, timeout_ms)
                    if w != WAIT_OBJECT_0:
                        tx_err[0] = f"TX timeout at chunk {completed}/{n_chunks} (wait={w})"
                        return
                    sent = wintypes.ULONG(0)
                    if not winusb.WinUsb_GetOverlappedResult(self.husb, ctypes.byref(tx_ovs[slot]), ctypes.byref(sent), False):
                        tx_err[0] = f"TX result err={ctypes.get_last_error()} at chunk {completed}"
                        return
                    pending[slot] = False
                    if sent.value != chunk_size:
                        tx_err[0] = f"TX short write {sent.value}/{chunk_size}"
                        return
                    tx_bytes[0] += sent.value
                    completed += 1
                    if submitted < n_chunks and not stop.is_set():
                        if not kernel32.ResetEvent(tx_ovs[slot].hEvent):
                            raise ctypes.WinError(ctypes.get_last_error())
                        struct.pack_into('<Q', tx_bufs[slot], 0, submitted)
                        sent2 = wintypes.ULONG(0)
                        ok = winusb.WinUsb_WritePipe(self.husb, EP_OUT, tx_bufs[slot], chunk_size, ctypes.byref(sent2), ctypes.byref(tx_ovs[slot]))
                        if not ok:
                            err = ctypes.get_last_error()
                            if err != ERROR_IO_PENDING:
                                tx_err[0] = f"TX resubmit {submitted} err={err}"
                                return
                        pending[slot] = True
                        submitted += 1
            except Exception as e:
                tx_err[0] = repr(e)
            finally:
                if tx_err[0]:
                    stop.set()

        rx_ready = threading.Event()
        tr = threading.Thread(target=rx_thread)
        tw = threading.Thread(target=tx_thread)
        try:
            for ov in tx_ovs + rx_ovs:
                ov.hEvent = kernel32.CreateEventW(None, True, False, None)
                if not ov.hEvent:
                    raise ctypes.WinError(ctypes.get_last_error())
            t0 = time.perf_counter()
            tr.start()
            tw.start()
            tw.join()
            tr.join()
            dt = time.perf_counter() - t0
        finally:
            stop.set()
            rx_ready.set()
            for worker in (tr, tw):
                if worker.is_alive():
                    worker.join()
            for ovs, pending in ((tx_ovs, tx_pending), (rx_ovs, rx_pending)):
                for ov, active in zip(ovs, pending):
                    if active:
                        self._cancel_and_drain(ov)
                    if ov.hEvent:
                        kernel32.CloseHandle(ov.hEvent)

        if tx_err[0] or rx_err[0] or tx_bytes[0] != n_chunks * chunk_size or rx_bytes[0] != tx_bytes[0]:
            raise RuntimeError(f"bench {chunk_size}B q={queue_depth}: tx={tx_err[0]} rx={rx_err[0]}")

        mb = tx_bytes[0] / 1e6
        rate = mb / dt
        print(
            f"[PASS] {chunk_size // 1024:4d} KB q={queue_depth:2d}: {mb:6.2f} MB/dir "
            f"in {dt:5.3f} s -> {rate:6.2f} MB/s per dir ({2 * rate:6.2f} MB/s bidir) "
            f"{'(verified)' if verify else '(payload not checked)'}",
            flush=True,
        )


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--size", type=int, default=0, help="Single chunk size in bytes (0 = run full suite)")
    parser.add_argument("--queue", type=int, default=8, help="Async queue depth")
    parser.add_argument("--mb", type=float, default=256.0, help="Megabytes per direction")
    parser.add_argument("--no-verify", action="store_true", help="Skip per-byte verify for peak throughput")
    args = parser.parse_args()

    path = find_winusb_path()
    dev = WinUsbDevice(path)
    try:
        print(f"Opened WinUSB: {path} (speed={dev.speed_str()})", flush=True)
        dev.set_policy(EP_IN, POLICY_AUTO_CLEAR_STALL, 1)
        for p in (EP_IN, EP_OUT):
            dev.set_policy(p, POLICY_PIPE_TRANSFER_TIMEOUT, 3000, wintypes.ULONG)
        # Quick smoke test on non-aligned and packet boundaries
        for sz in (4, 7, 64, 1024, 2048, 4096, 16384):
            pat = bytes(((i * 19 + sz) & 0xFF) for i in range(sz))
            tb = (ctypes.c_ubyte * sz).from_buffer_copy(pat)
            rb = (ctypes.c_ubyte * sz)()
            w = dev.sync_xfer(EP_OUT, tb)
            r = dev.sync_xfer(EP_IN, rb)
            if w != sz or r != sz or bytes(rb) != pat:
                raise RuntimeError(f"Smoke mismatch at {sz}B: w={w} r={r}")
        print("[PASS] Smoke test (4B..16KB) verified 0 errors!", flush=True)

        # RAW_IO requires transfer lengths to be exact multiples of wMaxPacketSize;
        # enable it only after the non-aligned smoke test and use >=16KB chunks.
        dev.set_policy(EP_IN, POLICY_RAW_IO, 1)

        if args.size > 0:
            dev.bench_async(args.size, args.queue, args.mb, verify=not args.no_verify)
        else:
            dev.bench_async(65536, 8, 128, verify=True)
            dev.bench_async(262144, 8, 256, verify=True)
            dev.bench_async(524288, 8, 512, verify=not args.no_verify)
            dev.bench_async(1048576, 8, 512, verify=not args.no_verify)
            dev.bench_async(1048576, 16, 512, verify=True)
    finally:
        dev.close()


if __name__ == "__main__":
    main()
