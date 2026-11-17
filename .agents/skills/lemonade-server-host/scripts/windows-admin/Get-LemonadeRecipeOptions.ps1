[CmdletBinding()]
param(
    [Parameter(ValueFromPipelineByPropertyName=$true, ValueFromPipeline=$true)]
    [Alias("id", "model_name")]
    [string[]]$Model,

    [string]$IdPattern,
    [switch]$Json
)

begin {
    Import-Module "$PSScriptRoot\LemonadeAdmin.psm1" -Force
    $paths = Get-LemonadePaths
    $data = Read-JsonFile -Path $paths.RecipeOptions
    $models = @()
}

process {
    if ($Model) { $models += $Model }
}

end {
    $props = $data.PSObject.Properties
    if ($models.Count -gt 0) {
        $keys = $models | ForEach-Object { Get-RecipeOptionKey -Model $_ }
        $props = $props | Where-Object { $keys -contains $_.Name }
    }
    if ($IdPattern) {
        $props = $props | Where-Object { $_.Name -match $IdPattern }
    }

    $rows = $props | ForEach-Object {
        [pscustomobject]@{
            key = $_.Name
            model = ($_.Name -replace '^user\.', '')
            backend = $_.Value.llamacpp_backend
            ctx_size = $_.Value.ctx_size
            llamacpp_args = $_.Value.llamacpp_args
        }
    }

    if ($Json) { $rows | ConvertTo-Json -Depth 50 } else { $rows }
}