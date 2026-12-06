# Scripts

- `devenv-update-pr [--repo <path>] [--dry-run]`: run `devenv update` in a throwaway git worktree, commit `devenv.lock`, push, open a PR, then remove the worktree and branch. `--dry-run` prints the PR body and diff stat, pushes nothing. Default target is the cwd repo.
  - Available in the home devenv shell only (`devenv shell`). From other repos, call `/workspace/home/main/scripts/devenv-update-pr.sh` by full path or pass `--repo`.
