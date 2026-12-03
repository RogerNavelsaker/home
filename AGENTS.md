# Home Repo Agent Guide

Shared agent starting point at `/workspace/home`: guidance, reusable skills (`.agents/skills/`), and repository-set pointers (`repo-sets/`, pointers only). Supplements `/workspace/AGENTS.md` (layout, branches, worktree rules live there). Do not add a `CLAUDE.md`.

## Environment

`/workspace/common/main/devenv.nix` (repo `RogerNavelsaker/common`, commit there) is the canonical toolchain. Home imports it via `./devenv/shared` in `devenv.yaml`; child repos use `/workspace/home/main/devenv.base.nix`; Home-only coordinator packages are in `devenv.agent.nix`. Devenv 2.4.0 rejects cross-project YAML imports: keep the local bridge. Orca resolves from `~/.local/bin` (`orca-ide`; never bare `orca`). Approve `.envrc` with `direnv allow <path>`; preserve repo-local `.envrc`, `/home/rona/.envrc`; `/workspace/.envrc` stays limited to workspace exports and per-worktree Pi profile.

## Coordinator model

The coordinator agent here coordinates; it is not the implementation checkout.

- Inspect other checkouts read-only (nearest `AGENTS.md`, git state). Never edit, stage, or commit in another project's checkout from this session.
- Implement via a bounded task in a worktree of the target repo, per its branch policy. Give workers: repo, worktree, outcome, constraints, verification gate; require preservation of existing work and a report of paths, tests, commit/PR.
- Worker deliverables: a pushed branch and PR by default, unless explicitly overridden. Local, unpushed, or uncommitted work is not an acceptable end state.
- Result needed back: `ORCA orchestration worker-start` with a self-contained spec (load `ORCA skills get orchestration`), then end the turn. One-way handoff: `ORCA worktree create --agent ... --prompt ...`. See skills `orchestration`, `orca-cli`.
- Worker lifecycle, one worktree per worker: (1) `orca-ide worktree create --name <slug> --repo path:<repo> --base-branch origin/main`; (2) `orca-ide orchestration worker-start --worktree name:<slug> --spec-file <path> --agent <agent>` (existing worktree only; NEVER `--worktree current`, which shares the coordinator's checkout; NEVER `new-child`/`new-top-level`, which keep workers open); (3) optional metadata: `orca-ide worktree set --worktree name:<slug> --pr <n>` once the PR exists, and `--workspace-status completed` after merge (not needed for pruning, kept for the board). Workers make their own edits only in their assigned worktree.
- Cleanup (measured 2026-12-03): (a) Orca auto-releases a worker ~2 min after worker_done (4 observations) when it runs in an existing worktree (`worker-start --worktree name:<slug>`); `new-child`/`new-top-level` keep it open. (b) Hourly Orca sweep (`worktree.remove` in `~/.config/orca/logs/main.trace.ndjson`; at about :03-:04 since 14:03, earlier ~:50) pruned worktree + local branch of merge-commit-merged `survey-upstream-behind` and rebase-merged `docs-worker-merge-method` (tip not in default branch, pruned 17:03). (c) An idle shell terminal left open in the worktree blocks pruning (measured twice, one controlled change each time): `docs-worker-lifecycle3` (merge-commit) survived the 15:03, 16:03, 17:03 sweeps, its terminal closed 17:07, pruned at 18:04; `docs-worker-cleanup-facts` (merge-commit) survived 18:03 with an idle shell, its terminal closed 18:05, pruned at 19:04. (d) Merge method is not a pruning factor for merge-commit or rebase; squash with no open terminal is untested. (e) Pruning deletes the branch without a bundle: rely on it only after merge. Procedure: after merge, close terminals in the worktree (`orca-ide terminal list --worktree path:<path>`, then `orca-ide terminal close --terminal <handle>`); check `git worktree list` after the next sweep; if still present, `git bundle create <bundle-path> <branch>` then `git bundle verify <bundle-path>` inside the repo, then `orca-ide worktree rm` only with explicit approval. Merge preference (not a pruning rule): merge commits or rebase, no squash (`gh pr merge --merge` or `--rebase`).
- Review worker diffs read-only; request fixes through the worker. If delegation is unsafe, stop and ask.
- One writer per repo, disjoint scopes, one owner per shared file. Audits are read-only; orchestrator verifies candidates before edits. Missing evidence => "unverified". No pruning or branch deletion without explicit approval.

## Pi extensions (when using Pi)

Project `.pi/settings.json` owns interactive/memory packages (zentui, rpiv-*, compact-tools, LLM Wiki, Mnemosyne, Lossless/LCM, Blackhole); configs in `.pi/*.json`, prompts in `.pi/prompts/`, UI extensions in `.pi/extensions/`. Global Pi settings keep shared provider/editing/Nushell/web tools.

## Working safely

Read the target repo's `AGENTS.md` and git status (staged, untracked) before editing. Commit only task-owned changes after verification. Push or create remotes only when explicitly requested (except worker PR deliverables, which push their branch and open a PR by default unless overridden). Keep secrets and local-only state out of this repo.
