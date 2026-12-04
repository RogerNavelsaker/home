# Home Repo Agent Guide

Shared agent starting point at `/workspace/home`: guidance, reusable skills (`.agents/skills/`), and repository-set pointers (`repo-sets/`, pointers only). Supplements `/workspace/AGENTS.md` (layout, branches, worktree rules). Do not add a `CLAUDE.md`.

## Environment

`/workspace/common/main/devenv.nix` (repo `RogerNavelsaker/common`, commit there) is the canonical toolchain. Home imports it via `./devenv/shared` in `devenv.yaml`; child repos use `/workspace/home/main/devenv.base.nix`; Home-only coordinator packages are in `devenv.agent.nix`. Devenv 2.4.0 rejects cross-project YAML imports: keep the local bridge. Orca resolves from `~/.local/bin` (`orca-ide`; never bare `orca`). Approve `.envrc` with `direnv allow <path>`; preserve repo-local `.envrc`, `/home/rona/.envrc`; `/workspace/.envrc` stays limited to workspace exports and per-worktree Pi profile.

## Coordinator model

The coordinator agent here coordinates; it is not the implementation checkout.

- Inspect other checkouts read-only (nearest `AGENTS.md`, git state). Never edit, stage, or commit in another project's checkout from this session.
- Implement via a bounded task in a worktree of the target repo, per its branch policy. Give workers: repo, worktree, outcome, constraints, verification gate; require preservation of existing work and a report of paths, tests, commit/PR.
- Worker deliverables: a pushed branch and PR by default, unless explicitly overridden. Local, unpushed, or uncommitted work is not an acceptable end state.
- Result needed back: `ORCA orchestration worker-start` with a self-contained spec (load `ORCA skills get orchestration`), then end the turn. One-way handoff: `ORCA worktree create --agent ... --prompt ...`. See skills `orchestration`, `orca-cli`.
- Worker lifecycle, one worktree per worker: (1) `orca-ide worktree create --name <slug> --repo path:<repo> --base-branch origin/main`; (2) optional: close the worktree's first shell (`orca-ide terminal list --worktree name:<slug>`, then `orca-ide terminal close --terminal <handle>`); (3) `orca-ide orchestration worker-start --worktree name:<slug> --spec-file <path> --agent <agent>`; (4) optional board metadata: `orca-ide worktree set --worktree name:<slug> --pr <n>`, then `--workspace-status completed` after merge. Never use `--worktree current` (shares the coordinator's checkout), `new-child`/`new-top-level` (worker stays open), or one-way `worktree create --agent ... --prompt ...` (no `worker_done`, terminal never released). Workers edit only their assigned worktree.
- Cleanup: Orca releases a worker terminal ~2 min after `worker_done`. Orca pruning of merged worktrees is unreliable: after merge run `git worktree list`; if the worktree remains, run `git bundle create <bundle-path> <branch>` and `git bundle verify <bundle-path>` inside the repo, then `orca-ide worktree rm` and `git branch -D` only with explicit approval. Merge with `gh pr merge --merge` or `--rebase`, not squash.
- Review worker diffs read-only; request fixes through the worker. If delegation is unsafe, stop and ask.
- One writer per repo, disjoint scopes, one owner per shared file. Audits are read-only; orchestrator verifies candidates before edits. Missing evidence => "unverified". No pruning or branch deletion without explicit approval.

## Pi extensions (when using Pi)

Project `.pi/settings.json` owns interactive/memory packages (zentui, rpiv-*, compact-tools, LLM Wiki, Mnemosyne, Lossless/LCM, Blackhole); configs in `.pi/*.json`, prompts in `.pi/prompts/`, UI extensions in `.pi/extensions/`. Global Pi settings keep shared provider/editing/Nushell/web tools.

## Working safely

Read the target repo's `AGENTS.md` and git status (staged, untracked) before editing. Commit only task-owned changes after verification. Push or create remotes only when explicitly requested, except worker PR deliverables (pushed and opened by default unless overridden). Keep secrets and local-only state out of this repo.
