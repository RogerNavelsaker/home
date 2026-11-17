# All-owner Devenv and direnv rollout

## Goal
Use `/workspace/home` as the shared Devenv base for all active owner repositories, while keeping repo-specific environments composable and preserving dirty worktrees. Provide clean default-branch checkouts (`main`, `master`, or the actual GitHub default) where needed.

## Non-goals
- Do not push, create remotes, rewrite remote history, or delete existing worktrees.
- Do not modify the archived `RogerNavelsaker/Repositories` checkout or the three external-origin repositories found under owner roots.
- Do not read or copy `.envrc` secret values; preserve existing `.envrc` logic.
- Do not relocate primary repository directories wholesale or prune missing worktree registrations.

## Context and verified inventory
- Home environment config: `/workspace/home`, local `main`, commit `7609889`, no remote.
- GitHub scope: 148 owner repos; 147 active plus archived `RogerNavelsaker/Repositories`. 142 active repos currently have owner-root checkouts; five active repos are remote-only.
- Live scan: 217 valid checkout paths across 146 canonical repositories (includes three external origins); 244 registered worktree paths, 21 missing/outside owner roots.
- 83 checkouts are dirty. Of the 142 active owner repos, 73 have a clean default checkout, 60 have only a dirty default checkout, and nine have no default-branch checkout. Default branches are 146 `main`, one `trunk`, one `develop`.
- The recursive scan found 160 `devenv.nix` and 32 `.envrc` files across checkout paths; this includes branch/worktree copies and must be reconciled to the active owner-repo set before edits.
- `/workspace/devenv.nix`, `devenv.yaml`, and `devenv.lock` are user-owned files and remain untouched. The YAML inputs are remote and the lock contains no local `/workspace` path inputs. The existing Nix config provides shared tools and several custom package inputs.
- Home base module: `devenv.base.nix` exposes core tools, while Home-only packages remain in its `devenv.nix`. The initial imported child profile exposed 896 symlinks; separating Home-only packages reduced it to 552 in the `nixpkg-antigravity` trial. Home shell checks pass (`git 2.55.0`, `direnv 2.37.1`, `REPOS_ROOT=/workspace`); child imports passed in `linehash` and `nixpkg-antigravity`.
- `devenv` 2.4.0 is installed; `direnv` is not on PATH, so automatic `.envrc` activation cannot currently be verified.
- Scratch Git tests: moving a dirty linked worktree with `git worktree move` preserved tracked and untracked changes. `git worktree move` refuses a primary worktree; manually moving a primary directory with nested worktrees broke registrations. Never move primary directories as a batch.
- The `/workspace/NacoSolutions/senshac-infra` pilot could not create a worktree: Git reported missing object files for `.seeds/plans.jsonl` and `.seeds/templates.jsonl`. The temporary branch created by the failed attempt was deleted; `main` is clean and no checkout path was created. Treat this repository as a Git-integrity exception until repaired.
- Workspace policy requires `<repo>/main` and `<repo>/<branch>` for new checkouts where the repo is non-bare, but preserves existing bare containers such as `senshac-content`, `senshac-web`, and `senshac-workspace`. Branch rules vary: `mini-volition` uses an integration shadow worktree; `nix-config` requires its task branch; `grove-rust` discourages disposable worktrees without a specific plan; `senshac-infra` uses one worktree per Seed. Read each root `AGENTS.md`; nested `upstream/` policies do not automatically govern the packaging parent. No Worktrunk config was found under Roger roots; Naco `senshac-infra/main/.config/wt.toml` has a pre-start `direnv allow` hook.
- Completed local integration: 38 repositories (linehash plus 37 `nixpkg-*` packages); see [integration ledger](all-owner-environments-integrated.md) for branches, commits, and smoke gates. All package `main` worktrees are clean and one commit ahead of origin; `linehash` is clean on `chore/home-env-stack`. No pushes.

