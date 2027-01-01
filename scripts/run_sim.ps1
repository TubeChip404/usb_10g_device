param(
    [string]$VivadoBin = $env:VIVADO_BIN,
    [switch]$SingleFile
)

$ErrorActionPreference = "Stop"
if (!$VivadoBin) { $VivadoBin = Split-Path -Parent (Get-Command xvlog.bat).Source }
$root = Split-Path -Parent $PSScriptRoot
$sim  = Join-Path $root ("sim\regression_" + (Get-Date -Format yyyyMMdd_HHmmss))
$log  = Join-Path $sim "sim.log"

New-Item -ItemType Directory -Path $sim -Force | Out-Null

$rtl = @(
    "..\rtl\common\usb3_pkg.sv",
    "..\rtl\common\usb3_8b10b_pkg.sv",
    "..\rtl\common\usb3_crc_pkg.sv",
    "..\rtl\common\usb3_8b10b.sv",
    "..\rtl\common\usb3_scrambler.sv",
    "..\rtl\common\usb3_async_fifo.sv",
    "..\rtl\common\usb3_training.sv",
    "..\rtl\common\usb3_lfps.sv",
    "..\rtl\common\usb3_ltssm.sv",
    "..\rtl\common\usb3_idle_handshake.sv",
    "..\rtl\common\usb3_word_aligner.sv",
    "..\rtl\common\usb3_skp.sv",
    "..\rtl\common\usb3_rx_idle_filter.sv",
    "..\rtl\gen2\usb3_ssp_lfps.sv",
    "..\rtl\gen2\usb3_gen2_scrambler.sv",
    "..\rtl\gen2\usb3_gen2_dc_balance.sv",
    "..\rtl\gen2\usb3_gen2_tx_gearbox.sv",
    "..\rtl\gen2\usb3_gen2_block_aligner.sv",
    "..\rtl\gen2\usb3_gen2_datapath.sv",
    "..\rtl\gen2\usb3_gen2_framing.sv",
    "..\rtl\gen2\usb3_gen2_pipe.sv",
    "..\rtl\phy\xc7k\usb3_gtx10g_init.sv",
    "..\rtl\phy\xc7k\usb3_gtx10g_serdes.sv",
    "..\rtl\common\usb3_phy.sv",
    "..\rtl\common\usb3_clockgen.v",
    "..\rtl\common\usb3_reset_sync.v",
    "..\rtl\common\usb3_bulk_loopback.v",
    "..\rtl\common\usb3_bulk_stream.sv",
    "..\rtl\common\usb3_dpp_fifo.sv",
    "..\rtl\common\usb3_link.sv",
    "..\rtl\common\usb3_ep0_rom.sv",
    "..\rtl\common\usb3_ep0_handler.sv",
    "..\rtl\common\usb3_device_core.sv",
    "..\rtl\common\usb3_ila_stub.sv",
    "..\rtl\common\usb_10g_device.sv",
    "..\rtl\phy\xc7k\usb_10g_device_xc7k.sv"
)

$tb = @(
    "..\tb\tb_usb3_reset_sync.sv",
    "..\tb\tb_usb3_bulk_loopback.v",
    "..\tb\tb_usb3_units.sv",
    "..\tb\tb_usb3_enum.sv",
    "..\tb\tb_usb3_cdc.sv",
    "..\tb\tb_usb3_ltssm.sv",
    "..\tb\tb_usb3_gtx10g_init.sv",
    "..\tb\tb_usb3_ssp_ltssm.sv",
    "..\tb\tb_usb3_gen2_phy.sv",
    "..\tb\tb_usb3_gen2_enum.sv",
    "..\tb\tb_usb3_gtx10g_buf_init.sv",
    "..\tb\tb_usb3_gen2_raw80.sv",
    "..\tb\tb_usb3_gen2_skp80.sv",
    "..\tb\tb_usb3_skp_first_error.sv",
    "..\tb\tb_usb3_rec_ts2.sv",
    "..\tb\tb_usb3_header_retry.sv",
    "..\tb\tb_usb3_tx_replay.sv",
    "..\tb\tb_usb3_crc64.sv",
    "..\tb\tb_usb3_wide_bulk.sv",
    "..\tb\tb_usb3_stream_pattern.sv",
    "..\tb\tb_usb3_tx_prefix.sv",
    "..\tb\tb_usb3_tx_flush.sv",
    "..\tb\tb_usb3_credit.sv",
    "..\tb\tb_framer64.sv",
    "..\tb\tb_usb3_rx_fast_lc.sv",
    "..\tb\tb_usb3_gen1_80.sv"
)

