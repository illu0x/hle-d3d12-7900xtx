# Before a launch: which other programs hold the card's memory. On an 8 GB card the system
# gives the game only what they leave (a run here: budget 7,378 MB fell to 5,100 MB with
# Discord, Firefox, Steam and dwm holding 3.2 GB), and past that budget the game's memory
# is moved into the PC's RAM and read over the bus every frame.
# Read only: Windows' "GPU Process Memory" counters and process names.
param([int]$WarnMB = 1024)
try {
    $samples = (Get-Counter '\GPU Process Memory(*)\Dedicated Usage' -ErrorAction Stop).CounterSamples
} catch {
    exit 0
}
$rows = $samples | Where-Object CookedValue -gt 64MB | ForEach-Object {
    $procId = [int]($_.InstanceName -replace '^pid_(\d+).*', '$1')
    $name = (Get-Process -Id $procId -ErrorAction SilentlyContinue).ProcessName
    if ($name -and $name -ne 'victory') { [pscustomobject]@{ Name = $name; MB = [math]::Round($_.CookedValue / 1MB) } }
} | Group-Object Name | ForEach-Object { [pscustomobject]@{ Name = $_.Name; MB = ($_.Group | Measure-Object MB -Sum).Sum } } |
    Sort-Object MB -Descending
$total = ($rows | Measure-Object MB -Sum).Sum
if ($total -ge $WarnMB) {
    Write-Host ("Other programs hold {0} MB of the card's memory; the game gets that much less:" -f $total) -ForegroundColor Yellow
    $rows | Select-Object -First 8 | ForEach-Object { Write-Host ("  {0,-20} {1,6} MB" -f $_.Name, $_.MB) }
    Write-Host "  Close them or turn off their hardware acceleration (Discord, browsers, Steam overlay) for more fps." -ForegroundColor Yellow
}
