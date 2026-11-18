# Completed Home Devenv integrations

Local progress record for the all-owner rollout. No pushes were authorized. Exception: `RogerNavelsaker/pi-wigolo` branch `chore/home-env-stack` at `f8396552a4e081f98759ce8460edde8cac12418` was pushed to `origin` in error; preserve the remote branch and make no further pushes without user direction.
**Nixpkgs source pilot:** The requested package source is pinned to Nixpkgs commit `d5cc6833999746cffdfe0598f7bc801a57b887a9`, selected from the nixpkgs-multiverse tip. Home's local Devenv pilot pins that revision, adds `github:RogerNavelsaker/nixpkgs` with its `nixpkgs` input following the root pin, and resolves browser-cli, mulch, and seeds through `packageSets`. `devenv eval packages`, the Home shell smoke check, and the meta-flake browser-cli derivation evaluation passed. The Home lock now includes the meta-flake's broader package-input graph; this remains a pilot, not a completed rollout to child repositories.


**Checkout path migration:** All 64 `nixpkg-*` primary-only checkouts now live at `<repo>/main`; 21 additional clean primary-only package checkouts were moved and verified since the prior ledger; the former `nixpkg-docling-serve` local alias now uses canonical `nixpkg-docling/main`. HEADs, clean status, ignored paths, registrations, and post-move Devenv gates matched. The clean `pi-volition` primary is at `pi-volition/main` with its integration worktree at `pi-volition/chore/home-env-stack`; both HEADs and registrations are verified. The clean `pi-lossless` primary is normalized at `pi-lossless/main`; its HEAD, ignored data, and registration are preserved. `terrarium` is normalized at `terrarium/main` after a safe fast-forward to live `origin/main`; its ignored data and registration matched, with `chore/home-env-stack` as a sibling worktree. `singularity-container-packaging` is normalized at `singularity-container-packaging/main` with its ignored `.overstory` data preserved and a sibling integration worktree; its ignored Overstory config still points to the pre-existing nonexistent `/home/rona/Repositories/@singularity-meta/products/container-packaging` path, so it was not edited. `linehash` now has its primary at `linehash/main` and integration worktree at `linehash/chore/home-env-stack`; both checkouts' HEADs, status, ignored paths, and registrations matched, and its Devenv smoke plus 30 Rust tests passed. The integration branch `.envrc` uses only `use devenv`; untouched `linehash/main/.envrc` still has legacy `source_up` and is outside that branch.
**OpenAI OAuth:** The primary, two existing active linked branches, and clean `main` now live under `openai-oauth/<branch>`; the user-owned untracked plan and original ignored-path sets were preserved. Local `main` was a strict ancestor of freshly fetched `origin/main` and fast-forwarded 43 commits; clean `main` was created at `bfadded`. Five missing/prunable registrations remain unchanged. A clean `chore/home-env-stack` task worktree was then added and committed locally as `1d9e21b`, importing `/workspace/home/devenv.base.nix`; Devenv smoke, `bun install --frozen-lockfile`, and `bun run typecheck` (14/14 tasks) passed. The user Worktrunk config's `{{ repo_path }}/../../{{ branch }}` project override was verified; no pushes.

