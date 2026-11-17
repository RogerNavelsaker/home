param([switch]$Json)

Import-Module "$PSScriptRoot\LemonadeAdmin.psm1" -Force
$loaded = (Invoke-LemonadeApi -Path "/api/v0/health").all_models_loaded

if ($Json) {
    $loaded | ConvertTo-Json -Depth 50
} else {
    $loaded | ForEach-Object {
        [pscustomobject]@{
            model_name = $_.model_name
            pid = $_.pid
            backend_url = $_.backend_url
            checkpoint = $_.checkpoint
            recipe = $_.recipe
            backend = $_.recipe_options.llamacpp_backend
            ctx_size = $_.recipe_options.ctx_size
        }
    }
}