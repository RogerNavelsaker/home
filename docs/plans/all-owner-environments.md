# All-owner Devenv and direnv rollout

## Goal
Use `/workspace/home/devenv.base.nix` as the shared Devenv base for all active owner repositories, and normalize checkout paths to `/workspace/<owner>/<repo>/<default-branch>/` plus sibling `/workspace/<owner>/<repo>/<branch>/` checkouts. Keep repo-specific environments composable and preserve all existing work; configure Worktrunk to create branch folders inside each repo container.

## Non-goals
- Do not push, create remotes, rewrite remote history, or delete existing worktrees.
- Do not modify the archived `RogerNavelsaker/Repositories` checkout or the three external-origin repositories found under owner roots.
- Do not read or copy `.envrc` secret values; preserve existing `.envrc` logic.
- Do not move any checkout until its complete Git/worktree state is audited and the migration method is proven; never discard data, prune missing registrations, or remove the old copy before verification.

## Context and verified inventory
- Home environment config: `/workspace/home`, local `main`, commit `7609889`, no remote.
- GitHub scope: 148 owner repos; 147 active plus archived `RogerNavelsaker/Repositories`. 142 active repos currently have owner-root checkouts; five active repos are remote-only.
- Live scan: 217 valid checkout paths across 146 canonical repositories (includes three external origins); 244 registered worktree paths, 21 missing/outside owner roots.
- 83 checkouts are dirty. Of the 142 active owner repos, 73 have a clean default checkout, 60 have only a dirty default checkout, and nine have no default-branch checkout. Default branches are 146 `main`, one `trunk`, one `develop`.
- The recursive scan found 160 `devenv.nix` and 32 `.envrc` files across checkout paths; this includes branch/worktree copies and must be reconciled to the active owner-repo set before edits.
- `/workspace/devenv.nix`, `devenv.yaml`, and `devenv.lock` are user-owned files and remain untouched. The YAML inputs are remote and the lock contains no local `/workspace` path inputs. The existing Nix config provides shared tools and several custom package inputs.
- Home base module: `devenv.base.nix` exposes core tools, while Home-only packages remain in its `devenv.nix`. The initial imported child profile exposed 896 symlinks; separating Home-only packages reduced it to 552 in the `nixpkg-antigravity` trial. Home shell checks pass (`git 2.55.0`, `direnv 2.37.1`, `REPOS_ROOT=/workspace`); child imports passed in `linehash` and `nixpkg-antigravity`.
- `devenv` 2.4.0 is installed; `direnv` is not on PATH, so automatic `.envrc` activation cannot currently be verified.
- Scratch Git tests: `git worktree move` preserved a dirty linked worktree but refuses a primary worktree. A raw move of a primary checkout with linked worktrees broke registrations, and `git worktree repair` did not recover them. A primary-only scratch move into `<repo>/main` preserved dirty, untracked, and ignored data, HEAD, status, and a Worktrunk-created nested `feature/task`; this validates only roots with one worktree. Do not raw-move a primary that has linked worktrees.
- The `/workspace/NacoSolutions/senshac-infra` pilot could not create a worktree: Git reported missing object files for `.seeds/plans.jsonl` and `.seeds/templates.jsonl`. The temporary branch created by the failed attempt was deleted; `main` is clean and no checkout path was created. Treat this repository as a Git-integrity exception until repaired.
- Workspace policy requires `<repo>/main` and `<repo>/<branch>` for new checkouts where the repo is non-bare, but preserves existing bare containers such as `senshac-content`, `senshac-web`, and `senshac-workspace`. Branch rules vary: `mini-volition` uses an integration shadow worktree; `nix-config` requires its task branch; `grove-rust` discourages disposable worktrees without a specific plan; `senshac-infra` uses one worktree per Seed. Read each root `AGENTS.md`; nested `upstream/` policies do not automatically govern the packaging parent. No Worktrunk config was found under Roger roots; Naco `senshac-infra/main/.config/wt.toml` has a pre-start `direnv allow` hook.
- Latest layout decision: normalize active owner-root checkouts to `/workspace/<owner>/<repo>/<branch>` with no repository-name prefix in branch-folder names. All 40 integrated `nixpkg-*` repos were clean primary-only `main` checkouts with one registration each; they now live at `/workspace/RogerNavelsaker/<repo>/main`, with HEAD, status, ignored state, registrations, and post-move Devenv smoke checks verified.
- Worktrunk user config has project-specific path overrides for some repositories but no global `worktree-path`; the default adds `<repo>` to sibling branch-folder names. Set the global `{{ repo_path }}/../{{ branch }}` template only after owner checkouts are nested under `<repo>/<default-branch>`, audit and align any project-specific overrides that would supersede it, then verify it in a scratch repo and with `wt config show`.
- OpenAI OAuth example: `/workspace/openai-oauth` does not exist. The actual `/workspace/RogerNavelsaker/openai-oauth` primary is on `fix/oci-deps-hash-after-atomic-persistence`, has an untracked user plan file, and has two linked worktrees in repo-prefixed sibling paths; no local default-main checkout was found. Preserve and audit it before migration.
- Completed local integration: 41 repositories (linehash plus 40 `nixpkg-*` packages); see [integration ledger](all-owner-environments-integrated.md) for branches, commits, and smoke gates. All package `main` worktrees are clean and one commit ahead of origin; `linehash` is clean on `chore/home-env-stack`. No pushes.

