param(
    [int]$HealthTimeoutSec = 45
)

& "$PSScriptRoot\Stop-Lemonade.ps1"
Start-Sleep -Seconds 2
& "$PSScriptRoot\Start-Lemonade.ps1" -HealthTimeoutSec $HealthTimeoutSec