# Home Repo Agent Guide

## Autonomy policy (`/workspace/*`)

- You may inspect, create, edit, delete, and run commands anywhere under `/workspace/*` as needed to complete the user's task. Preserve unrelated work and follow the relevant repository and workspace instructions; autonomy does not override branch, worktree, ownership, or safety policies.
- Do not pause for permission, confirmation, or progress updates for actions permitted by those instructions. Work end-to-end: inspect, implement, run the applicable verification gate, and resolve failures where possible.
- Stop and ask only when the next necessary action would modify files outside `/workspace/*`, requires external credentials or authorization, conflicts with an explicit approval boundary, or is blocked in a way you cannot resolve. Explain the specific blocker and ask only for what is needed.
- Orca/worktree rules remain in force. In particular, the Home coordinator is not an implementation checkout: inspect other repos read-only and use the prescribed Orca worker handoff for implementation there. Do not treat general `/workspace/*` autonomy as permission to edit another project's checkout, bypass worker boundaries, prune worktrees, merge, or perform other explicitly gated actions.


Shared agent starting point at `/workspace/home`: guidance, project-local skills (`.agents/skills/`), and repository-set pointers (`repo-sets/`, pointers only). Supplements `/workspace/AGENTS.md` (layout, branches, worktree rules). Do not add a `CLAUDE.md`.

## Environment

`/workspace/common/main` (repo `RogerNavelsaker/common`, commit there) is the canonical shared toolchain, managed via `den` (`.den/den.toml` with `include = ["/workspace/common/main"]`; inspect with `den env status`). Orca resolves from `~/.local/bin` (`orca-ide`; never bare `orca`). Approve `.envrc` with `direnv allow <path>`; preserve repo-local `.envrc`, `/home/rona/.envrc`; `/workspace/.envrc` stays limited to workspace exports and per-worktree Pi profile.

## Coordinator model

The coordinator agent here coordinates; it is not the implementation checkout.

- Inspect other checkouts read-only (nearest `AGENTS.md`, git state). Never edit, stage, or commit in another project's checkout from this session.
- Implement via a bounded task in a worktree of the target repo, per its branch policy. Give workers: repo, worktree, outcome, constraints, verification gate; require preservation of existing work and a report of paths, tests, commit/PR.
- Worker deliverables: a pushed branch and PR by default, unless explicitly overridden. Local, unpushed, or uncommitted work is not an acceptable end state.
- Result needed back: prefer `orca-ops fan-out --repo <path>... --name <slug> --spec-file <path> [--agent <agent>]` (which creates the worktree, closes its initial terminal, and starts the worker on an existing worktree so Orca's 2-min `autoReleaseAt` stays enabled). If calling `orca-ide orchestration worker-start` directly, load `ORCA skills get orchestration` and end the turn. One-way handoff: `ORCA worktree create --agent ... --prompt ...`. See the `orchestration`, `orca-cli`, and `repo-ops` skills.
- Worker lifecycle, one worktree per worker: if not using `orca-ops fan-out`, either create the worktree first (`orca-ide worktree create --no-parent --name <slug> --repo path:<repo> --base-branch origin/main` + close initial terminal) and run `worker-start --worktree <selector>`, or run `orca-ide orchestration worker-start --worktree new-top-level --repo path:<repo> --name <slug> --base-branch origin/main --spec-file <path> --agent <agent>` (note: `new-top-level`/`new-child` sets `keepOpenByDefault` / `retainedReason=user_requested` and disables `autoReleaseAt`, so you must run `worker-release` after `worker_done`). Optional board metadata: `orca-ide worktree set --worktree name:<slug> --pr <n>`, then `--workspace-status completed` after merge. Never use `--worktree current` (shares the coordinator's checkout), `new-child`, or one-way `worktree create --agent ... --prompt ...` (no `worker_done`, terminal never released). Workers edit only their assigned worktree.
- Cleanup: Require workers to stop any background services/dev servers and close any extra terminal or browser tabs they opened before reporting `worker_done` (or close any leftover tabs in that worktree after `worker_done`). After `worker_done` settles a worker (and you no longer need its terminal), explicitly run `orca-ide orchestration worker-release --dispatch <dispatch_id>` unless `--keep-open` was requested—do not rely solely on Orca's ~2 min auto-release, since retained terminals block hourly worktree cleanup as `bot-work-active`. Orca's hourly cleanup removes a worktree and its local branch when its PR is merged, or when it is clean with no new commits for 1 day; it keeps worktrees with uncommitted changes or recent activity. Check with `orca-ide workspace cleanup report --json` (`preview` lists pending removals); never run `workspace cleanup run` without approval. Do not remove merged worktrees by hand. When authorized to merge, use `gh-ops pr-ship --strategy rebase` (or `gh pr merge --rebase`) — standardize on rebase only (no merge commits, no squash).
- Review worker diffs and PRs read-only (e.g., `gh-ops pr-triage <owner/repo> <pr> --json`); request fixes through the worker via `orca-ide orchestration send --to dispatch:<dispatch_id>` before releasing its terminal. If delegation is unsafe, stop and ask.
- One writer per repo, disjoint scopes, one owner per shared file. Audits are read-only; orchestrator verifies candidates before edits. Missing evidence => "unverified". Orca's hourly cleanup removes merged worktrees without approval; any other pruning or branch deletion needs explicit approval.

## Pi extensions (when using Pi)

Project `.pi/settings.json` owns interactive/memory packages (zentui, rpiv-*, compact-tools, LLM Wiki, Mnemosyne, Lossless/LCM, Blackhole); configs in `.pi/*.json`, prompts in `.pi/prompts/`, UI extensions in `.pi/extensions/`. Global Pi settings keep shared provider/editing/Nushell/web tools.

## Working safely

Read the target repo's `AGENTS.md` and git status (staged, untracked) before editing. Commit only task-owned changes after verification. Push or create remotes only when explicitly requested, except worker PR deliverables (pushed and opened by default unless overridden). Keep secrets and local-only state out of this repo. Prefer `gh-ops` (`assess`, `pr-assess`, `git-audit`, `sync`, `pr-triage`, `pr-ship`), `wt-ops` (`status`, `prune`), and `orca-ops` (`fan-out`, `register`, `cleanup`) over chaining raw `gh`/`git`/`orca-ide` calls. For shell-based file reads and edits without native line-hash tools, prefer `linehash` for hash-verified edits.

## Agent skills

### Issue tracker

Issues, specs, and plans are tracked git-natively in `seeds` (`.seeds/`) and `espalier` (`.espalier/`), paired with `mulch` (`.mulch/`) for structured expertise/decisions, `canopy` (`.canopy/`) for prompt composition, `scion` (`.scion/`) for live-state handoffs, and `truffle` / `mycelium` for search and concept graphs. Long-form binary names are canonical (`seeds`, `mulch`, `canopy`, etc.; short forms `sd`, `ml`, `cn` are shell aliases). See `docs/agents/issue-tracker.md`.

### Triage labels

Default five-role triage label vocabulary (`needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human`, `wontfix`) applied via `sd label` and ranked with `tr triage` / `tr priority`. See `docs/agents/triage-labels.md`.

### Domain docs

Single-context layout (`GLOSSARY.md` + `docs/adr/` at the repo root), paired with Mulch (`ml prime` / `ml query` / `ml record`) for structured conventions and decisions. See `docs/agents/domain.md`.
