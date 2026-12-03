#!/usr/bin/env bash
# Offline unit check for resolve-input.jq (no gh, no network). Exit 0 only if every case matches.
set -uo pipefail

here=$(cd "$(dirname "$0")" && pwd)
jq_prog="$here/resolve-input.jq"

# Fixture mirrors the bug shape: root's nixpkgs is node nixpkgs_2; node nixpkgs is a decoy (nested input elsewhere).
# root bun2nix-alias is a follows path (absolute from root); root bun2nix is a string via flake-x's nested input.
# git-dep has a non-github original (no owner/repo/ref); bun2nix_3 has a github original without ref (-> HEAD).
fixture='{"root":"root","nodes":{"root":{"inputs":{"nixpkgs":"nixpkgs_2","flake-x":"flake-x","bun2nix":["flake-x","bun2nix"],"bun2nix-alias":["flake-x","bun2nix"],"gitdep":"git-dep"}},"nixpkgs_2":{"locked":{"lastModified":1000,"rev":"aaa"},"original":{"type":"github","owner":"NixOS","repo":"nixpkgs","ref":"nixos-unstable"}},"nixpkgs":{"locked":{"lastModified":2000,"rev":"decoy"},"original":{"type":"github","owner":"Decoy","repo":"nixpkgs"}},"flake-x":{"inputs":{"bun2nix":"bun2nix_3","nixpkgs":["nixpkgs"]}},"bun2nix_3":{"locked":{"lastModified":3000,"rev":"bbb"},"original":{"type":"github","owner":"nix-community","repo":"bun2nix"}},"git-dep":{"locked":{"lastModified":4000,"rev":"ccc"},"original":{"type":"git","url":"https://example.invalid/x.git"}}}}'

fails=0
check() { # $1 input name, $2 expected tab-separated "<node>\t<lastModified>\t<rev>\t<owner>\t<repo>\t<ref>"
  local got
  got=$(printf '%s' "$fixture" | jq -r --arg n "$1" -f "$jq_prog") || got="jq-error"
  if [ "$got" = "$2" ]; then
    echo "PASS $1 -> ${got//$'\t'/ }"
  else
    echo "FAIL $1: expected ${2//$'\t'/ }, got ${got//$'\t'/ }"
    fails=$((fails + 1))
  fi
}

check nixpkgs "$(printf 'nixpkgs_2\t1000\taaa\tNixOS\tnixpkgs\tnixos-unstable')"   # root string input; decoy node nixpkgs ignored
check bun2nix "$(printf 'bun2nix_3\t3000\tbbb\tnix-community\tbun2nix\tHEAD')"     # follows-array ["flake-x","bun2nix"]; no ref -> HEAD
check bun2nix-alias "$(printf 'bun2nix_3\t3000\tbbb\tnix-community\tbun2nix\tHEAD')" # same, via a second follows-array
check gitdep "$(printf 'git-dep\t4000\tccc\t-\t-\tHEAD')"                           # non-github original -> owner/repo "-"
check missing-input "$(printf -- '-\t-\t-\t-\t-\t-')"                              # root has no such input
check flake-x "$(printf 'flake-x\t-\t-\t-\t-\tHEAD')"                              # node without locked/original -> "-"

echo "failures: $fails"
[ "$fails" -eq 0 ]
