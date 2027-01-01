# Rust Agent CLI Suite — Feature Roadmap

Status: Global review closure checks passed; repo-local planning is pending. The [Phase 1 spec](suite-phase1-spec.md) records the Turso `0555` evidence and acceptance cases.

---

## Settled Invariants (Locked — Do Not Re-Debate)

Reviewers and planners must treat the following architectural decisions as fixed:

1. **Zero required runtime daemons:** All 13 tools (1 shared library: `rhizome`; 12 CLIs: `seeds`, `espalier`, `canopy`, `mulch`, `scion`, `humus`, `truffle`, `mycelium`, `wt-ops`, `gh-ops`, `orca-ops`, `den`) are one-shot CLIs (with optional stdio/MCP adapters only). Reject daemon/server/DB-backed designs from upstream repos (`OB1`, `volition`, `mcp_agent_mail_rust` server, `slb` daemon).
2. **Git-native source of truth:** JSONL and Markdown files committed in git are canonical; SQLite/Turso indexes (`index.db`) and static HTML dashboards are disposable, rebuildable caches. Raw agent transcripts stay out of git.
3. **`rhizome` shared foundation:**
   - Output & envelopes: `rhizome::output::{Envelope, OutputArgs, OutputMode, ExitCode, ErrorCode}` (`table` on TTY, `json` when piped, `--robot`, `--quiet`, `Envelope::failure` + nonzero exit on failure; `OutputMode::Toon` already implemented).
   - Concurrency & atomic I/O: `rhizome::lock::{FileLock, LockMode}` and `rhizome::jsonl::{atomic_write, atomic_write_jsonl, open_jsonl, read_jsonl_lenient}`.
   - Schema discovery: `rhizome::capabilities::{from_clap, format_capabilities}` (`<tool> capabilities`).
4. **3-way JSONL merge driver (`os-eco` alignment):** ID-keyed JSONL stores rewritten in place use `<tool> merge-driver %O %A %B %P` (`rhizome::merge::merge_jsonl_3way`) + `git check-attr merge` / `merge.<driver>.driver` checks in `doctor`, never `merge=union` (append-only logs like `.scion/handoffs.jsonl` are the explicit exception).
5. **Canonical binary names:** Always use long-form binary names (`seeds`, `mulch`, `espalier`, `canopy`, `scion`, `humus`, `truffle`, `mycelium`, `wt-ops`, `gh-ops`, `orca-ops`, `den`, `linehash`) in docs, prompts, and generated configs — never `sd`, `tr`, `ml`, or `cn`.
6. **Nix-sandbox-safe tests:** `cargo test` must pass inside `nix build` sandboxes without `/workspace`, network access, or host-specific `PATH` binaries (stub external tools or handle missing `/workspace` cleanly).

---

## Phase 1 issue and spec reviews

After the Phase 1 spec converges, create a global Espalier spec and plan in agent-home. Use the agent-home Seeds store for cross-repo sequencing, dependencies, and rollout gates. Review that graph first, including the rhizome foundation and consumer migration order. Then create and review an Espalier spec and plan with implementation seeds in each affected repo, linked to the global records and coordinator issues. In the orca-ops plan, capture the redacted worktree-list fixture before starting the parser. Start implementation after both levels pass review.

## Graph vs. Context Architecture (Round 0 Synthesis)

Per DataHub (*Context Graph vs Knowledge Graph*) and our codebase reality:
- **`mycelium` (Structural / Co-occurrence Graph):** Computes deterministic IDF-weighted concept-cooccurrence and wikilink edges. Edges must carry `edge_type` + `derived: true` semantics and **must never be cited as ground-truth decisions**. Generated `INDEX.md` / MOC hubs must not distort co-occurrence weights.
- **`mulch` & `humus` (Context Graph — Validity, Provenance & Outcomes):** Own `source_ref`, `authority`, `confidence` (`verified | hypothesis | superseded`), `last_verified`, and outcome feedback. `mulch` is repo-local operational expertise; `humus` is cross-repo personal/global memory.
- **`truffle` (Retrieval Plane):** Indexes and ranks documents/records with `qmd`-style hierarchical collection context + deterministic short `docid` handles (index-scoped, ephemeral; may widen on collision), surfacing provenance/confidence on hits without conflating search rank with truth.

