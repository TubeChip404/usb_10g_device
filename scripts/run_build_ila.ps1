param(
    [string]$VivadoBin = $env:VIVADO_BIN
)

$ErrorActionPreference = "Stop"
if (!$VivadoBin) { $VivadoBin = Split-Path -Parent (Get-Command vivado.bat).Source }
$root   = Split-Path -Parent $PSScriptRoot
$outDir = Join-Path $root "sim\vivado_ila_xc7k"
$log    = Join-Path $outDir "build.log"
New-Item -ItemType Directory -Path $outDir -Force | Out-Null
Remove-Item -Force $log -ErrorAction SilentlyContinue

Push-Location $root
try {
    & "$VivadoBin\vivado.bat" -mode batch -source scripts\build_vivado_ila.tcl `
        -log $log -journal (Join-Path $outDir "build.jou") *> $null
    $code = $LASTEXITCODE
} finally {
    Pop-Location
}

Get-Content $log -Tail 30
if ($code -ne 0) { throw "Vivado ILA build failed with exit code $code" }
if (-not (Select-String -Path $log -Pattern 'VIVADO_ILA_BUILD_ALL_DONE' -Quiet)) { throw "Vivado ILA build did not complete" }

Write-Host "[PASS] Vivado ILA build completed."
