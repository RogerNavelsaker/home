# Scripts

- `devenv-update-pr.sh [--repo <path>] [--dry-run]`: run `devenv update` in a throwaway git worktree, commit `devenv.lock`, push, open a PR, then remove the worktree and branch. `--dry-run` prints the PR body and diff stat, pushes nothing.
