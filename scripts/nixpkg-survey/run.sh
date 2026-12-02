#!/usr/bin/env bash
# Read-only (gh GET only): regenerates repos.tsv from the RogerNavelsaker repo list, then writes fleet.txt
# with per active nixpkg-* repo: latest main CI run, latest "Sync Upstream" run, and open PR count.
# Outputs go to $SURVEY_DIR (default ~/.cache/survey).
set -uo pipefail

dir=${SURVEY_DIR:-$HOME/.cache/survey}
mkdir -p "$dir" && cd "$dir" || exit 1

gh repo list RogerNavelsaker --limit 300 --json name,isArchived,defaultBranchRef \
  -q '.[] | select(.name | startswith("nixpkg-")) | [.name, (.isArchived | tostring), (.defaultBranchRef.name // "main")] | @tsv' \
  > repos.tsv || { echo "run.sh: gh repo list failed; repos.tsv not updated" >&2; exit 1; }

while IFS=$'\t' read -r r archived _; do
  [ "$archived" = false ] || continue
  m=$(gh run list -R "RogerNavelsaker/$r" -b main -L1 --json conclusion,createdAt -q '.[0]|"\(.conclusion)|\(.createdAt[:10])"' 2>/dev/null)
  s=$(gh run list -R "RogerNavelsaker/$r" -w "Sync Upstream" -L1 --json conclusion,createdAt -q '.[0]|"\(.conclusion)|\(.createdAt[:10])"' 2>/dev/null)
  p=$(gh pr list -R "RogerNavelsaker/$r" --json number -q length 2>/dev/null)
  echo "$r|main:$m|sync:$s|prs:$p"
done < repos.tsv > fleet.txt
