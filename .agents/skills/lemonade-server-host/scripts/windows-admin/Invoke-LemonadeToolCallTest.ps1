param(
    [Parameter(Mandatory=$true)][string]$Model,
    [int]$TimeoutSec = 300,
    [switch]$Json
)

Import-Module "$PSScriptRoot\LemonadeAdmin.psm1" -Force

$body = @{
    model = $Model
    messages = @(@{ role = "user"; content = "Call the add_numbers tool with a=19 and b=23." })
    chat_template_kwargs = @{ enable_thinking = $false }
    tools = @(@{
        type = "function"
        function = @{
            name = "add_numbers"
            description = "Add two integers"
            parameters = @{
                type = "object"
                properties = @{
                    a = @{ type = "integer" }
                    b = @{ type = "integer" }
                }
                required = @("a", "b")
            }
        }
    })
    tool_choice = "auto"
    max_tokens = 128
    temperature = 0
}

$result = Invoke-LemonadeApi -Path "/v1/chat/completions" -Method POST -Body $body -TimeoutSec $TimeoutSec
if ($Json) {
    $result | ConvertTo-Json -Depth 50
} else {
    [pscustomobject]@{
        model = $Model
        finish_reason = $result.choices[0].finish_reason
        tool_calls = ($result.choices[0].message.tool_calls | ConvertTo-Json -Compress -Depth 20)
        usage = ($result.usage | ConvertTo-Json -Compress)
    }
}