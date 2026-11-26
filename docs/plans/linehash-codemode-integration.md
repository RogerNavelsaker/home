# Linehash Plan (Verification & Additions for Codemode)

## Goal
Verify the current behavior of `/workspace/RogerNavelsaker/linehash/main` and expand it only with features that directly benefit from linehash markers when used inside `codemode` and `nu`.

## Phase 1: Verify Current Behaviour
Inspect and test `/workspace/RogerNavelsaker/linehash/main`:
1. Run `cargo test` in `/workspace/RogerNavelsaker/linehash/main`.
2. Verify existing CLI subcommands, flags, and JSON/text output formats in `src/main.rs`:
   - How `read` formats `line:hash|content`
   - How `replace` / `insert` / `write` validate hashes and handle stale/mismatched hashes
   - Exit codes and structured error messages (needed for `codemode` tool wrappers)
   - Line-ending (CRLF vs LF) handling

## Phase 2: Possible Additions (Only Marker-Benefiting Features)
1. **Atomic multi-edit (`batch`)**:
   - Apply multiple hash-verified edits to a single file in one invocation so line numbers/hashes do not shift mid-script.
2. **Hash-stamped `grep` (built-in `linehash grep` subcommand)**:
   - Single binary subcommand respecting `.gitignore` and skipping binary files, returning matching lines with `line:hash|content` so `codemode` scripts can edit matches without a separate `read` call.
3. **CRLF/LF preservation**:
   - Detect and preserve existing file line endings on `replace` / `insert` / `batch`.
4. **Structured JSON output mode (`--json`)**:
   - Clean machine-readable output (and structured hash-mismatch errors) for `codemode` TypeScript wrappers and `nu` pipelines.

## Verification
- Unit/integration tests in `linehash` covering `batch`, hash mismatch errors, CRLF preservation, and `--json` output.
- End-to-end smoke test calling `linehash` from `tools.nu` and `tools.read`/`tools.replace` inside `codemode`.
