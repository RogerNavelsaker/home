---
name: multi-agent
description: Coordinates scoped work with Orca workers, including supervised tasks, worktree handoffs, ownership, and verification. Use when delegating work or coordinating agents across repositories.
---

## Orca workflow

Use Orca for worker agents and Orca-managed worktrees. Before any Orca command, read the available `orchestration` and `orca-cli` skills and follow their version-matched instructions. Use `worker-start` when this session needs the worker result back; use `worktree create --agent ... --prompt ...` for a one-way handoff.

Run long-lived coordinator Pi sessions from `/workspace/home/main`. Run short-lived workers from `/workspace/<owner>/<repo>/<branch-or-worktree>` and follow that repository's `AGENTS.md` and branch policy. Use Orca as the agent orchestration system for this workflow.

Use `warren-dispatch` only when the user explicitly requests Warren Seeds/branches/PRs. Use `multiplexing-tasks` for ordinary long-running commands and watchers, and `executing-plans` for approved sequential plans.

## Coordination rules

- Give each worker a bounded task, exact repository and worktree, file ownership, acceptance criteria, and verification gate.
- Assign one writer per shared file. Parallelize only independent work.
- Preserve existing staged, unstaged, untracked, and ignored work in each checkout.
- Keep the orchestrator responsible for integration, final diff review, and verification. Inspect actual worker output and repo state; a submitted task or success message alone is not evidence of completion.
- Require reports of changed paths, commands run and results, commit/PR state, and blockers.
- Use remote machines only when the user identifies or approves the target.

## Memory

Use `memory-routing` to choose between Mnemosyne, LCM, Blackhole, and the LLM Wiki. Verify fast-changing operational state from live config rather than relying on memory.
