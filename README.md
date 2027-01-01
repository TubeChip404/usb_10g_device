# USB 3.2 Gen 2x1 FPGA Device · ALINX AX7325

A USB 3.2 Gen 2x1 device implemented in SystemVerilog / Verilog on a Kintex-7 `xc7k325tffg900-2`. SFP1 connects to the USB SuperSpeed differential pairs through an adapter board, using the on-chip GTXE2 transceivers — no external USB PHY or controller is needed. The GTX user interface is 80 bits wide, system logic runs at 125 MHz, and the Bulk user interface is 64 bits.

![AX7325 test setup: FPGA board with the SuperSpeed adapter board and USB cable](docs/images/img.jpg)

## Current Version · Dual-Rate GTXE2

The same firmware supports both 10 Gbps and 5 Gbps. After the LTSSM negotiates the link speed, the initialization state machine updates the divider, clock-and-data-recovery (CDR), and equalization parameters over DRP; when falling back to Gen 1, the corresponding configuration is reloaded. The default build is a Vendor Bulk loopback. `-Stream` is a standalone source/sink mirror, with the two directions tested in turn.

| Link | Encoding | RXOUT_DIV | RXCDR_CFG | RX Equalization |
|---|---|---:|---|---|
| Gen 1 · 5 Gbps | 8b/10b | 2 | `03_8800_8BFF_4020_0008` | LPM |
| Gen 2 · 10 Gbps | 128b/132b | 1 | `03_8000_8BFF_1020_0010` | DFE |

