param(
    [string]$VivadoBin = $env:VIVADO_BIN
)

$ErrorActionPreference = "Stop"
if (!$VivadoBin) { $VivadoBin = Split-Path -Parent (Get-Command vivado.bat).Source }
$root   = Split-Path -Parent $PSScriptRoot
$outDir = Join-Path $root "sim\ooc"
$log    = Join-Path $outDir "synth_ooc.log"
New-Item -ItemType Directory -Path $outDir -Force | Out-Null
Remove-Item -Force $log -ErrorAction SilentlyContinue

Push-Location $root
try {
    & "$VivadoBin\vivado.bat" -mode batch -source scripts\synth_ooc.tcl `
        -log $log -journal (Join-Path $outDir "synth_ooc.jou") *> $null
    $code = $LASTEXITCODE
} finally {
    Pop-Location
}

Get-Content $log -Tail 25
if ($code -ne 0) { throw "Vivado OOC synthesis failed with exit code $code" }
if (-not (Select-String -Path $log -Pattern 'OOC_SYNTH_ALL_DONE' -Quiet)) { throw "OOC synthesis did not complete" }
if (Select-String -Path $log -Pattern 'WARNING:.*[Ll]atch|Latch inferred' -Quiet) {
    Write-Warning "Inferred latch message found; inspect the OOC log."
}
Write-Host "[PASS] OOC synthesis completed."
