param(
    [string]$Name = "GGML_VK_DISABLE_COOPMAT"
)

[pscustomobject]@{
    name = $Name
    process = [Environment]::GetEnvironmentVariable($Name, "Process")
    user = [Environment]::GetEnvironmentVariable($Name, "User")
    machine = [Environment]::GetEnvironmentVariable($Name, "Machine")
}