param(
    [string]$VivadoBin = $env:VIVADO_BIN,
    [switch]$Stream
)

$ErrorActionPreference = "Stop"
if (!$VivadoBin) { $VivadoBin = Split-Path -Parent (Get-Command vivado.bat).Source }
$root   = Split-Path -Parent $PSScriptRoot
$folder = if ($Stream) { 'stream_xc7k' } else { 'vivado_xc7k' }
$outDir = Join-Path $root "sim\$folder"
$extra = @()
if ($Stream) { $extra = @('-tclargs', 'stream') }
$log    = Join-Path $outDir "build.log"
New-Item -ItemType Directory -Path $outDir -Force | Out-Null
Remove-Item -Force $log -ErrorAction SilentlyContinue

Push-Location $root
try {
    & "$VivadoBin\vivado.bat" -mode batch -source scripts\build_vivado.tcl `
        -log $log -journal (Join-Path $outDir "build.jou") @extra *> $null
    $code = $LASTEXITCODE
} finally {
    Pop-Location
}

Get-Content $log -Tail 30
if ($code -ne 0) { throw "Vivado build failed with exit code $code" }
if (-not (Select-String -Path $log -Pattern 'VIVADO_BUILD_ALL_DONE' -Quiet)) { throw "Vivado build did not complete" }

$timing_report = Join-Path $outDir "impl_timing_summary.rpt"
if (-not (Test-Path $timing_report)) { throw "Implementation timing report missing" }
if (-not (Select-String -Path $timing_report -Pattern 'All user specified timing constraints are met' -Quiet)) {
    throw "Implementation timing constraints were NOT met! Inspect $timing_report"
}

$image = if ($Stream) { 'usb_10g_device_xc7k_stream.bit' } else { 'usb_10g_device_xc7k.bit' }
$bitstream = Join-Path $outDir $image
if (-not (Test-Path $bitstream)) { throw "Bitstream not generated: $bitstream" }

Write-Host "[PASS] Vivado synthesis, implementation, timing closure and bitstream completed: $bitstream"
