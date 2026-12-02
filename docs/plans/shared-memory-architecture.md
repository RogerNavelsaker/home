# Shared Multi-Agent Memory Architecture

Status: approved design, pre-implementation. Phase 0 spike approved. Reviewed by Codex twice; both review passes applied (second pass: findings 1–6, hypotheses option A).

## Context & Problem

Pi's memory stack in [`.pi/settings.json`](../../.pi/settings.json) (`pi-mnemosyne`, `pi-lossless`, `pi-blackhole`, `pi-llm-wiki`) is coupled to Pi's extension runtime. Codex, Claude, Antigravity, and Orca workers cannot read or write that state. The Home Repo (`/workspace/home/main`) stays focused on agent configuration, shared skills, and `repo-sets/` pointers, not memory data.

## Design Goals

1. **Agent-agnostic:** any agent reads and writes memory through one CLI/MCP front-end (`mem`) over plain Markdown files.
2. **One-way data flow:** Markdown files are the source of truth. The search index (`qmd`) and graph (`musubi`) are derived, per-host, rebuildable.
3. **Two-axis separation:** Durable Knowledge (`knowledge/`) vs Live Task State (`state/`).
4. **Anti-self-poisoning:** unverified claims (hypotheses) stay in host-local `state/scratchpad/` until evidence-backed; sharing a hypothesis is a deliberate, reasoned act (`mem promote --as hypothesis`); canonical outranks recent conversation and an agent's own prior conclusions.
5. **Safe operations:** mutating bulk operations are snapshotted and validated; undo is guarded against concurrent Syncthing or agent changes.
6. **Explicit model policy:** model-backed consolidation and promotion run only under a recorded, user-approved, per-host-trusted mode.
7. **Honest coordination:** locks and leases are advisory and same-host; cross-host coordination is advisory metadata plus Syncthing conflict detection.

## Two components

| | Store | Project |
|---|---|---|
| Path | `/workspace/memory/main` | `/workspace/RogerNavelsaker/memory/main` |
| Holds | Markdown data | `mem` CLI, MCP server, schemas, templates, `memory-handoff` skill source, tests |
| Sync | Syncthing (no git transport) | Git, normal branch policy |
| Created by | `mem init` | Orca worker in a task worktree |

The store is data, not a project. It has no remote and no in-tree `.git`.

## Store layout (`/workspace/memory/main`)

```text
/workspace/memory/main/
├── mem.toml                    # store policy (model modes, retention); synced, hash-trusted per host
├── AGENTS.md                   # store rules for agents
├── knowledge/                  # Axis 1: durable, validated      [synced]
│   ├── distilled/              # one claim + evidence per file
│   ├── wiki/                   # concept, architecture, repo-set notes
│   ├── episodes/               # summarized session/task outcomes
│   └── evidence/<note-id>/     # curated evidence excerpts copied at promotion
└── state/                      # Axis 2: live task state
    ├── handoffs/<task-id>.md   # [synced] finished tasks move to handoffs/archive/
    ├── todo/<id>.md            # [synced] one file per item
    ├── scratchpad/<agent>-<task>.md   # [host-local]
    ├── jobs/<id>.json          # [host-local] session-mode model jobs and results
    ├── overflow/               # [host-local] oversized outputs (head+tail kept inline)
    ├── evidence/               # [host-local] raw task artifacts
    └── logs/                   # [host-local] working.log (append-only), consolidated.jsonl (watermark), archive/
```

