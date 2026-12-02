# nixpkg survey scripts

Read-only survey of the `RogerNavelsaker/nixpkg-*` fleet and local checkouts. Writes only to `$SURVEY_DIR` (default `~/.cache/survey`); makes no pushes, deletes, or prunes.

## run.sh
- Purpose: regenerate `repos.tsv` from `gh repo list`, then record per active repo the latest main CI run, latest "Sync Upstream" run, and open PR count (gh GET only).
- Output: `$SURVEY_DIR/repos.tsv` and `$SURVEY_DIR/fleet.txt` (`repo|main:<conclusion>|sync:<conclusion>|prs:<n>`).
- Runtime: about 2.5 min for 62 active repos (about 3 gh calls each, measured 2026-12-02).

## refresh-check.sh
- Purpose: per active repo, report latest Sync Upstream result, age of the root flake's `nixpkgs` and `bun2nix` inputs, main CI, and last flake.lock refresh commit (gh api GET only).
- Input resolution: each input is looked up as `.nodes[.root].inputs[<name>]` and followed to its lock node (string, or follows-array walked from root) via `resolve-input.jq`. Lock node names are not input names: a lock can name the root's `nixpkgs` `nixpkgs_2` while node `nixpkgs` is a nested input of another flake.
- Columns: `repo|sync|nixpkgs_age_h|bun2nix_age_h|main_ci|last_refresh_commit|nixpkgs_node|bun2nix_node`. The last two columns are the resolved lock node names for audit; `-` in an age or node column means the root has no such input (or the node has no `locked.lastModified`).
- Output: pipe-delimited table on stdout, e.g. `refresh-check.sh > "$SURVEY_DIR/refresh.txt"`; needs `repos.tsv` from `run.sh` first.
- Unit check (offline, no gh): `test-resolve-input.sh` runs `resolve-input.jq` against an inline fixture (root `nixpkgs_2`, decoy `nixpkgs` node, follows-array, missing input).
- Runtime: about 3 min for 62 active repos (about 4 gh calls each, measured 2026-12-02).

## local-state.sh
- Purpose: per `$NIXPKG_ROOT/nixpkg*/main` checkout (default `/workspace/RogerNavelsaker`), report branch, behind/ahead of origin/main, dirty count, local branches, extra worktrees, and stale remote refs (`git fetch` only).
- Output: one pipe-delimited line per repo on stdout, e.g. `local-state.sh > "$SURVEY_DIR/local-state.txt"`.
- Runtime: about 35 s for 80 checkouts (dominated by `git fetch` over the network; measured 2026-12-02).
