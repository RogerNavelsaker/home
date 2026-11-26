# Unified Codemode Plan (Pi, Codex, Claude, Antigravity)

## Goal
Standardize on a single TypeScript `codemode` execution surface across **Pi, Codex, Claude Code, and Antigravity**, with:
- **Only `codemode`** exposed as the primary execution/file tool.
- **Explicit disablement** of built-in `bash`, `read`, `write`, `edit`, `patch`, `grep`, `find`, `ls` tools where the harness allows.
- **Explicit system prompt override** removing POSIX/patch bias and instructing agents to use `codemode` (`tools.nu`, `tools.linehash_*`, `tools.rg`/`tools.ast_grep`).

## Architecture
- **Shared Core (TypeScript)**: Wraps `@earendil-works/pi-codemode` (`CodemodeSandbox`) and registers:
  - `tools.nu`: Nushell execution (combining `pi-nushell` + `pi-nushell-guidance` idioms in the tool schema/description).
  - `tools.read`, `tools.replace`, `tools.insert`, `tools.write` (backed by `linehash`).
  - `tools.rg`, `tools.ast_grep` (fast search primitives, optionally hash-stamped).
- **Delivery**:
  - **Shared Package Location**: New repo at `/workspace/RogerNavelsaker/codemode/main`.
  - **Pi**: Native extension / `codemode.mode: "only"` + `defaultTools` explicit disablement.
  - **Codex / Claude Code / Antigravity**: Shared HTTP/SSE MCP daemon exposing the exact same `codemode` tool and sandboxed `tools.*` surface. Paired with `/workspace/memory/main/state/handoffs/`, this enables seamless cross-harness handovers where one agent starts a task and another resumes it on the same execution surface.

## Implementation Steps
1. **Pi Configuration**:
   - Set `"codemode": { "mode": "only" }` and explicit `-bash`, `-read`, `-write`, `-edit`, `-grep`, `-find`, `-ls` in `~/.pi/agent/settings.json`.
   - Override system prompt / `AGENTS.md` guidance to direct all file/shell work through `codemode`.
2. **Shared TypeScript Package**:
   - Extract/compose `nu` tool (`pi-nushell` + `pi-nushell-guidance`), `linehash` tool wrappers, and `rg`/`ast-grep` wrappers into one shared TypeScript module.
   - Export both a Pi extension entrypoint and a stdio/HTTP MCP server entrypoint.
3. **Harness Rollout**:
   - Register the MCP server in Claude Code, Codex, and Antigravity.
   - Disable native shell/edit tools per harness where supported and apply the shared system prompt override.

## Verification
- Run the same multi-step edit + `nu` pipeline task in `codemode` on Pi and via MCP on another harness; confirm identical tool schemas, hash-verified edits, and no fallback to `bash`/`patch`.
