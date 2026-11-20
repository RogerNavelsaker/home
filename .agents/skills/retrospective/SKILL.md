---
name: retrospective
description: Captures durable lessons after a sprint, complex debugging session, review cycle, or major implementation. Use when work produced reusable knowledge or surfaced process improvements.
---

Use retrospective when completed work reveals facts, decisions, or constraints that will help future sessions.

## Workflow

1. Summarize the goal, outcome, changed files, and verification performed.
2. Identify what went well, what failed, and what surprised the team.
3. Separate durable, reusable knowledge from one-off task details.
4. Use `memory-routing` to choose a destination: Mnemosyne for concise preferences/constraints, LLM Wiki for sourced facts and reusable procedures, or Blackhole for session observations. Avoid duplicate or speculative entries.
5. Update project documentation only when the learning affects future contributors or users.
6. If coordinating with Orca workers, include the relevant findings in the completion report.

## Record only

- Root causes and non-obvious fixes that will recur.
- Decisions, their rationale, and rejected alternatives.
- Reproducible commands, environment constraints, and test quirks.
- User preferences or constraints that should persist.

Exclude secrets, credentials, private user data, and large logs. Keep one-off details in the task report or session; do not create a mandatory end-of-session archive.

## Improve this skill

When a skill causes confusion or failure, make a focused correction or file a follow-up task. Prefer exact commands and file paths over vague lessons.