[Design specification](docs/SPEC.md#速率协商均衡和训练) · [GTXE2 initialization and dynamic reconfiguration](rtl/phy/xc7k/usb3_gtx10g_init.sv) · [Speed-switch simulation](tb/tb_usb3_gtx10g_init.sv) · [Measured firmware and verification records](docs/results/gen2-stability-20261230/README.md)

**Rationale for the 10 Gbps receive parameters**　The high-speed entries in the [RXCDR_CFG bit-definition guide](GTXE2_RXCDR_CFG_GUIDE.md) can be used to pick candidate values. Section 5 of the guide uses another project's CPLL and divider combination. This project uses QPLL and keeps the `03` full-word that completed long-duration testing on the AX7325. See [full-word, single-bit, and enumerated comparison](docs/results/gen2-tune-20261230/CDR.md).

## AX7325 Board Results · 2026-12-30

**Gen 2 passed two independent long runs, each completing 1 TiB continuously.** Between the two rounds, a loopback image was loaded for testing, and the same Stream firmware was reloaded. Windows + WinUSB, 1 MiB per request. Each round completes 64 alternating IN and OUT groups, 8 GiB per batch, queue depth 8, stop on first error. The table summarizes full batches by direction; rates are total bytes divided by transfer time, in decimal MB/s.

| Firmware | IN / OUT verified (GiB) | IN avg MB/s | OUT avg MB/s | Result |
|---|---:|---:|---:|---|
| [Stream long run A](docs/results/gen2-stability-20261230/fix1a/run.txt) | 512 / 512 | **888.78** | **841.77** | 21 min 12 s, 0 interruptions, no re-enumeration observed |
| [Stream long run B](docs/results/gen2-stability-20261230/fix1b/run.txt) | 512 / 512 | **888.88** | **843.18** | 21 min 11 s, 0 interruptions, no re-enumeration observed |
| [Stream queue and idle recovery](docs/results/gen2-stability-20261230/fix1idle/run.txt) | 80.375 / 80.375 | 888.73 | 841.46 | 54 batches passed, including a 60 s idle |
| [Default loopback concurrent R/W](docs/results/gen2-stability-20261230/loop-long.txt) | 32 / 32 | 695.05 | 695.05 | 1390.10 MB/s combined both directions, byte-exact verification passed |

This version fixes duplicate credit deduction on LBAD retransmission, payload not released when exiting U0, and a handshake conflict between Bulk IN Retry ACK and old packets. The Gen 2 GTXE2 transmit parameters `TXDIFFCTRL / TXPRECURSOR / TXPOSTCURSOR` use `12 / 3 / 10`, while Gen 1 keeps `12 / 0 / 0`. The two CDR and equalization settings are unchanged. See [tuning records, regression, and limitations](docs/results/gen2-stability-20261230/README.md), [measured summary CSV](docs/results/gen2-stability-20261230/summary.csv), and [two-round offline audit](docs/results/gen2-stability-20261230/audit.txt).

### Historical Comparison · Before Tuning

The data from the older images below is kept for comparison. This version's Gen 1 has been simulated and timing-analyzed, but has not been re-tested on a 5 Gbps port.

| Test | IN / OUT verified (GiB) | IN avg MB/s | OUT avg MB/s | Result |
|---|---:|---:|---:|---|
| [Gen 1 stability](docs/results/dual-rate-20261230/gen1/rounds.csv) | 80.375 / 80.375 | 408.58 | 431.64 | 54 rounds passed, including recovery after a 60 s idle |
| [Gen 2 first test](docs/results/dual-rate-20261230/gen2/run.txt) | 48.375 / 0.375 | 887.93 | 833.34 | Continuous read errors; OUT only short-tested |
| [Gen 2 retest after IN reset](docs/results/dual-rate-20261230/gen2-after-reset/rounds.csv) | 80.375 / 80.375 | 887.80 | 841.13 | 54 rounds passed |
| [Gen 2 alternating R/W 1 TiB](docs/results/gen2-1tib-20261230/README.md) | 512 / 512 | **888.06** | **840.28** | Two IN interruptions, completed in three segments |

- **1 TiB test** 8 GiB per batch, queue depth 8, 64 R/W groups in total, taking about 21 min 31 s. WinUSB error 31 occurred once each at the cumulative 128 GiB and 480 GiB marks, each requiring an EP1 IN reset and a full batch retest. Longest continuous completion: 544 GiB. 11,681 PnP samples showed no re-enumeration. In two earlier independent tests, the device disappeared during writes; see [fault timeline and recovery records](docs/results/gen2-1tib-20261230/README.md).
- **[CDR comparison](docs/results/gen2-0b-1tib-20261230/README.md)** With Gen 2 RXCDR_CFG[67] set to 1, the `0B_8000_8BFF_1020_0010` image enumerated 0/3 times and throughput could not be tested. The original `03` image enumerated 3/3, so the project keeps the original value. Current evidence is insufficient to attribute the transfer interruptions to the CDR.
- **[Full 10 Gbps CDR configuration comparison](docs/results/gen2-tune-20261230/CDR.md)** On the same cabling, three groups were loaded once each: Wizard no-SSC full-word, a version changing only `0A9=1040`, and the original-value control. Only the original-value control enumerated as Gen 2 and passed 2 GiB IN and OUT verification.

[Test result index and summary CSV](docs/results/README.md) · [Dual-rate measurements and timing](docs/results/dual-rate-20261230/README.md) · [Unidirectional test protocol and legacy speed tests](docs/STREAM.md) · [Historical loopback tests](docs/VERIFICATION.md)

Tests only cover the boards and host environments listed. Unidirectional data does not represent concurrent loopback throughput or physical-layer bit error rate. The project has not undergone USB-IF compliance certification.

## Choosing an Image and Test Program

| Mode | Purpose | Build | Host program |
|---|---|---|---|
| Vendor Bulk loopback (default) | Data written to EP2 OUT returns on EP1 IN; tests concurrent R/W | `run_build.ps1` | [host_winusb_bench.py](scripts/host_winusb_bench.py) |
| Dual-rate Stream unidirectional test | EP1 generates data continuously, EP2 verifies independently, no return | `run_build.ps1 -Stream` | [host_winusb_stream.py](scripts/host_winusb_stream.py) |
| CDC-ACM | Virtual serial port; requires `pyserial` | Set `ENABLE_CDC=1` at the top level, keep `STREAM_BENCH=0` | [host_cdc_loopback.py](scripts/host_cdc_loopback.py) |

Both Vendor modes use `1D50:605A`, EP2 OUT `0x02`, and EP1 IN `0x81`. **Do not run the loopback smoke test on a unidirectional image**: its short packets trigger the error latch of the unidirectional verifier. The unidirectional program uses an EP0 `B0` request to check the image type, the requested speed, and error flags. The CDC-ACM VID:PID is `1D50:605C`.

## Quick Start

1. **Check the hardware.** Connect the AX7325's SFP1 to a correctly wired SuperSpeed adapter board, and to a host port that supports 10 Gbps. C8/C7 must carry a 125 MHz low-jitter differential reference clock. If the reference clock source differs, verify the hardware and constraints first.
2. **Pick a firmware.** Use `sim/stream_xc7k/usb_10g_device_xc7k_stream.bit` from the matching dual-rate firmware package to reproduce the measurements, or build from source as described below. The Git source package does not include bitstreams. In Vivado Hardware Manager, confirm the target is `xc7k325t` and run **Program Device**. A JTAG download drops the current USB session and only writes the volatile configuration RAM; it does not survive power-off.
3. **Check enumeration.** Windows binds WinUSB to the Vendor device; LED1, LED2, and LED3 indicate U0, Configured, and Gen 2 respectively. You can verify the negotiated result via USBView's `DeviceIsOperatingAtSuperSpeedPlusOrHigher` rather than the device name or `bcdUSB` alone.

   ![USBView enumeration: DeviceIsOperatingAtSuperSpeedPlusOrHigher is yes at 10 Gbps (CDC-ACM mode, 1D50:605C)](docs/images/emu.jpg)

4. **Pick one command group below per image.** Run from the project root, Windows Python 3.10; the WinUSB tests need only the standard library.

### Dual-Rate Unidirectional Stability Test

After building `-Stream`, load the newly generated `usb_10g_device_xc7k_stream.bit` with Hardware Manager, or set `AX7325_JTAG_SERIAL` and run `vivado -mode batch -source scripts/program_ax7325.tcl -tclargs stream`. The legacy `stream128` firmware does not enable the Gen 1 unidirectional data stream.

On Windows, first connect to a 5 Gbps port and run the first command. After it passes, keep the board powered, switch to a 10 Gbps port, wait for re-enumeration, and then run the second. Use a fresh output directory each time.

```powershell
python scripts/host_winusb_stability.py --gen 1 --output sim/check_gen1
python scripts/host_winusb_stability.py --gen 2 --output sim/check_gen2
```

Each run reads and writes 80.375 GiB, including one 60 s idle and recovery. The script checks the Windows port and B0, and stops on data errors, timeouts, or re-enumeration. Stability tests record rates but impose no speed threshold. For a short Gen 1 test use `python scripts/host_winusb_stream.py --gen 1 --direction in`; replace `in` with `out` to test writes. Omitting `--gen` requires Gen 2.

### Gen 2 Unidirectional Alternating 1 TiB R/W

Use a freshly loaded dual-rate Stream image that has enumerated as Gen 2 and has not yet transferred data. Close other WinUSB test programs; the output directory must not exist yet. The default is stop on first error.

```powershell
python -B docs/results/gen2-0b-1tib-20261230/run_1tib.py --output sim/check_1tib
```

Afterwards run `python -B docs/results/gen2-stability-20261230/verify_1tib.py sim/check_1tib` to audit batches, counts, and device state. Add `--continue-in31` only when reproducing the legacy segmented diagnostics. That mode allows recovery attempts for specific IN error 31 and must not be used to validate continuous stability.

### Gen 2 Unidirectional Speed Test · 2 GiB per Round

```powershell
python scripts/host_winusb_stream.py --direction in  --mib 2048 --queue 8 --rounds 3 --target 800
if ($LASTEXITCODE) { throw 'IN test failed' }
python scripts/host_winusb_stream.py --direction out --mib 2048 --queue 8 --rounds 3 --target 800
if ($LASTEXITCODE) { throw 'OUT test failed' }
```

`--mib` is the MiB count per round. Exit code `0` means all rounds met the target, `1` means at least one round was too slow, and `2` means a parameter, device, I/O, or verification anomaly. On disconnects, timeouts, or verification errors, keep the failure record and retest after recovering a clean session. [Protocol and legacy speed-test definitions](docs/STREAM.md)

### Default Loopback Build · Concurrent R/W with Return-Data Verification

```powershell
python scripts/host_winusb_bench.py --size 65536 --queue 8 --mb 16
python scripts/host_winusb_bench.py --size 1048576 --queue 8 --mb 2148
```

`--size` is in bytes and must be a positive multiple of 1024. `--mb` is decimal MB per direction, floored to whole requests, with at least one queue depth submitted. The second command actually transfers 2 GiB per direction. The previous loopback version measured 682.36 MB/s per direction across three rounds on 2026-12-29; the [historical record](docs/PERFORMANCE.md) including failures is not directly comparable to the unidirectional tests here.

## Building from Source

Use **Vivado 2022.2**. From the project root, pick one build command; if PowerShell has no PATH entry for Vivado, set `$env:VIVADO_BIN` or pass `-VivadoBin` to the script. The scripts use 8 jobs and check GTX width, clock endpoints, and setup/hold.

```powershell
.\scripts\run_build.ps1              # default loopback
.\scripts\run_build.ps1 -Stream      # unidirectional test
.\scripts\run_build_ila.ps1          # ILA/VIO debug build
```

| Mode | Direct Vivado Tcl | Local output |
|---|---|---|
| Loopback | `vivado -mode batch -source scripts/build_vivado.tcl` | `sim/vivado_xc7k/usb_10g_device_xc7k.bit` |
| Unidirectional | `vivado -mode batch -source scripts/build_vivado.tcl -tclargs stream` | `sim/stream_xc7k/usb_10g_device_xc7k_stream.bit` |
| Debug | `vivado -mode batch -source scripts/build_vivado_ila.tcl` | `sim/vivado_ila_xc7k/usb_10g_device_xc7k_ila.bit` and the matching `.ltx` |

The current unidirectional image file name ends in `_stream.bit`. The legacy `_stream128.bit` is only for reproducing early Gen 2 data. The debug image uses probe files from the same build only.

**Manual integration — one of two**: import the modular `rtl/` per the [build script](scripts/build_vivado.tcl), or import only the [single-file RTL](usb_10g_device_xc7k_clean.sv); do not import both. Add the [board constraints](constraints/xc7k/top_ax7325.xdc) and the [internal clock constraints](constraints/xc7k/usb_10g_device_int.xdc). The top level is `usb_10g_device_xc7k`; set `STREAM_BENCH=1` when synthesizing the unidirectional image manually. After modifying RTL, sync the 36 source files with `python scripts/make_clean.py`; the standalone ILA implementation is not in the single file.

## Regression and Implementation Results

The [implementation and verification record](docs/results/gen2-stability-20261230/README.md) for the current version includes 33 simulations, 16 host tests, implementation reports for both images, and clock-domain-crossing checks. Both images have 0 default DRC violations. The Stream's two clock models still each carry 17 Critical CDC report items, and the TIMING-25 clock-derivation warnings still need review.

### Pre-Tuning Dual-Rate Baseline Below

[Pre-release offline rechecks](docs/results/dual-rate-20261230/release-checks.txt) cover both RTL organizations and host emulation tests. The [42 build inputs](docs/results/dual-rate-20261230/build-inputs.sha256) corresponding to the measured images have been verified by SHA-256, and the regenerated single file is byte-identical to the release version.

| Check | Result | Evidence |
|---|---|---|
| XSim modular / single-file | 31/31 each, covering CRC, retry, backpressure, Recovery, Gen 1 → Gen 2 → Gen 1, reconfiguration interrupts, and dual-rate data flows | [Simulation log](docs/results/dual-rate-20261230/simulation.txt) |
| Windows host emulation | 16/16 passed, covering queue reuse, content corruption, counter wraparound, rate judgment, and device-disappearance detection | [Host tests](docs/results/dual-rate-20261230/host-tests.txt) |
| Dual-rate Stream, 4 ns PMA model | WNS / WHS +0.176 / +0.054 ns, 0 default DRC violations | [Unidirectional implementation](docs/results/dual-rate-20261230/stream-implementation.txt) |
| Same Stream implementation, Gen 1 8 ns PMA model | WNS / WHS +0.661 / +0.054 ns, TNS / THS both 0 | [Gen 1 timing](docs/results/dual-rate-20261230/gen1_timing.rpt) |
| Dual-rate default loopback, 4 ns PMA model | WNS / WHS +0.869 / +0.068 ns, 0 default DRC violations, not board-tested this round | [Loopback implementation](docs/results/dual-rate-20261230/loop-implementation.txt) |

**Timing and CDC limitations**　Both rate models still carry [TIMING-25 clock-derivation warnings](docs/results/dual-rate-20261230/README.md). The [full-design CDC report](docs/results/dual-rate-20261230/gen1_cdc.rpt) for the Gen 1 model lists 17 Critical items that still need review.

```powershell
.\scripts\run_sim.ps1
python scripts/make_clean.py
.\scripts\run_sim.ps1 -SingleFile
python -m unittest -v tb.test_winusb_bench tb.test_winusb_stream tb.test_winusb_stability
```

## Configuration, Hardware, and Documentation

After changing the [board-level top parameters](rtl/phy/xc7k/usb_10g_device_xc7k.sv), resynthesize. Some submodules default to single-word for legacy-test compatibility and require explicit width parameters when instantiated standalone.

| Parameter | Default | Effect |
|---|---:|---|
| `STREAM_BENCH` | `0` | Requires GEN2_CAPABLE, wide mode, and the Vendor interface. Source/sink remain usable after negotiating down to Gen 1 |
| `WIDE_BULK` / `EARLY_BULK_IN` | `1` / `1` | 64-bit user interface; publish cached full packets early. Disable early publish if a custom data source may stall |
| `BULK_T2_HOLD` | `3` | Number of Type 2 credits the default loopback holds back from returning on consecutive full packets |
| `ENABLE_CDC` / `GEN2_CAPABLE` | `0` / `1` | Select CDC-ACM; allow Gen 2 negotiation with Gen 1 fallback |
| `MAX_BURST` / `BULK_IN_IDLE_CYCLES` | `16` / `1024` | Endpoint burst capacity and Bulk IN idle-determination cycles |
| `WITH_LPM` / `USE_FABRIC_REFCLK` | `0` / `0` | Do not accept U1/U2 by default; use external MGTREFCLK0 |
| `ENABLE_DFE_GEN2` | `1` | Gen 2 uses DFE; see the [design specification](docs/SPEC.md) for speed-switch and CDR parameters |

| Port | Pin P/N or single-ended | Function |
|---|---|---|
| `clk200_p/n` | AE10 / AF10 | On-board 200 MHz system clock |
| `ref125_p/n` | C8 / C7 | Bank 118 MGTREFCLK0, 125 MHz differential reference clock |
| `sfp_tx_p/n`, `sfp_rx_p/n` | K2 / K1, K6 / K5 | SFP1, GTX Quad 117 Ch0 |
| `sfp_tx_disable` | T28 | Low level enables transmit |
| `user_led0/1/2` | A22, C19, B19 | U0, Configured, Gen 2 active |

- [Common logic](rtl/common/) · [Gen 2 PIPE](rtl/gen2/) · [GTXE2 and board-level top](rtl/phy/xc7k/) · [Testbenches](tb/) · [Build and debug scripts](scripts/)
- [Porting and debugging](docs/AX7325_NATIVE80.md) · [Loopback optimization record](docs/TUNING.md) · [Historical test reports](docs/VERIFICATION.md) · [Historical loopback CSV](docs/results/throughput.csv)
- The original project is marked BSD 2-Clause. When distributing source and firmware, keep the license text and copyright notice of the original repository.