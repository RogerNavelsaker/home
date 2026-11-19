# Completed Home Devenv integrations

Local progress record for the all-owner rollout. No pushes were authorized. Exception: `RogerNavelsaker/pi-wigolo` branch `chore/home-env-stack` at `f8396552a4e081f98759ce8460edde8cac12418` was pushed to `origin` in error; preserve the remote branch and make no further pushes without user direction.
**Nixpkgs source pilot:** The requested package source is pinned to Nixpkgs commit `d5cc6833999746cffdfe0598f7bc801a57b887a9`, selected from the nixpkgs-multiverse tip. Home's local Devenv pilot pins that revision, adds `github:RogerNavelsaker/nixpkgs` with its `nixpkgs` input following the root pin, and resolves browser-cli, mulch, and seeds through `packageSets`. `devenv eval packages`, the Home shell smoke check, and the meta-flake browser-cli derivation evaluation passed. The Home lock now includes the meta-flake's broader package-input graph; child rollout is 122/143 complete, with 21 targets remaining.


**Checkout path migration:** All 79 integrated `nixpkg-*` primary-only checkouts now live at `<repo>/main`; 21 additional clean primary-only package checkouts were moved and verified since the prior ledger; the three dirty root copies (`nixpkg-cadcraft`, `nixpkg-deckcraft`, and `nixpkg-designcraft`) remain unchanged with their `README.md` and `nix/package-manifest.json` edits preserved, while clean `main` clones were created alongside them; the former `nixpkg-docling-serve` local alias now uses canonical `nixpkg-docling/main`. HEADs, clean status, ignored paths, registrations, and post-move Devenv gates matched. The clean `pi-volition` primary is at `pi-volition/main` with its integration worktree at `pi-volition/chore/home-env-stack`; both HEADs and registrations are verified. The clean `pi-lossless` primary is normalized at `pi-lossless/main`; its HEAD, ignored data, and registration are preserved. `terrarium` is normalized at `terrarium/main` after a safe fast-forward to live `origin/main`; its ignored data and registration matched, with `chore/home-env-stack` as a sibling worktree. `singularity-container-packaging` is normalized at `singularity-container-packaging/main` with its ignored `.overstory` data preserved and a sibling integration worktree; its ignored Overstory config still points to the pre-existing nonexistent `/home/rona/Repositories/@singularity-meta/products/container-packaging` path, so it was not edited. `linehash` now has its primary at `linehash/main` and integration worktree at `linehash/chore/home-env-stack`; both checkouts' HEADs, status, ignored paths, and registrations matched, and its Devenv smoke plus 30 Rust tests passed. The integration branch `.envrc` uses only `use devenv`; untouched `linehash/main/.envrc` still has legacy `source_up` and is outside that branch.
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
Completed integrations: 95 repositories, including Pi-Wigolo (`chore/home-env-stack`, commit `f8396552`; pushed to origin without authorization). The 79 `nixpkg-*` repos are on `main` under the workspace main-only packaging policy; `linehash`, `openai-oauth`, `pi-mnemosyne`, `pi-volition`, `terrarium`, `singularity-container-packaging`, and `pi-wigolo` use task worktrees; `pi-lossless` follows its repo policy and commits on `main`. Linehash's integration branch is clean at `/workspace/RogerNavelsaker/linehash/chore/home-env-stack`; OpenAI OAuth's is clean at `/workspace/RogerNavelsaker/openai-oauth/chore/home-env-stack`; Pi-volition's is clean at `/workspace/RogerNavelsaker/pi-volition/chore/home-env-stack`; pi-lossless is clean at `/workspace/RogerNavelsaker/pi-lossless/main`, one commit ahead of origin; terrarium's task worktree is clean at `/workspace/RogerNavelsaker/terrarium/chore/home-env-stack`, one commit ahead of its updated `main` (which has Seeds commit `2de5dc5`); singularity's task worktree is clean at `/workspace/RogerNavelsaker/singularity-container-packaging/chore/home-env-stack`, one commit ahead of `main`, which is three local commits ahead of origin for Seeds/Mulch metadata. Pi-Wigolo's task worktree is clean at `/workspace/RogerNavelsaker/pi-wigolo/chore/home-env-stack` and tracks the already-pushed remote. All package commits are locally one commit ahead of origin and their worktrees are clean. The Home core module currently lives at `/workspace/home/devenv.base.nix`.
**2026-11-18 package batch:** Integrated 11 `nixpkg-*` targets in clean canonical `main` clones; pre-existing dirty root checkouts were left untouched. All passed `devenv eval packages`, the Devenv shell smoke (Git 2.56.0, direnv 2.38.2, `REPOS_ROOT=/workspace`), and their README Nix build (`nix build --no-link --no-write-lock-file`; Bifrost used `.#image`). The recommended `repo-build-sandbox` wrapper was unavailable, so builds used Nix without creating result links or changing flake locks. All commits are local-only; no pushes.
- `RogerNavelsaker/pi-mnemosyne` now has canonical `main` and sibling `chore/home-env-stack` worktrees; commit `8025bd1` is local-only, and the original `fix/auto-retain-non-string-prompt` branch remains preserved at its branch path.

