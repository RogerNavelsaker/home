param(
    [string[]]$Model = @(
        "gemma-4-26b-a4b-coding",
        "gemma-4-26b-a4b-general",
        "gemma-4-31b-coding",
        "gemma-4-31b-general",
        "qwen3.6-35b-a3b-coding",
        "qwen3.6-35b-a3b-general",
        "qwen3.6-27b-coding",
        "qwen3.6-27b-general"
    ),
    [int]$BatchSize = 2048,
    [int]$UbatchSize = 512,
    [switch]$PassThru
)

Set-StrictMode -Version Latest
Import-Module "$PSScriptRoot\LemonadeAdmin.psm1" -Force

function Remove-ArgWithValue {
    param(
        [Parameter(Mandatory=$true)][string]$ArgsText,
        [Parameter(Mandatory=$true)][string]$Name
    )
    $escaped = [regex]::Escape($Name)
    [regex]::Replace($ArgsText, "(^|\s)$escaped\s+(?:""[^""]*""|'[^']*'|\S+)", " ")
}

function Remove-Flag {
    param(
        [Parameter(Mandatory=$true)][string]$ArgsText,
        [Parameter(Mandatory=$true)][string]$Name
    )
    $escaped = [regex]::Escape($Name)
    [regex]::Replace($ArgsText, "(^|\s)$escaped(?=\s|$)", " ")
}

function Normalize-Args {
    param([Parameter(Mandatory=$true)][string]$ArgsText)
    [regex]::Replace($ArgsText, "\s+", " ").Trim()
}

$paths = Get-LemonadePaths
$data = Read-JsonFile -Path $paths.RecipeOptions
$backup = Backup-JsonFile -Path $paths.RecipeOptions
$updated = @()

foreach ($modelId in $Model) {
    $key = Get-RecipeOptionKey -Model $modelId
    $recipe = $data.$key
    if (-not $recipe) {
        Write-Warning "Missing recipe options: $key"
        continue
    }

    $args = [string]$recipe.llamacpp_args
    foreach ($argName in @("--batch-size", "-b", "--ubatch-size", "-ub")) {
        $args = Remove-ArgWithValue -ArgsText $args -Name $argName
    }
    foreach ($flagName in @("--no-mmap", "--mmap", "-dio")) {
        $args = Remove-Flag -ArgsText $args -Name $flagName
    }

    $args = Normalize-Args "$args --no-mmap -dio --batch-size $BatchSize --ubatch-size $UbatchSize"
    $recipe.llamacpp_args = $args
    $updated += [pscustomobject]@{
        key = $key
        model = $modelId
        backend = $recipe.llamacpp_backend
        ctx_size = $recipe.ctx_size
        llamacpp_args = $recipe.llamacpp_args
        backup = $backup
    }
}

Write-JsonFile -Path $paths.RecipeOptions -Data $data

if ($PassThru) {
    $updated | ConvertTo-Json -Depth 6
} else {
    [pscustomobject]@{ updated = $updated.Count; backup = $backup }
}