## Rollout steps
1. **Reconcile targets — in progress.** The 148-repository GitHub inventory is verified, but owner-root checkout mapping and per-repo policy/environment reconciliation remain incomplete for the 106 active repos not yet integrated. Continue excluding the archived repository and external-origin checkouts.
2. **Build and test Home base — complete.** The core module exports common tools; Home-only packages remain in Home's own `devenv.nix` to avoid expanding every repo environment. The environment configuration is committed as `7609889` (initial base setup: `e25ea55`). Home shell checks pass; absolute imports passed in linehash and all 40 package integrations. The host still lacks `direnv` on PATH; do not modify shell startup files.
3. **Normalize checkout paths and preserve dirty work — in progress.** For each active repository, reconcile current paths, canonical Git directory, default branch, every registered worktree, refs, full status (including untracked files), ignored paths, and repository policy. Target `/workspace/<owner>/<repo>/<default-branch>/` for the default checkout and sibling `/workspace/<owner>/<repo>/<branch>/` for every other branch, with no repo-name prefix in branch-folder names. The primary-only rename path is scratch-validated and has migrated the 40 clean `nixpkg-*` package checkouts; prove a separate procedure for primaries with linked worktrees and never raw-move them. Move linked worktrees only with a validated Git-aware procedure and collision checks. Preserve dirty work and ignored/user data; for dirty-default repos, create a clean default checkout only after choosing a distinct preservation path for the dirty copy. Create missing default/remote-only checkouts after validating the live default branch. Leave existing bare containers already following this layout in place. Configure Worktrunk from `<repo>/<default-branch>` to place branches at `{{ repo_path }}/../{{ branch }}`. Do not remove old paths until refs, status, data, and `git worktree list --porcelain` match after migration.
4. **Integrate each active repo — in progress.** Read the root checkout's nearest `AGENTS.md` and follow its branch/worktree policy; do not use one blanket branch recipe. Where allowed, use a short-lived task branch/worktree based on its clean default checkout and import the Home core module while preserving repo-specific options. Preserve existing `.envrc`; add `use devenv` only when safe and do not overwrite custom activation logic. Where no `devenv.nix` exists, add a minimal one only if no conflicting environment contract exists. Treat bare worktree containers and repo-specific layouts as exceptions; do not apply nested `upstream/` repository rules to the packaging parent or work in nested upstream checkouts that prohibit worktrees. If a repo cannot compose without replacing its environment or its Git metadata is unhealthy, stop that repo and record the exception. Completed: 41 repositories; see `all-owner-environments-integrated.md`.
5. **Verify and commit locally.** Per repo, check branch/status, evaluate Devenv, run the repo's documented fast gate, and confirm shared packages. Commit only task-owned changes using that repo's allowed branch/commit model; do not push. Update repo-set checkout notes for clean defaults and preservation worktrees.
6. **Final audit.** Reconcile all 147 active repos against GitHub; confirm each checkout is under `<owner>/<repo>/<branch>` with the default at `<owner>/<repo>/<default-branch>`, Worktrunk creates sibling branch folders from that checkout, dirty and ignored data are preserved, missing registrations are unchanged, diffs contain no secrets, no pushes occurred, and Home is clean.

## Verification commands
- Home shell: `devenv shell -- git --version`, `devenv shell -- direnv --version`, and `devenv shell -- printenv REPOS_ROOT`. All 40 package integrations passed the corresponding Devenv smoke gate; linehash passed Devenv and 30 Rust tests. See the integration ledger.
- Pilot/each repo: `devenv shell -- <repo-safe smoke command>`; run the repo's documented `devenv test` or local fast gate when configured.
- Git preservation: compare pre/post branch, HEAD, porcelain status counts, tracked diff hash, untracked path set, and `git worktree list --porcelain`; keep the stash until verified.
- Final: `git -C /workspace/home status --short --branch`; compare all Git worktree registrations and paths against the migration snapshots; verify Worktrunk resolves branch folders beside `<repo>/<default-branch>`, no remote was added, and no push occurred.

## Rollback
- Home environment changes are local commits with no remote configured; revert only task-owned environment commits if a pilot fails.
- Repository integrations stay on task-owned worktrees/branches or the repo's permitted main-only flow. Do not reset user branches. Retain the original path until the normalized checkout passes all verification. On mismatch, use only the scratch-proven reverse procedure; if rollback is uncertain, leave both paths and registrations intact for recovery.
- If module import or `.envrc` composition fails, stop that repo, restore only the integration edits, and keep the clean/default and preservation checkouts intact.

## Open validation points
- Absolute Home-module imports passed in linehash and all 40 package integrations; continue validating each non-package project configuration before broad application.
- Automatic activation remains unverified: host `direnv` is not on PATH; determine shell-hook and approval requirements without modifying global shell configuration.
- Environment stacking is via each repo's `devenv.nix` importing `/workspace/home/devenv.base.nix`, then activating that repo with `use devenv`; do not source the ancestor `/workspace/.envrc` or `$HOME/.envrc`.
- Classify repos that currently use non-Devenv `use flake` or custom `.envrc` flows before adapting them.
- The linked-worktree primary migration method is still unproven; test a reversible procedure in a scratch repository before handling `linehash`, `openai-oauth`, or other multi-worktree repositories.
- When a dirty checkout on the default branch must coexist with a clean `<repo>/main`, choose a distinct preservation folder name before migrating; do not guess.

### For Executor
Read order:
`AGENTS.md`, this plan, `/workspace/devenv.nix`, `/workspace/devenv.yaml`, then each pilot repo's `AGENTS.md` and environment files.

Assumed working state:
Home environment configuration commit `7609889` is on local `main` with no remote; `/workspace` and every child repo may contain pre-existing user work.

Owned files:
Home Devenv/direnv config and plan; only explicitly inventoried migration worktrees/config files in active owner repositories. Never edit `/workspace` source environment files.

Verification commands:
Use the Home/repo Devenv commands above; run `git status --short --branch` before and after each repo; keep all changes local and do not push.
