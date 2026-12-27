# Workspace standardization handoff (2026-12-01)

Goal: every repo = bare container `/workspace/<owner>/<repo>/.git` + linked `main` worktree, origin has only default branch, local in sync, direnv/devenv importing `/workspace/common/main/devenv.nix`.

## State (audit 2026-12-01; raw: ~/.cache/audit-{main,senshac,nixpkg}.txt)
- Non-nixpkg, non-senshac: 54 repos, 49 fully clean. `second-brain` default is now `main` (was `trunk`; GitHub branch renamed, Orca entry re-imported, old trunk entry deleted). `trellis` merged to main, re-archived on GitHub (read-only).
- Home and `common` are normal checkouts (not bare) by design.
- senshac-* (tab 577610ad): 5/7 clean. `senshac-content` (11 local branches, main 1 behind) and `senshac-web` (9 local branches, 1 open PR, main 1 behind) = other tab's active work.
- nixpkg*/nixpkgs (tab 70be6a9d): 65/66 bare; `nixpkgs` not bare. 23/66 clean. 21 mains behind origin (1-3 commits; nixpkgs 62 behind). 28 repos keep origin branches (warren/*, dependabot/*). Local branches in aweb, beeper-desktop-cli, cloudflare-cli, headroom, sapling, terrarium, warren.
- Relays sent: `~/.cache/relay-nixpkg-tab.md` (cleanup policy), `~/.cache/relay-nixpkg-convert.md` + `~/.cache/convert-bare.sh` (bare conversion, pilot first).

## Open items
1. `wip/*` branches (local + origin, no PRs, none merged):
   - nix-config: `wip/feat/bcachefs-ephemeral-root-qemu-prototype`, `wip/feat/miniserver-install-readiness` -> third agent (nix-* owner) handles.
   - nix-keys: `wip/main-drift` -> same agent. PUBLIC repo; adds ~15 GPG-encrypted host keys; decide whether it stays on origin.
   - graft `wip/main-drift`, tailnet-gateway `wip/main-drift`, pi-cot `wip/feat/cot-learn` + `feat/cot-slash-settings` -> unassigned.
2. Home: local branches `chore/bonsai-memory-experiment` (also on origin, no PR), `RogerNavelsaker/methods-touch-toggle` (not mine). Uncommitted: `repo-sets/RogerNavelsaker/agent-tools.md` (second-brain default `main`).
3. `docs/plans/all-owner-environments-integrated.md` still says `trunk` for second-brain (history table, left).
4. Obsidian vault for second-brain: re-open from `second-brain/main`.

## Backups (all verified bundles)
- `~/.cache/deleted-branch-bundles/`: pruned origin branches (`*-origin-prune-2026-11-27.bundle`, `nix-config-origin-*`), `second-brain-pre-rename-2026-11-27.bundle`, `trellis-branches-2026-11-27.bundle`, `*rootclone*` bundles, `nix-keys-wip-main-drift-prerebase.bundle`, `openai-oauth-fix-oci-local-only.bundle`, `openai-oauth-fork-maintenance-doc.tgz`.
- Prune log: `~/.cache/prune-origin-2026-11-27.tsv`, `~/.cache/nix-config-deleted-remote-branches.txt`.
- `/workspace/.archive/RogerNavelsaker/`: only `toolflow-mcp-preserve` (ignored secrets file) and `_e2e_tests` remain.
- Old trellis origin branches and pruned warren/* PRs were closed by deletion.

## Gotchas
- Never bare `orca`; use `orca-ide`. `tr` on this host is the Terrarium CLI: use bash parameter expansion.
- zsh does not word-split unquoted vars: loop with `while read`.
- Container dir owned by sub-uid breaks git ("dubious ownership"): `podman unshare chown 0:0 <dir>`. Root-owned node_modules: `podman unshare rm -rf`.
- Orca cannot change a repo path in place: `orca-ide repo add --path`, then `orca-ide project setup-update --display-name/--worktree-base-path`, then `project setup-delete --force` for the old entry.
- Protected main (NacoSolutions): PR + `gh pr merge N --auto --squash`.
- Worker model: `claude-haiku-5-5`; fail-fast specs (bundle + verify before any delete).
- No force push; no `git worktree prune` without approval.
