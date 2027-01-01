"""Read the negotiated speed and arrival times for the AX7325 in Windows."""
import ctypes as c
from ctypes import wintypes as w
import struct

if __package__:
    from . import host_winusb_bench as usb
else:
    import host_winusb_bench as usb

cfg = c.WinDLL('cfgmgr32')
k = usb.kernel32
DEVICE = r'USB\VID_1D50&PID_605A\0001'


class Key(c.Structure):
    _fields_ = [('fmtid', usb.GUID), ('pid', w.DWORD)]


arrival_key = Key(usb.GUID.from_str('83DA6326-97A6-4088-9453-A1923F573B29'), 102)
address_key = Key(usb.GUID.from_str('A45C254E-DF1C-4EFD-8020-67D146A850E0'), 30)
hub_class = usb.GUID.from_str('F18A0E88-C30C-11D0-8815-00A0C906BED8')
cfg.CM_Locate_DevNodeW.argtypes = [c.POINTER(w.DWORD), w.LPCWSTR, w.ULONG]
cfg.CM_Get_DevNode_PropertyW.argtypes = [w.DWORD, c.POINTER(Key), c.POINTER(w.ULONG),
                                        c.c_void_p, c.POINTER(w.ULONG), w.ULONG]
cfg.CM_Get_Parent.argtypes = [c.POINTER(w.DWORD), w.DWORD, w.ULONG]
cfg.CM_Get_Device_IDW.argtypes = [w.DWORD, w.LPWSTR, w.ULONG, w.ULONG]
cfg.CM_Get_Device_Interface_ListW.argtypes = [c.POINTER(usb.GUID), w.LPCWSTR, w.LPWSTR, w.ULONG, w.ULONG]
k.DeviceIoControl.argtypes = [w.HANDLE, w.DWORD, c.c_void_p, w.DWORD, c.c_void_p,
                              w.DWORD, c.POINTER(w.DWORD), c.c_void_p]


def check(rc, operation):
    if rc:
        raise RuntimeError(f'{operation} failed (CONFIGRET {rc:#x})')


def locate(name):
    node = w.DWORD()
    check(cfg.CM_Locate_DevNodeW(c.byref(node), name, 0), f'locate {name}')
    return node


def read_property(node, key, value):
    kind, size = w.ULONG(), w.ULONG(c.sizeof(value))
    check(cfg.CM_Get_DevNode_PropertyW(node, c.byref(key), c.byref(kind), c.byref(value),
                                       c.byref(size), 0), f'property {key.pid}')
    if size.value != c.sizeof(value) or not value.value:
        raise RuntimeError(f'Missing property {key.pid}')
    return value.value


def arrival(name):
    return read_property(locate(name), arrival_key, c.c_uint64())


def connection():
    node = locate(DEVICE)
    port = read_property(node, address_key, w.DWORD())
    parent, name = w.DWORD(), c.create_unicode_buffer(512)
    check(cfg.CM_Get_Parent(c.byref(parent), node, 0), 'USB parent')
    check(cfg.CM_Get_Device_IDW(parent, name, len(name), 0), 'hub ID')
    return name.value, port


def speed(hub, port):
    paths = c.create_unicode_buffer(4096)
    check(cfg.CM_Get_Device_Interface_ListW(c.byref(hub_class), hub, paths, len(paths), 0), 'hub path')
    if not paths.value:
        raise RuntimeError('No active hub interface')
    handle = k.CreateFileW(paths.value, usb.GENERIC_WRITE, 3, None, usb.OPEN_EXISTING, 0, None)
    if handle == usb.INVALID_HANDLE_VALUE:
        raise c.WinError(c.get_last_error())

    def query(code, raw):
        buf, used = c.create_string_buffer(raw, len(raw)), w.DWORD()
        if not k.DeviceIoControl(handle, code, buf, len(raw), buf, len(raw), c.byref(used), None):
            raise c.WinError(c.get_last_error())
        return buf.raw[:used.value]

    try:
        # USB_NODE_CONNECTION_INFORMATION_EX and _EX_V2 (request USB 3.x).
        desc = query(0x220448, struct.pack('<I', port) + bytes(1020))
        if struct.unpack_from('<HH', desc, 12) != (0x1d50, 0x605a):
            raise RuntimeError('The device on this USB port changed')
        data = query(0x22045c, struct.pack('<IIII', port, 16, 4, 0))
        index, size, _, flags = struct.unpack('<IIII', data)
        if index != port or size != 16 or not flags & 1:
            raise RuntimeError('No active SuperSpeed connection')
        return (2 if flags & 4 else 1), flags
    finally:
        k.CloseHandle(handle)


if __name__ == '__main__':
    hub, port = connection()
    gen, flags = speed(hub, port)
    print(f'{DEVICE} hub={hub} port={port} flags={flags:#x} Gen {gen} arrival={arrival(DEVICE)}')
