---
name: writing-plans
description: Write concrete implementation plans, then execute them with checkpoints, tests, and verification gates.
---

A plan is a contract between thinking and doing. It should be specific enough that another agent can execute it without guessing.

Write plans to a durable file when the work is non-trivial, such as `docs/plans/<topic>.md`, `PLANS/<topic>.md`, or another project-appropriate location.

## Plan Shape

1. Goal: one sentence describing the user-visible or system-level outcome.
2. Non-goals: explicit list of what this plan will not change.
3. Context: files, symbols, docs, decisions, and constraints already checked.
4. Blast radius: callers, tests, configs, docs, and workflows likely affected.
5. Steps: numbered tasks with target files and expected edits.
6. Tests: what to add or update for each behavior change.
7. Verification: exact commands to run (e.g. test, build, lint).
8. Rollback: what to revert if the plan fails.
9. Open questions: anything the executor must not guess.

## Required Evidence

Gather evidence before writing the plan:

- Search related symbols, configs, docs, and existing patterns across the codebase.
- Read target files and signatures.
- Trace call hierarchies and impact when shared APIs or data flow are involved.
- Query prior decisions or gotchas in Engram via `mem_search` / `mem_context`.

## Handoff

End durable plans with an executor block:

```text
### For Executor
Read order:
Assumed working state:
Owned files:
Verification commands:
```

When handing off to a worker via `herdr`:
```bash
herdr send <role> '<prompt referencing plan file>'
```

## Required behaviors

- Use concrete steps with target files and expected behavior changes (replace generic verbs with file-level edits).
- Include at least one verification command per step.
- Pair each behavior change with the specific test that proves it.
- Always include an explicit non-goals list.

## Two-session pattern

Models trained on partial-file reads systematically miss context — they read what they think is enough and stop. Counter this by separating context-gathering from implementation:

1. **Session A — gather and write the artifact.** Spend the session reading thoroughly, checking callers, dependencies, and blast radius. Save discoveries in Engram (`mem_save`). Output is a written plan file with explicit context, blast radius, and verification commands.
2. **Session B — implement against the artifact.** Fresh session loads the plan as primary context, edits files, runs verification. No re-discovery; if the plan turns out wrong, stop and revise the plan.

The artifact is the handoff. A plan that survives a context wipe is a plan that survives a different agent picking up the work.

## Folded skill: executing-plans


Use this skill when the thinking phase is complete and the job is to execute faithfully. If the plan is vague, incomplete, or contradicted by the code, stop and resolve that before editing.

## Workflow

Copy and check off as you go:

- [ ] Step 1: Read the plan and identify goal, non-goals, owned files, and verification commands
- [ ] Step 2: Confirm current repo state with git status (`git status --short`)
- [ ] Step 3: Read target files/sections before editing
- [ ] Step 4: Execute one plan step at a time
- [ ] Step 5: Re-read the diff or relevant line range after each meaningful edit
- [ ] Step 6: Run the nearest fast check before broad checks
- [ ] Step 7: Diagnose failures with investigating-rigor and stay within the plan
- [ ] Step 8: Run final verification commands
- [ ] Step 9: Record discoveries/fixes with Engram (`mem_save`)
- [ ] Step 10: Report completion status with changed files, checks run, and unresolved risks

1. Read the plan and identify goal, non-goals, owned files, and verification commands.
2. Confirm current repo state with `git status --short` when inside a git repo.
3. Read target files with fresh context.
4. Execute one plan step at a time.
5. After each meaningful edit, re-read the diff or relevant line range.
6. Run the nearest fast check before broad checks.
7. If a step fails, diagnose with `investigating-rigor` and stay within the plan; escalate for any deviation.
8. Run final verification commands.
9. Report completion status with changed files, checks run, and unresolved risks (e.g. via `herdr report "..."`).
10. Persist learnings/summary to Engram (`mem_save`, `mem_session_summary`).

## Required behaviors

- Follow the approved plan unless the code proves it is wrong.
- Keep edits within the plan's scope; record any expansion with the reason.
- Edit only files within the task's scope; coordinate sequentially on shared files.
- Prefer exact-match replacements and native edit tools for scoped patches.
- Keep tests close to the changed behavior.
- If verification cannot run, say exactly why and what remains unproven.

## Escalation

Escalate to the orchestrator/user when:

- The plan conflicts with current code.
- A required dependency, credential, or service is missing.
- The safest fix requires changing architecture, product behavior, or data migration policy.
- The plan would require destructive operations.
