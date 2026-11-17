#!/usr/bin/env nu

def main [
  action: string = "status"
  --host: string = "ester@ester-desktop"
] {
  let script = match $action {
    "status" => "Get-LemonadeStatus.ps1"
    "restart" => "Restart-Lemonade.ps1"
    "env" => "Get-LemonadeEnv.ps1"
    "models" => "Get-LemonadeModel.ps1"
    "loaded" => "Get-LemonadeLoadedModel.ps1"
    _ => { error make {msg: $"unknown action: ($action)"} }
  }
  ssh $host $"powershell.exe -NoProfile -ExecutionPolicy Bypass -File \"%USERPROFILE%\\lemonade-admin-scripts\\($script)\""
}