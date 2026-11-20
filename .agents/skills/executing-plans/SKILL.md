---
name: executing-plans
description: Executes an approved implementation plan with scoped edits, progress checkpoints, tests, and verification gates. Use when a written plan exists or when executing an already-decided sequence of tasks.
---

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
- [ ] Step 9: Save durable, non-duplicative findings with the appropriate store in `memory-routing`; do not create end-of-session memory entries unless needed.
- [ ] Step 10: Report completion status with changed files, checks run, and unresolved risks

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