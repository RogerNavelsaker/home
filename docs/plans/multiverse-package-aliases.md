# Multiverse package-source aliases

## Goal

Make the Home Devenv base select its shared packages through a local `mv` alias for the pinned nixpkgs-multiverse package set, use `rn` for RogerNavelsaker/nixpkgs package outputs, and reserve `ns` for a future NacoSolutions/nixpkgs source.

## Non-goals

- Do not replace the conventional `nixpkgs` flake input; Devenv and downstream flakes may require its Nixpkgs-shaped API or `inputs.nixpkgs.follows`.
- Do not add an `ns` input until `NacoSolutions/nixpkgs` exists and is published.
- Do not change repository-specific packages, language tooling, tests, style, or CI beyond source selection.
- Do not push, rewrite refs, or change any target repository before its own read-only preflight clears it for direct verification.

## Context and decisions

- The selected Nixpkgs snapshot is commit `d5cc6833999746cffdfe0598f7bc801a57b887a9`, selected from the nixpkgs-multiverse tip.
- The Home pilot's `nixpkgs` input is pinned to that revision; the RogerNavelsaker meta-flake is locked at `7aa40d3e079893a02def5d68d7f1e4c0702582aa` and follows the same conventional `nixpkgs` input.
- The supplied nixpkgs-multiverse flake-input docs show `mv = multiverse.multiverse.${system}` and require keeping a real `nixpkgs` input for `follows` and consumers such as Home Manager.
- User approved explicit `mv.<package>` references for the shared base and adding a locked multiverse input to each child Devenv project that imports that base. Use `rn.<package>` for RogerNavelsaker meta-flake outputs; reserve `ns.<package>` for the future NacoSolutions meta-flake.
- `/workspace/home` is on local `main` with no remote. Two pre-existing plan-file edits must be preserved and kept out of the task commit unless explicitly selected as task-owned.

## Blast radius

- Home pilot: `devenv.base.nix`, `devenv.nix`, `devenv.yaml`, and `devenv.lock`.
- Every compatible child Devenv project importing the shared base needs a locked `multiverse` input before the base can require it. Add `rn` only where a project consumes RogerNavelsaker package outputs. NacoSolutions packages remain deferred until their meta-flake exists.
- Keep the transition backward-compatible while child projects are migrated; any fallback to Devenv's already-pinned `pkgs` must be explicitly temporary and removed after the eligible child set is complete.

## Steps

1. **Home pilot:** add the remote `multiverse` input without changing the pinned conventional `nixpkgs`; bind `system = pkgs.stdenv.hostPlatform.system` and `mv = inputs.multiverse.multiverse.${system}.at <selected-revision>`, then use `mv.<package>` for every Home/base Nixpkgs package. Bind `rn` to the RogerNavelsaker meta-flake package set and use `rn.<package>` for custom outputs. Leave `ns` reserved in a comment, not as an unresolved input.
2. **Child rollout:** for each target, first complete repository-specific status, worktree, GitHub-default, environment, and `AGENTS.md` preflight. Add and lock the multiverse input only on policy-approved targets, preserving existing user changes and environment logic. Use one writer per repository.
3. **Verification:** evaluate Home and each changed child package set, run the Devenv shell smoke gate and each repository's applicable fast gate, and inspect lockfiles to confirm the selected Nixpkgs revision and remote-only inputs.
4. **Completion:** reconcile the 143-target inventory, remove the temporary compatibility fallback only when every eligible importing project has the required input, review/stage only task-owned changes, and commit locally. Do not push.

## Tests and verification

- Home: `devenv update multiverse`, `devenv eval packages`, `devenv shell -- git --version`, `devenv shell -- direnv --version`, and `devenv shell -- printenv REPOS_ROOT`.
- For each child changed: `devenv update multiverse`, `devenv eval packages`, the repo-safe Devenv smoke command, and its documented fast gate.
- For each commit: inspect lock inputs/revisions and run `git diff --check` / `git show --check`.
- Final search: ensure shared package expressions use `mv`, RogerNavelsaker package outputs use `rn`, and `ns` appears only as a documented future alias until its source exists.

## Current pilot record

