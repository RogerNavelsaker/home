#!/usr/bin/env bash
# Run `devenv update` in a throwaway worktree, then commit, push, and open a PR.
set -euo pipefail

usage() {
  printf 'usage: %s [--repo <path>] [--dry-run]\n' "$(basename "$0")" >&2
  exit 2
}

repo=""
dry_run=0
while [ $# -gt 0 ]; do
  case "$1" in
    --repo)
      [ $# -ge 2 ] || usage
      repo="$2"
      shift 2
      ;;
    --dry-run)
      dry_run=1
      shift
      ;;
    *) usage ;;
  esac
done

die() {
  printf 'error: %s\n' "$*" >&2
  exit 1
}

command -v gh >/dev/null || die "gh not on PATH"
command -v devenv >/dev/null || die "devenv not on PATH"
command -v jq >/dev/null || die "jq not on PATH"

if [ -n "$repo" ]; then
  top=$(git -C "$repo" rev-parse --show-toplevel)
else
  top=$(git rev-parse --show-toplevel)
fi
git -C "$top" ls-files --error-unmatch devenv.lock >/dev/null 2>&1 || die "devenv.lock not tracked in $top"

git -C "$top" fetch -q origin
default=$(git -C "$top" symbolic-ref refs/remotes/origin/HEAD)
default=${default#refs/remotes/origin/}

stamp=$(date -u +%Y%m%d-%H%M%S)
branch="RogerNavelsaker/devenv-update-$stamp"
wt="$(dirname "$top")/devenv-update-$stamp"

git -C "$top" worktree add -q -b "$branch" "$wt" "origin/$default"

body=$(mktemp)
log=$(mktemp)
old=""
cleanup_wt() {
  git -C "$top" worktree remove --force "$wt"
  git -C "$top" branch -q -D "$branch"
}
on_exit() {
  status=$?
  rm -f "$body" "$old"
  [ "$status" -eq 0 ] && rm -f "$log"
  return 0
}
trap on_exit EXIT

fail_with_log() {
  printf '%s; worktree kept at %s\n' "$1" "$wt" >&2
  printf 'log kept at %s (last 30 lines):\n' "$log" >&2
  tail -n 30 "$log" >&2
  exit 1
}

cd "$wt"
if ! devenv update >"$log" 2>&1; then
  fail_with_log "devenv update failed"
fi

if git diff --quiet -- devenv.lock; then
  printf 'already current\n'
  cd "$top"
  cleanup_wt
  exit 0
fi

if [ -e devenv.nix ] || [ -e devenv.yaml ]; then
  if ! flock "$HOME/.cache/nix-build.lock" devenv info >>"$log" 2>&1; then
    fail_with_log "eval check failed"
  fi
fi

old=$(mktemp)
git show HEAD:devenv.lock >"$old"
if ! jq -r -n --slurpfile o "$old" --slurpfile n devenv.lock '
  def locks(f): f.nodes | to_entries
    | map(select(.value.locked.rev != null))
    | map({key: .key, value: .value.locked}) | from_entries;
  (locks($o[0])) as $a | (locks($n[0])) as $b
  | $b | to_entries[]
  | select(($a[.key].rev // "") != .value.rev)
  | "- \(.value.owner // .value.type // .key)/\(.value.repo // .key): \(($a[.key].rev // "none")[0:7]) to \(.value.rev[0:7])"
' >"$body"; then
  printf 'jq body step failed; worktree kept at %s\n' "$wt" >&2
  exit 1
fi

if [ "$dry_run" -eq 1 ]; then
  cat "$body"
  git diff --stat -- devenv.lock
  cd "$top"
  cleanup_wt
  exit 0
fi

git add devenv.lock
git commit -m "chore(devenv): update inputs"
if ! git push -q -u origin "$branch:$branch"; then
  printf 'push failed; worktree kept at %s\n' "$wt" >&2
  exit 1
fi
if ! url=$(gh pr create --base "$default" --head "$branch" --title "chore(devenv): update inputs" --body-file "$body"); then
  printf 'PR creation failed; worktree kept at %s\n' "$wt" >&2
  exit 1
fi
printf '%s\n' "$url"
cd "$top"
cleanup_wt
