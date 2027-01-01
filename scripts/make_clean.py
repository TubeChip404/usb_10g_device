#!/usr/bin/env python3
"""Generate single-file clean RTL for usb_10g_device (Kintex-7 AX7325)."""

from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "usb_10g_device_xc7k_clean.sv"

FILES = [
    "common/usb3_pkg.sv",
    "common/usb3_8b10b_pkg.sv",
    "common/usb3_crc_pkg.sv",
    "common/usb3_8b10b.sv",
    "common/usb3_scrambler.sv",
    "common/usb3_async_fifo.sv",
    "common/usb3_training.sv",
    "common/usb3_lfps.sv",
    "common/usb3_ltssm.sv",
    "common/usb3_idle_handshake.sv",
    "common/usb3_word_aligner.sv",
    "common/usb3_skp.sv",
    "common/usb3_rx_idle_filter.sv",
    "gen2/usb3_ssp_lfps.sv",
    "gen2/usb3_gen2_scrambler.sv",
    "gen2/usb3_gen2_dc_balance.sv",
    "gen2/usb3_gen2_tx_gearbox.sv",
    "gen2/usb3_gen2_block_aligner.sv",
    "gen2/usb3_gen2_datapath.sv",
    "gen2/usb3_gen2_framing.sv",
    "gen2/usb3_gen2_pipe.sv",
    "phy/xc7k/usb3_gtx10g_init.sv",
    "phy/xc7k/usb3_gtx10g_serdes.sv",
    "common/usb3_phy.sv",
    "common/usb3_clockgen.v",
    "common/usb3_reset_sync.v",
    "common/usb3_bulk_loopback.v",
    "common/usb3_bulk_stream.sv",
    "common/usb3_dpp_fifo.sv",
    "common/usb3_link.sv",
    "common/usb3_ep0_rom.sv",
    "common/usb3_ep0_handler.sv",
    "common/usb3_device_core.sv",
    "common/usb3_ila_stub.sv",
    "common/usb_10g_device.sv",
    "phy/xc7k/usb_10g_device_xc7k.sv",
]


def main() -> None:
    parts = [
        "// Auto-generated single-file clean RTL for usb_10g_device (Kintex-7 AX7325).\n"
        "// Source: rtl/ (run scripts/make_clean.py after editing rtl/).\n"
        "// Do not edit this generated file directly.\n"
    ]
    for rel in FILES:
        path = ROOT / "rtl" / rel
        parts.append(f"\n// ===== rtl/{rel} =====\n")
        parts.append(path.read_text(encoding="utf-8"))
    OUT.write_text("".join(parts), encoding="utf-8", newline="\n")
    print(f"wrote {OUT} from {len(FILES)} files")


if __name__ == "__main__":
    main()
