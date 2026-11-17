# All-owner Devenv and direnv rollout

## Goal
Use `/workspace/home` as the shared Devenv base for all active owner repositories, while keeping repo-specific environments composable and preserving dirty worktrees. Provide clean default-branch checkouts (`main`, `master`, or the actual GitHub default) where needed.

## Non-goals
- Do not push, create remotes, rewrite remote history, or delete existing worktrees.
- Do not modify the archived `RogerNavelsaker/Repositories` checkout or the three external-origin repositories found under owner roots.
- Do not read or copy `.envrc` secret values; preserve existing `.envrc` logic.
- Do not relocate primary repository directories wholesale or prune missing worktree registrations.

## Context and verified inventory
- Home baseline: `/workspace/home`, local `main`, commit `8bc84f3`, no remote.
- GitHub scope: 148 owner repos; 147 active plus archived `RogerNavelsaker/Repositories`. 142 active repos currently have owner-root checkouts; five active repos are remote-only.
- Live scan: 217 valid checkout paths across 146 canonical repositories (includes three external origins); 244 registered worktree paths, 21 missing/outside owner roots.
- 83 checkouts are dirty. Of the 142 active owner repos, 73 have a clean default checkout, 60 have only a dirty default checkout, and nine have no default-branch checkout. Default branches are 146 `main`, one `trunk`, one `develop`.
- The recursive scan found 160 `devenv.nix` and 32 `.envrc` files across checkout paths; this includes branch/worktree copies and must be reconciled to the active owner-repo set before edits.
- `/workspace/devenv.nix`, `devenv.yaml`, and `devenv.lock` are user-owned files and remain untouched. The YAML inputs are remote and the lock contains no local `/workspace` path inputs. The existing Nix config provides shared tools and several custom package inputs.
- Devenv 2.4 supports importing a shared Nix module from repo `devenv.nix`; `inputsFrom` is not module composition. A `/workspace/home/...` absolute import was validated in a detached `RogerNavelsaker/linehash` pilot on Devenv 2.4 (`devenv shell -- git --version`, `direnv --version`, and `REPOS_ROOT` all passed); the task-owned pilot worktree was removed cleanly. Validate project variants before rollout.
- `devenv` 2.4.0 is installed; `direnv` is not on PATH, so automatic `.envrc` activation cannot currently be verified.
- Scratch Git tests: moving a dirty linked worktree with `git worktree move` preserved tracked and untracked changes. `git worktree move` refuses a primary worktree; manually moving a primary directory with nested worktrees broke registrations. Never move primary directories as a batch.
- The `/workspace/NacoSolutions/senshac-infra` pilot could not create a worktree: Git reported missing object files for `.seeds/plans.jsonl` and `.seeds/templates.jsonl`. The temporary branch created by the failed attempt was deleted; `main` is clean and no checkout path was created. Treat this repository as a Git-integrity exception until repaired.

## Rollout steps
1. **Reconcile targets.** Map each active GitHub repo to its actual default branch, canonical Git dir, existing default worktrees, `.envrc`/`devenv.nix` presence, and dirty state. Ignore external origins and the archived repo. Leave missing/outside registrations untouched.
2. **Build and test Home base.** Copy the existing remote-pinned shared Devenv configuration into Home without changing the originals; split a reusable `devenv.base.nix` module for packages/config that can be merged by child projects. Add Home `.envrc` using Devenv. Validate the Home shell and an absolute-path module import in a pilot repo before mass edits. Do not install host-global packages or modify shell startup files.
3. **Preserve dirty default work.** For each of the 60 dirty-default repos, record HEAD/branch/status and worktree registrations. Create a branch-specific preservation checkout and retain a `git stash -u` backup until status/content verification passes; never reset or drop the stash. For linked worktrees, use Git worktree commands only after collision checks. For primary worktrees, leave the primary directory in place; do not attempt filesystem relocation. Create the clean default checkout alongside it. For the nine repos without a default checkout and five active remote-only repos, create a clean checkout at `<owner>/<repo>/<default-branch>/` after validating remote/default branch. Do not create a checkout for the archived repo.
4. **Integrate each active repo.** In a separate local branch/worktree based on its clean default checkout, import the Home base module into the existing Devenv module while preserving repo-specific options. Where no `devenv.nix` exists, add a minimal one only if no conflicting environment contract exists. Preserve existing `.envrc`; add `use devenv` only when safe and do not overwrite custom `use flake` or other activation logic. If a repo cannot compose without replacing its existing environment, record it as an exception rather than guessing.
5. **Verify and commit locally.** Per repo, check the branch and status, evaluate/activate Devenv, run the repository's documented fast gate, and confirm the shared packages are present. Commit only task-owned environment changes on the migration branch; do not push. Update repo-set checkout notes for created clean defaults and preservation worktrees.
6. **Final audit.** Reconcile all 147 active repos against GitHub; confirm clean default checkouts, preserved dirty status/stashes, unchanged missing registrations, no secret contents in diffs, no pushes, and clean Home status.

## Verification commands
- Home: `devenv shell -- git --version`, `devenv shell -- direnv --version` (if included), and a Devenv evaluation of the shared module.
- Pilot/each repo: `devenv shell -- <repo-safe smoke command>`; run the repo's documented `devenv test` or local fast gate when configured.
- Git preservation: compare pre/post branch, HEAD, porcelain status counts, tracked diff hash, untracked path set, and `git worktree list --porcelain`; keep the stash until verified.
- Final: `git -C /workspace/home status --short --branch`; enumerate owner repos/worktrees again; verify no remote was added and no push occurred.

## Rollback
- Home changes are isolated in the local Home repo; revert only the Home rollout commit if the pilot fails.
- Repository integrations stay on local migration branches. Do not reset user branches. Remove only migration-owned worktrees after verifying they contain no pre-existing data; retain preservation branches/stashes and all original checkouts.
- If module import or `.envrc` composition fails, stop that repo, restore only the integration edits, and keep the clean/default and preservation checkouts intact.

## Open validation points
- Prove absolute Home-module imports work under the actual Devenv/flake mode before applying repo-wide.
- Determine `direnv` installation/activation availability without modifying global shell configuration.
- Classify repos that currently use non-Devenv `use flake` or custom `.envrc` flows before adapting them.

### For Executor
Read order:
`AGENTS.md`, this plan, `/workspace/devenv.nix`, `/workspace/devenv.yaml`, then each pilot repo's `AGENTS.md` and environment files.

Assumed working state:
Home baseline commit `8bc84f3` is clean; `/workspace` and every child repo may contain pre-existing user work.

Owned files:
Home Devenv/direnv config and plan; only explicitly inventoried migration worktrees/config files in active owner repositories. Never edit `/workspace` source environment files.

Verification commands:
Use the Home/repo Devenv commands above; run `git status --short --branch` before and after each repo; keep all changes local and do not push.
