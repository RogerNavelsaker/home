# Worktree layout plans: senshac-* and openai-oauth

Scope: bring the remaining non-canonical worktrees to `/workspace/<owner>/<repo>/<branch>/`
(slashes in branch names become nested directories). Read-only inventory taken 2026-11-26.
Nothing in this document has been executed.

Global rules for both plans:

- Use `git worktree move` and `git worktree repair` only. No raw `mv` of a registered worktree, no `git worktree prune`, no branch deletion, no `git clean`, no `git reset --hard`, no stash, no push.
- Run every command from a worktree that stays in place (`<repo>/main`); never from a directory being moved.
- Per worktree: record `git status --porcelain=v1 --ignored`, `rev-parse HEAD`, and upstream state into `~/.cache/layout-<repo>-before.txt` before moving; compare after.
- Dirty files stay with their worktree (they move with it). Record the file names, never print contents.
- `senshac-web/main` and `senshac-content/main` are deployed live. Do not touch, move, switch, or run installs in either `main`. Their `git worktree move` targets are other worktrees only.
- One writer per repo; verify each repo from the coordinator with `git worktree list` before the next.

## Plan A: senshac-*

Container shape: each `senshac-*` container is a bare repository (`.git/` directory at the container root, `git rev-parse --is-bare-repository` = true) whose worktrees are all linked. That makes every worktree movable with `git worktree move`.

### A0. Already canonical (no action)

`senshac-web` (main only), `senshac-infra` (main, chore/layered-devenv-dx), `senshac-media-runner` (main, chore/layered-dev-env-stack, chore/layered-devenv-dx), `senshac-coming-soon` (main), and in `senshac-content`: `main`, `chore/layered-dev-env-stack`, `chore/layered-devenv-dx`, `fix/design-page-chrome-contrast`, `fix/home-hero-header-contrast`, `fix/home-pdf-block-order`. `senshac-workspace`: `main`, `chore/layered-devenv-dx`. `senshac-runner`: `main`, `chore/layered-devenv-dx`.

### A1. Move to canonical path (git worktree move)

| Repo | From | To | State |
|---|---|---|---|
| senshac-content | `.git.design-reference-intake` | `design/reference-intake` | dirty: `.seeds/issues.jsonl` |
| senshac-content | `.git.feat-homepage-content-flow` | `feat/homepage-content-flow` | clean |
| senshac-content | `.git.fix-homepage-fidelity-followup` | `fix/homepage-fidelity-followup` | dirty: `.seeds/issues.jsonl` |
| senshac-content | `.git.fix-homepage-highlight-fill-spelling` | `fix/homepage-highlight-fill-spelling` | dirty: `pages/{ca,en,es}/home.json`, `tests/web4_home_method.test.mjs`; upstream is `origin/main` (likely mis-set) |
| senshac-runner | `wip-preserve-runner-lockfile-update` | `wip/preserve-runner-lockfile-update` | dirty: `devenv.lock`; no upstream, contained in 4 remote refs |
| senshac-workspace | `.git.design-reference-intake` | `design/reference-intake` | dirty: `.seeds/issues.jsonl`, `docs/container-topology.md`; no upstream |
| senshac-workspace | `.git.docs-homepage-fidelity-followup` | `docs/homepage-fidelity-followup` | dirty: `.seeds/issues.jsonl` |
| senshac-workspace | `.git.fix-home-pdf-block-order-coordination` | `fix/home-pdf-block-order-coordination` | clean |
| senshac-workspace | `docs-clarify-cloudflare-scopes` | `docs/clarify-cloudflare-scopes` | clean |
| senshac-workspace | `docs-record-cloudflare-access-validation` | `docs/record-cloudflare-access-validation` | clean |
| senshac-workspace | `docs-record-wrangler-auth-recovery` | `docs/record-wrangler-auth-recovery` | clean |
| senshac-workspace | `docs-refresh-cutover-after-admin-fix` | `docs/refresh-cutover-after-admin-fix` | clean |
| senshac-workspace | `docs-status-after-gatewatch-3466-2026-10-09` | `docs/status-after-gatewatch-3466-2026-10-09` | clean |
| senshac-workspace | `docs-status-after-tastewatch-7174-2026-10-09` | `docs/status-after-tastewatch-7174-2026-10-09` | clean |
| senshac-workspace | `docs-status-after-web-constitution-2026-10-09` | `docs/status-after-web-constitution-2026-10-09` | clean |
| senshac-workspace | `docs-verify-pages-config-cutover` | `docs/verify-pages-config-cutover` | clean; 1 local-only commit `8c9ce8b`, no remote contains it |
| senshac-workspace | `wip-pre-main-cleanup-20261008` | `wip/pre-main-cleanup-20261008` | clean; 3 local-only commits (tip `48ffed3`), no remote contains it |

Procedure per row, from `<repo>/main`: record evidence, `git worktree move <from> <to>` (create the parent directory first with `mkdir -p`), then `git worktree list` and `git -C <to> status -sb` and compare the dirty-file list with the evidence. Row order within a repo: clean rows first, dirty rows after.

Two local-only worktrees (`docs/verify-pages-config-cutover`, `wip/pre-main-cleanup-20261008`) hold commits that exist nowhere else. Move them with the same procedure, and before moving create no new refs; consider (user decision) pushing them or tagging `preserve/...` later. Pushing is out of scope here.

### A2. Stale registrations (decision needed)

`senshac-content` registers three `/tmp/senshac-content-*` worktrees and `senshac-workspace` registers one `/tmp/senshac-workspace-coord-tina-typography-controls`. `/tmp` is tmpfs and the directories are gone; Git marks them `prunable`.