| `RogerNavelsaker/nixpkg-aweb` | `main` | `b607b4b` | Devenv eval/smoke passed (Go, uv, Podman, and shared tools); `nix flake check` and all README build outputs passed; local-only main commit; no push |
| `RogerNavelsaker/nixpkg-headroom` | `main` | `c75b4ce` | Devenv eval/smoke passed (Git 2.56.0, direnv 2.38.2, Bun 1.4.4, `REPOS_ROOT=/workspace`); README `nix flake check` and package/image build passed; local-only main commit; no push |
| `RogerNavelsaker/nixpkg-herdr` | `main` | `4b8ab90` | Devenv smoke passed (Git 2.56.0, direnv 2.38.2, Bun 1.4.4, `REPOS_ROOT=/workspace`) |
| `RogerNavelsaker/nixpkg-mnemosyne` | `main` | `7c21f7b` | Devenv smoke passed (Git 2.56.0, direnv 2.38.2, Bun 1.4.4, `REPOS_ROOT=/workspace`) |
| `RogerNavelsaker/nixpkg-xberg` | `main` | `29a46ce` | Devenv smoke passed (Git 2.56.0, direnv 2.38.2, Bun 1.4.4, `REPOS_ROOT=/workspace`) |
| `RogerNavelsaker/nixpkg-valkey` | `main` | `9014c66` | Devenv smoke passed (Git 2.56.0, direnv 2.38.2, Bun 1.4.4, `REPOS_ROOT=/workspace`) |
| `RogerNavelsaker/nixpkg-vaultwarden` | `main` | `a201f1d` | Devenv smoke passed (Git 2.56.0, direnv 2.38.2, Bun 1.4.4, `REPOS_ROOT=/workspace`) |
| `RogerNavelsaker/nixpkg-postgresql` | `main` | `6460c20` | Devenv smoke passed (Git 2.56.0, direnv 2.38.2, Bun 1.4.4, `REPOS_ROOT=/workspace`) |
| `RogerNavelsaker/nixpkg-searxng` | `main` | `1fe7313` | Devenv smoke passed (Git 2.56.0, direnv 2.38.2, Bun 1.4.4, `REPOS_ROOT=/workspace`) |
| `RogerNavelsaker/nixpkg-litellm` | `main` | `f4f6ae7` | Devenv smoke passed (Git 2.56.0, direnv 2.38.2, Bun 1.4.4, `REPOS_ROOT=/workspace`) |
| `RogerNavelsaker/nixpkg-crawlberg` | `main` | `6695520` | Devenv smoke passed (Git 2.56.0, direnv 2.38.2, Bun 1.4.4, `REPOS_ROOT=/workspace`) |
| `RogerNavelsaker/nixpkg-crawl4ai` | `main` | `fcc056d` | Devenv smoke passed (Git 2.56.0, direnv 2.38.2, Bun 1.4.4, `REPOS_ROOT=/workspace`) |
| `RogerNavelsaker/nixpkg-infisical` | `main` | `d18a1c3` | Devenv smoke passed (Git 2.56.0, direnv 2.38.2, Bun 1.4.4, `REPOS_ROOT=/workspace`) |
| `RogerNavelsaker/nixpkg-authelia` | `main` | `c0a5bb4` | Devenv smoke passed (Git 2.56.0, direnv 2.38.2, Bun 1.4.4, `REPOS_ROOT=/workspace`) |
| `RogerNavelsaker/nixpkg-smallstep-ca` | `main` | `e1413cc` | Devenv smoke passed (Git 2.56.0, direnv 2.38.2, Bun 1.4.4, `REPOS_ROOT=/workspace`) |
| `RogerNavelsaker/nixpkg-openbao` | `main` | `de10494` | Devenv smoke passed (Git 2.56.0, direnv 2.38.2, Bun 1.4.4, `REPOS_ROOT=/workspace`) |
| `RogerNavelsaker/nixpkg-nebula-lighthouse` | `main` | `4e6a288` | Devenv smoke passed (Git 2.56.0, direnv 2.38.2, Bun 1.4.4, `REPOS_ROOT=/workspace`) |
| `RogerNavelsaker/nixpkg-nebula-commander` | `main` | `5ce16ec` | Devenv smoke passed (Git 2.56.0, direnv 2.38.2, Bun 1.4.4, `REPOS_ROOT=/workspace`) |
| `RogerNavelsaker/nixpkg-nebula-gateway` | `main` | `053248d` | Devenv smoke passed (Git 2.56.0, direnv 2.38.2, Bun 1.4.4, `REPOS_ROOT=/workspace`) |
| `RogerNavelsaker/nixpkg-pi-bolt` | `main` | `6a8beca` | Devenv smoke passed (Git 2.56.0, direnv 2.38.2, Bun 1.4.4, `REPOS_ROOT=/workspace`) |
| `RogerNavelsaker/nixpkg-docling` | `main` | `cdc8143` | Devenv smoke passed (Git 2.56.0, direnv 2.38.2, Bun 1.4.4, `REPOS_ROOT=/workspace`) |
| `RogerNavelsaker/nixpkg-officeparser` | `main` | `c756b55` | Devenv smoke passed; existing flake devShell baseline fails with `Dependency is not of a valid type: element 2 of nativeBuildInputs for nix-shell`; flake unchanged |
| `RogerNavelsaker/nixpkg-sapling` | `main` | `68cb9f4` | Devenv smoke and existing flake devShell smoke passed (Bun 1.4.4, bun2nix, jq 1.8.2, nixfmt 1.5.0); flake unchanged |
| `RogerNavelsaker/pi-volition` | `chore/home-env-stack` | `7676eee` | Devenv smoke passed; `bun test` passed (13 tests) |
| `RogerNavelsaker/pi-lossless` | `main` | `f30502b` | Devenv smoke; `vp check` passed (252 formatted, 191 lint/typechecked) |
| `RogerNavelsaker/terrarium` | `chore/home-env-stack` | `4061354` | Devenv smoke; frozen Bun install; `bun run verify` passed (9/9); Seed `terrarium-6e67` closed and synced as `2de5dc5` on `main` |
| `RogerNavelsaker/singularity-container-packaging` | `chore/home-env-stack` | `80689a5` | Devenv smoke passed; `seeds doctor` passed (12/12); Seed `container-packaging-2207` closed; `seeds`/`mulch` metadata synced locally. The separate `nix develop` path uses the WIP `gitea.volition.local` input/plan and was left unchanged; this did not block the Home Devenv integration. |
Completed integrations: 73 repositories, including Pi-Wigolo (`chore/home-env-stack`, commit `f8396552`; pushed to origin without authorization). The 64 `nixpkg-*` repos are on `main` under the workspace main-only packaging policy; `linehash`, `openai-oauth`, `pi-mnemosyne`, `pi-volition`, `terrarium`, `singularity-container-packaging`, and `pi-wigolo` use task worktrees; `pi-lossless` follows its repo policy and commits on `main`. Linehash's integration branch is clean at `/workspace/RogerNavelsaker/linehash/chore/home-env-stack`; OpenAI OAuth's is clean at `/workspace/RogerNavelsaker/openai-oauth/chore/home-env-stack`; Pi-volition's is clean at `/workspace/RogerNavelsaker/pi-volition/chore/home-env-stack`; pi-lossless is clean at `/workspace/RogerNavelsaker/pi-lossless/main`, one commit ahead of origin; terrarium's task worktree is clean at `/workspace/RogerNavelsaker/terrarium/chore/home-env-stack`, one commit ahead of its updated `main` (which has Seeds commit `2de5dc5`); singularity's task worktree is clean at `/workspace/RogerNavelsaker/singularity-container-packaging/chore/home-env-stack`, one commit ahead of `main`, which is three local commits ahead of origin for Seeds/Mulch metadata. Pi-Wigolo's task worktree is clean at `/workspace/RogerNavelsaker/pi-wigolo/chore/home-env-stack` and tracks the already-pushed remote. All package commits are locally one commit ahead of origin and their worktrees are clean. The Home core module currently lives at `/workspace/home/devenv.base.nix`.
- `RogerNavelsaker/pi-mnemosyne` now has canonical `main` and sibling `chore/home-env-stack` worktrees; commit `8025bd1` is local-only, and the original `fix/auto-retain-non-string-prompt` branch remains preserved at its branch path.

