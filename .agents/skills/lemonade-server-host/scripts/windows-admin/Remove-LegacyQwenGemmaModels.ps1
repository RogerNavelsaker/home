[CmdletBinding()]
param(
    [string[]]$Keep = @(
        "gemma-4-26b-a4b-coding",
        "gemma-4-26b-a4b-general",
        "gemma-4-31b-coding",
        "gemma-4-31b-general",
        "qwen3.6-35b-a3b-coding",
        "qwen3.6-35b-a3b-general",
        "qwen3.6-27b-coding",
        "qwen3.6-27b-general"
    ),
    [switch]$PassThru
)

Import-Module "$PSScriptRoot\LemonadeAdmin.psm1" -Force

$paths = Get-LemonadePaths
$userModels = Read-JsonFile -Path $paths.UserModels
$recipeOptions = Read-JsonFile -Path $paths.RecipeOptions
$userModelsBackup = Backup-JsonFile -Path $paths.UserModels
$recipeOptionsBackup = Backup-JsonFile -Path $paths.RecipeOptions
$keepSet = @{}
foreach ($id in $Keep) {
    $keepSet[$id] = $true
    $keepSet["user.$id"] = $true
}

$removedModels = @()
foreach ($prop in @($userModels.PSObject.Properties)) {
    $name = $prop.Name
    if (($name -match "^(Qwen3\.6|qwen3\.6|gemma-4)") -and -not $keepSet.ContainsKey($name)) {
        $userModels.PSObject.Properties.Remove($name)
        $removedModels += $name
    }
}

$removedRecipes = @()
foreach ($prop in @($recipeOptions.PSObject.Properties)) {
    $name = $prop.Name
    if (($name -match "^user\.(Qwen3\.6|qwen3\.6|gemma-4)") -and -not $keepSet.ContainsKey($name)) {
        $recipeOptions.PSObject.Properties.Remove($name)
        $removedRecipes += $name
    }
}

Write-JsonFile -Path $paths.UserModels -Data $userModels
Write-JsonFile -Path $paths.RecipeOptions -Data $recipeOptions

if ($PassThru) {
    [pscustomobject]@{
        kept = ($Keep -join ",")
        removed_models = ($removedModels -join ",")
        removed_recipes = ($removedRecipes -join ",")
        user_models_backup = $userModelsBackup
        recipe_options_backup = $recipeOptionsBackup
    }
}