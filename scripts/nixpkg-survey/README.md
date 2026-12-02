# nixpkg survey scripts

Read-only survey of the `RogerNavelsaker/nixpkg-*` fleet and local checkouts. Writes only to `$SURVEY_DIR` (default `~/.cache/survey`); makes no pushes, deletes, or prunes.

## run.sh
- Purpose: regenerate `repos.tsv` from `gh repo list`, then record per active repo the latest main CI run, latest "Sync Upstream" run, and open PR count (gh GET only).
- Output: `$SURVEY_DIR/repos.tsv` and `$SURVEY_DIR/fleet.txt` (`repo|main:<conclusion>|sync:<conclusion>|prs:<n>`).
- Runtime: about 2.5 min for 62 active repos (about 3 gh calls each, measured 2026-12-02).

## refresh-check.sh
- Purpose: per active repo, report latest Sync Upstream result, age of locked `nixpkgs` and `bun2nix` inputs, main CI, and last flake.lock refresh commit (gh api GET only).
- Output: pipe-delimited table on stdout, e.g. `refresh-check.sh > "$SURVEY_DIR/refresh.txt"`; needs `repos.tsv` from `run.sh` first.
- Runtime: about 3 min for 62 active repos (about 4 gh calls each, measured 2026-12-02).

## local-state.sh
- Purpose: per `$NIXPKG_ROOT/nixpkg*/main` checkout (default `/workspace/RogerNavelsaker`), report branch, behind/ahead of origin/main, dirty count, local branches, extra worktrees, and stale remote refs (`git fetch` only).
- Output: one pipe-delimited line per repo on stdout, e.g. `local-state.sh > "$SURVEY_DIR/local-state.txt"`.
- Runtime: about 35 s for 80 checkouts (dominated by `git fetch` over the network; measured 2026-12-02).
