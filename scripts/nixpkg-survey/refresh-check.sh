#!/usr/bin/env bash
# Read-only (gh api GET only): per active nixpkg-* repo, latest Sync Upstream result, age of locked nixpkgs/bun2nix,
# main CI, and last "chore: refresh flake.lock" commit. Needs repos.tsv from run.sh in $SURVEY_DIR (default ~/.cache/survey).
# Prints a pipe-delimited table to stdout.
dir=${SURVEY_DIR:-$HOME/.cache/survey}
mkdir -p "$dir" && cd "$dir" || exit 1
[ -e repos.tsv ] || { echo "refresh-check.sh: $dir/repos.tsv missing; run run.sh first" >&2; exit 1; }

now=$(date +%s)
echo "repo|sync|nixpkgs_age_h|bun2nix_age_h|main_ci|last_refresh_commit"
while IFS=$'\t' read -r r archived _; do
  [ "$archived" = false ] || continue
  s=$(gh run list -R "RogerNavelsaker/$r" -w "Sync Upstream" -L1 --json conclusion,createdAt -q '.[0]|"\(.conclusion)@\(.createdAt[5:16])"' 2>/dev/null)
  m=$(gh run list -R "RogerNavelsaker/$r" -b main -L1 --json conclusion -q '.[0].conclusion' 2>/dev/null)
  lock=$(gh api "repos/RogerNavelsaker/$r/contents/flake.lock" --jq .content 2>/dev/null | base64 -d 2>/dev/null)
  age() { echo "$lock" | jq -r --arg n "$1" '.nodes[$n].locked.lastModified // empty' 2>/dev/null; }
  np=$(age nixpkgs)
  bn=$(age bun2nix)
  nph=$([ -n "$np" ] && echo $(( (now-np)/3600 )) || echo -)
  bnh=$([ -n "$bn" ] && echo $(( (now-bn)/3600 )) || echo -)
  rc=$(gh api "repos/RogerNavelsaker/$r/commits?per_page=30" --jq '[.[]|select(.commit.message|startswith("chore: refresh flake.lock"))][0].commit.committer.date // "-"' 2>/dev/null)
  echo "$r|${s:--}|$nph|$bnh|$m|$rc"
done < repos.tsv