- Branch tips are safe: `feat/tina-typography-preset` and `fix/home-instagram-limit` exist on origin; `coord/tina-typography-controls` is contained in `origin/main`; the detached `5254074` is already merged (PR #70, contained in `chore/layered-dev-env-stack`).
- Unrecoverable: any uncommitted edits that lived only in those `/tmp` directories.
- Action requires approval: `git worktree prune` (run per repo, after the A1 moves) removes only these four registrations. Held until you approve.

### A3. Orca registrations

`senshac-*` Orca entries still register paths under `.../chore/layered-devenv-dx` (one, `senshac-web`, points at a path that no longer exists) and now carry `worktreeBasePath` = repo container (done 2026-11-26). After A1, re-check `orca project setups` and `orca repo list`; a registered path that no longer exists is an Orca metadata fix via `orca project setup-update --path`, not a Git change.

### A4. Verification

For each repo: `git worktree list` shows only canonical paths plus (until approval) the stale `/tmp` rows; `ls -A <container>` shows only `.git`, `main`, and branch-prefix directories (`chore`, `design`, `docs`, `feat`, `fix`, `wip`); dirty-file lists match the evidence files; `main` of `senshac-web` and `senshac-content` has an unchanged `git rev-parse HEAD`, `git status`, and mtime on its tree.

## Plan B: openai-oauth

Container shape (unusual): `/workspace/RogerNavelsaker/openai-oauth` is not itself a repository. The primary repository store lives inside the worktree directory `fix/oci-deps-hash-after-atomic-persistence/.git/`; every other worktree, including `main`, is linked (`git -C main rev-parse --git-dir` returns `.../fix/oci-deps-hash-after-atomic-persistence/.git/worktrees/main`).

Consequence: the primary directory cannot be moved with `git worktree move`. This is why it already sits at a canonical path (`openai-oauth/fix/oci-deps-hash-after-atomic-persistence`). Leave it there. If you later want `main` to hold the primary store, that is a separate, larger conversion (copy-then-switch) with its own plan.

### B0. Already canonical

`fix/oci-deps-hash-after-atomic-persistence` (primary), `chore/all-dependency-bumps`, `chore/home-env-stack`, `feat/oauth-ui-auth-metadata`, `main`.

### B1. Five worktrees with stale registrations

Git registers these at `/home/rona/workspace/RogerNavelsaker/openai-oauth-*` (directory no longer exists, marked `prunable`). The real directories now sit loose in `/workspace/RogerNavelsaker/openai-oauth-*` with sizes 17M, 3.5M, 909M, 895M, 919M. Each has a `.git` file still pointing at the old `/home/rona/workspace/.../openai-oauth/.git/worktrees/<name>` path, so `git status` fails inside them today. Content is intact (they hold the project files); their branch tips are all contained in remote refs, so no commits are at risk.

| Loose directory (now) | Branch | Target |
|---|---|---|
| `/workspace/RogerNavelsaker/openai-oauth-device-code` | `feat/device-code-login-startup` | `openai-oauth/feat/device-code-login-startup` |
| `/workspace/RogerNavelsaker/openai-oauth-expiry-image-hash` | `fix/expiry-image-bun-hash` | `openai-oauth/fix/expiry-image-bun-hash` |
| `/workspace/RogerNavelsaker/openai-oauth-expiry-refresh` | `fix/expiry-based-refresh` | `openai-oauth/fix/expiry-based-refresh` |
| `/workspace/RogerNavelsaker/openai-oauth-refresh-diagnostics` | `fix/refresh-diagnostic-detail` | `openai-oauth/fix/refresh-diagnostic-detail` |
| `/workspace/RogerNavelsaker/openai-oauth-verbose-refresh-diagnostics` | `chore/upstream-sdk-dependency-bumps` | `openai-oauth/chore/upstream-sdk-dependency-bumps` |

Procedure (all from `openai-oauth/main`, which stays in place):

1. Evidence: `git worktree list --porcelain`; for each loose directory `ls -A | wc -l` and `du -sh`; save `~/.cache/layout-openai-oauth-before.txt`. Dirty state cannot be read until step 2; the files are intact on disk meanwhile.
2. Repair, not prune: `git worktree repair /workspace/RogerNavelsaker/openai-oauth-<name>` for each of the five (run once with all five paths). This rewrites the registration and the `.git` file to the actual location. Confirm `git -C <dir> status -sb` now works and the branch matches the table, and record dirty files.
3. Move: `mkdir -p openai-oauth/feat openai-oauth/fix openai-oauth/chore`; `git worktree move <loose dir> <target>` for each row.
4. Verify: `git worktree list` shows no `prunable` rows and only canonical paths; dirty-file lists match step 2; `ls /workspace/RogerNavelsaker | grep openai-oauth-` is empty.

Optional follow-up needing approval: nothing else. The repair step removes the need for any `git worktree prune`.

## Execution

Worker dispatch (one worker per repo; senshac-content and senshac-workspace and senshac-runner are separate workers, openai-oauth is a fourth). Each worker spec carries the global rules above, the repo's table, and its verification list. Group order: openai-oauth and senshac-runner first (smallest), then senshac-workspace, then senshac-content last (touches the live repo's container). Start only after the user approves this plan.

## Open decisions

1. Approve `git worktree prune` for the four stale `/tmp` registrations after A1 (A2).
2. Whether to push or tag the two local-only senshac-workspace branches (`docs/verify-pages-config-cutover`, `wip/pre-main-cleanup-20261008`) before moving them.
3. Whether to leave openai-oauth's primary store inside `fix/oci-deps-hash-after-atomic-persistence` (recommended) or plan a conversion.
