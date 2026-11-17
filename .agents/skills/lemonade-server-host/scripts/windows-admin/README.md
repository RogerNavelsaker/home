# Lemonade Admin Scripts

Composable PowerShell building blocks for the Windows Lemonade host.

Run from PowerShell:

```powershell
cd $env:USERPROFILE\lemonade-admin-scripts
.\Get-LemonadeStatus.ps1
.\Get-LemonadeEnv.ps1
.\Set-LemonadeEnv.ps1 -Name GGML_VK_DISABLE_COOPMAT -Value 1 -PassThru
.\Restart-Lemonade.ps1
.\Get-LemonadeModel.ps1 -IdPattern "Qwen3\.6|gemma-4-(26|31)"
.\Get-LemonadeLoadedModel.ps1
.\Invoke-LemonadeChat.ps1 -Model "Qwen3.6-35B-A3B-GGUF-UD-Q6_K_XL"
.\Invoke-LemonadeImageTest.ps1 -Model "Qwen3.6-35B-A3B-GGUF-UD-Q6_K_XL"
.\Invoke-LemonadeToolCallTest.ps1 -Model "Qwen3.6-35B-A3B-GGUF-UD-Q6_K_XL"
```

Pipeline examples:

```powershell
.\Get-LemonadeModel.ps1 -IdPattern "Qwen3\.6" |
  .\Set-LemonadeReasoningBudget.ps1 -Budget 1024 -PassThru

.\Get-LemonadeModel.ps1 -IdPattern "Qwen3\.6|gemma-4-(26|31)" |
  .\Set-LemonadeUserModelMetadata.ps1 -Mmproj "mmproj-F16.gguf" -AddLabel vision,llamacpp,tool-calling -PassThru

.\Get-LemonadeLoadedModel.ps1 | .\Unload-LemonadeModel.ps1
```

`Set-*` scripts create timestamped `.bak-*` backups before editing Lemonade JSON files.

This Lemonade llama.cpp build accepts `--reasoning-budget`, but rejects
`--reasoning-budget-msg`.

For Strix Halo Vulkan stability, `GGML_VK_DISABLE_COOPMAT=1` must be set before
starting Lemonade. Setting it while `LemonadeServer.exe` is already running will
not reach already-spawned or future child processes from that old parent.