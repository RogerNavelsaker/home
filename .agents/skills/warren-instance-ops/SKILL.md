---
name: warren-instance-ops
description: Operates the user's self-hosted Warren instances, agent catalog, and scheduler safely. Use when changing Warren instance configuration, enabling schedulers, or removing seeded agents.
---

# Warren instance operations

Use for the user's local Casa and Solutions Warren deployments. Protect provider credits, preserve run history, and verify live server state after every change.

## Deployment map

- Casa: `warren.naco.casa`, container `warren-naco-casa`, systemd user unit `warren-rona-warren-rona-app.service`, data volume `warren-rona-data`.
- Solutions: `warren.naco.solutions`, container `warren-naco-solutions`, systemd user unit `warren-naco-warren-naco-app.service`, data volume `warren-naco-data`.
- Shared seeded-agent source: `~/.config/warren-stack/agents/local-agents.json`, mounted read-only at `/etc/warren/local-agents.json`.
- Per-instance operator token: `<volume>/_data/operator-token`; never print or persist token contents.

## Scheduler changes

1. Read each systemd unit and inspect each live container's environment before editing. Confirm image, scheduler setting, concurrency, and window.
2. Preserve the one-run cap: `WARREN_AUTOMATIC_MAX_CONCURRENT_RUNS=1`.
3. Production automatic-run window is `02:00-09:00@Europe/Madrid`; keep it unless the user explicitly changes the policy.
4. Enable or disable the scheduler consistently on both instances when requested. Restart the two units, then verify both containers are running with the intended environment.
5. Check recent container logs for `scheduler running` or errors. Run `warren doctor --no-auth --url <base-url>` for reachability and version checks.

## Routing and spend safeguards

- Project `.warren/config.yaml` provider/model defaults can override an agent's local frontmatter and were the cause of scheduled agents selecting OpenRouter despite being registered for Lemonade. Prefer the central instance choice: remove repo-level provider/model overrides, then verify run records, not only the agent catalog.
- Automatic local agents should explicitly select `provider: lemonade-server` and the model in their agent frontmatter. In this setup, manual `pi` and `claude-code` use OpenRouter `openai/gpt-6-luna:floor:low`; don't change those user-controlled defaults when fixing automatic routes.
- A run's stored provider/model can differ from the current agent definition. Inspect actual run details (`warren show --output json <run-id>`) or the run row before declaring routing fixed.
- Automatic provider-error retries can be triggered outside the scheduler tick. Preserve the failed run's provider/model and enforce the same time-window/capacity admission on retry; a local-provider failure must not retry through a cloud default.
- Validate fail-closed behavior in a disposable canary with no cloud credential (or a deliberately unavailable local endpoint). Assert failure remains `lemonade-server` with the selected Qwen model and `$0` cost. A credit cap is a backstop, not proof of local routing.

## Capacity and scheduler testing

- Kubernetes-only limits such as `WARREN_K8S_MAX_PROJECT_CONCURRENCY` do not constrain the local/Podman deployment. Use the patched `WARREN_AUTOMATIC_MAX_CONCURRENT_RUNS` admission guard; it is per Warren instance, not a shared cap across Casa and Solutions.
- The guard must cover cron, scheduled seeds, CI fixer, plan-run coordination, and provider-error retries. Manual owner-dispatched runs are outside the automatic-run cap.
- The global scheduler may inspect many project triggers. Test through an isolated canary before enabling it; a one-off CLI run or host timer does not prove the global scheduler path.
- Host systemd probe timers dispatch independently of Warren's global scheduler. Disable/check those timers separately. Stopping a Podman container alone may cause systemd to restart it; stop its service unit to keep it down.
- When changing a cron time, assign a fresh trigger ID. Reusing an ID with persisted scheduler state has coincided with an extra stale-slot run. Commit canary trigger edits to its isolated repo before refreshing/cloning, or the refresh can discard them.
- A canary with three overlapping Qwen3.8 runs succeeded, but that does not establish safe cross-model concurrency. A prior mixed Qwen3.6/Qwen3.8 test returned `model_load_error` for Qwen3.6 while Qwen3.8 was loaded; keep production per-instance concurrency at one and stagger work until the current Lemonade host proves otherwise.

## Removing seeded agents

In Warren 0.19.2, `WARREN_SEED_AGENTS_FILE` is an idempotent seed/upsert input, not a desired-state reconciler: removing a definition from the JSON file does **not** remove its existing database row. The app also exposes no agent-delete API in this version. Verify against the running version before applying this procedure elsewhere.

1. Search the shared config, systemd user units/timers, and project trigger config for the agent name. Disable any associated timer before changing the registry.
2. Back up the JSON file, remove only the named records, validate JSON and expected count, then restart both Warren units so their read-only bind mounts and agent seed pass reload.
3. Check each instance's run table for nonterminal runs and inspect its `agents` table schema and foreign keys. Stop before editing if runs are active, the schema differs, or deletion would cascade into history.
4. For this 0.19.2 SQLite layout, run records retain their own `rendered_agent_json` snapshot and have no foreign key to `agents`. Stop both app units, checkpoint WAL, make a consistent SQLite `.backup`, and delete only the exact obsolete names in a transaction. Keep historical `runs` rows intact.
5. Restart both units. Verify `/agents` on both servers using each instance's bearer token without printing the token; confirm only the intended names disappeared. Check health/version and scheduler logs.

Example inspection (do not expose token output):

```bash
sqlite3 "$DB" "SELECT agent_name,state,COUNT(*) FROM runs WHERE agent_name IN ('obsolete-agent') GROUP BY agent_name,state;"
sqlite3 "$DB" 'PRAGMA foreign_key_list(runs);'
sqlite3 "$DB" ".backup '$DB.pre-agent-removal'"
```

If an API deletion path or schema is different, use the supported path and preserve run history; do not assume the SQLite details above still apply.