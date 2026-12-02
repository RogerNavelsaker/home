#!/usr/bin/env bash
# Read-only (git fetch only; no prune, no deletes): local checkout state of every nixpkg* repo under
# $NIXPKG_ROOT (default /workspace/RogerNavelsaker), reading each <repo>/main checkout.
# Prints one pipe-delimited line per repo to stdout.
root=${NIXPKG_ROOT:-/workspace/RogerNavelsaker}
cd "$root" || exit 1
for d in nixpkg*/; do
  r=${d%/}; m=$r/main
  [ -e "$m/.git" ] || { echo "$r|NO_MAIN"; continue; }
  git -C "$m" fetch -q origin 2>/dev/null
  b=$(git -C "$m" rev-parse --abbrev-ref HEAD)
  ab=$(git -C "$m" rev-list --left-right --count origin/main...main 2>/dev/null | /usr/bin/tr '\t' ' ')
  dirty=$(git -C "$m" status --porcelain | wc -l)
  br=$(git -C "$m" for-each-ref refs/heads --format='%(refname:short)' | grep -vx main | /usr/bin/tr '\n' ',')
  wt=$(git -C "$m" worktree list --porcelain | grep '^worktree ' | grep -v "/$m\$" | sed 's/^worktree //' | /usr/bin/tr '\n' ',')
  rb=$(git -C "$m" for-each-ref refs/remotes/origin --format='%(refname:short)' | grep -v 'origin/main$\|origin/HEAD$\|^origin$' | /usr/bin/tr '\n' ',')
  echo "$r|$b|behind_ahead=$ab|dirty=$dirty|local=$br|extra_wt=$wt|stale_remote_refs=$rb"
done