---

## Completed Foundation (Done)

- **Hardening Round 1 (`M-01`–`M-32`) & Round 2 (`S2-01`–`S2-52`):** Completed and shipped across all 13 repos. Archived in [suite-review-master-checklist.md](../archive/suite-review-master-checklist.md) and [suite-review-post-hardening.md](../archive/suite-review-post-hardening.md).
- **`os-eco` 3-way JSONL merge driver alignment:** Implemented across `seeds`, `espalier`, `scion`, `canopy`, and `mulch` (including `init` git config + `doctor` `git check-attr` checks).

---

## Phase 1: Quick-Win High-ROI Features ([suite-phase1-spec.md](suite-phase1-spec.md))

> **Round 0 Baseline Note:** Several Phase 1 items already have partial foundations in `main` (`espalier` `dispatch`/`verify`, `gh-ops --match-head-commit`, `seeds --robot triage`, `mulch` `--evidence-*`/`--outcome`, `rhizome` `OutputMode::Toon`). Round 1 specs must **extend existing commands/schemas**, not duplicate them.

| # | Feature | Target Repo(s) | Baseline | Upstream Inspiration | ROI | Concrete Delta Needed |
|---|---|---|---|---|---|---|
| 1 | **Hierarchical collection context + `docid` handles** | `truffle` | `partial` (has `Document { id, content, source }`, RRF, `--explain`, `--expand-graph`) | `tobi/qmd` | Very High | Add longest-matching collection/path context metadata + deterministic short `docid` handles resolving unambiguously to canonical store/id/path, plus provenance fields on hits. |
| 2 | **Cross-tool provenance contract & integrity audit** | `rhizome`, `mulch`, `humus`, `mycelium` | `partial` (`mulch` has `--evidence-*`/stale; `humus` has `Verified`/`Hypothesis`; `mycelium` has `cold_notes`) | `datahub`, `hanupratap/llm-wiki-okf`, `coolthor/musubi`, `basic-memory`, `mnemosyne` | Very High | Define shared `ProvenanceRef` / `Confidence` (adding `superseded`) in `rhizome`; add deterministic `doctor`/`audit` checks for missing `source_ref`, dangling refs, orphan notes, and `mycelium` `edge_type`/`derived` labels. |
| 3 | **Acceptance & red-line dispatch contract** | `espalier`, `orca-ops` | `partial` (`espalier` `dispatch`/`verify` already implements Goal/Steps/Acceptance/Red-lines + `cmd:` receipts) | `ai-muninn` (`dispatch-tickets-not-conversations`) | High | Standardize `espalier` ticket/receipt schema (`cwd`, command allowlist, commit binding, `schema: 2` gated receipts vs `default_receipt_schema() == 1`, with `features::guard` ignoring `schema >= 2` receipts and failing closed without `--force` when `ticket.schema >= 2` or any `(kind, id)` receipt has `schema >= 2`) and wire `orca-ops accept` / coordinator `worker_done` acceptance re-verification without duplicating `espalier verify`. |
| 4 | **Pre-merge acceptance gate (`--verify-cmd` / receipt)** | `gh-ops` (`pr-ship`; `pr-triage` deferred to Phase 1.1) | `partial` (`--match-head-commit` already shipped) | `ai-muninn` (`publish-gate-hook`) | Very High | Add `--verify-cmd` (and/or linked `espalier` receipt verification) to `pr-ship` before `gh pr merge --rebase`, failing closed on missing/failed/stale receipts at pinned PR head SHA. |
| 5 | **Explainable `--robot triage` + `--stats` byte counter** | `seeds` triage, `rhizome` and all 12 CLI consumers for stats | `partial` (`seeds --robot triage` & `OutputMode::Toon` already exist) | `Dicklesworthstone/beads_viewer` (`bv`) | High | Audit/extend `seeds --robot triage` with concise top-pick (`data[0]` / `--top-pick`) + claim command + blocker/critical-path reasons; add `--stats` (TOON vs JSON byte comparison) to `rhizome`. |
| 6 | **Preview-then-mutate plan tokens** | `rhizome`, `seeds`, `mulch`, `canopy` | `net-new` | `Dicklesworthstone/ntm` (pattern only) | High | Implement `rhizome::plan_token` (SHA-256 of canonical inputs + mutation intent, validated on `--apply`) and wire into multi-record bulk mutations in `seeds`, `mulch`, and `canopy`. |