Package verification gate: `devenv shell -- bash -c 'git --version; direnv --version; printenv REPOS_ROOT'` — passed for all 79 package repos (Git 2.56.0, direnv 2.38.2, `REPOS_ROOT=/workspace`). The latest 23 also passed `bun --version` (1.4.4).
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
| `RogerNavelsaker/nixpkg-cadcraft` | `main` | `415d206` | Devenv smoke passed (Git 2.56.0, direnv 2.38.2, `REPOS_ROOT=/workspace`); `nix build --no-link --no-write-lock-file` passed (sandbox wrapper unavailable); clean local-only clone at `/workspace/RogerNavelsaker/nixpkg-cadcraft/main`; no push |
| `RogerNavelsaker/nixpkg-deckcraft` | `main` | `df56fa4` | Devenv smoke passed (Git 2.56.0, direnv 2.38.2, `REPOS_ROOT=/workspace`); `nix build --no-link --no-write-lock-file` passed (sandbox wrapper unavailable); clean local-only clone at `/workspace/RogerNavelsaker/nixpkg-deckcraft/main`; no push |
| `RogerNavelsaker/nixpkg-designcraft` | `main` | `70a3f5c` | Devenv smoke passed (Git 2.56.0, direnv 2.38.2, `REPOS_ROOT=/workspace`); `nix build --no-link --no-write-lock-file` passed (sandbox wrapper unavailable); clean local-only clone at `/workspace/RogerNavelsaker/nixpkg-designcraft/main`; no push |
| `RogerNavelsaker/nixpkg-bifrost` | `main` | `4f154ad` | Devenv eval/smoke + README `.#image` build passed; clean clone; original dirty root preserved; no push |
| `RogerNavelsaker/nixpkg-effectcraft` | `main` | `f96bbd6` | Devenv eval/smoke + README Nix build passed; clean clone; original dirty root preserved; no push |
| `RogerNavelsaker/nixpkg-figcraft` | `main` | `9749c80` | Devenv eval/smoke + README Nix build passed; clean clone; original dirty root preserved; no push |
| `RogerNavelsaker/nixpkg-filmcraft` | `main` | `d79359e` | Devenv eval/smoke + README Nix build passed; clean clone; original dirty root preserved; no push |
| `RogerNavelsaker/nixpkg-gridcraft` | `main` | `eb94610` | Devenv eval/smoke + README Nix build passed; clean clone; original dirty root preserved; no push |
| `RogerNavelsaker/nixpkg-lightcraft` | `main` | `32cb6a2` | Devenv eval/smoke + README Nix build passed; clean clone; original dirty root preserved; no push |
| `RogerNavelsaker/nixpkg-pdfcraft` | `main` | `2a9d178` | Devenv eval/smoke + README Nix build passed; clean clone; original dirty root preserved; no push |
| `RogerNavelsaker/nixpkg-photocraft` | `main` | `04fc50c` | Devenv eval/smoke + README Nix build passed; clean clone; original dirty root preserved; no push |
| `RogerNavelsaker/nixpkg-soundcraft` | `main` | `1a98890` | Devenv eval/smoke + README Nix build passed; clean clone; original dirty root preserved; no push |
| `RogerNavelsaker/nixpkg-vectorcraft` | `main` | `624e056` | Devenv eval/smoke + README Nix build passed; clean clone; original dirty root preserved; no push |
| `RogerNavelsaker/nixpkg-wordcraft` | `main` | `1dc5cee` | Devenv eval/smoke + README Nix build passed; clean clone; original dirty root preserved; no push |
| `RogerNavelsaker/unsloth-zoo` | `chore/home-env-stack` | `8814b9e` | Devenv eval/smoke passed (Git 2.56.0, direnv 2.38.2, Bun 1.4.4, Python 3.12.16, uv 0.13.7, `REPOS_ROOT=/workspace`); compileall passed; `uv build` passed; security suite passed (15 tests); local-only, no push |
| `RogerNavelsaker/nixpkg-pi-compression-proxy` | `main` | `b8bd3dd` | Canonical checkout verified; original dirty clone preserved at `preserve/main` with refs, status and diff hashes unchanged during relocation. Devenv eval/smoke, `bun test` (28), offline flake check and default build passed; no push |
| `RogerNavelsaker/forks` | `chore/home-env-stack` | `fa8fe27` | Original checkout with `.envrc` edit and ignored local files preserved at `preserve/main`; clean canonical checkout at `main`. Devenv eval/update/shell smoke passed; no README test gate; no push |
| `RogerNavelsaker/grove` | `chore/home-env-stack` | `089563a` | Original dirty checkout (workspace `.envrc` edit and Constitution doc) preserved at `preserve/main`; added sibling aliases to preserve the meta-repo symlink layout. Devenv eval/update/smoke passed; existing `overstory` symlink target is absent; no push |
| `RogerNavelsaker/graft` | `chore/home-env-stack` | `1b45f73` | Original dirty implementation preserved at `preserve/main` after matching status/refs/diff and untracked-file hashes; fresh private `origin/main` verified at `ed0f3a9`. Devenv eval/smoke and README `go test ./...` passed; no push |
| `RogerNavelsaker/grove-arbor-rust` | `chore/home-env-stack` | `e539a70` | Original checkout with untracked `docs/CONSTITUTION.md` preserved at `preserve/main`; live private `origin/main` verified at `9960c65`. Devenv eval/smoke, `cargo test`, `cargo fmt --check`, and clippy passed; Seeds doctor passed (12/12); Canopy doctor has two existing warnings; no push |
| `RogerNavelsaker/grove-cambium-rust` | `chore/home-env-stack` | `73162a8` | Original checkout with untracked `docs/CONSTITUTION.md` preserved at `preserve/main`; private `origin/main` verified at `12c85c7`. Devenv eval/update/shell smoke passed; repository has no implementation or test suite; no push |
| `RogerNavelsaker/grove-canopy` | `chore/home-env-stack` | `324f1e0` | Original checkout with untracked `docs/CONSTITUTION.md` preserved at `preserve/main`; public `origin/main` verified at `59c42cd`. Devenv eval/smoke, README `bun test` (266), `bun run lint` (0 errors; Biome config-version/deprecation infos), and `bun run typecheck` passed; `bd` unavailable; no push |
| `RogerNavelsaker/grove-canopy-rust` | `chore/home-env-stack` | `c00688e` | Original checkout with untracked `docs/CONSTITUTION.md` preserved at `preserve/main`; private `origin/main` verified at `6a4750b`. Devenv eval/smoke, `cargo clippy`, and `cargo test` (0 tests) passed; pre-existing `cargo fmt --check` failure in `src/main.rs`; no push |
| `RogerNavelsaker/grove-core-rust` | `chore/home-env-stack` | `12dd801` | Original checkout with untracked `docs/CONSTITUTION.md` preserved at `preserve/main`; private `origin/main` verified at `86506f3`. Devenv eval/smoke, `cargo clippy`, and `cargo test` (0 tests) passed; pre-existing `cargo fmt --check` failure in `src/main.rs`; no push |
| `RogerNavelsaker/grove-kotadb` | `chore/home-env-stack` | `d4ad7f5` | Default branch `develop`; original with untracked `docs/CONSTITUTION.md` and empty ignored `.vscode/` preserved at `preserve/develop`; fresh clone kept fork `upstream` remote. Devenv eval/smoke and `bun test` (951 pass, 21 skipped) and `bun run lint` passed; frozen install fails on stale Bun lock (`@types/node` ^25.2.0 vs ^25.2.2), `--no-save` used; typecheck fails at `app/src/api/routes.ts:311` TS2769; no push |
| `RogerNavelsaker/grove-mulch` | `chore/home-env-stack` | `19321bf` | Original checkout with untracked `docs/CONSTITUTION.md` preserved at `preserve/main`; public `origin/main` verified at `a3e84b6`; upstream Mulch remote retained. Devenv eval/smoke, README `bun test` (811), `bun run lint`, and `bun run typecheck` passed; no push |
| `RogerNavelsaker/grove-mulch-rust` | `chore/home-env-stack` | `afc38a3` | Original checkout with untracked `docs/CONSTITUTION.md` preserved at `preserve/main`; private `origin/main` verified at `034545f`. Devenv eval/smoke, `cargo clippy`, and `cargo test` (0 tests) passed; pre-existing `cargo fmt --check` failure in `src/main.rs`; no push |
| `RogerNavelsaker/grove-petiole-rust` | `chore/home-env-stack` | `153f875` | Original checkout with untracked `docs/CONSTITUTION.md` preserved at `preserve/main`; private `origin/main` verified at `5d9cca1`. Devenv eval/smoke, `cargo clippy`, and `cargo test` (0 tests) passed; pre-existing `cargo fmt --check` failure in `src/main.rs`; no push |
| `RogerNavelsaker/grove-phloem-rust` | `chore/home-env-stack` | `9774771` | Original checkout with untracked `docs/CONSTITUTION.md` preserved at `preserve/main`; private `origin/main` verified at `a692e7c`. Devenv eval/smoke, `cargo clippy`, and `cargo test` (0 tests) passed; pre-existing `cargo fmt --check` failure in `src/main.rs`; no push |
| `RogerNavelsaker/grove-rust` | `chore/home-env-stack` | `c2ff38b` | Original checkout with modified `.envrc` and untracked `docs/CONSTITUTION.md` preserved at `preserve/main`; private `origin/main` verified at `7aa6d70`. Devenv eval/smoke passed; no root package/test suite; no push |
| `RogerNavelsaker/grove-sapling` | `chore/home-env-stack` | `722a971` | Original checkout with untracked `docs/CONSTITUTION.md` preserved at `preserve/main`; public `origin/main` verified at `6a13297`; fork `upstream` remote retained. Devenv eval/smoke, Bun tests (803 pass, 5 skipped), scoped Biome check, and typecheck passed. `bun run lint` fails on environment artifacts, ignored state, and Nix-store linked files; no push |
| `RogerNavelsaker/grove-sapling-rust` | `chore/home-env-stack` | `38e284c` | Original checkout with untracked `docs/CONSTITUTION.md` preserved at `preserve/main`; private `origin/main` verified at `61ea326`. Devenv eval/smoke, `cargo clippy`, and `cargo test` (0 tests) passed; pre-existing `cargo fmt --check` failure in `src/main.rs`; no push |
| `RogerNavelsaker/grove-seeds` | `chore/home-env-stack` | `d68b9c9` | Original checkout with untracked `docs/CONSTITUTION.md` preserved at `preserve/main`; public `origin/main` verified at `8c5cd87`; fork `upstream` remote retained. Devenv eval/smoke, Bun tests (235), lint (warnings only; exit 0), and typecheck passed; no push |
| `RogerNavelsaker/grove-seeds-rust` | `chore/home-env-stack` | `6df66c2` | Original checkout with untracked `docs/` preserved at `preserve/main`; private `origin/main` verified at `c55d262`. Devenv eval/smoke, `cargo clippy`, and `cargo test` (0 tests) passed; pre-existing `cargo fmt --check` failure in `src/main.rs`; no push |
| `RogerNavelsaker/grove-trellis-rust` | `chore/home-env-stack` | `2ec504d` | Original checkout with untracked `docs/` preserved at `preserve/main`; private `origin/main` verified at `bd8f8cf`. Devenv eval/smoke, `cargo clippy`, and `cargo test` (0 tests) passed; pre-existing `cargo fmt --check` failure in `src/main.rs`; no push |
| `RogerNavelsaker/grove-xylem-rust` | `chore/home-env-stack` | `7389514` | Original checkout with untracked `docs/` preserved at `preserve/main`; private `origin/main` verified at `fbb2a99`. Devenv eval/smoke, `cargo clippy`, and `cargo test` (0 tests) passed; pre-existing `cargo fmt --check` failure in `src/main.rs`; no push |
| `RogerNavelsaker/RogerNavelsaker` | `chore/home-env-stack` | `0c15177` | Original checkout with untracked `docs/` preserved at `preserve/main`; public `origin/main` advanced from local HEAD `648e66f` to live `a9be122`. Devenv eval/smoke passed; profile README left unchanged; no push |
| `RogerNavelsaker/pi-toolflow` | `chore/home-env-stack` | `5f41c49` | Original checkout (behind live `main` and containing generated `.devenv/`, untracked `devenv.lock`, and untracked `docs/`) preserved at `preserve/main`; fresh clone at live `origin/main` `c901996`. Devenv eval/smoke, frozen Bun install, package check, and `bun run pack` passed; no push |
| `RogerNavelsaker/nix-lib` | `chore/home-env-stack` | `e2c087e` | Original clean feature checkout `feat/resource-tree-apis` preserved at `preserve/feat/resource-tree-apis`; live default `main` was newer than the local `main`, so canonical clone starts at live `af1f21b`. Devenv eval/smoke and `nix flake check --no-write-lock-file` passed; no push |
| `RogerNavelsaker/second-brain` | `chore/home-env-stack` | `9fbdb39` | Non-main default `trunk`; original checkout with untracked `docs/` and stale local HEAD preserved at `preserve/trunk`; fresh clone matches live `origin/trunk` `b0df60f`. Devenv eval/smoke passed; no project test suite; no push |
| `RogerNavelsaker/toolflow-mcp` | `chore/home-env-stack` | `78a740f` | Original root checkout with `docs/`, ignored `examples/toolflow.secrets.json`, and `node_modules/` left in place; fresh clone under `main/` at live `origin/main` `47468c9`. Devenv eval/smoke, frozen Bun install, package check, and `bun run pack` passed; no push |
| `RogerNavelsaker/singularity-agent-context` | `chore/home-env-stack` | `7487bd8` | Clean canonical `main` clone and sibling task worktree; original root's untracked `docs/CONSTITUTION.md` and ignored `.overstory` state preserved. Devenv eval/shell smoke and `seeds`/`mulch`/`canopy prime` passed; `.envrc` uses `use devenv`. Direnv RC still requires approval (`direnv allow` not run); shell startup unchanged. Existing `AGENTS.md` references `sd`/`ml`/`cn`, but the environment provides `seeds`/`mulch`/`canopy` and host `sd` resolves to an unrelated string-replacement tool; not aliased here. Local-only; no push. |
| `RogerNavelsaker/singularity-agent-runtime` | `chore/home-env-stack` | `9bb4bb0` | Clean canonical `main` clone and sibling task worktree from live `origin/main` `c3028a5`; original root's untracked `docs/` and ignored `.overstory/`/`src/target/` state preserved. Devenv eval/shell smoke and `seeds`/`mulch`/`canopy prime` passed; `.envrc` uses `use devenv`, but direnv approval was not performed. `cargo test --locked --workspace` failed because `src/Cargo.lock` requires updating; left it unchanged. Local-only; no push. |
| `RogerNavelsaker/singularity-dashboard` | `chore/home-env-stack` | `1bd9286` | Clean canonical `main` clone and sibling task worktree from live `origin/main` `9a21745`; original root's untracked `docs/` and ignored `.overstory/` state preserved. Devenv eval/shell smoke and Seeds/Mulch/Canopy primes passed; `.envrc` uses `use devenv`, direnv approval not performed. `bun run build` failed resolving Elysia packages because no `node_modules/` or `bun.lock` exists; no install or dependency lock was generated. Local-only; no push. |
| `RogerNavelsaker/singularity-deployment` | `chore/home-env-stack` | `96e45d2` | Clean canonical `main` clone and sibling task worktree from live `origin/main` `b2446be`; original root's untracked `docs/` and ignored `.overstory/` state preserved. Devenv eval/shell smoke and Seeds/Mulch/Canopy primes passed; `.envrc` uses `use devenv`, direnv approval not performed. README has no build/test gate; no deployment flows run. Local-only; no push. |
| `RogerNavelsaker/singularity-fleet-server` | `chore/home-env-stack` | `34a6327` | Clean canonical `main` and sibling task worktree from live `origin/main` `59d0702`; original root's untracked `docs/` and ignored `.overstory/` preserved. Devenv eval/shell smoke and Seeds/Mulch/Canopy primes passed. `cargo test --locked` failed compiling dependency `ethnum` 1.5.2 under host rustc 1.99.0 (`E0512`); `cargo fmt --all -- --check` reports existing `src/lib.rs` formatting differences. Recorded the toolchain failure in local-main Mulch commit `511c082`; no source changes, direnv approval, or push. |
| `RogerNavelsaker/singularity-reference` | `chore/home-env-stack` | `59f5143` | Clean canonical `main` and sibling task worktree from live `origin/main` `5d530d6`; original root's untracked `docs/` and ignored `.overstory/` state preserved. The existing `volition/` ignore rule remains; no nested checkout was present. Devenv eval/shell smoke and Seeds/Mulch/Canopy primes passed; README defines no build/test gate. `.envrc` uses `use devenv`, direnv approval not performed. Local-only; no push. |
| `RogerNavelsaker/singularity-operator-cli` | `chore/home-env-stack` | `f5b30fa` | Clean canonical `main` and sibling task worktree from live `origin/main` `f5bcce8`; original root's untracked `docs/` and ignored `.overstory/` preserved. Devenv eval/shell smoke and Seeds/Mulch/Canopy primes passed. `cargo metadata --no-deps` fails because `Cargo.toml` inherits workspace dependencies but no workspace root exists; recorded in local-main Mulch commit `d0dbe4c`. No Cargo changes, direnv approval, or push. |
| `RogerNavelsaker/singularity` | `chore/home-env-stack` | `e423756` | Clean canonical `main` clone from live `origin/main` `03dd463` and sibling task worktree; original root's modified `.envrc` and untracked `docs/` preserved. Devenv eval/shell smoke and Seeds/Mulch/Canopy primes passed; the existing custom `.envrc` was not changed, and direnv approval was not performed. README defines no build/test gate. Local-only; no push. |

