param([switch]$Json)

Import-Module "$PSScriptRoot\LemonadeAdmin.psm1" -Force
$health = Invoke-LemonadeApi -Path "/api/v0/health"

if ($Json) {
    $health | ConvertTo-Json -Depth 50
} else {
    $health
}