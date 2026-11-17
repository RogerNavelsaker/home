[CmdletBinding()]
param(
    [Parameter(ValueFromPipelineByPropertyName=$true, ValueFromPipeline=$true)]
    [Alias("id", "model_name")]
    [string[]]$Model,

    [string]$IdPattern,
    [string]$AppendArgs,
    [string[]]$RemoveArg,
    [string]$SetArgs,
    [string]$Backend,
    [int]$CtxSize,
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
    $data = Read-JsonFile -Path $paths.RecipeOptions
    $keys = @($models | Where-Object { $_ } | ForEach-Object { Get-RecipeOptionKey -Model $_ })
    if ($IdPattern) {
        $keys += @($data.PSObject.Properties | Where-Object { $_.Name -match $IdPattern } | ForEach-Object { $_.Name })
    }
    $keys = $keys | Select-Object -Unique
    if (-not $keys) { throw "No recipe options selected. Use -Model, pipeline input, or -IdPattern." }

    $backup = Backup-JsonFile -Path $paths.RecipeOptions
    foreach ($key in $keys) {
        $r = $data.$key
        if (-not $r) {
            Write-Warning "Missing recipe options: $key"
            continue
        }

        if ($PSBoundParameters.ContainsKey("SetArgs")) {
            $args = $SetArgs
        } else {
            $args = [string]$r.llamacpp_args
            foreach ($arg in @($RemoveArg)) {
                $escaped = [regex]::Escape($arg)
                $args = [regex]::Replace($args, "\s*$escaped(\s+\S+)?", "")
            }
            if ($AppendArgs) { $args = "$args $AppendArgs" }
        }

        $args = [regex]::Replace($args, '\s+', ' ').Trim()
        $r.llamacpp_args = $args
        if ($PSBoundParameters.ContainsKey("Backend")) { $r.llamacpp_backend = $Backend }
        if ($PSBoundParameters.ContainsKey("CtxSize")) { $r.ctx_size = $CtxSize }
    }

    Write-JsonFile -Path $paths.RecipeOptions -Data $data
    if ($PassThru) {
        $keys | ForEach-Object {
            $r = $data.$_
            [pscustomobject]@{
                key = $_
                model = ($_ -replace '^user\.', '')
                backend = $r.llamacpp_backend
                ctx_size = $r.ctx_size
                llamacpp_args = $r.llamacpp_args
                backup = $backup
            }
        }
    } else {
        [pscustomobject]@{ updated = $keys.Count; backup = $backup }
    }
}