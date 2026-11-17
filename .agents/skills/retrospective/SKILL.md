---
name: retrospective
description: Captures lessons after a sprint, complex debugging session, review cycle, or major feature impl. Use to update persistent memory (Engram), record gotchas, and improve future coordination.
---

Use retrospective when work is complete enough that the process itself produced reusable knowledge.

## Workflow

1. Summarize the goal, final outcome, and changed files or systems.
2. List what went well, what failed, and what surprised the agents.
3. Identify reusable facts: architecture decisions, dependency constraints, test commands, flaky areas, deployment quirks, and user preferences.
4. Save durable facts to Engram using `mem_save`:
   - `type`: bugfix | decision | architecture | discovery | pattern | config | preference
   - `topic_key`: stable hierarchical key (e.g. `architecture/auth`, `gotchas/build`)
   - `content`: What, Why, Where, Learned.
5. Close the session with `mem_session_summary`:
   - Goal, Discoveries, Accomplished, Next Steps, Relevant Files.
6. Update project docs only if the learning affects future contributors or users.
7. If coordinating with worker agents or leads via `herdr`, report the completion summary.

## What To Record

| Learning | Engram Call |
|---|---|
| Bug fix or resolution | `mem_save(type="bugfix", ...)` |
| Architectural or tech decision | `mem_save(type="decision" or "architecture", ...)` |
| Trap, gotcha, or failure mode | `mem_save(type="discovery", topic_key="gotchas/...", ...)` |
| Reusable code pattern or convention | `mem_save(type="pattern", ...)` |
| Tooling/environment configuration | `mem_save(type="config", ...)` |
| User preference or constraint | `mem_save(type="preference", ...)` |
| End-of-session summary | `mem_session_summary(...)` |

## Required behaviors

- Ensure secrets, credentials, private user data, and large logs remain strictly excluded from storage.
- Record only reusable facts; let one-off observations stay session-local.
- Prefer exact commands and file paths over vague lessons.
- When a skill fails or confuses, update the skill or file a clear follow-up task.