Set-StrictMode -Version Latest

function Get-LemonadePaths {
    $cache = Join-Path $env:USERPROFILE ".cache\lemonade"
    $config = Join-Path $env:USERPROFILE ".config\lemonade"
    [pscustomobject]@{
        CacheDir = $cache
        ConfigDir = $config
        ServerExe = Join-Path $env:LOCALAPPDATA "lemonade_server\bin\LemonadeServer.exe"
        UserModels = Join-Path $config "user_models.json"
        RecipeOptions = Join-Path $config "recipe_options.json"
        ServerModels = Join-Path $env:LOCALAPPDATA "lemonade_server\bin\resources\server_models.json"
        ApiBase = "http://100.108.123.126:13305"
    }
}

function Invoke-LemonadeApi {
    param(
        [Parameter(Mandatory=$true)][string]$Path,
        [string]$Method = "GET",
        [object]$Body = $null,
        [int]$TimeoutSec = 30
    )

    $base = (Get-LemonadePaths).ApiBase
    $uri = "$base$Path"
    if ($null -eq $Body) {
        return Invoke-RestMethod -Uri $uri -Method $Method -TimeoutSec $TimeoutSec
    }

    $json = $Body | ConvertTo-Json -Depth 50
    Invoke-RestMethod -Uri $uri -Method $Method -ContentType "application/json" -Body $json -TimeoutSec $TimeoutSec
}

function Backup-JsonFile {
    param([Parameter(Mandatory=$true)][string]$Path)
    $backup = "$Path.bak-$(Get-Date -Format 'yyyyMMdd-HHmmss')"
    Copy-Item -Path $Path -Destination $backup
    $backup
}

function Read-JsonFile {
    param([Parameter(Mandatory=$true)][string]$Path)
    Get-Content -Path $Path -Raw | ConvertFrom-Json
}

function Write-JsonFile {
    param(
        [Parameter(Mandatory=$true)][string]$Path,
        [Parameter(Mandatory=$true)][object]$Data
    )
    $Data | ConvertTo-Json -Depth 80 | Set-Content -Path $Path -Encoding UTF8
}

function Get-QwenGemmaCustomIds {
    throw "Get-QwenGemmaCustomIds was removed. Use Get-LemonadeModel.ps1 -IdPattern instead."
}

function Resolve-LemonadeModelIds {
    param(
        [string[]]$Model,
        [string]$IdPattern
    )

    $ids = @()
    if ($Model) { $ids += $Model }
    if ($IdPattern) {
        $models = Invoke-LemonadeApi -Path "/v1/models"
        $ids += @($models.data | Where-Object { $_.id -match $IdPattern } | ForEach-Object { $_.id })
    }

    $ids | Where-Object { $_ } | Select-Object -Unique
}

function Add-UniqueLabel {
    param(
        [Parameter(Mandatory=$true)][object]$ModelObject,
        [Parameter(Mandatory=$true)][string[]]$Label
    )

    $labels = @($ModelObject.labels)
    foreach ($item in $Label) {
        if ($labels -notcontains $item) { $labels += $item }
    }
    $ModelObject.labels = $labels
}

function Get-RecipeOptionKey {
    param([Parameter(Mandatory=$true)][string]$Model)
    if ($Model.StartsWith("user.")) { return $Model }
    "user.$Model"
}

Export-ModuleMember -Function *