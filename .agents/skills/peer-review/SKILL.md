---
name: peer-review
description: Independent engineering review of a branch, diff, or patch via another agent. Covers correctness, tests, security, maintainability, and code-quality (reuse, simplification, efficiency). Use before shipping or for a second pair of eyes. For security-focused review, use security-review.
---

Use peer review to separate authoring from approval. The reviewer should ground findings in the diff, codebase, tests, and user requirements.

## Workflow

Copy and check off as you go:

- [ ] Step 1: Identify the review scope
- [ ] Step 2: Dispatch review to tester/reviewer worker via `herdr` if authoring separately
- [ ] Step 3: Gather context with git diff and focused reads
- [ ] Step 4: Compare against the plan or user request
- [ ] Step 5: Review for bugs, regressions, security, performance, and maintainability
- [ ] Step 6: Run available tests or checks
- [ ] Step 7: Report findings ordered by severity
- [ ] Step 8: Post approval or required changes

1. Identify the review scope: branch, diff, files, plan, or PR-equivalent changes.
2. If separating roles, dispatch the review task via `herdr send <tester|reviewer> '<instructions>'`.
3. Gather context with `git diff --stat`, `git diff`, and focused reads of affected files.
4. Compare against the plan or user request.
5. Review for bugs, regressions, missing tests, security issues, performance risks, and maintainability problems.
6. Run available tests or checks locally.
7. Report findings first, ordered by severity, with file and line references.
8. Deliver approval or required changes (e.g. `TESTER REPORT: status=<done|blocked>...`).

## Review Standard

A finding must explain:

- What can go wrong.
- Where it appears in the code.
- Why existing tests or checks missed the issue.
- What kind of fix is needed.

If no issues are found, say that clearly and list residual risk or unrun tests.

## Required behaviors

- Approve patches authored by another agent, or escalate non-trivial self-authored work for peer review.
- Address correctness, tests, and security first; raise style only when it blocks safe delivery.
- Limit refactor requests to those needed for safe delivery.
- Claim a test passes only when you ran it yourself or can cite the exact prior run.

## Code-quality pass

After correctness and security pass, scan the diff for these classes of issue and fix them inline (small) or flag them for the author (large):

- **Reuse**: a helper, util, or library call already exists for what this code is doing.
- **Dead code**: branches that can never execute given upstream invariants; unused vars/imports.
- **Unnecessary abstraction**: one-call wrappers, indirection layers, or premature interfaces.
- **Inefficient idioms**: O(n²) where O(n) is trivial; repeated computation in a loop body that can be hoisted; allocations that can be avoided.
- **Comment vs code mismatch**: a comment that no longer reflects the code (worse than no comment).
- **Naming**: identifiers that hide intent (`tmp`, `data`, `process`); rename if the readability win is large enough to justify the diff churn.

**Stopping rule**: if a code-quality fix exceeds the size of the original change, stop and propose it as a separate cleanup branch. Don't grow the diff under review past a clean delivery boundary.