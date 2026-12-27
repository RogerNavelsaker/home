# Bonsai Memory Stack Experiment

Archived from branch `chore/bonsai-memory-experiment` (commit `9ea5129ec67d06e331ca175a09dd2cbdd8ef5498`, 2026-11-27) so `main` stays the single branch while preserving the experiment parameters for future evaluation.

## Goal

Test running the local `local/bonsai2-2B` model across all Pi memory/summarization/synthesis components instead of remote `bifrost/openrouter/*` models, with tighter context window budgets suited to a 2B local model.

## Configuration Changes Tested

- **`.pi/lcm.json`**:
  - `summarizer`: `["local/bonsai2-2B"]` (replacing `bifrost/openrouter/baidu/ernie-5.5-flash-preview:free` and `bifrost/openrouter/google/gemma-4-26b-a4b-it:free`).
- **`.pi/mnemosyne.json`**:
  - `retentionModel`: `{ "provider": "local", "id": "bonsai2-2B" }`.
- **`.pi/pi-blackhole-config.json`**:
  - `model`, `observerModel`, `reflectorModel`, `dropperModel`: `{ "provider": "local", "id": "bonsai2-2B", "thinking": "low" }`.
  - Token budget reductions:
    - `reflectorInputMaxTokens`: `80000` → `28000`
    - `dropperInputMaxTokens`: `80000` → `28000`
    - `observerChunkMaxTokens`: `40000` → `24000`
- **`.pi/settings.json`**:
  - Added `"npm:pi-orca-images"` to `packages`.
  - `llm-wiki.taskModel`: `{ "provider": "local", "id": "bonsai2-2B" }`.
- **`docs/plans/shared-memory-architecture.md` notes**:
  - Proposed incremental synthesis (`state/logs/` → `knowledge/episodes/` → `knowledge/wiki/` & `knowledge/distilled/` using the `pi-blackhole` worker pattern).
  - Proposed exposing a unified memory MCP (`memory_read`, `memory_write`, `memory_promote`, `memory_handoff`, `qmd` search, `musubi` graph) across Pi, Codex, Claude, and Antigravity, and retiring Pi-only memory extensions (`.pi/*.json` + `pi-lossless`) in favor of built-in compaction + `state/handoffs/`.
