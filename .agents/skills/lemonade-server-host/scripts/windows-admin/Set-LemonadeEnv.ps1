param(
    [string]$Name = "GGML_VK_DISABLE_COOPMAT",
    [string]$Value = "1",
    [ValidateSet("User", "Machine")]
    [string]$Scope = "User",
    [switch]$PassThru
)

[Environment]::SetEnvironmentVariable($Name, $Value, $Scope)
[Environment]::SetEnvironmentVariable($Name, $Value, "Process")

if ($PassThru) {
    & "$PSScriptRoot\Get-LemonadeEnv.ps1" -Name $Name
}