## Rollout steps
1. **Reconcile targets — in progress.** The 148-repository GitHub inventory is verified, but owner-root checkout mapping and per-repo policy/environment reconciliation remain incomplete for the 109 active repos not yet integrated. Continue excluding the archived repository and external-origin checkouts.
2. **Build and test Home base — complete.** The core module exports common tools; Home-only packages remain in Home's own `devenv.nix` to avoid expanding every repo environment. The environment configuration is committed as `7609889` (initial base setup: `e25ea55`). Home shell checks pass; absolute imports passed in linehash and all 37 package integrations. The host still lacks `direnv` on PATH; do not modify shell startup files.
3. **Preserve dirty default work — pending.** No existing dirty default checkout has been changed. For each of the 60 dirty-default repos, record HEAD/branch/status and worktree registrations. Create a branch-specific preservation checkout and retain a `git stash -u` backup until status/content verification passes; never reset or drop the stash. For linked worktrees, use Git worktree commands only after collision checks. For primary worktrees, leave the primary directory in place; do not attempt filesystem relocation. Create the clean default checkout alongside it. For the nine repos without a default checkout and five active remote-only repos, create a clean checkout at `<owner>/<repo>/<default-branch>/` after validating remote/default branch. Follow the workspace layout and each repo's tooling; do not create a checkout for the archived repo.
4. **Integrate each active repo — in progress.** Read the root checkout's nearest `AGENTS.md` and follow its branch/worktree policy; do not use one blanket branch recipe. Where allowed, use a short-lived task branch/worktree based on its clean default checkout and import the Home core module while preserving repo-specific options. Preserve existing `.envrc`; add `use devenv` only when safe and do not overwrite custom activation logic. Where no `devenv.nix` exists, add a minimal one only if no conflicting environment contract exists. Treat bare worktree containers and repo-specific layouts as exceptions; do not apply nested `upstream/` repository rules to the packaging parent or work in nested upstream checkouts that prohibit worktrees. If a repo cannot compose without replacing its environment or its Git metadata is unhealthy, stop that repo and record the exception. Completed: 38 repositories; see `all-owner-environments-integrated.md`.
5. **Verify and commit locally.** Per repo, check branch/status, evaluate Devenv, run the repo's documented fast gate, and confirm shared packages. Commit only task-owned changes using that repo's allowed branch/commit model; do not push. Update repo-set checkout notes for clean defaults and preservation worktrees.
6. **Final audit.** Reconcile all 147 active repos against GitHub; confirm clean default checkouts, preserved dirty status/stashes, unchanged missing registrations, no secret contents in diffs, no pushes, and clean Home status.

## Verification commands
- Home shell: `devenv shell -- git --version`, `devenv shell -- direnv --version`, and `devenv shell -- printenv REPOS_ROOT`. All 37 package integrations passed the corresponding Devenv smoke gate; linehash passed Devenv and 30 Rust tests. See the integration ledger.
- Pilot/each repo: `devenv shell -- <repo-safe smoke command>`; run the repo's documented `devenv test` or local fast gate when configured.
- Git preservation: compare pre/post branch, HEAD, porcelain status counts, tracked diff hash, untracked path set, and `git worktree list --porcelain`; keep the stash until verified.
- Final: `git -C /workspace/home status --short --branch`; enumerate owner repos/worktrees again; verify no remote was added and no push occurred.

## Rollback
- Home environment changes are local commits with no remote configured; revert only task-owned environment commits if a pilot fails.
- Repository integrations stay on task-owned worktrees/branches or the repo's permitted main-only flow. Do not reset user branches. Remove only migration-owned worktrees after verifying they contain no pre-existing data; retain preservation branches/stashes and original checkouts.
- If module import or `.envrc` composition fails, stop that repo, restore only the integration edits, and keep the clean/default and preservation checkouts intact.

## Open validation points
- Absolute Home-module imports passed in linehash and all 37 package integrations; continue validating each non-package project configuration before broad application.
- Automatic activation remains unverified: host `direnv` is not on PATH; determine shell-hook and approval requirements without modifying global shell configuration.
- New repo `.envrc` files use `use devenv` and take precedence over the ancestor `/workspace/.envrc`; its observed directives include `source_env_if_exists "$HOME/.envrc"` and `use devenv`. Child modules import Home core, but host direnv is unavailable, so confirm whether this should replace workspace activation or preserve the user-level source behavior before extending this pattern.
- Classify repos that currently use non-Devenv `use flake` or custom `.envrc` flows before adapting them.

### For Executor
Read order:
`AGENTS.md`, this plan, `/workspace/devenv.nix`, `/workspace/devenv.yaml`, then each pilot repo's `AGENTS.md` and environment files.

Assumed working state:
Home environment configuration commit `7609889` is on local `main` with no remote; `/workspace` and every child repo may contain pre-existing user work.

Owned files:
Home Devenv/direnv config and plan; only explicitly inventoried migration worktrees/config files in active owner repositories. Never edit `/workspace` source environment files.

Verification commands:
Use the Home/repo Devenv commands above; run `git status --short --branch` before and after each repo; keep all changes local and do not push.