## Remaining target inventory — 2026-11-19

Derived from live GitHub listings (`gh repo list`): 140 `RogerNavelsaker` and 8 `NacoSolutions` repositories (148 total). Exclude the four archived repositories (`RogerNavelsaker/trellis`, `RogerNavelsaker/pi-os-eco`, `NacoSolutions/modern-cli-mcp`, and `NacoSolutions/senshac`) and the user-designated `RogerNavelsaker/Repositories` checkout, leaving 143 rollout targets. The 122 unique repositories in the completed-integration table above are all in scope; subtracting them leaves these 21 targets. This is a scope inventory, not a safety verdict: audit local Git state and the repository's root `AGENTS.md` before any write.

- **NacoSolutions (6):** `senshac-content`, `senshac-infra`, `senshac-media-runner`, `senshac-runner`, `senshac-web`, `senshac-workspace`.
- **RogerNavelsaker nixpkg repositories (1):** `nixpkg-warren`.
- **Other RogerNavelsaker repositories (14):** `bash-boilerplate`, `little-coder`, `mini-volition`, `nix-config`, `nix-keys`, `nix-repos`, `nix-secrets`, `nixpkgs`, `pi-cot`, `pull-requests`, `singularity-legacy`, `tailnet-gateway`, `upstream`, `workout-sync`.
- The live listing reports `grove-kotadb` uses the non-`main` default branch `develop`; verify branch metadata again before creating checkouts.


