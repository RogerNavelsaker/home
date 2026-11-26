# Context Management, Compaction & Process Resilience Plan

## Goal
Prevent context rot, context-window overflow, infinite compaction loops, and stalled/hanged subprocesses across **Pi** and the shared **`codemode` HTTP/SSE MCP daemon** (`/workspace/RogerNavelsaker/codemode/main`), integrating with `/workspace/memory/main`.

## Reference Patterns
- **Sapling (`jayminwest/sapling`)**: Proactive per-turn context pipeline—turn scoring, pruning/truncation of stale/bloated tool outputs, `compact.ts` summarization, `budget.ts` dynamic token budgeting, and **orphan prevention** (never leaving a dangling `tool_use` without a matching `tool_result`).
- **Volition (`AIndoria/volition`)**: Proactive reserve token floor, **compaction circuit breakers** (max-retry counter to prevent infinite compaction loops), and offloading large outputs to `overflow/`.
- **Little-Coder (`/workspace/RogerNavelsaker/little-coder/main`)**: `context-watchdog` extension and structured `ctx_packet` / `ctx_inject` / `ctx_record` patterns.

---

## Architecture

### 1. Proactive Context & Compaction Pipeline (Sapling + Volition + Pi Extensions)
- **Reserve Token Floor:** Trigger compaction proactively (e.g., at 75–80% of model context) rather than waiting for an API overflow error.
- **Per-Turn Pruning & Truncation:**
  - Cap inline tool outputs (`tools.nu`, `tools.read`, `tools.rg`); spill anything larger than the cap to `/workspace/memory/main/state/overflow/<id>.log` (`pi-blackhole` noise-sinking pattern) and return a pointer + tail/summary.
  - Prune stale/low-scoring tool outputs from older turns while preserving valid `tool_use` $\leftrightarrow$ `tool_result` pairs (**orphan prevention**).
  - **Recoverable Compaction (`pi-lossless`):** Store raw compacted slices in `state/logs/` or `state/overflow/` with a reference ID so summarized details can be expanded on demand.
  - **Bounded Recall (`pi-mnemosyne`):** Cap per-turn memory injection from `qmd`/`musubi` so retrieval itself cannot trigger context overflow.
- **Compaction & Loop Circuit Breakers:**
  - Track consecutive compaction attempts; if compaction fails to reduce tokens below the threshold or hits `max_retries` (e.g., 2), abort compaction, write a live-state handoff packet to `/workspace/memory/main/state/handoffs/<task-id>.md`, and surface a clean recovery prompt instead of spinning.
  - Cap consecutive failed retries or agent-to-agent critique loops (e.g., max 3 attempts) and require deterministic checks (linters/tests) or a forced handoff (`ai-muninn`).

### 2. Stalled, Hanged, or Slow Process Management (`codemode` / `tools.nu`)
- **Dual Timeouts:**
  - **Wall-clock timeout** (hard ceiling per command, configurable per call).
  - **Idle-output (stall) timeout** (detects processes producing no stdout/stderr for N seconds, e.g., interactive prompts or deadlocks).
- **Process-Group Cleanup:**
  - Spawn subprocesses in their own process group (`PGID`); on timeout or cancellation, send `SIGTERM` to the group, wait a short grace period, then `SIGKILL` to prevent orphaned background children.
- **Non-Blocking Pipes & Non-Interactive Guardrails:**
  - Drain stdout/stderr asynchronously so full OS pipe buffers never deadlock child processes (`ai-muninn`).
  - Force non-interactive env/flags where possible (`CI=true`, `GIT_TERMINAL_PROMPT=0`, etc.) so commands fail fast instead of hanging on stdin.
- **Slow/Long-Running Escalation (`pi-blackhole` background worker pattern):**
  - Offload legitimately slow commands or heavy synthesis/indexing to background workers, returning partial output + PID/log path in `state/overflow/` rather than blocking the agent loop.

### 3. Harness-Level Session Rotation & Safe-Point Watchdog (Separate Plugin/Hook)
Implemented as a **separate per-harness plugin/extension/hook** (Pi extension, Claude Code hook, Codex/Antigravity wrapper)—decoupled from `codemode` and the memory MCP:
- **Safe-Point Compaction:** Trigger compaction only at clean boundaries (e.g., after a verified test/commit or between subtasks), never mid-edit or mid-tool-chain.
- **Session Rotation (Compaction Replacement):** Instead of compacting a degraded/bloated session, the hook:
  1. Writes a structured `state/handoffs/<task-id>.md` packet (objective, completed steps, exact next step, active files/worktrees).
  2. Clears or spawns a fresh session.
  3. Automatically injects the handoff packet (plus active `state/todo.md` / `knowledge/` pointers) as the new session's opening context—allowing a long-lived agent to run indefinitely with zero context rot.

---

## Implementation Steps
1. **Codemode Runtime (`/workspace/RogerNavelsaker/codemode/main`):**
   - Implement process-group spawning, dual timeouts (wall-clock + idle), non-interactive env defaults, and `state/overflow/` output spilling in `tools.nu` / `CodemodeSandbox`.
2. **Pi Context Watchdog (referencing `little-coder`'s `context-watchdog`):**
   - Enforce reserve token floor, orphan-safe pruning, and compaction circuit breaker with automatic `state/handoffs/` checkpointing.
3. **Verification:**
   - Test a hanging command (`sleep` / stdin-waiting prompt) in `tools.nu` $\rightarrow$ verify idle timeout + PGID cleanup.
   - Test a stdout-flooding command $\rightarrow$ verify `state/overflow/` spill + bounded inline return.
   - Test forced context pressure $\rightarrow$ verify proactive compaction and circuit-breaker handoff.
