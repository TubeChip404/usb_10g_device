# Passive Windows PnP check. Do not open the USB pipes or reset the device.
param(
    [ValidateRange(1,86400)][int]$Seconds = 300,
    [string]$InstanceId = 'USB\VID_1D50&PID_605A\0001',
    [string]$LogPath = (Join-Path $PSScriptRoot (Get-Date -Format "'../sim/pnp_'yyyyMMdd_HHmmss'.log'"))
)
$ErrorActionPreference = 'Stop'
$timer = [Diagnostics.Stopwatch]::StartNew()
$old = $null; $previousArrival = $null; $arrivals = 0; $missing = 0; $samples = 0; $unknown = 0
function Record([string]$line) {
    $entry = "$(Get-Date -Format o) $line"
    Add-Content -LiteralPath $LogPath -Encoding UTF8 -Value $entry
    Write-Output $entry
}
Record "START $InstanceId duration=$Seconds"
do {
    $props = @{}
    Get-PnpDeviceProperty -InstanceId $InstanceId -KeyName 'DEVPKEY_Device_IsPresent','DEVPKEY_Device_LastArrivalDate','DEVPKEY_Device_LastRemovalDate','DEVPKEY_Device_ProblemCode' -ErrorAction SilentlyContinue | ForEach-Object { $props[$_.KeyName] = $_.Data }
    $present = $props['DEVPKEY_Device_IsPresent']
    $arrival = $props['DEVPKEY_Device_LastArrivalDate']
    if ($null -eq $present) { $unknown++ } elseif (!$present) { $missing++ }
    if ($arrival) {
        if ($previousArrival -and $arrival -ne $previousArrival) { $arrivals++ }
        $previousArrival = $arrival
    }
    $line = "present=$present arrival=$arrival removal=$($props['DEVPKEY_Device_LastRemovalDate']) problem=$($props['DEVPKEY_Device_ProblemCode'])"
    if ($line -ne $old) { Record $line; $old = $line }
    $samples++
    if ($timer.Elapsed.TotalSeconds -ge $Seconds) { break }
    Start-Sleep -Milliseconds 750
} while ($true)
Record "END samples=$samples new_arrivals=$arrivals absent_samples=$missing unknown_samples=$unknown"
if ($arrivals -or $missing -or $unknown -or !$previousArrival -or $props['DEVPKEY_Device_ProblemCode'] -ne 0) { throw 'Idle PnP check failed or incomplete; see log.' }