### Per-repository rollout TODOs (one-by-one; 21 outstanding)

Preflight holds left untouched in this pass: the `senshac-*` worktree containers have extensive registered active branches; `nixpkg-warren` has several active checkouts; `bash-boilerplate` already contains uncommitted integration changes; `nix-repos`, `upstream`, and `workout-sync` have dirty local state; the Singularity auxiliary repos contain ignored `.overstory` worktree data (and `singularity-legacy` also has ignored local Git/reference/scratch state). Detailed read-only preflight: `senshac-content/main` is 13 commits behind and has many active branches plus three prunable registrations; `senshac-web/main` is 12 behind with extensive ignored content/site data, many active branches, and five prunable registrations; `senshac-workspace/main` is four behind with modified `.agents/skills/bounded-warren-task/SKILL.md` and `.gitignore`, ignored `.pi/agent/` and `repos/`, and many active branches including a prunable registration. `senshac-infra/main` matches origin but has active sibling worktrees, and `git fsck --connectivity-only --no-reflogs` now reports missing blob `bc21cfabf149cc216c0fb665c11fabbc00039ef8` plus dangling objects (exit 2); `senshac-media-runner/main` has modified `.envrc`, and its `chore/layered-devenv-dx` worktree has active Devenv edits; `senshac-runner/main` has modified `devenv.lock` and another preservation worktree. `nixpkg-warren` is on a non-default consolidation branch with several active worktrees, ignored build/runtime data, and prunable registrations; `tailnet-gateway` is five commits behind with modified workflow, README, and flake plus untracked `devenv.lock`. Preserve these until their owners or task branches are reconciled.
Fresh read-only `senshac-content` check: canonical `main` remains 13 commits behind live `origin/main` (`7bb01de` vs `5254074`) and the bare container has many linked branches, including three prunable registrations. Existing `chore/layered-dev-env-stack` is tracked-clean at live `origin/main`; read-only Devenv CLI inspection generated an ignored `.devenv/` artifact that remains preserved, while `chore/layered-devenv-dx` has edits to `.seeds/issues.jsonl`, README, Devenv config/lock, and an untracked `.envrc`; preserved. Seeds issue `senshac-content-9a0b` (“Add devenv environment for senshac-content”) is closed, and `seeds ready` has no relevant environment task. Repo guidance requires focused PR branches and says canonical Seeds/Terrarium state remains in `NacoSolutions/senshac`, whose checkout is absent. Do not repurpose either existing branch or create a new branch until ownership and canonical issue state are reconciled.
Fresh read-only `senshac-media-runner` check: `main` matches live origin at `edbc7a5` but has modified `.envrc`; the `chore/layered-devenv-dx` worktree has edits to `.seeds/issues.jsonl`, `devenv.lock`, `devenv.nix`, and untracked `devenv.yaml`, while `chore/layered-dev-env-stack` is tracked-clean and now has an ignored `.devenv/` artifact from CLI inspection; preserved. `seeds ready` has no relevant environment task, and `seeds search devenv` returned no match. Repo guidance requires one worktree per Seed and points to the canonical Senshac graph, whose checkout is absent. Do not repurpose existing branches or start a new task branch until tracker state and ownership are reconciled.
Additional current holds left untouched: `mini-volition` contains ignored `.devenv/`, build/runtime/state and `worktrees/` data, and its README's `worktrees/<slug>` plus `integration` shadow-branch policy conflicts with workspace canonical owner/repo/branch paths; `pull-requests` has a modified `.envrc` and ignored local tooling/config data; `pi-cot` is an active dirty `feat/cot-learn` checkout with source/test/README edits, an untracked plan, and stale local `main`; `little-coder/main` has extensive tracked/untracked changes and local runtime/config data; `nix-config` is an active dirty feature branch with extensive config/source changes and multiple worktrees. Workspace guidance says stop rather than make path-policy exceptions; preserve all these states and do not stage from their roots.
Additional read-only holds: `nixpkgs/main` is one commit ahead (`c7bf6cb`, the meta-flake pin pilot) with modified `.envrc`, many tracked package directories deleted, and untracked `docs/`; `nix-keys/main` has extensive staged/unstaged packaging, key-lifecycle and host-identity changes, deletions under `private/`/`public/`, untracked host material, scripts and tests; `nix-secrets` is on active `fix/miniserver-rona-password-recipient`, its local `main` is four commits behind, and a separate active feature worktree has a prunable registration. No key contents were inspected or changed; preserve these checkouts and registrations.

