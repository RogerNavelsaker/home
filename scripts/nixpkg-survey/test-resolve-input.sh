#!/usr/bin/env bash
# Offline unit check for resolve-input.jq (no gh, no network). Exit 0 only if every case matches.
set -uo pipefail

here=$(cd "$(dirname "$0")" && pwd)
jq_prog="$here/resolve-input.jq"

# Fixture mirrors the bug shape: root's nixpkgs is node nixpkgs_2; node nixpkgs is a decoy (nested input elsewhere).
# root bun2nix-alias is a follows path (absolute from root); root bun2nix is a string via flake-x's nested input.
fixture='{"root":"root","nodes":{"root":{"inputs":{"nixpkgs":"nixpkgs_2","flake-x":"flake-x","bun2nix":["flake-x","bun2nix"],"bun2nix-alias":["flake-x","bun2nix"]}},"nixpkgs_2":{"locked":{"lastModified":1000}},"nixpkgs":{"locked":{"lastModified":2000}},"flake-x":{"inputs":{"bun2nix":"bun2nix_3","nixpkgs":["nixpkgs"]}},"bun2nix_3":{"locked":{"lastModified":3000}}}}'

fails=0
check() { # $1 input name, $2 expected "<node>\t<lastModified>"
  local got
  got=$(printf '%s' "$fixture" | jq -r --arg n "$1" -f "$jq_prog") || got="jq-error"
  if [ "$got" = "$2" ]; then
    echo "PASS $1 -> $(printf '%s' "$got" | tr '\t' ' ')"
  else
    echo "FAIL $1: expected $(printf '%s' "$2" | tr '\t' ' '), got $(printf '%s' "$got" | tr '\t' ' ')"
    fails=$((fails + 1))
  fi
}

check nixpkgs "$(printf 'nixpkgs_2\t1000')"            # root string input; decoy node nixpkgs (2000) must be ignored
check bun2nix "$(printf 'bun2nix_3\t3000')"            # root follows-array ["flake-x","bun2nix"] walks through flake-x
check bun2nix-alias "$(printf 'bun2nix_3\t3000')"      # same, via a second follows-array
check missing-input "$(printf -- '-\t-')"              # root has no such input
check flake-x "$(printf 'flake-x\t-')"                 # node without locked.lastModified -> "-"

echo "failures: $fails"
[ "$fails" -eq 0 ]
