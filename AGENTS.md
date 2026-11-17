# Home Repo Agent Guide

This repository is the shared agent starting point at `/workspace/home`. It holds Home Repo guidance, reusable skills, and repository-set pointers. Do not add a `CLAUDE.md`.

## Guidance scope

This file adds Home Repo guidance. The user-level `~/.pi/agent/AGENTS.md` and workspace-level `/workspace/AGENTS.md` remain applicable; do not duplicate their general instructions here.

Keep repository-specific implementation guidance in the owning repository. Use the `repo-sets/` files to find repositories; they are pointers, not copies, submodules, or instructions to clone repositories.

## Checkout layout

For new checkouts and branch worktrees, use:

`/workspace/<owner>/<repo>/<branch>/`
From `<repo>/<default-branch>`, Worktrunk should use `worktree-path = "{{ repo_path }}/../{{ branch }}"` so branch directories are siblings. Apply a global override only after checkout paths are normalized; otherwise this template can point outside the repo container.

Keep branch names unchanged; a slash in a branch name becomes a nested directory. The user has approved normalizing existing checkouts to this layout; follow the repo-by-repo migration plan and safety checks.

Before moving existing checkouts, follow `docs/plans/all-owner-environments.md` and inspect Git status, staged/untracked/ignored data, worktree registrations, and repository tooling. Preserve existing work; do not prune stale worktree records. Follow each repository’s own branch policy.
If a refactor needs a clean `main` or `master` checkout while the current checkout is dirty, preserve that work in a separate branch-specific checkout and create the clean default-branch checkout alongside it. Verify the branch, status, and worktree registrations first; never overwrite or discard the dirty checkout.

## Shared environment

`devenv.base.nix` is the common core-tool module for Home and compatible repo environments. Home-only packages remain in the Home project's own `devenv.nix` and are not inherited by repo modules. Enter Home with `devenv shell`; repo Devenv modules can import `/workspace/home/devenv.base.nix` while retaining repo-specific options. Do not assume two independent Devenv activations compose automatically.

Home's `.envrc` uses `use devenv`. Automatic direnv activation also requires a host `direnv` binary and shell hook, plus approval of each `.envrc`; if those are unavailable, start with `devenv shell`. Preserve existing repo `.envrc` logic and never expose secret values. Keep `/workspace` source environment files untouched and keep committed flake inputs remote and locked.

## Shared skills

Home Repo skills live under `.agents/skills/`. Keep supporting files with their skill and use paths relative to the skill directory.

## Working safely

Before editing another repository, read its nearest `AGENTS.md` and inspect its Git status, including staged and untracked changes. Preserve pre-existing work and use that repository’s environment and verification gate.

Commit only task-owned changes after verification. Do not push or create a remote unless explicitly requested. Keep secrets and local-only state out of the Home Repo.