$tests = @(
    @{ top = "tb_usb3_reset_sync";    marker = 'RESET_SYNC PASS' },
    @{ top = "tb_usb3_bulk_loopback"; marker = '\[PASS\] Simulation completed with 0 errors\.' },
    @{ top = "tb_usb3_units";         marker = 'UNITS PASS' },
    @{ top = "tb_usb3_enum";          marker = 'ENUM PASS' },
    @{ top = "tb_usb3_cdc";           marker = 'CDC PASS' },
    @{ top = "tb_usb3_ltssm";         marker = 'LTSSM PASS' },
    @{ top = "tb_usb3_gtx10g_init";   marker = 'GTX10G_INIT PASS' },
    @{ top = "tb_usb3_ssp_ltssm";     marker = 'SSP_LTSSM PASS' },
    @{ top = "tb_usb3_gen2_phy";      marker = 'GEN2_PHY PASS' },
    @{ top = "tb_usb3_gen2_enum";     marker = 'GEN2_ENUM PASS' },
    @{ top = "tb_usb3_gtx10g_buf_init"; marker = 'GTX_BUF_INIT PASS' },
    @{ top = "tb_usb3_gen2_raw80";    marker = 'GEN2_RAW80 PASS' },
    @{ top = "tb_usb3_gen2_skp80";    marker = 'GEN2_SKP80 PASS' },
    @{ top = "tb_usb3_skp_first_error"; marker = 'SKP_FIRST PASS' },
    @{ top = "tb_usb3_rec_ts2";       marker = 'REC_TS2 PASS' },
    @{ top = "tb_usb3_header_retry";   marker = 'HEADER_RETRY PASS' },
    @{ top = "tb_usb3_tx_replay";      marker = 'TX_REPLAY PASS' },
    @{ top = "tb_usb3_in_retry";       marker = 'IN_RETRY PASS' },
    @{ top = "tb_usb3_crc64";         marker = 'CRC64 PASS' },
    @{ top = "tb_usb3_pipe64";        marker = 'PIPE64 PASS' },
    @{ top = "tb_usb3_wide_bulk";     marker = 'WIDE_BULK PASS' },
    @{ top = "tb_usb3_stream";        marker = 'STREAM PASS' },
    @{ top = "tb_usb3_stream_slow";   marker = 'STREAM PASS' },
    @{ top = "tb_usb3_quad_mixed";    marker = 'WIDE_BULK PASS' },
    @{ top = "tb_usb3_stream_pattern"; marker = 'STREAM_PATTERN PASS' },
    @{ top = "tb_usb3_tx_prefix";     marker = 'TX_PREFIX PASS' },
    @{ top = "tb_usb3_quad_prefix";   marker = 'QUAD_PREFIX PASS' },
    @{ top = "tb_usb3_tx_flush";      marker = 'TX_FLUSH PASS' },
    @{ top = "tb_usb3_credit";        marker = 'CREDIT PASS' },
    @{ top = "tb_usb3_gen1_wide";     marker = 'ENUM PASS' },
    @{ top = "tb_framer64";           marker = 'FRAMER64 PASS' },
    @{ top = "tb_usb3_rx_fast_lc";    marker = 'RX_FAST_LC PASS' },
    @{ top = "tb_usb3_gen1_80";        marker = 'PASS: Gen1 80-bit bridge' }
)

if ($SingleFile) {
    $rtl = @(Join-Path $root 'usb_10g_device_xc7k_clean.sv')
} else {
    $rtl = $rtl | ForEach-Object { Join-Path $root $_.Substring(3) }
}
$tb = $tb | ForEach-Object { Join-Path $root $_.Substring(3) }
Push-Location $sim
try {
    & "$VivadoBin\xvlog.bat" -sv -work work @rtl @tb *> $log
    if ($LASTEXITCODE -ne 0) {
        Get-Content $log -Tail 80
        throw "xvlog failed with exit code $LASTEXITCODE"
    }

    foreach ($t in $tests) {
        $top = $t.top
        $snap = "${top}_sim"
        Write-Host "Running $top ..."
        & "$VivadoBin\xelab.bat" -mt 8 "work.$top" -s $snap *>> $log
        if ($LASTEXITCODE -ne 0) {
            Get-Content $log -Tail 60
            throw "xelab $top failed"
        }
        $output = & "$VivadoBin\xsim.bat" $snap -runall 2>&1
        $rc = $LASTEXITCODE
        $output | Out-File -Append $log
        if ($rc -ne 0 -or !($output -match $t.marker) -or ($output -match '^Fatal:|^ERROR:|\bFAIL\b')) {
            $output | Select-Object -Last 60
            throw "$top failed or did not report expected PASS marker"
        }
        Write-Host "  [PASS] $top"
    }
} finally {
    Pop-Location
}

Write-Host "[PASS] All $($tests.Count) Vivado simulations passed (Gen 1 and Gen 2x1, 80-bit GTX)."
