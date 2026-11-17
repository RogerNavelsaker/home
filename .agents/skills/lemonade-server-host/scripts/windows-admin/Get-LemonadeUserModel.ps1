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
    $data = Read-JsonFile -Path $paths.UserModels
    $ids = @()
}

process {
    if ($Model) { $ids += $Model }
}

end {
    $props = $data.PSObject.Properties
    if ($ids.Count -gt 0) {
        $props = $props | Where-Object { $ids -contains $_.Name }
    }
    if ($IdPattern) {
        $props = $props | Where-Object { $_.Name -match $IdPattern }
    }

    $rows = $props | ForEach-Object {
        $v = $_.Value
        [pscustomobject]@{
            id = $_.Name
            checkpoint = $v.checkpoint
            recipe = $v.recipe
            labels = ($v.labels -join ",")
            mmproj = $v.mmproj
        }
    }

    if ($Json) { $rows | ConvertTo-Json -Depth 50 } else { $rows }
}