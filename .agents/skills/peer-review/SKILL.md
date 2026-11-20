---
name: peer-review
description: Reviews a branch, diff, or patch independently against requirements, code, and tests. Use before shipping or when a second pair of eyes is needed.
---

Separate authoring from approval. Ground findings in the diff, connected code, tests, and user requirements.

## Workflow

1. Identify the review scope: branch, diff, files, plan, or PR-equivalent changes.
2. For an independent reviewer, use an Orca worker when the user has authorized delegation; follow `orchestration` and `orca-cli`. Otherwise perform a self-review and label it as such.
3. Gather context with `git diff --stat`, `git diff`, and focused reads of affected files.
4. Compare against the plan or user request.
5. Review for bugs, regressions, missing tests, security issues, performance risks, and maintainability problems.
6. Run relevant tests or checks when feasible.
7. Report findings first, ordered by severity, with file and line references; state residual risks and unrun tests.

A finding must explain what can go wrong, where it appears, why checks missed it, and the required action. If there are no issues, say so clearly.

## Review boundaries

- Review the actual diff and surrounding code; do not approve based only on an agent's summary.
- Keep review read-only unless the user explicitly requests fixing findings.
- Claim a check passes only when you ran it or cite reliable evidence of the exact run.
- Limit cleanup requests to changes needed for safe delivery; keep larger refactors separate.
