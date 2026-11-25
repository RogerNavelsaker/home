# Shared Multi-Agent Memory Architecture (`/workspace/memory/main`)

## Context & Problem

Currently, Pi's memory stack in [`.pi/settings.json`](../../.pi/settings.json) (`pi-mnemosyne`, `pi-lossless`, `pi-blackhole`, `pi-llm-wiki`) is coupled to Pi's extension runtime. Other agents—Codex, Claude, Antigravity, and Orca workers—cannot read or write that state. Meanwhile, the Home Repo (`/workspace/home/main`) is intended to stay focused on agent configuration, shared skills, and `repo-sets/` pointers rather than storing local-only memory state.

## Design Goals

1. **Agent-agnostic:** Any agent (Pi, Codex, Claude, Antigravity, Orca workers) can read/write memory using plain files plus shared `qmd` and `musubi` tools/MCP.
2. **One-way data flow:** Plain Markdown files are the single immutable source of truth. Search indexes (`qmd`) and knowledge graphs (`musubi`) are derived, rebuildable layers.
3. **Two-axis separation:** Separate **Durable Knowledge** (long-term, Git-tracked) from **Live Task State** (ephemeral, per-task/per-agent).
4. **Anti-self-poisoning:** Prevent agents from promoting unverified hallucinations into canonical memory.

---

## Architecture: Fusion of `ai-muninn` + `AIndoria/volition`

### Directory Layout (`/workspace/memory/main`)

```text
/workspace/memory/main/
├── knowledge/                  # Axis 1: Durable Knowledge (Git-tracked)
│   ├── distilled/              # Curated, evidence-backed conclusions ("parts bin")
│   ├── wiki/                   # Concept notes, architecture, repo-set notes
│   └── episodes/               # Summarized session/task outcomes (Volition Tier 2)
├── state/                      # Axis 2: Live Task State (gitignored or Syncthing-synced)
│   ├── todo.md                 # Shared task/goal tracker (Volition todo pattern)
│   ├── scratchpad/             # Ephemeral agent clipboards (<agent>-<task>.md)
│   ├── handoffs/               # Live-state handoff packets (<task-id>.md)
│   ├── overflow/               # Large docs/outputs too big to read inline
│   └── logs/                   # Raw working.log / session traces (Volition Tier 1)
└── .index/                     # Rebuildable Layer 2 & 3 (gitignored)
    ├── qmd/                    # Local BM25 + vector search index
    └── musubi/                 # Local deterministic knowledge graph
```

### Volition Tier 1–3 Adaptation (`Markdown` + `qmd` / `musubi`)

Replaces Volition's ChromaDB (`vector.db/`) and SQLite (`todo.db`) with plain Markdown + `qmd`/`musubi` while preserving full traceability (`distilled/wiki` $\rightarrow$ `episodes` $\rightarrow$ `logs/archive`):

| Volition Component | Adapted Markdown Path | `qmd` (Search) | `musubi` (Graph) |
| :--- | :--- | :--- | :--- |
| **Tier 1:** `working.log` / `tier_1_archive/` | `state/logs/working.log` $\rightarrow$ `state/logs/archive/` | Optional (excluded from default search) | Not indexed (linked *from* Tier 2) |
| **Tier 2:** `memory/episodes/` | `knowledge/episodes/<date>-<topic>.md` (`source_log:` $\rightarrow$ Tier 1) | **Indexed** (BM25 + vector) | **Indexed** (links episodes $\leftrightarrow$ concepts/repos) |
| **Tier 3:** `memory/vector.db/` | `knowledge/distilled/` + `knowledge/wiki/` (`source_episode:` $\rightarrow$ Tier 2) | **Indexed** (primary retrieval) | **Indexed** (primary graph + verification tags) |
| **Overflow:** `memory/overflow/` | `state/overflow/` | Optional local search | Not indexed |
| **Clipboard:** `.abe-clipboard-*.md` | `state/scratchpad/<agent>-<task>.md` | Not indexed | Not indexed |
| **Todo:** `todo.db` | `state/todo.md` | Not indexed | Not indexed |

### The Layers

1. **Layer 1 — Source of Truth (Plain Markdown):**
   * `knowledge/` is Git-tracked for diffs, blame, and rollback.
   * `state/` holds ephemeral working state so unverified notes never pollute `knowledge/`.
2. **Layer 2 — Findability (`qmd`):**
   * Local BM25 + semantic vector search over `knowledge/`. Exposed via CLI/MCP to all agents.
3. **Layer 3 — Connectivity (`musubi`):**
   * Local deterministic knowledge graph connecting notes by shared concepts, exposed via CLI/MCP.
   * Kept lean to avoid the "hairball" graph trap where index summaries drown out actual answers.

---

## Enhancements from `ai-muninn` (`ai-workflow` series)

1. **Distilled Layer (`knowledge/distilled/`):**
   * Search finds raw ore; the distilled layer stores finished parts—short, canonical files with an explicit claim and its evidence/proof. Agents reuse conclusions instead of re-deriving them every session.
2. **Live-State Handoff Protocol (`state/handoffs/<task-id>.md`):**
   * Captures current objective, completed steps, exact next step, active files/worktrees, and blockers. Any agent can resume mid-task when quotas run out or work moves across agents.
3. **Anti-Self-Poisoning (Provenance + Verification Tags):**
   * Every `knowledge/` note carries a status (`verified` | `hypothesis` | `superseded`) and provenance (link to the `episodes/` or `logs/` entry that proved it).
   * Unverified findings stay in `state/scratchpad/` until verified.
4. **Self-Auditing / `/slim` Hygiene:**
   * Periodic audit skill to prune/archive stale `state/` files, supersede outdated `knowledge/` notes, and keep always-loaded context lean.
5. **System-Level Enforcement over "MANDATORY" Prose:**
   * Enforce memory hygiene and handoff schemas via skills, templates, and MCP/CLI tooling rather than relying on emphatic prompt instructions alone.

---

## Migration Plan (Home Repo `.pi/settings.json`)

1. **Create `/workspace/memory/main`** with `knowledge/`, `state/`, and `.index/` (`.gitignore` for `state/` and `.index/`).
2. **Configure `qmd` and `musubi`** as shared MCP servers/CLI tools available to Pi, Codex, Claude, and Antigravity.
3. **Remove Pi-only memory extensions** from [`.pi/settings.json`](../../.pi/settings.json):
   * Remove `git:github.com/RogerNavelsaker/pi-mnemosyne`, `npm:pi-blackhole`, and `npm:@zosmaai/pi-llm-wiki@0.12.5` (and their `.pi/*.json` configs).
   * *Decision point for `pi-lossless`:* Keep `pi-lossless` only if needed for in-session context compaction, or remove it and rely on Pi's built-in compaction + `state/handoffs/` checkpoints.
4. **Add a shared `memory-handoff` skill** in `.agents/skills/` so all agents follow the same read/write/promote protocol.
