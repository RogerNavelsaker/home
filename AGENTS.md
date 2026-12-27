# Home Repo Agent Guide

## Autonomy policy (`/workspace/*`)

- You may inspect, create, edit, delete, and run commands anywhere under `/workspace/*` as needed to complete the user's task. Preserve unrelated work and follow the relevant repository and workspace instructions; autonomy does not override branch, worktree, ownership, or safety policies.
- Do not pause for permission, confirmation, or progress updates for actions permitted by those instructions. Work end-to-end: inspect, implement, run the applicable verification gate, and resolve failures where possible.
- Stop and ask only when the next necessary action would modify files outside `/workspace/*`, requires external credentials or authorization, conflicts with an explicit approval boundary, or is blocked in a way you cannot resolve. Explain the specific blocker and ask only for what is needed.
- Orca/worktree rules remain in force. In particular, the Home coordinator is not an implementation checkout: inspect other repos read-only and use the prescribed Orca worker handoff for implementation there. Do not treat general `/workspace/*` autonomy as permission to edit another project's checkout, bypass worker boundaries, prune worktrees, merge, or perform other explicitly gated actions.


Shared agent starting point at `/workspace/home`: guidance, reusable skills (`.agents/skills/`), and repository-set pointers (`repo-sets/`, pointers only). Supplements `/workspace/AGENTS.md` (layout, branches, worktree rules). Do not add a `CLAUDE.md`.

## Environment

`/workspace/common/main/devenv.nix` (repo `RogerNavelsaker/common`, commit there) is the canonical toolchain. Home imports it via `./devenv/shared` in `devenv.yaml`; child repos use `/workspace/home/main/devenv.base.nix`; Home-only coordinator packages are in `devenv.agent.nix`. Devenv 2.4.0 rejects cross-project YAML imports: keep the local bridge. Orca resolves from `~/.local/bin` (`orca-ide`; never bare `orca`). Approve `.envrc` with `direnv allow <path>`; preserve repo-local `.envrc`, `/home/rona/.envrc`; `/workspace/.envrc` stays limited to workspace exports and per-worktree Pi profile.

## Coordinator model

The coordinator agent here coordinates; it is not the implementation checkout.

- Inspect other checkouts read-only (nearest `AGENTS.md`, git state). Never edit, stage, or commit in another project's checkout from this session.
- Implement via a bounded task in a worktree of the target repo, per its branch policy. Give workers: repo, worktree, outcome, constraints, verification gate; require preservation of existing work and a report of paths, tests, commit/PR.
- Worker deliverables: a pushed branch and PR by default, unless explicitly overridden. Local, unpushed, or uncommitted work is not an acceptable end state.
- Result needed back: `ORCA orchestration worker-start` with a self-contained spec (load `ORCA skills get orchestration`), then end the turn. One-way handoff: `ORCA worktree create --agent ... --prompt ...`. See skills `orchestration`, `orca-cli`.
- Worker lifecycle, one worktree per worker: `orca-ide orchestration worker-start --worktree new-top-level --repo path:<repo> --name <slug> --base-branch origin/main --spec-file <path> --agent <agent>` (creates a sibling worktree without a separate initial shell, and auto-closes after `worker_done` unless `--keep-open` is passed). Optional board metadata: `orca-ide worktree set --worktree name:<slug> --pr <n>`, then `--workspace-status completed` after merge. Never use `--worktree current` (shares the coordinator's checkout), `new-child`, or one-way `worktree create --agent ... --prompt ...` (no `worker_done`, terminal never released). Workers edit only their assigned worktree.
- Cleanup: Require workers to close any extra terminal or browser tabs they opened before reporting `worker_done` (or close any leftover tabs in that worktree after `worker_done`). Orca releases a worker terminal ~2 min after `worker_done`. Orca's hourly cleanup removes a worktree and its local branch when its PR is merged, or when it is clean with no new commits for 1 day; it keeps worktrees with uncommitted changes or recent activity. Check with `orca-ide workspace cleanup report --json` (`preview` lists pending removals); never run `workspace cleanup run` without approval. Do not remove merged worktrees by hand. Merge with `gh pr merge --merge` or `--rebase`, not squash.
- Review worker diffs read-only; request fixes through the worker. If delegation is unsafe, stop and ask.
- One writer per repo, disjoint scopes, one owner per shared file. Audits are read-only; orchestrator verifies candidates before edits. Missing evidence => "unverified". Orca's hourly cleanup removes merged worktrees without approval; any other pruning or branch deletion needs explicit approval.

## Pi extensions (when using Pi)

Project `.pi/settings.json` owns interactive/memory packages (zentui, rpiv-*, compact-tools, LLM Wiki, Mnemosyne, Lossless/LCM, Blackhole); configs in `.pi/*.json`, prompts in `.pi/prompts/`, UI extensions in `.pi/extensions/`. Global Pi settings keep shared provider/editing/Nushell/web tools.

## Working safely

Read the target repo's `AGENTS.md` and git status (staged, untracked) before editing. Commit only task-owned changes after verification. Push or create remotes only when explicitly requested, except worker PR deliverables (pushed and opened by default unless overridden). Keep secrets and local-only state out of this repo. Prefer `gh-ops` (`assess`, `pr-triage`, `pr-ship`) over chaining multiple `gh` CLI calls for multi-repo CI/PR assessment, PR triage, and merge-gated shipping.

## Agent skills

### Issue tracker

Issues, specs, and plans are tracked git-natively in Seeds (`sd`, `.seeds/`), analyzed and prioritized across dependency graphs with Terrarium (`tr` / `terrarium`), and paired with Mulch (`ml`, `.mulch/`) for structured expertise, decisions, and outcomes. See `docs/agents/issue-tracker.md`.

### Triage labels

Default five-role triage label vocabulary (`needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human`, `wontfix`) applied via `sd label` and ranked with `tr triage` / `tr priority`. See `docs/agents/triage-labels.md`.

### Domain docs

Single-context layout (`GLOSSARY.md` + `docs/adr/` at the repo root), paired with Mulch (`ml prime` / `ml query` / `ml record`) for structured conventions and decisions. See `docs/agents/domain.md`.
