param()

Import-Module "$PSScriptRoot\LemonadeAdmin.psm1" -Force

try {
    Invoke-LemonadeApi -Path "/api/v0/health" | ConvertTo-Json -Depth 20
} catch {
    Write-Error "Lemonade health check failed: $($_.Exception.Message)"
    exit 1
}

Get-Process LemonadeServer,llama-server -ErrorAction SilentlyContinue |
    Select-Object ProcessName,Id,StartTime,CPU,WorkingSet64 |
    Format-Table -AutoSize