---

## Phase 2: Core Orchestration, Memory & Graph Capabilities

| # | Feature | Target Repo(s) | Baseline | Upstream Inspiration | ROI | Concrete Delta Needed |
|---|---|---|---|---|---|---|
| 7 | **Cross-agent session IR import/export** | `scion` | `partial` (`Phase` + `expected_until` + `lease_until` already shipped) | `Dicklesworthstone/casr`, `lcm-x` | High | Add bounded import/export adapters for Claude/Codex/Gemini/Pi session files into `scion`'s existing canonical handoff record (keep raw transcripts out of git). |
| 8 | **Curated/distilled MOC layer above search** | `mycelium`, `humus`, `truffle` | `partial` (`mycelium` has `orient`/`map`/`health`/`is_map_or_index`) | `ai-muninn` (`distilled-layer`), `llm-wiki-okf` | High | Optional `INDEX.md` / MOC generator with source links and a no-feedback-loop guard so generated MOCs do not distort `mycelium` co-occurrence hubs. |
| 9 | **`humus` parity sub-tasks (`shared-memory-architecture.md`)** | `humus` | `partial` (has store, `todo`, `scratch`, `promote`, `search`, `validate`, `audit`, `doctor`) | `ai-muninn`, `volition`, `qmd`, `musubi` | High | Split into bounded increments: (a) `truffle`+`mycelium` tiered retrieval, (b) `consolidate` (`working.log` -> `episodes/`), (c) `humus.toml` + `trust`, (d) out-of-tree git safety journal (`snapshot`/`restore`/`undo`), (e) `prune` + stdio `mcp`. |
| 10 | **Typed cross-tool binder validation** | `espalier` | `partial` (`espalier` already has typed attachments & dispatch context) | `jayminwest/plot` | Med–High | Extend `espalier` attachment role validation and cross-tool target checks rather than creating a separate `plot` store. |
| 11 | **Advisory file reservations (TTL) + delivery cursors** | `scion` | `partial` (`lease_until` exists) | `mcp_agent_mail_rust` (data format only) | Med–High | Zero-daemon file-backed lease records (`acquire --paths --ttl`) in `$XDG_STATE_HOME` + monotonic delivery cursors, kept distinct from `rhizome::lock::FileLock`. |
| 12 | **Outcome ranking in `prime` / `query`** | `mulch` | `partial` (`--outcome` helpful/harmful + decay already exist) | `cass_memory_system`, `ai-muninn` | High | Audit and wire outcome-weighted ranking (e.g. 4x harmful multiplier) into `mulch prime` / `query` scoring. |

---

## Phase 3: Safety Hooks, Session Search & Static Dashboards

| # | Feature | Target Repo(s) | Baseline | Upstream Inspiration | ROI | Concrete Delta Needed |
|---|---|---|---|---|---|---|
| 13 | **Pre-execution destructive command hook** | `den` / `orca-ops` | `net-new` | `Dicklesworthstone/dcg` | High (if license permits) | Inspect `dcg` `LICENSE` (`license-custom` badge) before packaging `nixpkg-dcg`; if non-redistributable, build a compact rule pack in `den`. |
| 14 | **Command-hash approval gate & JSONL audit log** | `gh-ops`, `orca-ops`, `wt-ops` | `net-new` | `Dicklesworthstone/slb` (hash/expiry only) | Med–High | Bind destructive ops (`prune --apply`, `workspace cleanup run`, force ops) to SHA-256 of argv+cwd+repo+HEAD+expiry in append-only JSONL audit logs (no daemon/SQLite). |
| 15 | **Static scrub-aware project dashboard export** | `seeds`, `espalier`, `mycelium` | `net-new` | `beads_viewer`, `ai-muninn` | Med–High | Disposable static HTML bundle (no external scripts, strict secret scrubbing). |
| 16 | **Cross-agent session archive adapter (`cass`-lite)** | `truffle`, `humus` | `net-new` | `Dicklesworthstone/cass`, `lcm-x` | Med | Opt-in read-only adapter indexing local transcripts into `truffle` with exact `provider/session/turn` citations (transcripts never committed). |
| 17 | **Structural debt metrics** *(Deferred / Backlog)* | `gh-ops` | `net-new` | `jayminwest/trellis` | Low–Med | Offline complexity/duplication/cycle checks; deferred behind Phase 1–3 core items. |
| 18 | **OS-isolated agent sandbox & CoW staging CLI** *(Potential New CLI)* | New CLI (`burrow`/`agentfs`-style) | `net-new` | `jayminwest/burrow`, `Turso AgentFS`, `arXiv:2604.13536` (YoloFS) | Med–High | Zero-daemon `bwrap` OS isolation + network policy (`none\|restricted\|open`), copy-on-write staging for review/rollback, progressive permissions, and Turso audit timeline (`agentfs timeline`-style). |

