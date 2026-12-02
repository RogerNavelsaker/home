# Home Repo Agent Guide

This repository is the shared agent starting point at `/workspace/home`. It holds Home Repo guidance, reusable skills, and repository-set pointers. Do not add a `CLAUDE.md`.

## Guidance scope

This file provides Home Repo guidance and supplements the workspace-level `/workspace/AGENTS.md`. Keep the Home Repo agent setup usable when launched from `/workspace/home/main` without depending on files under `~/.pi/agent/`.

Keep repository-specific implementation guidance in the owning repository. Use the `repo-sets/` files to find repositories; they are pointers, not copies, submodules, or instructions to clone repositories.

## Checkout layout

For new checkouts and branch worktrees, use:

`/workspace/<owner>/<repo>/<branch>/`
From `<repo>/<default-branch>`, Worktrunk should use `worktree-path = "{{ repo_path }}/../{{ branch }}"` so branch directories are siblings. Apply a global override only after checkout paths are normalized; otherwise this template can point outside the repo container.

Keep branch names unchanged; a slash in a branch name becomes a nested directory. The user has approved normalizing existing checkouts to this layout; follow the repo-by-repo migration plan and safety checks.

Before moving existing checkouts, follow `docs/plans/all-owner-environments.md` and inspect Git status, staged/untracked/ignored data, worktree registrations, and repository tooling. Preserve existing work; do not prune stale worktree records. Follow each repository’s own branch policy.
If a refactor needs a clean `main` or `master` checkout while the current checkout is dirty, preserve that work in a separate branch-specific checkout and create the clean default-branch checkout alongside it. Verify the branch, status, and worktree registrations first; never overwrite or discard the dirty checkout.

## Shared environment

`/workspace/common/main/devenv.nix` is the canonical worker toolchain, including Pi and its shortforms. Home imports it through the local `./devenv/shared` profile in `/workspace/home/main/devenv.yaml`; `$HOME` imports it from `/home/rona/devenv.nix`. Existing child repositories reach it through `/workspace/home/main/devenv.base.nix` until their configs import Common directly. Home-only coordinator packages (Terrarium, Warren) live in `/workspace/home/main/devenv.agent.nix`, imported only by Home. Orca is a host install: `orca-ide` resolves from `~/.local/bin` (symlink to `/opt/stably-orca/resources/bin/orca-ide`); Devenv does not wrap it. `/workspace/common/main` is its own Git repository (`RogerNavelsaker/common`); commit Common changes there. Devenv 2.4.0 rejects cross-project YAML imports, so keep the local Home bridge and Nix imports.

Home's `/workspace/home/main/.envrc` uses `use devenv` for automatic activation. Review and approve each trusted `.envrc` with `direnv allow <path>`. Preserve existing repo-local `.envrc` logic and keep each repository independent of ancestor activation. Preserve `/home/rona/.envrc`; keep `/workspace/.envrc` limited to workspace exports and per-worktree Pi profile.

## Shared skills

Home Repo skills live under `.agents/skills/`. Keep supporting files with their skill and use paths relative to the skill directory.
## Coordinator operating model

Pi started from Home Repo coordinates work across local repositories; it is not the implementation checkout for those projects.

