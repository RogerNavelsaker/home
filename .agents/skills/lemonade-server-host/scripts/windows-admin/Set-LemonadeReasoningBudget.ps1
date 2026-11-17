[CmdletBinding()]
param(
    [Parameter(ValueFromPipelineByPropertyName=$true, ValueFromPipeline=$true)]
    [Alias("id", "model_name")]
    [string[]]$Model,

    [string]$IdPattern,
    [int]$Budget = 1024,
    [switch]$PassThru
)

begin { $items = @() }
process { if ($Model) { $items += $Model } }
end {
    $params = @{
        RemoveArg = @("--reasoning-budget", "--reasoning-budget-msg", "--reasoning-budget-message")
        AppendArgs = "--reasoning-budget $Budget"
        PassThru = $PassThru
    }
    if ($items) { $params.Model = $items }
    if ($IdPattern) { $params.IdPattern = $IdPattern }
    & "$PSScriptRoot\Set-LemonadeRecipeArgs.ps1" @params
}