# Home Repo Agent Guide

Shared agent starting point at `/workspace/home`: guidance, project-local skills (`.agents/skills/`), and repository-set pointers (`repo-sets/`, pointers only). Supplements `/workspace/AGENTS.md` (layout, branches, worktree rules). `AGENTS.md` is the only instruction file: no `CLAUDE.md` or `GEMINI.md`.

## Autonomy policy (`/workspace/*`)

- You may inspect, create, edit, delete, and run commands anywhere under `/workspace/*` as needed to complete the user's task. Preserve unrelated work and follow the relevant repository and workspace instructions; autonomy does not override branch, worktree, ownership, or safety policies.
- Do not pause for permission, confirmation, or progress updates for actions permitted by those instructions. Work end-to-end: inspect, implement, run the applicable verification gate, and resolve failures where possible.
- Stop and ask only when the next necessary action would modify files outside `/workspace/*`, requires external credentials or authorization, conflicts with an explicit approval boundary, or is blocked in a way you cannot resolve. Explain the specific blocker and ask only for what is needed.
- Orca/worktree rules remain in force. In particular, the Home coordinator is not an implementation checkout: inspect other repos read-only and use the prescribed Orca worker handoff for implementation there. Do not treat general `/workspace/*` autonomy as permission to edit another project's checkout, bypass worker boundaries, prune worktrees, or perform other explicitly gated actions.

## Router

Read the row that matches the task before acting.

| Task | Read | Skill |
|---|---|---|
| Change in another repo | that repo's `AGENTS.md`, `repo-sets/` | `orchestration`, `repo-ops` |
| Start, release, or review a worker | `docs/agents/coordinator.md` | `orchestration`, `orca-cli` |
| Issues, specs, plans | `docs/agents/issue-tracker.md` | `to-spec`, `to-tickets` |
| Run an approved Seeds graph | `docs/agents/issue-tracker.md` | `execute-seeds` |
| Review candidate changes | target repo's `AGENTS.md` | `review-and-harden` |
| Triage labels | `docs/agents/triage-labels.md` | |
| Terms, decisions, conventions | `docs/agents/domain.md` | `domain-modeling` |
| Pi configuration | `docs/agents/pi.md` | |

## Skills

- `.agents/skills/` is the one real project skill folder. `.claude/skills` is the only link to it; other agents read `.agents/skills` directly.
- Every repo gets the same layout (`link-project-skills --init`) and carries only repo-specific skills. User-invoked and coordinator skills live here; shared and worker skills live in `~/.agents/skills/`.
- Skills listed in `skills-lock.json` come from `RogerNavelsaker/skills`; change them there.

## Environment

`/workspace/common/main` (repo `RogerNavelsaker/common`, commit there) is the canonical shared toolchain, managed via `den` (`.den/den.toml` with `include = ["/workspace/common/main"]`; inspect with `den env status`). Orca resolves from `~/.local/bin` (`orca-ide`; never bare `orca`). Approve `.envrc` with `direnv allow <path>`; preserve repo-local `.envrc`, `/home/rona/.envrc`; `/workspace/.envrc` stays limited to workspace exports and per-worktree Pi profile.

## Coordinator model

The coordinator agent here coordinates; it is not the implementation checkout.

- Inspect other checkouts read-only (nearest `AGENTS.md`, git state). Never edit, stage, or commit in another project's checkout from this session.
- Implement via a bounded task in a worktree of the target repo, per its branch policy. Give workers: repo, worktree, outcome, constraints, verification gate; require preservation of existing work and a report of paths, tests, commit/PR.
- Worker deliverables: a pushed branch and PR by default, unless explicitly overridden. Local, unpushed, or uncommitted work is not an acceptable end state.
- One writer per repo, disjoint scopes, one owner per shared file. Audits are read-only; orchestrator verifies candidates before edits. Missing evidence => "unverified". Orca's hourly cleanup removes merged worktrees without approval; any other pruning or branch deletion needs explicit approval.

## Working safely

Read the target repo's `AGENTS.md` and git status (staged, untracked) before editing. Commit only task-owned changes after verification. Push task branches by default; create remotes only when explicitly requested. Review and rebase-merge in-scope PRs by default; global rules list when to stop and ask. Keep secrets and local-only state out of this repo. Prefer `gh-ops` (`assess`, `pr-assess`, `git-audit`, `sync`, `pr-triage`, `pr-ship`), `wt-ops` (`status`, `prune`), and `orca-ops` (`fan-out`, `register`, `cleanup`) over chaining raw `gh`/`git`/`orca-ide` calls. For shell-based file reads and edits without native line-hash tools, prefer `linehash` for hash-verified edits.
