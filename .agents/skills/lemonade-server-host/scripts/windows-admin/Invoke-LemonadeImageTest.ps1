param(
    [Parameter(Mandatory=$true)][string]$Model,
    [int]$TimeoutSec = 300,
    [switch]$Json
)

Import-Module "$PSScriptRoot\LemonadeAdmin.psm1" -Force

$redPixelPng = "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAIAAACQd1PeAAAADUlEQVR42mP8z8BQDwAFgwJ/lw9LqAAAAABJRU5ErkJggg=="
$body = @{
    model = $Model
    messages = @(@{
        role = "user"
        content = @(
            @{ type = "text"; text = "What is the dominant color in this image? Reply with one word." },
            @{ type = "image_url"; image_url = @{ url = "data:image/png;base64,$redPixelPng" } }
        )
    })
    chat_template_kwargs = @{ enable_thinking = $false }
    max_tokens = 32
    temperature = 0
}

$result = Invoke-LemonadeApi -Path "/v1/chat/completions" -Method POST -Body $body -TimeoutSec $TimeoutSec
if ($Json) {
    $result | ConvertTo-Json -Depth 50
} else {
    [pscustomobject]@{
        model = $Model
        finish_reason = $result.choices[0].finish_reason
        content = $result.choices[0].message.content
        usage = ($result.usage | ConvertTo-Json -Compress)
    }
}