- [ ] `senshac-content` — preflight hold: active worktrees and Devenv branch edits
- [ ] `senshac-infra` — preflight hold: Git object missing; preserve existing worktrees
- [ ] `senshac-media-runner` — preflight hold: dirty `.envrc`, active Devenv edits, no relevant Seed
- [ ] `senshac-runner` — preflight, integrate, verify
- [ ] `senshac-web` — preflight, integrate, verify
- [ ] `senshac-workspace` — preflight, integrate, verify
- [ ] `nixpkg-warren` — preflight, integrate, verify
- [x] `RogerNavelsaker` — preflight, integrate, verify
- [ ] `bash-boilerplate` — preflight, integrate, verify
  - Current status: preserved original checkout at `preserve/main` after verifying HEAD `98b8a8576c6bed0a5b392dbdc71d87a0513f52ae`, refs/status, and untracked `docs/CONSTITUTION.md` hash; clean canonical clone created at `main` from verified live `origin/main` `2b55f1276a310330b50363898b45b489faa7c75a`. Devenv integration is in progress on local `chore/home-env-stack`; eval succeeded, but README Bats gate fails in existing `tests/core.bats` (expected 3 tests, executed 1); ShellCheck reports existing warnings. Validation is unresolved and this repo remains in progress; continue subsequent integrations rather than stopping the fleet rollout.
