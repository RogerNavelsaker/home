# Issue tracker: Seeds + Espalier + Mulch

Issues and dependency graphs for this repo live git-natively in **Seeds** (`.seeds/`), which also includes dependency-graph analysis, topological triage ranking, and parallel track partitioning (formerly Terrarium, now retired). **Espalier** (`.espalier/`) tracks structured specs and implementation plan lifecycles, and **Mulch** (`.mulch/`) records structured expertise, decisions, failure resolutions, and session outcomes.

Never hand-edit `.seeds/*.jsonl`, `.espalier/*.jsonl`, or `.mulch/expertise/*.jsonl`; always use the canonical `seeds`, `espalier`, and `mulch` CLIs (which handle advisory file locking, schema validation, and deduplication). Avoid short aliases like `sd` (collides with `/usr/bin/sd`), `tr` (collides with `/usr/bin/tr`), `ml`, or `cn` unless shell aliases are explicitly defined.

All suite CLIs share `--format <table|json|toon>` (TTY defaults to `table`, piped output defaults to `json`), `--robot` (non-interactive machine mode override), and a `<tool> capabilities` subcommand for machine-readable schema discovery.

## Session lifecycle

- **Start of session**: run `seeds prime` and `mulch prime` (or `mulch prime --files <paths...>` / `mulch prime --domain <d> --render markdown`) to load tracker workflow rules and relevant expertise records; run `seeds triage --format json` (or `seeds graph --open-only`) when selecting or ordering ready work.
- **Before finishing**: close or file follow-up seeds (`seeds close`, `seeds create --from <id>`), record durable learnings or decisions in Mulch (`mulch record <domain> ... --evidence-seeds <id>`), and commit state changes when appropriate (`seeds sync`, or stage `.mulch/`).

## Conventions (Seeds)

- **Create an issue**: `seeds create --title "..." --type <task|bug|feature|epic> --priority <0-4> --description "..." --labels "l1,l2"`. Add `--from <id>` for non-blocking provenance (`discovered_from`) when discovered while working on `<id>`.
  - For `/triage` category roles, use label `bug` (with `--type bug`) or `enhancement` (with `--type feature`).
- **Read an issue**: `seeds show <id> --format json` (or `--format toon` for agents, `--format table` for humans).
- **List / filter issues**:
  - Open / active: `seeds list --status open --format json`, `seeds list --status in-progress --format json`
  - Ready (open with no unresolved blockers): `seeds ready --format json` (or `seeds ready --label-any l1,l2 --format json`)
  - Unlabeled: `seeds list --unlabeled --format json`
  - By label: `seeds list --label <label> --format json` (single label) or `seeds list --label-any <l1>,<l2> --format json` (any label)
  - Search: `seeds search "<query>" --format json`
- **Claim work**: `seeds update <id> --claim --as <agent>` (atomically transitions `open` -> `in-progress` and sets `assignee`; fails if already claimed).
- **Apply / remove labels**: one label per invocation — `seeds label add <id> <label>` and `seeds label rm <id> <label>` (or `seeds update <id> --add-label ... --remove-label ...`).
- **Comment / append triage notes or agent briefs**: Seeds stores issue text in `description` rather than a separate comments collection. Read the existing `description` via `seeds show <id> --format json`, append a dated section (`## Triage Notes`, `## Agent Brief`, or `## Comments`) preserving prior content, and write back with `seeds update <id> --description "..."`.
- **Parent-child (specs & plans)**: create the parent epic in Seeds (`seeds create --type epic ...`), manage ordered spec/plan lifecycles in Espalier (`espalier spec create <id> --title "..." --seed <seed-id>`, `espalier plan create <id> --title "..." --seed <seed-id> --spec <spec-id> --step "..."`), and pass `--from <epic-id>` when creating child seeds.
- **Blocking / dependencies**: `seeds dep add <child-id> <blocker-id>` (or `seeds block <child-id> --by <blocker-id>`); remove with `seeds dep rm <child-id> <blocker-id>` (or `seeds unblock <child-id> [--by <blocker-id>]`). Inspect via `seeds dep list <id>` and `seeds blocked --format json`. `seeds ready` automatically excludes blocked issues.
- **Close**: append any final summary to `description` if needed, then `seeds close <id> --reason "..."`.
- **Commit tracker changes**: `seeds sync` validates, stages `.seeds/`, and commits (no auto-push).

## Graph analysis & prioritization (Seeds)