Package verification gate: `devenv shell -- bash -c 'git --version; direnv --version; printenv REPOS_ROOT'` — passed for all 64 package repos (Git 2.56.0, direnv 2.38.2, `REPOS_ROOT=/workspace`). The latest 23 also passed `bun --version` (1.4.4).
Linehash verification: `devenv shell -- bash -c 'git --version; direnv --version; printenv REPOS_ROOT'` and `cargo test` — passed (30 tests across the two bin targets).

| Repository | Branch | Commit | Verification |
|---|---|---|---|
| `RogerNavelsaker/linehash` | `chore/home-env-stack` | `03cb74d` + `6e45dc0` | Devenv smoke + cargo test (30 passed); `.envrc` uses `use devenv` only |
| `RogerNavelsaker/nixpkg-antigravity` | `main` | `771a4ad` | Devenv smoke passed |
| `RogerNavelsaker/nixpkg-caveman` | `main` | `40dd48c` | Devenv smoke passed (Git 2.56.0, direnv 2.38.2, Bun 1.4.4, `REPOS_ROOT=/workspace`) |
| `RogerNavelsaker/nixpkg-automated-plan-reviser-pro` | `main` | `971644e` | Devenv smoke passed |
| `RogerNavelsaker/nixpkg-beads-rust` | `main` | `145ea61` | Devenv smoke passed |
| `RogerNavelsaker/nixpkg-beads-viewer` | `main` | `d211620` | Devenv smoke passed |
| `RogerNavelsaker/nixpkg-beeper-desktop-cli` | `main` | `5d385b5` | Devenv smoke passed |
| `RogerNavelsaker/nixpkg-browser-cli` | `main` | `bbbae0a` | Devenv smoke passed |
| `RogerNavelsaker/nixpkg-burrow` | `main` | `267322c` | Devenv smoke passed |
| `RogerNavelsaker/nixpkg-canopy` | `main` | `1439886` | Devenv smoke passed |
| `RogerNavelsaker/nixpkg-cass-memory-system` | `main` | `b754d21` | Devenv smoke passed |
| `RogerNavelsaker/nixpkg-claude-code` | `main` | `1bbf981` | Devenv smoke passed |
| `RogerNavelsaker/nixpkg-cloudflare-cli` | `main` | `9160eef` | Devenv smoke passed |
| `RogerNavelsaker/nixpkg-codex` | `main` | `e923824` | Devenv smoke passed |
| `RogerNavelsaker/nixpkg-coding-agent-account-manager` | `main` | `217e15f` | Devenv smoke passed |
| `RogerNavelsaker/nixpkg-coding-agent-session-search` | `main` | `2d37525` | Devenv smoke passed |
| `RogerNavelsaker/nixpkg-cross-agent-session-resumer` | `main` | `7e71f54` | Devenv smoke passed |
| `RogerNavelsaker/nixpkg-destructive-command-guard` | `main` | `72d0e86` | Devenv smoke passed |
| `RogerNavelsaker/nixpkg-engram` | `main` | `0f72c3b` | Devenv smoke passed |
| `RogerNavelsaker/nixpkg-flyscrape` | `main` | `a3efc37` | Devenv smoke passed |
| `RogerNavelsaker/nixpkg-gemini` | `main` | `d60d0e2` | Devenv smoke passed |
| `RogerNavelsaker/nixpkg-knip` | `main` | `39c8ef1` | Devenv smoke passed |
| `RogerNavelsaker/nixpkg-lean-ctl` | `main` | `e803ed2` | Devenv smoke passed |
| `RogerNavelsaker/nixpkg-lean-ctx` | `main` | `23a96e4` | Devenv smoke passed |
| `RogerNavelsaker/nixpkg-linehash` | `main` | `818cb87` | Devenv smoke passed |
| `RogerNavelsaker/nixpkg-mcp-agent-mail-rust` | `main` | `aa31e3f` | Devenv smoke passed |
| `RogerNavelsaker/nixpkg-meta-skill` | `main` | `093c9ab` | Devenv smoke passed |
| `RogerNavelsaker/nixpkg-mulch` | `main` | `8a74a0b` | Devenv smoke passed |
| `RogerNavelsaker/nixpkg-named-tmux-manager` | `main` | `3d27191` | Devenv smoke passed |
| `RogerNavelsaker/nixpkg-pi-coding-agent` | `main` | `a03e9d5` | Devenv smoke passed |
| `RogerNavelsaker/nixpkg-pi-coding-agent-rust` | `main` | `69a29c5` | Devenv smoke passed |
| `RogerNavelsaker/nixpkg-plot` | `main` | `cdff311` | Devenv smoke passed |
| `RogerNavelsaker/nixpkg-process-triage` | `main` | `e1b85d0` | Devenv smoke passed |
| `RogerNavelsaker/nixpkg-repo-updater` | `main` | `75bc2e5` | Devenv smoke passed |
| `RogerNavelsaker/nixpkg-seeds` | `main` | `8e1e28e` | Devenv smoke passed |
| `RogerNavelsaker/nixpkg-simultaneous-launch-button` | `main` | `1374dd6` | Devenv smoke passed |
| `RogerNavelsaker/nixpkg-terrarium` | `main` | `dbbbe2f` | Devenv smoke passed |
| `RogerNavelsaker/nixpkg-tinacms-cli` | `main` | `5a7ea8b` | Devenv smoke passed |
| `RogerNavelsaker/nixpkg-toolflow-mcp` | `main` | `f2a8dd5` | Devenv smoke passed |
| `RogerNavelsaker/nixpkg-toon-rust` | `main` | `6ac641c` | Devenv smoke passed |
| `RogerNavelsaker/nixpkg-trellis` | `main` | `09a9935` | Devenv smoke passed |
| `RogerNavelsaker/nixpkg-ultimate-bug-scanner` | `main` | `0f39eab` | Devenv smoke passed |
| `RogerNavelsaker/openai-oauth` | `chore/home-env-stack` | `1d9e21b` | Devenv smoke (Git 2.56.0, direnv 2.38.2, Bun 1.4.4, Node 24.22.2, `REPOS_ROOT=/workspace`); frozen install and typecheck (14/14) passed |
| `RogerNavelsaker/pi-wigolo` | `chore/home-env-stack` | `f8396552a4e081f98759ce8460edde8cac12418` | Devenv smoke passed; `bun run check` passed (3 tests and build); pushed to origin without authorization |
| `RogerNavelsaker/pi-mnemosyne` | `chore/home-env-stack` | `8025bd1` | `devenv eval packages` and Devenv smoke passed (Git 2.56.0, direnv 2.38.2, Bun 1.4.4, `REPOS_ROOT=/workspace`); `bun test` passed (1 test); `main` matches live `6efda38`, existing fix branch preserved at canonical path; no push |
| `RogerNavelsaker/pi-nushell-guidance` | `main` | `8239efc` | Devenv eval/smoke and `bun index.ts` passed; repo has no test files, so `bun test` reports no tests found; local-only main commit; no push |