- Inspect other project checkouts read-only: identify the repo, read its nearest `AGENTS.md`, inspect Git state and relevant files, and report findings. Do not edit, stage, commit, or otherwise mutate another project's checkout from the coordinator session.
- For implementation, dispatch a bounded task to an agent operating in a task worktree within the target project. Follow that project's branch/worktree policy and checkout layout. Never create a task branch or worktree in a different repository on the target project's behalf if its policy or tooling says otherwise.
- For independent Orca worktrees, select the target by its registered repo identity (`id:<repo-id>`) and use `new-top-level` (for example, `--worktree new-top-level --repo id:<repo-id>` with supervised worker start). Orca creates the worktree as a sibling under that repo's configured worktree base; do not hand-roll its path or use an unregistered arbitrary path.
- Keep worker scopes disjoint where possible. Give each worker the target repo, branch/worktree, desired outcome, constraints, verification gate, and expected deliverable. Include `--model` and `--effort` when the user requests or prefers them. Require workers to preserve pre-existing work and report changed paths, checks, and commit/PR status. Specify commit, push, and PR publication only when explicitly authorized or a PR is requested; never infer authorization to push or enable auto-merge without user direction.
- Review worker results from the coordinator using read-only inspection. Check the diff and verification evidence against the request and the target repo's instructions; request corrections through the worker rather than editing its checkout.
- If work cannot be safely delegated to a target-project worktree, stop and ask for direction rather than writing in the shared checkout.
- When the result must return to this coordinating session, use Orca's supervised worker workflow rather than a one-way handoff. Resolve the Orca CLI and load its version-matched instructions with `ORCA skills get orchestration`; use `ORCA orchestration worker-start` with a self-contained spec and the appropriate worktree/repo. End the turn after starting independent workers—Orca wakes the coordinator with their report when they finish.
- Use `ORCA worktree create --agent ... --prompt ...` for a one-way handoff when no result is expected back in this session. Do not confuse it with `worker-start` supervision.
- Prefer this repository's `orchestration` skill for the full coordinator loop and `orca-cli` skill for worktree/CLI details. Outside Orca-managed sessions, resolve the CLI as `orca-ide` on Linux; never invoke bare `orca`.
## Pi memory extensions

The Home Repo project-scoped `.pi/settings.json` owns interactive and memory-oriented Pi packages: `pi-zentui`, `rpiv-todo`, `rpiv-ask-user-question`, `rpiv-btw`, `pi-compact-tools`, LLM Wiki, Mnemosyne, Pi Lossless/LCM, and Blackhole. Keep them out of user-global Pi packages so long-lived coordinator sessions started here have them while short-lived repo workers do not load them by default. Global Pi settings retain shared provider, editing, Nushell, file-reference, Volition, and web tools. Home memory model configs live in `.pi/mnemosyne.json`, `.pi/lcm.json`, and `.pi/pi-blackhole-config.json`; legacy global paths for all three packages symlink to the project files; Blackhole also reads the project-local override directly. Zentui settings live in `.pi/zentui.json` (with a compatibility symlink for its current global resolver); Compact Tools uses `.pi/compact-tools.json`. Home-only prompt templates live in `.pi/prompts/`, and Orca-specific UI extensions live in `.pi/extensions/`. This is tool-loading separation, not a security boundary for agents running as the same OS user.


## Shared skills

Home Repo skills live under `.agents/skills/`. Keep supporting files with each skill and use paths relative to the skill directory.

## Working safely

Before editing another repository, read its nearest `AGENTS.md` and inspect its Git status, including staged and untracked changes. Preserve pre-existing work and use that repository’s environment and verification gate.

Commit only task-owned changes after verification. Do not push or create a remote unless explicitly requested. Keep secrets and local-only state out of the Home Repo.
## Cross-repository standardization

- For non-bare repositories, new default checkouts and worktrees use `/workspace/<owner>/<repo>/<branch>/`; branch worktrees are siblings of the default checkout. Do not create hidden `.git.*` or `.wt-*` worktree paths. If repository-specific `AGENTS.md` conflicts with this layout, stop and ask the user; do not create an alternate path without explicit approval.
- Each child repository uses its own Devenv project importing `/workspace/home/main/devenv.base.nix`. Do not source `/workspace/.envrc`, `$HOME/.envrc`, or use `source_up`; preserve repository-local exports and hooks without exposing secrets.
- Assign agents disjoint repository scopes. Audits are read-only and use one evidence schema: live GitHub default/ref SHA; origin, branch and HEAD; full status including ignored/untracked path names; worktree registrations; nearest `AGENTS.md` policy; environment-file presence; verdict and blockers. Missing evidence means “unverified,” never “safe.” The orchestrator directly verifies every proposed candidate before edits.
- During standardization, do not prune/remove worktrees, delete local or remote branches, or fetch with pruning. A missing remote ref is not authorization to delete or recreate a local ref. Branch cleanup is a separate task requiring explicit user approval and verified PR, worktree, reflog, and commit-reachability evidence.
- Default to one writer per repository and one owner for each shared file. Delegated edits must be narrowly scoped and independently verified by the orchestrator before commit. Never push unless the user explicitly authorizes it.
