#!/usr/bin/env bash
# Read-only (gh api GET only): per active nixpkg-* repo, latest Sync Upstream result, age of the root flake's
# nixpkgs/bun2nix inputs, main CI, last "chore: refresh flake.lock" commit, the lock node each input resolved to,
# and whether each locked rev equals the current upstream HEAD of that input's original ref.
# Inputs are resolved through .nodes[.root].inputs (resolve-input.jq), not by node name: a lock may name the root's
# nixpkgs "nixpkgs_2". Needs repos.tsv from run.sh in $SURVEY_DIR (default ~/.cache/survey).
# Prints a pipe-delimited table to stdout; "-" means the root has no such input or no lastModified.
# *_behind: 0 = locked rev is upstream HEAD of the original ref, 1 = behind, - = no such input, ? = cannot check
# (non-github original, unreadable lock, or gh lookup failed). Upstream HEADs are fetched once per owner/repo/ref.
here=$(cd "$(dirname "$0")" && pwd)
dir=${SURVEY_DIR:-$HOME/.cache/survey}
mkdir -p "$dir" && cd "$dir" || exit 1
[ -e repos.tsv ] || { echo "refresh-check.sh: $dir/repos.tsv missing; run run.sh first" >&2; exit 1; }

declare -A upstream_head=()  # "owner/repo/ref" -> commit sha, or "" when the lookup failed
RESULT=""

# Sets RESULT to 0/1/-/? (see header). Runs in the main shell so the upstream_head cache persists.
behind_of() { # $1 lock node, $2 locked rev, $3 original owner, $4 original repo, $5 original ref
  local key sha
  if [ "$1" = - ]; then RESULT=-; return; fi
  if [ "$2" = - ] || [ "$3" = - ] || [ "$4" = - ]; then RESULT='?'; return; fi
  key="$3/$4/$5"
  if [ -z "${upstream_head[$key]+x}" ]; then
    sha=$(gh api "repos/$3/$4/commits/$5" --jq .sha 2>/dev/null)
    upstream_head[$key]=$sha
  fi
  sha=${upstream_head[$key]}
  if [ -z "$sha" ]; then RESULT='?'
  elif [ "$2" = "$sha" ]; then RESULT=0
  else RESULT=1
  fi
}

now=$(date +%s)
echo "repo|sync|nixpkgs_age_h|bun2nix_age_h|main_ci|last_refresh_commit|nixpkgs_node|bun2nix_node|nixpkgs_behind|bun2nix_behind"
while IFS=$'\t' read -r r archived _; do
  [ "$archived" = false ] || continue
  s=$(gh run list -R "RogerNavelsaker/$r" -w "Sync Upstream" -L1 --json conclusion,createdAt -q '.[0]|"\(.conclusion)@\(.createdAt[5:16])"' 2>/dev/null)
  m=$(gh run list -R "RogerNavelsaker/$r" -b main -L1 --json conclusion -q '.[0].conclusion' 2>/dev/null)
  lock=$(gh api "repos/RogerNavelsaker/$r/contents/flake.lock" --jq .content 2>/dev/null | base64 -d 2>/dev/null)
  # Prints "<node>\t<lastModified>\t<rev>\t<owner>\t<repo>\t<ref>"; "-" fields when the root has no such input or the lock is unreadable.
  age() { [ -n "$lock" ] && echo "$lock" | jq -r --arg n "$1" -f "$here/resolve-input.jq" 2>/dev/null || printf -- '-\t-\t-\t-\t-\t-\n'; }
  IFS=$'\t' read -r np_node np np_rev np_owner np_repo np_ref < <(age nixpkgs)
  IFS=$'\t' read -r bn_node bn bn_rev bn_owner bn_repo bn_ref < <(age bun2nix)
  nph=$([ "$np" != - ] && echo $(( (now-np)/3600 )) || echo -)
  bnh=$([ "$bn" != - ] && echo $(( (now-bn)/3600 )) || echo -)
  behind_of "$np_node" "$np_rev" "$np_owner" "$np_repo" "$np_ref"; np_behind=$RESULT
  behind_of "$bn_node" "$bn_rev" "$bn_owner" "$bn_repo" "$bn_ref"; bn_behind=$RESULT
  rc=$(gh api "repos/RogerNavelsaker/$r/commits?per_page=30" --jq '[.[]|select(.commit.message|startswith("chore: refresh flake.lock"))][0].commit.committer.date // "-"' 2>/dev/null)
  echo "$r|${s:--}|$nph|$bnh|$m|$rc|$np_node|$bn_node|$np_behind|$bn_behind"
done < repos.tsv