**Synced** (Syncthing): `mem.toml`, `AGENTS.md`, `knowledge/`, `state/handoffs/`, `state/todo/`. **Host-local** (listed in each host's `.stignore`): `state/scratchpad/`, `state/jobs/`, `state/overflow/`, `state/evidence/`, `state/logs/`. `.stignore` is not synced by Syncthing, so `mem init` and `mem doctor` install and verify it on every host.

Derived and per-host data lives outside the synced tree:

- qmd index: `~/.cache/qmd/index.sqlite` (relocatable with `XDG_CACHE_HOME` or `--index`)
- musubi graph: `$XDG_DATA_HOME/musubi/graph.json` (`MUSUBI_GRAPH_PATH`)
- git safety journal: `~/.local/share/mem/store.git`
- operation records: `~/.local/share/mem/ops/<op-id>.json`
- locks: `~/.local/share/mem/locks/`
- host config and trust: `~/.config/mem/host.toml`

## Layers

1. **Source of truth:** Markdown files. `knowledge/` holds validated notes; `state/` holds working state that never enters default search.
2. **Findability:** `qmd` (BM25 + vector). Collections: `knowledge` (included by default), `handoffs` and `logs` (off by default; see Tiered search).
3. **Connectivity:** `musubi` (deterministic concept co-occurrence graph), built from `knowledge/` only. Optional: if absent or failing, `mem search` degrades to qmd-only.

## `mem`: CLI and MCP front-end

`mem` is the only interface agents use. qmd and musubi are backends hidden behind it.

| Command | Purpose |
|---|---|
| `mem init <path>` | Create the store, `mem.toml`, `AGENTS.md`, `.stignore`, git journal |
| `mem search <q> [--tier ...]` | Tiered search (see below) |
| `mem get <id>` / `mem neighbors <id>` | Read a note / list graph neighbors |
| `mem scratch new\|list\|show <task>` | Scratchpad files |
| `mem handoff new\|list\|show\|resume\|done <task-id>` | Live-state handoff protocol |
| `mem todo add\|list\|show\|done` | One file per item |
| `mem promote <scratch> --evidence <ref>...` / `--as hypothesis --reason <text>` | Write a validated `knowledge/` note and copy curated evidence; `--as hypothesis` shares an unverified claim deliberately, with a stated reason |
| `mem consolidate` | Summarize `state/logs` into `knowledge/episodes/` |
| `mem jobs next\|submit <id>` | Session-mode model jobs |
| `mem validate` / `mem audit` | Structural validation / availability and staleness report |
| `mem prune [--apply]` | Retention cleanup (dry run by default) |
| `mem snapshot` / `restore <path> [rev]` / `undo <op-id>` / `ops list` | Git journal and operation records |
| `mem trust` | Human approval of the current `mem.toml` for this host |
| `mem reindex` | `qmd update && qmd embed && musubi build` |
| `mem doctor` | Backend presence and versions, model cache, `.stignore`, Syncthing `ignorePerms`, trust state |
| `mem mcp` | The same operations over MCP |

Implementation: Bun/TypeScript. qmd through its TS SDK in-process; musubi through its CLI, or by running `musubi mcp` as a child MCP client if the CLI lacks machine-readable output (verify in the spike).

### Tiered search defaults and overrides

- Give agents a default search for each memory tier. Tier 1 (`state/logs/`) is not searched by default; Tier 2 (`knowledge/episodes/`) and Tier 3 (`knowledge/distilled/` and `knowledge/wiki/`) are searched through the qmd `knowledge` collection, with musubi neighbors as an optional expansion. Live task state (scratchpads, handoffs, todos) has explicit lookup commands (`mem handoff list|show`, `mem todo list`, `mem scratch list`) rather than being mixed into durable-knowledge search.
- Agents may override the default: `--tier 1|2|3|state` selects a tier; `--include-state` and `--include-logs` add the qmd `handoffs` and `logs` collections (configured with `includeByDefault: false`). Results carry tier and provenance labels so a temporary task artifact is not mistaken for canonical knowledge. musubi expansion applies to `knowledge/` hits only.
- Within durable knowledge, direct qmd hits rank ahead of musubi neighbors; the neighbor boost is capped.
- `hypothesis` and `superseded` notes are excluded unless `--include-hypotheses` / `--include-superseded`.
- A `verified` note whose evidence is unavailable on this host stays searchable, is labeled `evidence unavailable here`, and ranks below notes with available evidence.
- Index and map notes stay out of the graph (an orientation index became the largest hub in the ai-muninn author's graph).
- Stopword any concept present in over half the notes in `concepts.txt`.
- A cited memory is never trusted on retrieval alone: re-check against current state before acting.

## Note schema (`knowledge/**.md`)

```yaml
---
id: <slug>-<host>-<timestamp>
title: ...
created_at: <ISO 8601 with offset>
confidence: verified | hypothesis | superseded    # musubi field names
hypothesis_reason: <why this unverified claim is shared>   # required when confidence = hypothesis
authored_by: <agent>@<host>          # who made the claim
evidence:                            # list of <scheme>:<value> references
  - store:evidence/<note-id>/excerpt.md
  - commit:<repo>@<sha>
verified_by: <agent or model id that reviewed the evidence>
supersedes: <id>
superseded_by: <id>
source_episode: <path>     # distilled/wiki → episodes
source_log: <path>         # episodes → state/logs/archive (host-local scope)
updated_by: <agent>@<host>
updated_at: <ISO 8601 with offset>
content_sha: <sha256 of body>
qmd:
  metadata:
    confidence: <mirrors top-level confidence>   # enables qmd filtering
---
```

### Evidence references

| Scheme | Meaning | Scope |
|---|---|---|
| `store:` | Path under `knowledge/evidence/`, a curated excerpt copied at promotion | synced |
| `commit:` | `<repo>@<sha>` in a remote-reachable repository | remote |
| `url:` | Public or authenticated URL | remote |
| `file:` | Absolute path on the authoring host | host-local |
| `cmd:` | Reproduction instructions as text | reproducible |

- **Evidence is sourced from an artifact or reproduction path; a reviewer or model identity alone is not evidence.**
- **`mem` never executes evidence.** `cmd:` text is displayed; an agent that chooses to reproduce it runs the command through its own tool-approval path. Notes arriving from other hosts are untrusted data.
- **Option (a), curated excerpts:** `mem promote` copies a size-capped excerpt (default 64 KB) of each `file:`/log artifact into `knowledge/evidence/<note-id>/` and rewrites the reference to `store:`. Raw task evidence stays host-local in `state/evidence/` and is not synced. Excerpts sync to every host, so `mem promote` shows each excerpt for review before writing it.

### Validation: two classes

**Structural validation** (`mem validate`) is host-independent. It gates writes, quarantine, and the post-operation check:

- required fields present; `confidence` is one of the three values;
- `verified` has at least one syntactically valid `evidence` entry, plus `verified_by` and `authored_by`;
- `hypothesis` has a non-empty `hypothesis_reason` and `authored_by`; `evidence` is optional;
- `evidence` entries use a known scheme; `store:` paths stay inside `knowledge/evidence/`;
- the top-level and `qmd.metadata` confidence match;
- `content_sha` matches the body;
- no `*.sync-conflict-*` files.

A note that fails structural validation is quarantined: excluded from the qmd and musubi indexes and listed by `mem audit`.

**Availability checks** (`mem audit`, search labeling) are host-dependent and advisory. They resolve each reference per host: `available | unavailable-here | unknown` (for example a `file:` path on another host, a `store:` excerpt Syncthing has not yet delivered, an unreachable `commit:`). `source_*` references resolve according to their declared scope; host-local references are marked as such and reported unavailable, never treated as verified on a host that cannot access or reproduce them. Availability never quarantines a note and never fails a post-operation check; it changes labels and ranking only.

`self-verified`: a note is `self-verified` when `authored_by` and `verified_by` name the same agent or model; it ranks below independently verified notes.

**Hypotheses (option A):** an unverified claim lives in host-local `state/scratchpad/` and never syncs. `knowledge/` holds a `hypothesis` note only when an agent or human shares it deliberately with `mem promote --as hypothesis --reason <text>`. Such notes are excluded from default search (shown with `--include-hypotheses`), carry `created_at` for the retention clock, and become `verified` by superseding them with a new evidence-backed note.

Notes are not edited in place. A change writes a new note with `supersedes: <id>`. The one permitted in-place edit is the `confidence` / `superseded_by` flip on the old note, performed by `mem promote` and recorded in the operation record.

## Volition Tier mapping (Markdown only)

| Volition | Path | Indexed |
|---|---|---|
| Tier 1 `working.log` / `tier_1_archive/` | `state/logs/working.log` → `state/logs/archive/` (host-local) | Optional qmd `logs` collection, off by default |
| Tier 2 `episodes/` | `knowledge/episodes/<date>-<topic>.md` (`source_log:`) | qmd + musubi |
| Tier 3 `vector.db/` | `knowledge/distilled/` + `knowledge/wiki/` (`source_episode:`) | qmd + musubi (primary) |
| Overflow | `state/overflow/` (head+tail kept inline with a truncation marker; expires after ~3 days) | No |
| Clipboard | `state/scratchpad/<agent>-<task>.md` | No (`mem scratch list`) |
| `todo.db` | `state/todo/<id>.md` (one file per item) | No (`mem todo list`) |
| Handoffs | `state/handoffs/<task-id>.md` | Optional qmd `handoffs` collection, off by default |

Volition is AGPL v3: borrow patterns only, not code.

## Handoff protocol (`state/handoffs/<task-id>.md`)

From the ai-muninn handoff post; file-based so any agent resumes another's work.

```text
frontmatter   task / status / phase / owner / updated / lease_until / expected_until / project
Goal          what "done" means, one or two lines
Now           what is in flight, and how to collect it
Done          each item WITH evidence (file:line / commit / output)
Next          each item self-contained, runnable without the chat
Gotchas       traps the next owner would otherwise rediscover
Resume        the literal first command to run
```

- `phase`: `running_external | waiting_user | blocked | working`. Terminal `status`: `done | failed | cancelled | superseded`.
- `expected_until` and `lease_until` are ISO 8601 with an explicit UTC offset. Staleness depends on `phase`, not a fixed timer (a fixed 2-hour rule once marked a 19-hour run abandoned).
- Write on state transitions, not on a timer: a completed step with evidence, right after starting a long-running command, and on a change of direction. Each write renews `lease_until`.
- **Stale-suspected, not auto-takeover:** an expired `lease_until` (for `phase: working`) or an expired `expected_until` plus grace (for `running_external`) marks the handoff `stale-suspected`. A new agent confirms (the evidence re-check below, or the user) before taking over. A forced takeover is logged in `Gotchas`.
- Take-over: read the whole file, take the host-local `handoff:<task-id>` flock (see Locks and leases), set `owner` to yourself and bump `updated` and `lease_until`, re-run the evidence command for the last `Done` item (through your own tool-approval path), then start at the first `Next` item.
- `mem validate` rejects a `Done` item without evidence.

## Locks and leases

Researched from `mcp_agent_mail_rust` (details in Sources). Two layers, both advisory, both single-host:

**Layer 1: kernel `flock` for short critical sections.**

- Scope: journal operations (`~/.local/share/mem/locks/journal.lock`), handoff read-modify-write (`handoff:<task-id>.lock`), job submit.
- A kernel `flock` releases when its holding process dies, so a crashed agent cannot leave a stale lock.
- Beside each lock, write a small metadata file (pid, agent, op, started, host) for diagnostics. Reap that metadata only after a non-blocking exclusive `flock` probe proves no kernel holder.
- Acquire with a timeout (default 60 s). On timeout, exit 75 (`EX_TEMPFAIL`) and report; the caller retries.
- Lock files live **outside the synced tree** (`~/.local/share/mem/locks/`). A lock file inside the store would sync and create phantom cross-host locks.
- Only `mem` touches the journal repository. A raw `git --git-dir=...` call bypasses the lock; document it as unsupported.

**Layer 2: TTL leases for logical ownership.**

- Handoff `owner` plus `lease_until` is an advisory lease that survives agent restarts. A crashed agent's lease expires on its own (the borrowed idea: "Reservations ... expire, which makes the system robust to crashed or vanished agents").
- Across hosts the lease is only advisory metadata: Syncthing delivers it with latency, and clocks may skew. Overlapping edits surface as `*.sync-conflict-*` files, which `mem audit` flags.

**Idempotency keys:** operations and jobs carry `sha256(op + input hashes + policy hash)`. A repeated `mem jobs submit` or `mem promote` with the same key returns the recorded result instead of running twice (borrowed from the agent-mail `idempotency_key`, scoped per op).

**Not borrowed:** SQLite live state, a long-lived server process, server-side enforcement, glob-overlap reservations (our unit is one file per task).

## Promotion and consolidation (model-backed)

Promotion flow: untrusted `state/` inbox → durable evidence check → `knowledge/`. A model may help assess evidence, but its identity or judgment does not replace the evidence artifact or reproduction path. `mem validate` checks evidence syntax and gates the write; availability checks run per host. Raw task evidence is not synced by default; promotion syncs only the curated excerpt.

### Model policy (`mem.toml`) and per-host trust

```toml
[model.consolidate]    # and [model.promote]
mode        = "provider"             # off | provider | session
model       = "<provider>/<model>"   # when mode = provider
fallback    = "session"              # session | off
approved_by = "rona"
approved_at = "<ISO 8601>"
```

```toml
# ~/.config/mem/host.toml  (never synced)
[trust]
policy_sha256 = "<sha256 of the approved mem.toml>"
approved_at   = "<ISO 8601>"
[provider]
opt_in      = true
endpoint    = "https://..."
api_key_env = "PROVIDER_API_KEY"
```

| Mode | Behavior |
|---|---|
| `off` | Deterministic work only (validate, audit, prune). No model jobs are emitted. Promotion is manual. |
| `provider` | `mem` calls an OpenAI-compatible endpoint itself and can run headless. Endpoint and key env-var name come from `host.toml`, never from the synced store. |
| `session` | `mem` writes a job packet to `state/jobs/` (host-local). The agent in the current session runs the inference and submits through `mem jobs submit`. |

- **Human re-approval on every policy change (initial setting).** `mem trust` shows the diff between the last approved `mem.toml` and the current one, then records its sha256 in `host.toml`. It requires an interactive TTY and refuses when run non-interactively. A `mem.toml` whose hash differs from `policy_sha256` is untrusted: model calls and `prune --apply` stop and report; reads, search, validate, and audit continue. If this approval proves a hindrance (for example for retention-day edits), relax it to model-mode or model-id changes only. All agents share one OS user, so an agent could still edit `host.toml`: this is a guard against accidental or injected policy edits, not a security boundary.
- **Fail closed:** shared policy declares permitted modes; provider calls also require `provider.opt_in` in `host.toml`. Unset policy, untrusted policy, or missing opt-in → no provider call. Credentials and endpoint configuration remain per-host and are never synced.
- **Fallback:** if the provider fails, `mem` follows `fallback` (`session` queues the job; `off` stops and reports).
- **Reviewer independence:** `verified_by` records the agent or model id that reviewed the evidence; `evidence` records the artifact being reviewed. A promotion where the promoter authored the claim is `self-verified`.
- **Job idempotency:** job id = idempotency key (above). Jobs and results are host-local; `submit` rejects a second result for the same id.
- **Audit trail:** each model call logs prompt hash, model, and outcome to `state/logs/`.
- **Consolidation (from volition):** append-only in the initial implementation. Summarize unconsolidated entries, retaining the newest 10 unsummarized, into an episode without modifying or truncating `working.log`. Every log entry carries a stable `id` (JSONL). A host-local, append-only watermark `state/logs/consolidated.jsonl` records each consolidated id range together with its episode id; the next run starts after the last recorded range, so a repeat run never writes a duplicate episode. Append-only host-local files such as the watermark are allowed under the recovery rule below. Episode headings: Narrative Summary, Key Decisions & Outcomes, Changed State / New Knowledge, Pending / Unresolved. Idle periods yield "No significant actions were taken." Log rotation and pruning are separate retention operations; do not delete or truncate logs until a host-local backup and recovery path is specified and verified.

## Safe operations (git safety journal)

`mem` keeps a per-host git repository **outside** the synced tree: `--git-dir=~/.local/share/mem/store.git --work-tree=/workspace/memory/main`. Git history is local; Syncthing still syncs store files. The store contains no `.git`, so Syncthing never syncs the journal and a plain `git` in the store finds no repository.

- Tracked: `mem.toml`, `knowledge/`, `state/handoffs/`, `state/todo/`. Ignored: every host-local path and `*.sync-conflict-*`.
- Each host keeps its own history; there is no cross-host blame. Commits carry trailers (`Agent:`, `Host:`, `Model:`, `Verified-By:`).
- `mem snapshot` captures tracked store state, including changes delivered by Syncthing. Such snapshots are recovery points, not proof that every change in a commit belongs to the named operation.

**Op protocol** for `promote`, `consolidate`, `prune`, and `reindex`-triggered changes:

1. Take `journal.lock` (flock, Layer 1).
2. Snapshot `pre:<op>`.
3. Before mutation, durably write a `started` operation record at `~/.local/share/mem/ops/<op-id>.json` (write a temp file, `fsync`, rename, `fsync` the directory): operation, agent, host, start time, idempotency key, intended paths, pre-operation sha256 for each path (absent = deleted), `intended_post_sha256` for each path whose final content is known before applying (for example a promoted note body), and the pre-snapshot commit. Update the record as touched paths become known; persist each path's pre-hash before changing that path.
4. Apply the operation. Record post-hashes and status, then run structural `mem validate`. On failure, restore only operation-owned changes whose current hashes still match the recorded post-state. If Syncthing or another writer changed a touched path meanwhile, stop and report a conflict for manual recovery instead of reverting that concurrent change.
5. Snapshot `post:<op>` and mark the operation record complete with the post-snapshot commit.

**Crash detection and recovery.** Every mutating `mem` command and `mem doctor` scans `~/.local/share/mem/ops/` for records still marked `started`. If `journal.lock` is held, the operation is running; if the lock is free, the operation crashed (a kernel `flock` releases when its holder dies). Do not silently resume or roll back: report the operation and require guarded recovery. Recovery classifies each recorded path:

| Current hash | Meaning | Action |
|---|---|---|
| equals pre-hash | operation did not apply here | nothing to restore |
| equals `intended_post_sha256` | operation applied | complete or undo under the guard |
| anything else | concurrent writer or partial write | report a conflict for manual recovery |

Mutating operations that delete, truncate, or rewrite host-local paths outside the journal (for example logs) are not allowed until a host-local backup and recovery path is specified and verified. Appending to host-local files and creating new ones (the consolidation watermark, job results, scratch files) are allowed.

`mem undo <op-id>` reads the operation record and applies the same path-and-hash guard. It must not blindly revert a broad snapshot commit: if a file has changed since the operation, refuse to overwrite it and report the conflict. Git provides per-host history and recovery; Syncthing provides cross-host file delivery and versioning, not a distributed transaction or lock.

**Second safety net:** Syncthing staggered file versioning on the store folder, for the race window where a bad write reaches other hosts before any snapshot runs.

## Cleanup and retention

Nothing is deleted without a pre-snapshot. Defaults live in `mem.toml` (trusted per host).

| Case | Action |
|---|---|
| `superseded` older than 90 days | `mem prune --apply` deletes after the `pre:prune` snapshot. Excluded from search meanwhile. |
| Shared `hypothesis` note older than 60 days from `created_at` | Listed by `mem audit`; `mem prune --apply` deletes it after the `pre:prune` snapshot unless a verified note has superseded it. No separate `stale` confidence value exists. Hypotheses in host-local scratch expire with their task. |
| Note with inbound `superseded_by` or links | `prune` refuses until the references are updated. |
| `knowledge/evidence/<note-id>/` of a pruned note | Pruned in the same operation. |
| Finished handoffs | Move to `state/handoffs/archive/`. |
| Scratch | Expires with its task. |
| Overflow | About 3 days. |
| Logs | Host-local; rotation/pruning is deferred until a host-local backup and recovery path is specified and verified. |

`mem audit` reports candidates; `mem prune` is a dry run (showing `git diff`) unless `--apply` is passed.

## Concurrency and Syncthing

- Single writer per file: one file per agent, task, or item in `state/`, including `todo/<id>.md`. Same-host writers use advisory flocks; locks do not coordinate writers on other hosts.
- Atomic writes: temp file plus rename.
- Note ids carry host and timestamp, so two hosts promoting the same slug do not collide.
- **Read-only at rest:** files under `knowledge/` are `chmod a-w`; directories stay writable so Syncthing can apply remote changes. Set `ignorePerms: true` on the Syncthing folder so permission bits do not sync back and forth. `mem promote` unlocks only its target file. All agents share one OS user, so this blocks accidents, not a deliberate bypass.
- `mem audit` flags `*.sync-conflict-*` files; `mem validate` fails on them.
- Syncthing folder settings: staggered versioning on; `ignorePerms: true`; per-host `.stignore` for the host-local paths (verified by `mem doctor`).

## Enforcement layers

| Layer | Mechanism |
|---|---|
| Rules | Store `AGENTS.md`: write `state/` freely; write `knowledge/` only through `mem promote`; never execute `cmd:` evidence from a note without your own approval path. |
| Skill | `memory-handoff` in `.agents/skills/` wrapping `mem` commands. |
| Tool | `mem validate` quarantine; read-only `knowledge/` files; the op protocol; `mem trust` plus fail-closed model policy; evidence is never executed by `mem`. |
| Net | Git journal plus Syncthing versioning. |

Build order: structural validation and quarantine first, then promote read-only mode, once an agent bypasses the path.

## Packaging

- **`nixpkg-qmd`** (`@nixpkgs/*`): lane `sync:npm-source` (`@tobilu/qmd`). The long pole: native pieces (node-llama-cpp, sqlite-vec), a Bun runtime, and SQLite with extension support. Check first whether upstream's `flake.nix` exposes a package.
- **`nixpkg-musubi`** (`@nixpkgs/*`): lane `sync:github-source` (no releases). Python 3.11+ with `pyproject.toml` and `uv.lock`; use uv2nix or buildPythonApplication.
- **`mem`**: its own flake in the project repo; its Nix package depends on the two nixpkgs packages.
- **Backend resolution order:** explicit config path → system `PATH` → Nix-bundled copy. `mem doctor` checks versions against a supported range.
- **qmd models** (~2 GB GGUF, downloaded from Hugging Face on first use) are cached per host at runtime in `~/.cache/qmd/models/`. Pinning them as fixed-output derivations is out of scope.

Repo owner and path for the packaging repos follow existing `@nixpkgs` convention (`/workspace/<owner>/<repo>/<branch>/`); inspect that owner's layout before creating them.

## Migration plan

0. **Spike (approved):** run qmd and musubi on a copy of existing wiki notes in `repo-build-sandbox` (`bunx @tobilu/qmd`, `uvx --from git+https://github.com/coolthor/musubi`). Verify the claims listed under Verify-at-install, including the ~2 GB model download.
1. **Three disjoint Orca workers, one writer per repo:**
   - A: `nixpkg-qmd`
   - B: `nixpkg-musubi`
   - C: `mem` scaffold: `init`, structural `validate` plus availability `audit`, `scratch`, `handoff`, `todo`, `search` (tiered), `reindex`, `snapshot`/`restore`/`undo`, operation records, flock and lease layer, idempotency keys, `trust`, MCP server; tested with bad-note fixtures, operation-crash recovery fixtures (pre-hash, intended-post, and conflict cases), a same-host two-process handoff read-modify-write contention test, flock timeout/crash release, a stale-lease test, `mem trust` refusing a non-TTY run, availability labeling, idempotent `jobs submit`/`promote`, a `mem doctor` check of `.stignore` and `ignorePerms`, and a consolidation test showing a repeat run writes no duplicate episode.
2. **Store:** `mem init /workspace/memory/main`; configure Syncthing on each host (staggered versioning, `ignorePerms`, per-host `.stignore` via `mem doctor`).
3. **Model layer:** `mem.toml` modes, `host.toml` opt-in, `mem trust`, job packets, `consolidate`, `promote` (with evidence excerpts), `prune`, `audit`.
4. **Migrate and cut over:**
   - Snapshot the store before migration.
   - Export Mnemosyne entries → `knowledge/episodes/`, the LLM Wiki vault → `knowledge/wiki/`, Blackhole data → `state/logs/`.
   - Run a parity check on ~10 known queries.
   - Remove `git:github.com/RogerNavelsaker/pi-mnemosyne`, `npm:pi-blackhole`, `npm:@zosmaai/pi-llm-wiki@0.12.5`, and their `.pi/*.json` configs.
   - Keep `pi-lossless`: in-session compaction is a different job from cross-agent memory.
   - Update the "Shared Agent Memory Stack" section in `/workspace/AGENTS.md` and "Pi memory extensions" in `AGENTS.md` (both still reference `mnemosyne_recall` and `lcm_grep`).
5. **Skill and test:** ship `memory-handoff`; cross-agent test: Pi writes a handoff on host A, Codex resumes it on host B.

Coordinator constraint: implementation runs in Orca workers in task worktrees of the target repos, per `AGENTS.md`; this session reviews read-only.

## Decisions log

| Decision | Choice |
|---|---|
| Transport | Syncthing; no git remote |
| Store vs project | Separate paths (table above) |
| Front-end | `mem` CLI + MCP over qmd/musubi |
| Model use | `off \| provider/model \| session`, approved in `mem.toml`, hash-trusted per host via `mem trust`, per-host provider opt-in, fail closed |
| Policy re-approval | Human re-approval on every `mem.toml` change; relax to model-mode/id changes only if it hinders |
| Evidence | `evidence` (artifact refs) separate from `verified_by` (reviewer); `authored_by` added; `self-verified` rule |
| Evidence sync | Option (a): curated excerpt in `knowledge/evidence/` at promotion; raw artifacts host-local |
| Validation | Structural (host-independent, gates) vs availability (host-dependent, advisory) |
| Evidence execution | `mem` never executes evidence; `cmd:` is display-only |
| Search | Tiered defaults with overrides; qmd collections with `includeByDefault`; provenance labels |
| Safe ops / backup | Local out-of-tree git journal + Syncthing versioning; restic dropped |
| Undo | Operation records with path-and-hash guard; no blind revert |
| Locks | Host-local kernel flock (outside synced tree) for critical sections; advisory TTL leases for handoff ownership; idempotency keys; cross-host is advisory only |
| Hypotheses | Option A: unverified claims stay in host-local scratch; shared only via `mem promote --as hypothesis --reason`; shared hypotheses pruned 60 days after `created_at` unless superseded by a verified note |
| Superseded cleanup | Prune after 90 days |
| Consolidation | Append-only; stable log entry ids; host-local append-only watermark; no log truncation until a host-local backup path exists |
| Operation records | Write-ahead (`fsync`ed) record with pre-hashes and `intended_post_sha256`; crash detected via free `journal.lock` plus `started` record; recovery classified by hash |
| Host-local mutation | Appends and new files allowed; delete/truncate/rewrite blocked until a host-local recovery path exists |
| Packaging | Nix packages for both; resolution config → system → bundled |
| Tracked by journal | `mem.toml`, `knowledge/`, `state/handoffs/`, `state/todo/` |
| Synced vs host-local | Synced: knowledge, handoffs, todo, policy. Host-local: scratch, jobs, overflow, evidence, logs |
| Auto-snapshot | On every `promote`, `prune`, `reindex` |
| Read-only at rest | File-level `a-w`, writable dirs, Syncthing `ignorePerms: true` |
| Language | Bun/TypeScript |
| musubi | Optional; qmd-only fallback |
| Pi extensions | Remove mnemosyne, blackhole, llm-wiki after parity; keep lossless |

## Risks and verify-at-install

- **musubi maturity:** 2 stars, v0.1.0, single author. Mitigated by the qmd-only fallback.
- **qmd packaging** may be hard (native modules).
- **Verify in the spike** (read second-hand): qmd `qmd: metadata:` frontmatter filtering; qmd `includeByDefault` collection control; per-host index relocation via `XDG_CACHE_HOME`; musubi CLI machine-readable output; musubi `confidence` / `verified_by` / `superseded_by` field handling; qmd `ignore` globs; Syncthing `ignorePerms` behavior with read-only files.
- **Race window** between a bad write and the next snapshot; mitigated by Syncthing versioning.
- **Same-user permissions** make read-only `knowledge/` files, `mem trust`, and `host.toml` speed bumps, not boundaries.
- **Advisory coordination:** flocks and leases are same-host only; cross-host overlap is caught after the fact as sync-conflict files. Clock skew can make `lease_until` early or late; takeover requires confirmation.
- **Evidence excerpts sync to every host:** review before promotion; private data in an excerpt reaches the whole Syncthing mesh.
- **Unbounded log growth:** `working.log` is append-only and host-local with no rotation yet; monitor disk use via `mem doctor` until a verified host-local backup and recovery path allows rotation.
- **Crash recovery depends on recorded hashes:** an operation that dies before its `started` record is durable leaves no record; keep the record write ahead of every mutation.
- **Promotion quality:** evidence can be well-formed but wrong; `mem audit` samples promotions for human review.
- **`mcp_agent_mail_rust` license** reads "MIT+OpenAI/Anthropic Rider" (LICENSE file unread); patterns only, no vendored code, no runtime dependency.

## Sources

- <https://github.com/tobi/qmd> (MIT, TypeScript)
- <https://github.com/coolthor/musubi> (MIT, Python)
- <https://ai-muninn.com/en/blog/series/ai-workflow> (handoff, distilled layer, self-poisoning, `/slim`, graph lessons; single-user, self-reported)
- <https://github.com/AIndoria/volition> (AGPL v3 alpha; tier pattern only)
- <https://github.com/Dicklesworthstone/mcp_agent_mail_rust> (lock and lease patterns; single-host, advisory; Rust nightly; license "MIT+OpenAI/Anthropic Rider" per README badge). Facts used from the README: advisory leases with `ttl_seconds` and `idempotency_key`; expiry for crashed agents; stale lock handling by PID check and exclusive-lock probe; per-repo `flock` with 60 s default timeout and exit 75; state under a storage root outside the project tree; "Not a distributed system". Not confirmed (summarized or absent): default TTL, exclusive/shared rule, renew and force-release semantics.
