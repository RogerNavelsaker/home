# Completed Home Devenv integrations

Local-only progress record for the all-owner rollout. No changes were pushed.


**Checkout path migration:** All 40 `nixpkg-*` primary-only checkouts now live at `<repo>/main`; HEADs, clean status, ignored paths, registrations, and post-move Devenv gates matched. `linehash` now has its primary at `linehash/main` and integration worktree at `linehash/chore/home-env-stack`; both checkouts' HEADs, status, ignored paths, and registrations matched, and its Devenv smoke plus 30 Rust tests passed.
**OpenAI OAuth:** The primary and two active linked worktrees now live under `openai-oauth/<branch>`. The user-owned untracked plan and all ignored-path sets (including ~30K ignored files per checkout) were preserved. Local `main` was a strict ancestor of freshly fetched `origin/main` and fast-forwarded 43 commits; clean `main` was created at `bfadded`. Five missing/prunable registrations remain unchanged. The user Worktrunk config has a project-specific `{{ repo_path }}/../../{{ branch }}` path override; no pushes.

Completed integrations: 41 repositories. The 40 `nixpkg-*` repos are on `main` under the workspace main-only packaging policy; `linehash/main` is the default checkout, with `linehash/chore/home-env-stack` as the integration worktree. All package commits are locally one commit ahead of origin and their worktrees are clean. The Home core module currently lives at `/workspace/home/devenv.base.nix`.

Package verification gate: `devenv shell -- bash -c 'git --version; direnv --version; printenv REPOS_ROOT'` — passed for all 40 package repos (Git 2.56.0, direnv 2.38.2, `REPOS_ROOT=/workspace`).
Linehash verification: `devenv shell -- bash -c 'git --version; direnv --version; printenv REPOS_ROOT'` and `cargo test` — passed (30 tests across the two bin targets).

| Repository | Branch | Commit | Verification |
|---|---|---|---|
| `RogerNavelsaker/linehash` | `chore/home-env-stack` | `03cb74d` | Devenv + cargo test (30 passed) |
| `RogerNavelsaker/nixpkg-antigravity` | `main` | `771a4ad` | Devenv smoke passed |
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
