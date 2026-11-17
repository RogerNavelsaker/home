[CmdletBinding()]
param(
    [switch]$PassThru
)

Import-Module "$PSScriptRoot\LemonadeAdmin.psm1" -Force

function Copy-JsonObject {
    param([Parameter(Mandatory=$true)][object]$Value)
    $Value | ConvertTo-Json -Depth 80 | ConvertFrom-Json
}

function Set-Labels {
    param(
        [Parameter(Mandatory=$true)][object]$Entry,
        [string[]]$Add = @(),
        [string[]]$Remove = @()
    )
    $labels = @($Entry.labels | Where-Object { $_ })
    foreach ($item in $Remove) {
        $labels = @($labels | Where-Object { $_ -ne $item })
    }
    foreach ($item in $Add) {
        if ($labels -notcontains $item) { $labels += $item }
    }
    $Entry.labels = $labels
}

function Set-GemmaDefaults {
    param([Parameter(Mandatory=$true)][object]$Recipe)
    $args = [string]$Recipe.llamacpp_args
    foreach ($arg in @("--temp", "--top-p", "--top-k", "--min-p", "--presence-penalty", "--repeat-penalty")) {
        $args = [regex]::Replace($args, "\s*$([regex]::Escape($arg))\s+\S+", "")
    }
    $args = "$args --temp 1.0 --top-p 0.95 --top-k 64 --min-p 0.0 --presence-penalty 0.0 --repeat-penalty 1.0"
    $Recipe.llamacpp_args = ([regex]::Replace($args, "\s+", " ").Trim())
}

$aliases = [ordered]@{
    "gemma-4-26b-a4b-coding" = "gemma-4-26B-A4B-it-GGUF-UD-Q6_K_XL"
    "gemma-4-26b-a4b-general" = "gemma-4-26B-A4B-it-GGUF-UD-Q6_K_XL"
    "gemma-4-31b-coding" = "gemma-4-31B-it-GGUF-UD-Q6_K_XL"
    "gemma-4-31b-general" = "gemma-4-31B-it-GGUF-UD-Q6_K_XL"
}

$paths = Get-LemonadePaths
$userModels = Read-JsonFile -Path $paths.UserModels
$recipeOptions = Read-JsonFile -Path $paths.RecipeOptions
$userModelsBackup = Backup-JsonFile -Path $paths.UserModels
$recipeOptionsBackup = Backup-JsonFile -Path $paths.RecipeOptions
$created = @()

foreach ($newId in $aliases.Keys) {
    $sourceId = $aliases[$newId]
    $sourceModel = $userModels.$sourceId
    $sourceRecipe = $recipeOptions."user.$sourceId"
    if (-not $sourceModel) { throw "Missing user model: $sourceId" }
    if (-not $sourceRecipe) { throw "Missing recipe options: user.$sourceId" }

    $model = Copy-JsonObject -Value $sourceModel
    $recipe = Copy-JsonObject -Value $sourceRecipe
    Set-GemmaDefaults -Recipe $recipe

    if ($newId.EndsWith("-coding")) {
        if ($model.PSObject.Properties.Name -contains "mmproj") {
            $model.PSObject.Properties.Remove("mmproj")
        }
        Set-Labels -Entry $model -Add @("coding", "text", "tool-calling", "llamacpp") -Remove @("vision", "general")
    } else {
        $model.mmproj = "mmproj-F16.gguf"
        Set-Labels -Entry $model -Add @("general", "vision", "text", "tool-calling", "llamacpp") -Remove @("coding")
    }

    $userModels | Add-Member -NotePropertyName $newId -NotePropertyValue $model -Force
    $recipeOptions | Add-Member -NotePropertyName "user.$newId" -NotePropertyValue $recipe -Force
    $created += [pscustomobject]@{
        id = $newId
        source = $sourceId
        checkpoint = $model.checkpoint
        mmproj = $model.mmproj
        labels = ($model.labels -join ",")
        args = $recipe.llamacpp_args
    }
}

Write-JsonFile -Path $paths.UserModels -Data $userModels
Write-JsonFile -Path $paths.RecipeOptions -Data $recipeOptions

if ($PassThru) {
    $created | Add-Member -NotePropertyName user_models_backup -NotePropertyValue $userModelsBackup -PassThru |
        Add-Member -NotePropertyName recipe_options_backup -NotePropertyValue $recipeOptionsBackup -PassThru
}