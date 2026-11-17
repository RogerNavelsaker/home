#!/usr/bin/env nu

let prompt = ($env.PI_PROMPT? | default "Reply exactly: pi-smoke-ok")
let provider = ($env.PI_PROVIDER? | default "lemonade")
let model = ($env.PI_MODEL? | default ($env.LEMONADE_MODEL? | default "Qwen3.6-35B-A3B"))

print $"pi command: pi -ne -ns --no-session --provider ($provider) --model ($model) -p <prompt>"
let result = (do -i { pi -ne -ns --no-session --provider $provider --model $model -p $prompt } | complete)
{
  exit_code: $result.exit_code
  stdout: $result.stdout
  stderr: $result.stderr
}
if $result.exit_code != 0 {
  exit $result.exit_code
}