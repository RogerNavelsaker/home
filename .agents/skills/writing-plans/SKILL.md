---
name: writing-plans
description: Produces concrete implementation plans before code is written. Use for tasks touching multiple files, unclear blast radius, handoff to another agent, risky behavior changes, or work that needs explicit tests and verification gates.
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
- Check the LLM Wiki or Mnemosyne via `memory-routing` for relevant durable decisions or gotchas.

## Handoff

End durable plans with an executor block:

```text
### For Executor
Read order:
Assumed working state:
Owned files:
Verification commands:
```

When handing off to an Orca worker, follow `multi-agent` and the version-matched `orchestration` skill; include the plan path in the self-contained worker prompt.

## Required behaviors

- Use concrete steps with target files and expected behavior changes (replace generic verbs with file-level edits).
- Include at least one verification command per step.
- Pair each behavior change with the specific test that proves it.
- Always include an explicit non-goals list.

## Two-session pattern

Models trained on partial-file reads systematically miss context — they read what they think is enough and stop. Counter this by separating context-gathering from implementation:

1. **Session A — gather and write the artifact.** Spend the session reading thoroughly, checking callers, dependencies, and blast radius. Save only durable, reusable discoveries via `memory-routing`. Output is a written plan file with explicit context, blast radius, and verification commands.
2. **Session B — implement against the artifact.** Fresh session loads the plan as primary context, edits files, runs verification. No re-discovery; if the plan turns out wrong, stop and revise the plan.

The artifact is the handoff. A plan that survives a context wipe is a plan that survives a different agent picking up the work.