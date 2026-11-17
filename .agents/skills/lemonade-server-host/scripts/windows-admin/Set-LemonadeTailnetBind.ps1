param(
    [int[]]$Port = @(13305, 9000),
    [string]$LemonadeHost = "127.0.0.1",
    [string]$ConnectAddress = "127.0.0.1",
    [switch]$NoRestart,
    [switch]$PassThru
)

Set-StrictMode -Version Latest
Import-Module "$PSScriptRoot\LemonadeAdmin.psm1" -Force

function Get-TailscaleIPv4 {
    $candidates = Get-NetIPAddress -AddressFamily IPv4 |
        Where-Object {
            $_.IPAddress -like "100.*" -or
            $_.InterfaceAlias -like "*Tailscale*" -or
            $_.InterfaceAlias -like "*TailScale*"
        } |
        Where-Object { $_.IPAddress -ne "127.0.0.1" } |
        Sort-Object @{ Expression = { if ($_.InterfaceAlias -like "*Tailscale*") { 0 } else { 1 } } }, InterfaceMetric

    $ip = @($candidates | Select-Object -First 1).IPAddress
    if (-not $ip) {
        throw "Could not find a Tailscale IPv4 address. Start Tailscale or pass a fixed listener manually."
    }
    $ip
}

function Invoke-Netsh {
    param([Parameter(Mandatory=$true)][string[]]$Args)
    $output = & netsh @Args 2>&1
    if ($LASTEXITCODE -ne 0) {
        throw "netsh $($Args -join ' ') failed: $output"
    }
    $output
}

$paths = Get-LemonadePaths
$configPath = Join-Path (Split-Path $paths.UserModels -Parent) "config.json"
if (-not (Test-Path $configPath)) {
    throw "Lemonade config not found: $configPath"
}

$tailscaleIp = Get-TailscaleIPv4
$backup = Backup-JsonFile -Path $configPath
$config = Read-JsonFile -Path $configPath
$config.host = $LemonadeHost
$config.no_broadcast = $true
Write-JsonFile -Path $configPath -Data $config

foreach ($listenPort in $Port) {
    & netsh interface portproxy delete v4tov4 "listenaddress=$tailscaleIp" "listenport=$listenPort" 2>&1 | Out-Null
    Invoke-Netsh -Args @("interface", "portproxy", "add", "v4tov4", "listenaddress=$tailscaleIp", "listenport=$listenPort", "connectaddress=$ConnectAddress", "connectport=$listenPort") | Out-Null

    $ruleName = "Lemonade tailnet $listenPort"
    Remove-NetFirewallRule -DisplayName $ruleName -ErrorAction SilentlyContinue
    New-NetFirewallRule `
        -DisplayName $ruleName `
        -Direction Inbound `
        -Action Allow `
        -Protocol TCP `
        -LocalAddress $tailscaleIp `
        -LocalPort $listenPort `
        -RemoteAddress "100.64.0.0/10" `
        -Profile Any | Out-Null
}

if (-not $NoRestart) {
    & "$PSScriptRoot\Restart-Lemonade.ps1"
}

$result = [pscustomobject]@{
    ConfigPath = $configPath
    Backup = $backup
    LemonadeHost = $LemonadeHost
    TailscaleIp = $tailscaleIp
    Ports = $Port
    NoBroadcast = $true
}

if ($PassThru) {
    $result | ConvertTo-Json -Depth 4
} else {
    $result | Format-List
}