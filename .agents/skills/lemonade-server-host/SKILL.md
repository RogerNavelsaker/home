---
name: lemonade-server-host
description: Operate, configure, smoke test, and stress test a remote Lemonade Server host from Codex. Use when working with Lemonade on ester-desktop/Windows, llama.cpp args, model load/unload, GGML_VK_DISABLE_COOPMAT env propagation, curl tests, Pi no-extension tests with `pi -ne -p`, or reusable server-host sidecar scripts.
---

# Lemonade Server Host

Use this skill for remote Lemonade Server work where correctness depends on process state, llama.cpp launch args, or client/server boundary testing.

## Defaults

- Server host: `ester@ester-desktop`
- API base: `http://ester-desktop:13305`
- Windows admin scripts: `C:\Users\ester\lemonade-admin-scripts`
- Lemonade config files (`user_models.json`, `recipe_options.json`): `%USERPROFILE%\.config\lemonade` (model binaries and chat templates remain under `%USERPROFILE%\.cache\lemonade`)
- Client sidecar scripts: `.agents/skills/lemonade-server-host/scripts/client`
- Windows admin script source: `.agents/skills/lemonade-server-host/scripts/windows-admin`
- Stable default model: `Qwen3.6-35B-A3B-GGUF-UD-Q6_K_XL`

## Workflow

1. Prefer Nushell sidecars for client-side workflows:
   `nu .agents/skills/lemonade-server-host/scripts/client/lemonade-curl-smoke.nu`
2. For server process operations, use the Windows PowerShell building blocks in `C:\Users\ester\lemonade-admin-scripts`.
3. For client-visible behavior, test from Linux with curl sidecars, not from inside the server host.
4. For Pi client behavior, run `pi -ne -p '<prompt>'`; `-ne` avoids extensions interfering and `-p` keeps it non-interactive.
5. For stress tests, prefer `lemonade-curl-stress.nu` with `CONCURRENCY=5 ROUNDS=3` unless the user asks for a heavier run.

## Strix Halo Footgun

`GGML_VK_DISABLE_COOPMAT=1` must exist before `LemonadeServer.exe` starts. Setting it after Lemonade is already running does not reach child `llama-server.exe` processes. Restart Lemonade after changing the env var.

Recommended check:

```bash
ssh ester@ester-desktop 'powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$env:USERPROFILE\lemonade-admin-scripts\Get-LemonadeEnv.ps1"'
```

## Sidecar Scripts

- `lemonade-curl-smoke.nu`: health, models, chat, image, tool-call, post-health.
- `lemonade-curl-stress.nu`: concurrent chat stress, CSV output under `/tmp/lemonade-benchmarks` by default.
- `lemonade-pi-smoke.nu`: runs `pi -ne -ns --no-session -p` with a simple prompt.
- `lemonade-host.nu`: small SSH launcher for host-side scripts.

Do not add Bash or Python sidecars unless Nushell cannot perform the task.

Set `LEMONADE_BASE`, `LEMONADE_MODEL`, `CONCURRENCY`, `ROUNDS`, and `PI_PROMPT` to override defaults.