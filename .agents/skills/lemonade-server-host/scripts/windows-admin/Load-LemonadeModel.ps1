[CmdletBinding()]
param(
    [Parameter(Mandatory=$true, ValueFromPipelineByPropertyName=$true, ValueFromPipeline=$true)]
    [Alias("id", "model_name")]
    [string]$Model,

    [string]$Prompt = "Answer exactly: ok",
    [switch]$Thinking,
    [int]$MaxTokens = 8,
    [int]$TimeoutSec = 420
)

process {
    Import-Module "$PSScriptRoot\LemonadeAdmin.psm1" -Force
    $body = @{
        model = $Model
        messages = @(@{ role = "user"; content = $Prompt })
        chat_template_kwargs = @{ enable_thinking = [bool]$Thinking }
        max_tokens = $MaxTokens
        temperature = 0
    }
    $result = Invoke-LemonadeApi -Path "/v1/chat/completions" -Method POST -Body $body -TimeoutSec $TimeoutSec
    [pscustomobject]@{
        model = $Model
        finish_reason = $result.choices[0].finish_reason
        content = $result.choices[0].message.content
        usage = ($result.usage | ConvertTo-Json -Compress)
    }
}