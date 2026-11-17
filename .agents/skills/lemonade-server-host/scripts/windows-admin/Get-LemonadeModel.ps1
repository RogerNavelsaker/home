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
    $items = @()
}

process {
    if ($Model) { $items += $Model }
}

end {
    $models = (Invoke-LemonadeApi -Path "/v1/models").data
    if ($items.Count -gt 0) {
        $models = $models | Where-Object { $items -contains $_.id }
    }
    if ($IdPattern) {
        $models = $models | Where-Object { $_.id -match $IdPattern }
    }

    if ($Json) {
        $models | ConvertTo-Json -Depth 50
    } else {
        $models | ForEach-Object {
            [pscustomobject]@{
                id = $_.id
                recipe = $_.recipe
                labels = ($_.labels -join ",")
                checkpoint = $_.checkpoint
                downloaded = $_.downloaded
            }
        }
    }
}