- **Rank ready work**: `seeds triage --format json [--limit <n>]` — ranks unblocked issues using PageRank, betweenness centrality, and critical-path length.
- **Inspect dependency trees & bottlenecks**:
  - `seeds graph --open-only` (or `--format json` / `--dot`) — dependency tree of open issues
  - `seeds graph --critical-path` — longest dependency chain
  - `seeds graph --bottlenecks` — high-betweenness blockers holding up downstream work
- **Plan parallel execution tracks**: `seeds tracks --format json` — partitions open, unblocked issues into independent parallel tracks (ideal before dispatching disjoint Orca workers).
- **Audit priority vs. topology**: `seeds priority --format json` — flags issues whose `P0`–`P4` priority under-weights their blocking impact in the graph.
- **Validate graph health & metrics**: `seeds insights --format json` — checks cycles, density, articulation points, slack, and centrality metrics after decomposing specs into tickets.
- **Board & history views**: `seeds kanban [--format json]` for status columns; `seeds diff [<git-ref>] [--format json]` to compare graph state against a prior git ref.

## Expertise & outcome tracking (Mulch)

- **Query prior context**: `mulch prime --domain <d> --render markdown`, `mulch query [query] --domain <d> --format json`, or `mulch search "<query>"`.
- **Record insights / decisions / failures**:
  `mulch record <domain> --type <convention|pattern|failure|decision|reference|guide> --description "..." --evidence-seeds <id>`
  (for `decision`, prefer `--title "..." --rationale "..."`; for `failure`, provide `--description "..." --resolution "..."`).
- **Commit expertise changes**: stage and commit `.mulch/` changes per repository git rules.

## Companion suite tools

- **`canopy`**: git-native prompt composition (`.canopy/`).
- **`scion`**: project-local live-state handoffs and working todos (`.scion/`).
- **`humus`**: global XDG cross-repo memory, scratchpads, and todos.
- **`truffle`**: full-text and semantic corpus search (`.truffle/`).
- **`mycelium`**: wikilink concept graph (`.mycelium/`).
- **`gh-ops` / `wt-ops` / `orca-ops` / `linehash`**: GitHub PR assess/triage/rebase ship, worktree status/prune, Orca worker fan-out/cleanup, and hash-verified file edits.

## Pull requests as a triage surface

**PRs as a request surface: no.** _(Pull requests are managed through `gh-ops` and repository PR workflows rather than Seeds triage.)_

## When a skill says "publish to the issue tracker"

Create the issue(s) in Seeds via `seeds create` (wiring any parent provenance via `--from <epic-id>` and blockers via `seeds dep add` / `seeds block`, plus `espalier plan create` for ordered implementation plans). When publishing a multi-ticket dependency graph (e.g. `/to-tickets`), run `seeds insights --format json` and `seeds priority --format json` to verify there are no dependency cycles and priorities align with critical-path blockers. Record accompanying domain or tactical decisions in Mulch with `--evidence-seeds <id>`, and commit `.seeds/` / `.mulch/` per repository commit rules.

## When a skill says "fetch the relevant ticket"

Read it with `seeds show <id> --format json` (and check linked Mulch records with `mulch search <id>` and dependency context with `seeds dep list <id>` / `seeds graph --open-only`).

## Wayfinding operations

Used by `/wayfinder`. The **map** is an epic seed + Espalier plan with **child** seeds as tickets.

- **Map**: `seeds create --type epic --labels wayfinder:map --title "..." --description "..."`, paired with `espalier plan create ...` to track ordered steps.
- **Child ticket**: `seeds create --type task --labels wayfinder:<type> --from <map-id> --title "..." --description "..."` (`wayfinder:research` / `wayfinder:prototype` / `wayfinder:grilling` / `wayfinder:task`).
- **Blocking**: `seeds dep add <child-id> <blocker-id>` (verify acyclic structure and critical path with `seeds graph --open-only --critical-path` / `seeds insights --format json`).
- **Frontier query**: inspect `espalier plan show <plan-id> --format json` alongside `seeds ready --label-any wayfinder:research,wayfinder:prototype,wayfinder:grilling,wayfinder:task --format json` and `seeds triage --format json` (or `seeds tracks --format json` when fanning out parallel tracks); pick the first open, unblocked, unassigned (`status == "open"` and no `assignee`) child (breaking ties by `seeds triage` score).
- **Claim**: `seeds update <id> --claim --as <agent>`, the session's first write.
- **Resolve**: append the answer under `## Answer` in the child's description (`seeds update <id> --description "..."`), close with `seeds close <id> --reason "<gist>"`, append a context pointer under `## Decisions so far` on `<map-id>`, and record durable learnings in Mulch (`mulch record <domain> ... --evidence-seeds <id>`).
