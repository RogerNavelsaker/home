[CmdletBinding()]
param(
    [Parameter(ValueFromPipelineByPropertyName=$true, ValueFromPipeline=$true)]
    [Alias("id", "model_name")]
    [string[]]$Model,

    [switch]$All
)

begin {
    Import-Module "$PSScriptRoot\LemonadeAdmin.psm1" -Force
    $models = @()
}

process {
    if ($Model) { $models += $Model }
}

end {
    $health = Invoke-LemonadeApi -Path "/api/v0/health"
    $loaded = @($health.all_models_loaded)
    if (-not $All -and $models.Count -gt 0) {
        $loaded = $loaded | Where-Object { $models -contains $_.model_name }
    }
    if (-not $loaded) {
        [pscustomobject]@{ unloaded = 0; note = "No matching loaded models." }
        return
    }

    $loaded | ForEach-Object {
        if ($_.pid) {
            Stop-Process -Id $_.pid -Force -ErrorAction SilentlyContinue
            [pscustomobject]@{ model = $_.model_name; pid = $_.pid; action = "stopped" }
        }
    }
}