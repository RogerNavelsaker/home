[CmdletBinding()]
param(
    [string[]]$Model = @(
        "Qwen3.6-27B-GGUF-UD-Q6_K_XL",
        "Qwen3.6-27B-MTP-GGUF-UD-Q6_K_XL",
        "Qwen3.6-35B-A3B-GGUF-UD-Q6_K_XL",
        "Qwen3.6-35B-A3B-MTP-GGUF-UD-Q6_K_XL"
    ),
    [string]$TextSuffix = "-text",
    [string]$VisionSuffix = "-vision",
    [string]$Mmproj = "mmproj-F16.gguf",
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
    if ($labels.Count -gt 0) {
        $Entry.labels = $labels
    }
}

$paths = Get-LemonadePaths
$userModels = Read-JsonFile -Path $paths.UserModels
$recipeOptions = Read-JsonFile -Path $paths.RecipeOptions
$userModelsBackup = Backup-JsonFile -Path $paths.UserModels
$recipeOptionsBackup = Backup-JsonFile -Path $paths.RecipeOptions

$created = @()
foreach ($id in $Model) {
    $sourceModel = $userModels.$id
    $sourceRecipe = $recipeOptions."user.$id"
    if (-not $sourceModel -or -not $sourceRecipe) {
        Write-Warning "Skipping missing model or recipe: $id"
        continue
    }

    $isMtp = $id -match "MTP"
    $baseVisionId = if ($isMtp) { $id -replace "-MTP", "" } else { $id }
    $visionSourceModel = $userModels.$baseVisionId
    $visionSourceRecipe = $recipeOptions."user.$baseVisionId"
    if (-not $visionSourceModel) { $visionSourceModel = $sourceModel }
    if (-not $visionSourceRecipe) { $visionSourceRecipe = $sourceRecipe }

    $textId = "$id$TextSuffix"
    $textRecipeKey = "user.$textId"
    $textModel = Copy-JsonObject -Value $sourceModel
    if ($textModel.PSObject.Properties.Name -contains "mmproj") {
        $textModel.PSObject.Properties.Remove("mmproj")
    }
    Set-Labels -Entry $textModel -Add @("text", "tool-calling", "llamacpp") -Remove @("vision")
    $userModels | Add-Member -NotePropertyName $textId -NotePropertyValue $textModel -Force

    $textRecipe = Copy-JsonObject -Value $sourceRecipe
    $args = [string]$textRecipe.llamacpp_args
    $args = [regex]::Replace($args, "\s*--dry-multiplier(\s+\S+)?", "")
    $args = [regex]::Replace($args, "\s*--dry-allowed-length(\s+\S+)?", "")
    $args = [regex]::Replace($args, "\s*--dry-base(\s+\S+)?", "")
    $args = [regex]::Replace($args, "\s*--temp\s+\S+", "")
    $args = [regex]::Replace($args, "\s*--top-k\s+\S+", "")
    $args = [regex]::Replace($args, "\s*--top-p\s+\S+", "")
    $args = [regex]::Replace($args, "\s*--min-p\s+\S+", "")
    $args = [regex]::Replace($args, "\s*--repeat-penalty\s+\S+", "")
    $args = [regex]::Replace($args, "\s*--presence-penalty\s+\S+", "")
    $args = "$args --temp 0.6 --top-k 20 --top-p 0.95 --min-p 0.0 --repeat-penalty 1.0 --presence-penalty 0.0"
    $textRecipe.llamacpp_args = ([regex]::Replace($args, "\s+", " ").Trim())
    $recipeOptions | Add-Member -NotePropertyName $textRecipeKey -NotePropertyValue $textRecipe -Force
    $created += $textId

    if (-not $isMtp) {
        $visionId = "$id$VisionSuffix"
        $visionRecipeKey = "user.$visionId"
        $visionModel = Copy-JsonObject -Value $visionSourceModel
        $visionModel.mmproj = $Mmproj
        Set-Labels -Entry $visionModel -Add @("vision", "text", "tool-calling", "llamacpp")
        $userModels | Add-Member -NotePropertyName $visionId -NotePropertyValue $visionModel -Force

        $visionRecipe = Copy-JsonObject -Value $visionSourceRecipe
        $visionArgs = [string]$visionRecipe.llamacpp_args
        $visionArgs = [regex]::Replace($visionArgs, "\s*--spec-type\s+\S+", "")
        $visionArgs = [regex]::Replace($visionArgs, "\s*--spec-draft-n-max\s+\S+", "")
        $visionArgs = [regex]::Replace($visionArgs, "\s*--dry-multiplier(\s+\S+)?", "")
        $visionArgs = [regex]::Replace($visionArgs, "\s*--dry-allowed-length(\s+\S+)?", "")
        $visionArgs = [regex]::Replace($visionArgs, "\s*--dry-base(\s+\S+)?", "")
        $visionArgs = [regex]::Replace($visionArgs, "\s*--temp\s+\S+", "")
        $visionArgs = [regex]::Replace($visionArgs, "\s*--top-k\s+\S+", "")
        $visionArgs = [regex]::Replace($visionArgs, "\s*--top-p\s+\S+", "")
        $visionArgs = [regex]::Replace($visionArgs, "\s*--min-p\s+\S+", "")
        $visionArgs = [regex]::Replace($visionArgs, "\s*--repeat-penalty\s+\S+", "")
        $visionArgs = [regex]::Replace($visionArgs, "\s*--presence-penalty\s+\S+", "")
        $visionArgs = "$visionArgs --temp 0.6 --top-k 20 --top-p 0.95 --min-p 0.0 --repeat-penalty 1.0 --presence-penalty 0.0"
        $visionRecipe.llamacpp_args = ([regex]::Replace($visionArgs, "\s+", " ").Trim())
        $recipeOptions | Add-Member -NotePropertyName $visionRecipeKey -NotePropertyValue $visionRecipe -Force
        $created += $visionId
    }
}

Write-JsonFile -Path $paths.UserModels -Data $userModels
Write-JsonFile -Path $paths.RecipeOptions -Data $recipeOptions

if ($PassThru) {
    foreach ($id in $created) {
        $recipe = $recipeOptions."user.$id"
        [pscustomobject]@{
            model = $id
            checkpoint = $userModels.$id.checkpoint
            mmproj = $userModels.$id.mmproj
            backend = $recipe.llamacpp_backend
            ctx_size = $recipe.ctx_size
            llamacpp_args = $recipe.llamacpp_args
            user_models_backup = $userModelsBackup
            recipe_options_backup = $recipeOptionsBackup
        }
    }
}