---

## Upstream Repositories & Articles (References)

### Upstream Repositories
- **`Dicklesworthstone/*`:**
  - https://github.com/Dicklesworthstone/coding_agent_session_search (`cass`)
  - https://github.com/Dicklesworthstone/mcp_agent_mail_rust
  - https://github.com/Dicklesworthstone/beads_viewer (`bv`)
  - https://github.com/Dicklesworthstone/beads_rust (`br`)
  - https://github.com/Dicklesworthstone/ntm
  - https://github.com/Dicklesworthstone/destructive_command_guard (`dcg`)
  - https://github.com/Dicklesworthstone/slb
  - https://github.com/Dicklesworthstone/ultimate_bug_scanner (`ubs`)
  - https://github.com/Dicklesworthstone/cross_agent_session_resumer (`casr`)
  - https://github.com/Dicklesworthstone/cass_memory_system
  - https://github.com/Dicklesworthstone/eidetic_engine_cli
  - https://github.com/Dicklesworthstone/frankensearch
  - https://github.com/Dicklesworthstone/meta_skill
- **`jayminwest/*`:**
  - https://github.com/jayminwest/os-eco
  - https://github.com/jayminwest/overstory
  - https://github.com/jayminwest/mulch
  - https://github.com/jayminwest/seeds
  - https://github.com/jayminwest/canopy
  - https://github.com/jayminwest/plot
  - https://github.com/jayminwest/trellis
  - https://github.com/jayminwest/sapling
  - https://github.com/jayminwest/burrow
  - https://github.com/jayminwest/warren
- **Memory, Knowledge & Context Tools:**
  - https://github.com/AIndoria/volition
  - https://github.com/tobi/qmd
  - https://github.com/coolthor/musubi
  - https://github.com/basicmachines-co/basic-memory
  - https://github.com/NateBJones-Projects/OB1
  - https://github.com/hanupratap/llm-wiki-okf
  - https://github.com/electricsheephq/lcm-x
  - https://github.com/mnemosyne-oss/mnemosyne

### Articles, Papers & Docs
- **Muninn AI Engineering Blog:** https://ai-muninn.com/en/blog (dispatch tickets, distilled layer, publish-gate hooks, live-state handoffs)
- **Agent Flywheel Complete Guide:** https://agent-flywheel.com/complete-guide (multi-model competing plans, plan-space review rounds, bead-space decomposition)
- **DataHub — Context Graph vs Knowledge Graph:** https://datahub.com/blog/context-graph-vs-knowledge-graph/ (context-graph vs knowledge-graph distinctions for `mycelium`, `truffle`, `mulch`, `humus`)
- **arXiv:2604.13536 (YoloFS):** https://arxiv.org/pdf/2604.13536 (*"Don't Let AI Agents YOLO Your Files"* — native staging, snapshot/time-travel, progressive permissions)
- **Turso AgentFS:** https://docs.turso.tech/agentfs/introduction (copy-on-write isolation, portable SQLite/Turso state, `agentfs timeline` audit trail)

### Internal Reports & Specs
- Round 0 Reports: `/home/rona/.cache/suite-plan-space/round0/{antigravity,claude,codex}.md`
- [shared-memory-architecture.md](shared-memory-architecture.md) (`scion` + `humus` architecture)
- Archived checklists: [suite-review-master-checklist.md](../archive/suite-review-master-checklist.md), [suite-review-post-hardening.md](../archive/suite-review-post-hardening.md)