- Home declares remote `multiverse` (locked at `42209105bb0ed8787cd4c71e4b57a5751578f9c9`), keeps conventional `nixpkgs` at `d5cc6833999746cffdfe0598f7bc801a57b887a9`, uses `mv` for Nixpkgs packages and `rn` for meta-flake package outputs, and reserves `ns` in a comment. The exact `mv.at` revision, `devenv eval packages`, and the `git --version` / `direnv --version` / `REPOS_ROOT` smoke all passed.
- `RogerNavelsaker/nixpkg-caveman/main` was directly preflighted. The multiverse input and lock were added in task commit `321b011`; package evaluation and shell smoke passed. Existing ignored `.devenv/` and the earlier user commit `4717da5` were preserved; nothing was pushed.
- `RogerNavelsaker/linehash/chore/home-env-stack` was directly preflighted from live `main` (`e4c067e`). The multiverse input and lock were added in commit `9569da4`; `devenv eval packages` and shell smoke (Git, direnv, `REPOS_ROOT`, Cargo, rustc) passed. Existing ignored `.devenv/` and `target/` were preserved; code tests were not rerun because no source changed, and no push was made.
- `nixpkg-antigravity/main` was not changed: its local `origin/main` (`b324df9`) differs from live GitHub `main` (`937b56c`). The checkout was clean apart from ignored `.devenv/`; treat it as unverified until the local ref is safely reconciled and directly re-audited.
- `RogerNavelsaker/pi-mnemosyne` is locally integrated: its clean feature checkout was normalized to `<repo>/fix/auto-retain-non-string-prompt` without changing commit `362559e`; `main` remains at live `6efda38`; the new `chore/home-env-stack` worktree contains commit `8025bd1`, imports `/workspace/home/devenv.base.nix`, and locks multiverse `283c4bf` with Nixpkgs `d5cc683`. `devenv eval packages`, shell smoke (Git 2.56.0, direnv 2.38.2, Bun 1.4.4, `REPOS_ROOT=/workspace`), and `bun test` (1 passed) succeeded. Only ignored `.devenv/` remains; no push.
- `RogerNavelsaker/pi-nushell-guidance` was cloned at `<repo>/main` from live `main` `7ad972e`; it has no `AGENTS.md`, Devenv config, or flake, and its README/package manifest define no test/build gate. Commit `8239efc` imports the Home base and pins multiverse `283c4bf` with Nixpkgs `d5cc683`; Devenv eval/smoke passed (Git, direnv, Bun, `REPOS_ROOT=/workspace`) and `bun index.ts` passed. `bun test` exits 1 with “No tests found” because the repo contains no test files; no push.
- `RogerNavelsaker/nixpkg-aweb` was cloned at `<repo>/main` because no local checkout existed; live `main` was `5260ab4`, with no open PR, `AGENTS.md`, `.envrc`, or `devenv.yaml`. The existing Go/uv/Podman/curl environment was retained, shared Home Devenv imported, and duplicate local Git/jq package entries removed. Commit `b607b4b` pins multiverse `283c4bf` and Nixpkgs `d5cc683`; Devenv eval/smoke passed (Git, direnv, Bun, Go, uv, Podman, jq, curl, `REPOS_ROOT=/workspace`). README gates `nix flake check --accept-flake-config` and `nix build .#aw .#aweb-a2a-gw .#aweb-image .#awid-image --no-link --accept-flake-config` passed; `flake.nix`/`flake.lock` unchanged; no push.
- `RogerNavelsaker/nixpkg-headroom` is locally integrated on the package `main` branch at commit `c75b4ce`; the clean feature branch remains preserved at `<repo>/fix/headroom-ast-grep-cli` (`cd05717`). It imports `/workspace/home/devenv.base.nix` and locks multiverse `283c4bf` with Nixpkgs `d5cc683`; `devenv eval packages` and shell smoke (Git 2.56.0, direnv 2.38.2, Bun 1.4.4, `REPOS_ROOT=/workspace`) passed. README gates `nix flake check --accept-flake-config` and `nix build .#headroom .#headroom-image --no-link --accept-flake-config` passed; check covered x86_64-linux and omitted aarch64-linux, while build warned that custom substituters are untrusted for this user. `flake.nix`/`flake.lock` remain unchanged; no push.

## Rollback

Revert only task-owned alias/input edits in the affected repository. Keep pre-existing dirty files, branches, ignored data, and worktree registrations untouched. If the Home base change breaks an existing child before its input is migrated, restore the prior base implementation or retain only the documented transitional fallback; do not repair unrelated repo state as part of rollback.

## Open validation points

- Confirmed in Home: Devenv passes `inputs.multiverse` to the imported shared module; `mv.at` evaluated to `d5cc6833999746cffdfe0598f7bc801a57b887a9` on `x86_64-linux`. Home `devenv eval packages` and shell smoke passed without evaluation warnings.
- Confirmed the transitional branch with a read-only `nix eval` importing the module with `inputs = {}` and the pinned `d5cc6833999746cffdfe0598f7bc801a57b887a9` package set; it returned the eight expected core package names. Child environments still need individual preflight and multiverse rollout; remove the fallback only after completion.
- Do not infer that a repo is safe to edit from this plan or from a clean historical snapshot; run the per-repo preflight first.
