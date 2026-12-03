# Home Repo Agent Guide

Shared agent starting point at `/workspace/home`: guidance, reusable skills (`.agents/skills/`), and repository-set pointers (`repo-sets/`, pointers only). Supplements `/workspace/AGENTS.md` (layout, branches, worktree rules live there). Do not add a `CLAUDE.md`.

## Environment

`/workspace/common/main/devenv.nix` (repo `RogerNavelsaker/common`, commit there) is the canonical toolchain. Home imports it via `./devenv/shared` in `devenv.yaml`; child repos use `/workspace/home/main/devenv.base.nix`; Home-only coordinator packages are in `devenv.agent.nix`. Devenv 2.4.0 rejects cross-project YAML imports: keep the local bridge. Orca resolves from `~/.local/bin` (`orca-ide`; never bare `orca`). Approve `.envrc` with `direnv allow <path>`; preserve repo-local `.envrc`, `/home/rona/.envrc`; `/workspace/.envrc` stays limited to workspace exports and per-worktree Pi profile.

## Coordinator model

Pi here coordinates; it is not the implementation checkout.

- Inspect other checkouts read-only (nearest `AGENTS.md`, git state). Never edit, stage, or commit in another project's checkout from this session.
- Implement via a bounded task in a worktree of the target repo, per its branch policy. Give workers: repo, worktree, outcome, constraints, verification gate; require preservation of existing work and a report of paths, tests, commit/PR.
- Result needed back: `ORCA orchestration worker-start` with a self-contained spec (load `ORCA skills get orchestration`), then end the turn. One-way handoff: `ORCA worktree create --agent ... --prompt ...`. See skills `orchestration`, `orca-cli`.
- Dispatch every worker: `orca-ide orchestration worker-start --worktree new-child --name <task-slug> --repo path:<target-or-home-repo> --base-branch origin/main --spec-file <path> --agent <agent>`. NEVER `--worktree current`: it opens the worker in the coordinator's checkout and tab group, so worker and coordinator share a worktree. Workers make their own task worktrees in target repos for edits.
- After worker_done and merge, release the worker worktree. Before deleting any branch tip: `git bundle create <bundle-path> <branch>` then `git bundle verify <bundle-path>` inside the repo.
- Review worker diffs read-only; request fixes through the worker. If delegation is unsafe, stop and ask.
- One writer per repo, disjoint scopes, one owner per shared file. Audits are read-only; orchestrator verifies candidates before edits. Missing evidence => "unverified". No pruning or branch deletion without explicit approval.

## Pi extensions

Project `.pi/settings.json` owns interactive/memory packages (zentui, rpiv-*, compact-tools, LLM Wiki, Mnemosyne, Lossless/LCM, Blackhole); configs in `.pi/*.json`, prompts in `.pi/prompts/`, UI extensions in `.pi/extensions/`. Global Pi settings keep shared provider/editing/Nushell/web tools.

## Working safely

Read the target repo's `AGENTS.md` and git status (staged, untracked) before editing. Commit only task-owned changes after verification. Push or create remotes only when explicitly requested. Keep secrets and local-only state out of this repo.
