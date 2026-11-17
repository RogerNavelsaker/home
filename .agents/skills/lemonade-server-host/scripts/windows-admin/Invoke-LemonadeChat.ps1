param(
    [Parameter(Mandatory=$true)][string]$Model,
    [string]$Prompt = "Answer exactly: ok",
    [switch]$Thinking,
    [int]$MaxTokens = 256,
    [int]$TimeoutSec = 300,
    [switch]$Json
)

Import-Module "$PSScriptRoot\LemonadeAdmin.psm1" -Force

$body = @{
    model = $Model
    messages = @(@{ role = "user"; content = $Prompt })
    chat_template_kwargs = @{ enable_thinking = [bool]$Thinking }
    max_tokens = $MaxTokens
    temperature = 0
}

$result = Invoke-LemonadeApi -Path "/v1/chat/completions" -Method POST -Body $body -TimeoutSec $TimeoutSec
if ($Json) {
    $result | ConvertTo-Json -Depth 50
} else {
    $choice = $result.choices[0]
    [pscustomobject]@{
        model = $Model
        finish_reason = $choice.finish_reason
        content = $choice.message.content
        reasoning_prefix = ([string]$choice.message.reasoning_content).Substring(0, [Math]::Min(300, ([string]$choice.message.reasoning_content).Length))
        usage = ($result.usage | ConvertTo-Json -Compress)
    }
}