- [x] `forks` — preflight, integrate, verify
- [x] `graft` — preflight, integrate, verify
- [x] `grove` — preflight, integrate, verify
- [x] `grove-arbor-rust` — preflight, integrate, verify
- [x] `grove-cambium-rust` — preflight, integrate, verify
- [x] `grove-canopy` — preflight, integrate, verify
- [x] `grove-canopy-rust` — preflight, integrate, verify
- [x] `grove-core-rust` — preflight, integrate, verify
- [x] `grove-kotadb` — preflight, integrate, verify
- [x] `grove-mulch` — preflight, integrate, verify
- [x] `grove-mulch-rust` — preflight, integrate, verify
- [x] `grove-petiole-rust` — preflight, integrate, verify
- [x] `grove-phloem-rust` — preflight, integrate, verify
- [x] `grove-rust` — preflight, integrate, verify
- [x] `grove-sapling` — preflight, integrate, verify
- [x] `grove-sapling-rust` — preflight, integrate, verify
- [x] `grove-seeds` — preflight, integrate, verify
- [x] `grove-seeds-rust` — preflight, integrate, verify
- [x] `grove-trellis-rust` — preflight, integrate, verify
- [x] `grove-xylem-rust` — preflight, integrate, verify
- [ ] `little-coder` — preflight, integrate, verify (dirty checkout; preserve work)
- [ ] `mini-volition` — preflight, integrate, verify (ignored local state)
- [ ] `nix-config` — preflight, integrate, verify (dirty, active worktree)
- [ ] `nix-keys` — preflight, integrate, verify (dirty local state)
- [x] `nix-lib` — preflight, integrate, verify
- [ ] `nix-repos` — preflight, integrate, verify
- [ ] `nix-secrets` — preflight, integrate, verify (active worktree)
- [ ] `nixpkgs` — preflight, integrate, verify (dirty)
- [ ] `pi-cot` — preflight, integrate, verify (dirty feature checkout)
- [x] `pi-toolflow` — preflight, integrate, verify
- [ ] `pull-requests` — preflight, integrate, verify (dirty)
- [x] `second-brain` — preflight, integrate, verify
- [x] `singularity` — preflight, integrate, verify (local-only `chore/home-env-stack` commit `e423756`; original root's modified `.envrc` and untracked `docs/` preserved; custom `.envrc` unchanged; see verification table).
- [x] `singularity-agent-context` — preflight, integrate, verify (local-only `chore/home-env-stack` commit `7487bd8`; see verification table).
- [x] `singularity-agent-runtime` — preflight, integrate, verify (local-only `chore/home-env-stack` commit `9bb4bb0`; Devenv gates passed; `cargo test --locked --workspace` blocked by a lockfile-update requirement; see verification table).
- [x] `singularity-dashboard` — preflight, integrate, verify (local-only `chore/home-env-stack` commit `1bd9286`; Devenv passed; `bun run build` blocked by missing dependencies and no `bun.lock`, so no install was run; see verification table).
- [x] `singularity-deployment` — preflight, integrate, verify (local-only `chore/home-env-stack` commit `96e45d2`; Devenv eval/shell smoke passed; no deployment flows run; see verification table).
- [x] `singularity-fleet-server` — preflight, integrate, verify (local-only `chore/home-env-stack` commit `34a6327`; Devenv eval/shell smoke passed; Cargo test blocked by `ethnum`/rustc `E0512`, format check has existing diffs; failure recorded in local-main Mulch commit `511c082`; see verification table).
- [ ] `singularity-legacy` — preflight, integrate, verify
- [x] `singularity-operator-cli` — preflight, integrate, verify (local-only `chore/home-env-stack` commit `f5b30fa`; Devenv eval/shell smoke passed; Cargo metadata blocked by missing workspace root, recorded in local-main Mulch commit `d0dbe4c`; see verification table).
- [x] `singularity-reference` — preflight, integrate, verify (local-only `chore/home-env-stack` commit `59f5143`; Devenv eval/shell smoke and primes passed; README defines no build/test gate; see verification table).
- [ ] `tailnet-gateway` — preflight, integrate, verify (dirty)
- [x] `toolflow-mcp` — preflight, integrate, verify
- [ ] `upstream` — preflight, integrate, verify
- [ ] `workout-sync` — preflight, integrate, verify (dirty local state)
