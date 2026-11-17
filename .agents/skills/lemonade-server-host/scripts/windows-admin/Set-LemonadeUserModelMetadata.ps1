[CmdletBinding()]
param(
    [Parameter(ValueFromPipelineByPropertyName=$true, ValueFromPipeline=$true)]
    [Alias("id", "model_name")]
    [string[]]$Model,

    [string]$IdPattern,
    [string]$Mmproj,
    [string[]]$AddLabel,
    [string[]]$RemoveLabel,
    [switch]$PassThru
)

begin {
    Import-Module "$PSScriptRoot\LemonadeAdmin.psm1" -Force
    $models = @()
}

process {
    if ($Model) { $models += $Model }
}

end {
    $paths = Get-LemonadePaths
    $data = Read-JsonFile -Path $paths.UserModels
    $selected = @($models | Where-Object { $_ })
    if ($IdPattern) {
        $selected += @($data.PSObject.Properties | Where-Object { $_.Name -match $IdPattern } | ForEach-Object { $_.Name })
    }
    $selected = $selected | Select-Object -Unique
    if (-not $selected) { throw "No models selected. Use -Model, pipeline input, or -IdPattern." }

    $backup = Backup-JsonFile -Path $paths.UserModels
    foreach ($id in $selected) {
        $m = $data.$id
        if (-not $m) {
            Write-Warning "Missing user model: $id"
            continue
        }

        if ($PSBoundParameters.ContainsKey("Mmproj")) {
            if ($m.PSObject.Properties.Name -notcontains "mmproj") {
                $m | Add-Member -NotePropertyName "mmproj" -NotePropertyValue $Mmproj
            } else {
                $m.mmproj = $Mmproj
            }
        }

        if ($AddLabel) { Add-UniqueLabel -ModelObject $m -Label $AddLabel }
        if ($RemoveLabel) {
            $m.labels = @($m.labels | Where-Object { $RemoveLabel -notcontains $_ })
        }
    }

    Write-JsonFile -Path $paths.UserModels -Data $data
    if ($PassThru) {
        $selected | ForEach-Object {
            $m = $data.$_
            [pscustomobject]@{ id = $_; labels = ($m.labels -join ","); mmproj = $m.mmproj; backup = $backup }
        }
    } else {
        [pscustomobject]@{ updated = $selected.Count; backup = $backup }
    }
}