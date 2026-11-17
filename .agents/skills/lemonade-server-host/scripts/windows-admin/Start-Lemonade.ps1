param(
    [int]$HealthTimeoutSec = 45
)

Import-Module "$PSScriptRoot\LemonadeAdmin.psm1" -Force

$paths = Get-LemonadePaths
if (-not (Test-Path $paths.ServerExe)) {
    Write-Error "Lemonade server executable not found: $($paths.ServerExe)"
    exit 1
}

$coopmat = [Environment]::GetEnvironmentVariable("GGML_VK_DISABLE_COOPMAT", "User")
if ($coopmat) {
    [Environment]::SetEnvironmentVariable("GGML_VK_DISABLE_COOPMAT", $coopmat, "Process")
}

$task = "StartLemonadeAdmin"
Unregister-ScheduledTask -TaskName $task -Confirm:$false -ErrorAction SilentlyContinue | Out-Null
$action = New-ScheduledTaskAction -Execute $paths.ServerExe -Argument "--silent"
$principal = New-ScheduledTaskPrincipal -UserId $env:USERNAME -LogonType Interactive -RunLevel Limited
Register-ScheduledTask -TaskName $task -Action $action -Principal $principal -Force | Out-Null
Start-ScheduledTask -TaskName $task

$ok = $false
for ($i = 0; $i -lt $HealthTimeoutSec; $i++) {
    Start-Sleep -Seconds 1
    try {
        $health = Invoke-LemonadeApi -Path "/api/v0/health" -TimeoutSec 2
        if ($health.status -eq "ok") {
            $ok = $true
            break
        }
    } catch {}
}

Unregister-ScheduledTask -TaskName $task -Confirm:$false -ErrorAction SilentlyContinue | Out-Null

if (-not $ok) {
    Write-Error "Lemonade did not become healthy within $HealthTimeoutSec seconds."
    exit 1
}

"Lemonade started."
Get-Process LemonadeServer -ErrorAction Stop |
    Select-Object ProcessName,Id,StartTime |
    Format-Table -AutoSize