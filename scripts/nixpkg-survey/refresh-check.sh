#!/usr/bin/env bash
# Read-only (gh api GET only): per active nixpkg-* repo, latest Sync Upstream result, age of the root flake's
# nixpkgs/bun2nix inputs, main CI, last "chore: refresh flake.lock" commit, and the lock node each input resolved to.
# Inputs are resolved through .nodes[.root].inputs (resolve-input.jq), not by node name: a lock may name the root's
# nixpkgs "nixpkgs_2". Needs repos.tsv from run.sh in $SURVEY_DIR (default ~/.cache/survey).
# Prints a pipe-delimited table to stdout; "-" means the root has no such input or no lastModified.
here=$(cd "$(dirname "$0")" && pwd)
dir=${SURVEY_DIR:-$HOME/.cache/survey}
mkdir -p "$dir" && cd "$dir" || exit 1
[ -e repos.tsv ] || { echo "refresh-check.sh: $dir/repos.tsv missing; run run.sh first" >&2; exit 1; }

now=$(date +%s)
echo "repo|sync|nixpkgs_age_h|bun2nix_age_h|main_ci|last_refresh_commit|nixpkgs_node|bun2nix_node"
while IFS=$'\t' read -r r archived _; do
  [ "$archived" = false ] || continue
  s=$(gh run list -R "RogerNavelsaker/$r" -w "Sync Upstream" -L1 --json conclusion,createdAt -q '.[0]|"\(.conclusion)@\(.createdAt[5:16])"' 2>/dev/null)
  m=$(gh run list -R "RogerNavelsaker/$r" -b main -L1 --json conclusion -q '.[0].conclusion' 2>/dev/null)
  lock=$(gh api "repos/RogerNavelsaker/$r/contents/flake.lock" --jq .content 2>/dev/null | base64 -d 2>/dev/null)
  # Prints "<node>\t<lastModified>"; "-\t-" when the root has no such input or the lock is unreadable.
  age() { [ -n "$lock" ] && echo "$lock" | jq -r --arg n "$1" -f "$here/resolve-input.jq" 2>/dev/null || printf -- '-\t-\n'; }
  IFS=$'\t' read -r np_node np < <(age nixpkgs)
  IFS=$'\t' read -r bn_node bn < <(age bun2nix)
  nph=$([ "$np" != - ] && echo $(( (now-np)/3600 )) || echo -)
  bnh=$([ "$bn" != - ] && echo $(( (now-bn)/3600 )) || echo -)
  rc=$(gh api "repos/RogerNavelsaker/$r/commits?per_page=30" --jq '[.[]|select(.commit.message|startswith("chore: refresh flake.lock"))][0].commit.committer.date // "-"' 2>/dev/null)
  echo "$r|${s:--}|$nph|$bnh|$m|$rc|$np_node|$bn_node"
done < repos.tsv
