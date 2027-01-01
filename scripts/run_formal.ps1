param(
    [string]$YosysBin = $env:YOSYS
)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
$log  = Join-Path $root "sim\formal.log"

if ([string]::IsNullOrWhiteSpace($YosysBin)) {
    $cmd = Get-Command "yosys" -ErrorAction SilentlyContinue
    if ($null -eq $cmd) {
        $cmd = Get-Command "yowasp-yosys" -ErrorAction SilentlyContinue
    }
    if ($null -eq $cmd) {
        throw "Yosys 0.71 not found. Install yosys/yowasp-yosys or set YOSYS to the executable."
    }
    $YosysBin = $cmd.Source
}

New-Item -ItemType Directory -Path (Split-Path -Parent $log) -Force | Out-Null
Remove-Item -Force $log -ErrorAction SilentlyContinue

Push-Location $root
try {
    & $YosysBin -s formal\run_formal.ys *> $log
    $code = $LASTEXITCODE
} finally {
    Pop-Location
}

Get-Content $log -Tail 20
if ($code -ne 0) {
    throw "Yosys formal flow failed with exit code $code"
}
if (-not (Select-String -Path $log -Pattern 'SAT proof finished - no model found: SUCCESS!' -Quiet)) {
    throw "Formal proof did not report SUCCESS"
}
$cover_hits = @(Select-String -Path $log -Pattern 'SAT solving finished - model found:').Count
if ($cover_hits -ne 4) {
    throw "Expected 4 reachable cover predicates, found $cover_hits"
}

Write-Host "[PASS] Yosys 0.71 Bounded Model Check completed with no counterexample."
