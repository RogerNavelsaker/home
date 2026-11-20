<!-- Archived plan content follows; this document is not active guidance. -->
# Archived: Bounded local Pi-Bolt write launcher

**Archive status:** Inactive historical record; not an approved or active plan. Provenance is uncertain and may predate Orca. Do not implement, resume, or treat the historical status and verification claims below as current without explicit user confirmation and fresh review.

Historical notes claimed successful launcher and confinement tests, while also noting that active API/Codemode `nu`/`write` remained unrestricted. These claims have not been independently revalidated in this task.

## Historical context

The source document claimed the launcher lived at `~/.local/bin/pi-bolt-write-sandbox` and that earlier `~/.pi/agent/` material was retired. Those paths and current state are not verified. The historical checks below are retained for provenance only and must not be treated as current verification.

## Goal
Add an opt-in Pi-Bolt launcher that limits filesystem writes to explicit task roots and persistent Pi state.

## Non-goals
- Change the default pi-bolt command, global settings, trust decisions, or tool grants.
- Modify host privileges, install packages, create schedules, or launch a background service.
- Claim network isolation, private-read isolation, or confinement of the current Codemode/API tool host.

## Context
- /usr/bin/bwrap works unprivileged. A read-only root hid a home file; an explicit writable bind accepted a write and a read-only bind rejected a write.
- Pi-Bolt help needs writable settings/trust lock paths; a temporary overlay of ~/.pi/agent enabled CLI startup without host lock files.
- Active persistent stores include the working-directory Goal X root, Pi session/LCM directories, and configured Mnemosyne data directory.
- Pi-Bolt supports --no-mcp. The launcher disables MCP by default and keeps network shared for model and shell requests.
- /home/rona/.pi/agent is not a Git repository. No existing sandbox helper was found before implementation.

## Blast radius
New optional script /home/rona/.pi/agent/bin/pi-bolt-write-sandbox and guidance in APPEND_SYSTEM.md, current/02-agent-architecture.md, current/03-task-lifecycle.md, current/07-governance.md, and environment.md. Existing Pi-Bolt invocation and current API/Codemode process remain unchanged.

## Implementation
1. Add bin/pi-bolt-write-sandbox. Require one or more existing --write-root DIR values; reject / and HOME ancestors. Use a read-only root, temporary profile overlay, persistent binds for active goal/session/LCM/Mnemosyne data, explicit writable roots, and --no-mcp unless --with-mcp is supplied.
2. Document the write-only boundary and its limits: host reads, inherited environment (including credentials), and network remain available; current API/Codemode tools are not constrained.
3. Verify argument validation, shell syntax, Pi-Bolt help startup, root isolation, and absence of host lock/temp artifacts.

## Verification
- bash -n /home/rona/.pi/agent/bin/pi-bolt-write-sandbox
- /home/rona/.pi/agent/bin/pi-bolt-write-sandbox --help
- Invoke with `PI_OFFLINE=1`, a temporary --write-root, and -- --no-approve --help; verify no model request, lock error, or host lock artifact.
- Test rejection of --write-root /, --write-root $HOME, and --write-root /home.
- Test an explicit writable bind and a read-only bind using temporary directories; remove both probes.
- In no-session RPC mode, use a temporary explicit `-e` extension; invoke `/probe` only after `get_commands` confirms registration; assert allowed-root write succeeds, outside-root write is denied, and no `agent_start`/`turn_start` occurs.
- Fresh-session prompt check: isolated temporary profile, current AGENTS.md/APPEND_SYSTEM.md copies, file-reference extension, and capture hook; assert APPEND_SYSTEM and all 19 references appear in the effective prompt and loopback-only provider payload. Outcome: passed; one local stub request, no model backend.
- Interruption/resume check: seed a synthetic running dispatch in a temporary persistent session, kill the Pi-Bolt process, restart with the same session ID, assert restore pauses and clears the stale dispatch without resetting usage, then issue `/goal-resume` and assert a new kickoff ID/generation reaches only a local stub. Outcome: passed; no real goal or model touched.
- Built-in RPC Bash boundary check: under the launcher, start no-session RPC with `--tools bash`, no provider, and MCP/extensions disabled; assert an explicit-root write succeeds and a sibling write fails with `Read-only file system`. Outcome: passed; no model request.
- Unwrapped contrast: use the same temporary profile and `--tools bash` without the launcher; assert a write outside CWD succeeds. Outcome: passed; only a disposable sibling test file was written, with no provider configured.
- Active API/Codemode boundary check: inspect and exercise `nu`/`write` metadata; neither exposes allowed-root enforcement. Outcome: confirmed unconfined for this host; launcher does not cover it.
- Re-run AGENTS reference checks and inspect final files.

## Rollback
Remove bin/pi-bolt-write-sandbox and revert APPEND_SYSTEM.md plus the architecture, lifecycle, governance, and environment notes. No Pi settings edits were made. Help, no-session RPC, explicit extension, and built-in Bash probes used no provider or MCP. RPC `get_state` from `/home/rona` logged `EROFS` for its project settings lock. A corrected `--tools bash` probe passed inside/outside-root tests under the launcher; the unwrapped contrast wrote only to a disposable sibling file. Verify host settings before any rollback.

## Open boundaries
- Launcher is opt-in; normal Pi-Bolt RPC Bash and extension tools remain unrestricted unless launched through it; an unwrapped RPC Bash probe wrote outside CWD. The active API/Codemode host remains unrestricted: `nu`/`write` schemas expose no allowed roots, and this session confirmed tool access beyond CWD. This session exposes no host/runtime reconfiguration tool to wrap or restrict that host.
- Host reads and inherited environment (including credentials) remain available; shared network cannot distinguish model-provider calls from shell egress, and host IPC/service access remains available. Treat this as filesystem-write confinement, not a full security boundary.
- Custom Goal X storage configured outside PI_GOAL_ROOT/current .pi/goals must be supplied as --write-root. Persistent state binds cover whole directories, not only the active record.

### For Executor
Read order: APPEND_SYSTEM.md, current/02-agent-architecture.md, current/03-task-lifecycle.md, current/07-governance.md, environment.md, bin/pi-bolt-write-sandbox.
Assumed working state: one Pi agent; local task only; no scheduling or remote actions.
Owned files: bin/pi-bolt-write-sandbox, APPEND_SYSTEM.md, current/02-agent-architecture.md, current/03-task-lifecycle.md, current/07-governance.md, environment.md.
Verification commands: commands listed above.
