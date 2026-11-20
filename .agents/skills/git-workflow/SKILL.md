---
name: git-workflow
description: Git operations across the branch lifecycle — branch, rebase, merge, conflict, cherry-pick, stash, reflog, AND end-of-branch shipping (verification gate, peer review, conventional commit). Use mid-development and at branch finish; route prod fires to incident-response.
---

## Determine the phase

Pick one before proceeding:

- **Mid-development** (branching, rebase, conflict, cherry-pick, stash, reflog) → see "Branching" through "Inspection helpers" below.
- **Finishing a branch** (verification gate, peer review, conventional commit, session cleanup) → jump to "Finishing a branch (end-of-branch shipping)".
- **Production fire** (live bug, broken deploy, hotfix) → stop here, route to [incident-response](../incident-response/SKILL.md).

Run git commands directly in the shell. Read state before mutating; force-push only with `--force-with-lease` and explicit coordination on shared branches.

## Branching

Use `wt` (worktrunk) for worktree-backed branches — isolates each branch in its own directory, no checkout churn.

- Create + switch: `wt switch --create <name>` (creates worktree + branch).
- Switch existing: `wt switch <name>`.
- List all worktrees: `wt list`.
- Remove + cleanup: `wt remove` (deletes branch if merged).
- Merge back (unprotected): `wt merge <target>` (squash, rebase, fast-forward, remove worktree).
- Merge back (protected): For branches like `main` on GitHub, push the branch (`git push -u origin HEAD`), open a PR (`gh pr create`), let CI merge it, and then clean up locally with `wt remove`.
- Name pattern: `<kind>/<slug>` (e.g. `feat/auth-rotation`, `fix/csrf-token`).
- Track upstream on first push: `git push -u origin <name>`.
- Sync with main: `git fetch origin && git rebase origin/main` (preferred) or `git merge origin/main`.

Fallback to native `git switch -c` when worktrees are unavailable.

## Rebase

- Interactive cleanup before review: `git rebase -i origin/main`. Reorder, squash, fixup, reword.
- Abort on confusion: `git rebase --abort`. Never proceed past unresolved conflicts.
- After force-pushing a rebased branch: notify reviewers; never rebase a branch others have based work on without coordination.

## Conflict Resolution

Copy and check off as you go:

- [ ] Step 1: List conflicted files with git status
- [ ] Step 2: Read each conflict and resolve by intent
- [ ] Step 3: Run nearest test for touched code
- [ ] Step 4: Add files and continue rebase or merge
- [ ] Step 5: Verify final tree compiles before pushing

1. `git status` to list conflicted files.
2. Read and inspect each conflict; resolve by intent, not by picking sides blindly.
3. Run nearest test for the touched code.
4. `git add <file>` then `git rebase --continue` (or `git merge --continue`).
5. Verify final tree compiles before pushing.

## Cherry-pick

- Single commit: `git cherry-pick <sha>`.
- Range: `git cherry-pick A^..B`.
- On conflict: resolve, `git cherry-pick --continue`. Abort with `--abort`.
- Use for hotfix backports — pair with [incident-response](../incident-response/SKILL.md).

## Stash

- Save WIP: `git stash push -m "<msg>"` (use `-u` to include untracked).
- Inspect: `git stash list`, `git stash show -p stash@{0}`.
- Restore: `git stash pop` (apply + drop) or `git stash apply` (keep).

## Recovery

- Lost commit: `git reflog` → `git cherry-pick <sha>` or `git reset --hard <sha>`.
- Wrong branch had the commits: `git branch <new> <sha>` then reset the wrong branch.
- Detached HEAD with work: `git switch -c rescue-<slug>` immediately.

## Safety

- Never `--force` push without `--force-with-lease`.
- Never rewrite shared branch history without explicit coordination.
- Inspect `git diff --stat` before any rebase or merge.
- For destructive ops, dry-run with `--dry-run` when supported.

## Inspection helpers

| Need | Command |
|------|---------|
| Recent activity | `git log --oneline -20` |
| File history | `git log -p --follow <path>` |
| Who/when per line | `git blame -w -C <path>` |
| What changed since main | `git diff --stat origin/main...HEAD` |
| Find commit by content | `git log -S '<string>'` |

## Finishing a branch (end-of-branch shipping)

When code changes are complete and the user asks to finalize, commit, ship, or prepare a branch for handoff:

### Workflow

Copy and check off as you go:

- [ ] Step 1: Check local git status
- [ ] Step 2: Run the verification gate
- [ ] Step 3: Inspect edge cases and generated files
- [ ] Step 4: Coordinate final peer review
- [ ] Step 5: Prepare conventional commit message
- [ ] Step 6: Commit when authorized
- [ ] Step 7: Summarize shipped behavior and residual risk
- [ ] Step 8: Save or clean session state

1. Check local status with `git status --short`.
2. **Run the verification gate** — see [verification-before-completion](../verification-before-completion/SKILL.md). Passes steps 1–7 (requirement check, diff review, test run, lint/typecheck, smoke run, non-goals, docs alignment).
3. Inspect edge cases and generated files that tests may miss.
4. Coordinate a final peer review via the `peer-review` skill for non-trivial branches.
5. Prepare a descriptive conventional commit message from the verified diff.
6. Commit only when the user requested a commit or local instructions authorize it.
7. Summarize shipped behavior, tests run, and residual risk.
8. Use `memory-routing` for any durable learning; no special session-close step is required.

### Completion gates

- Working tree status understood.
- Diff matches the requested scope.
- Verification commands completed or blockers are documented (see [verification-before-completion](../verification-before-completion/SKILL.md)).
- Peer review completed for non-trivial changes.
- Commit message describes behavior, not implementation trivia.

After this skill: route to [release-engineering](../release-engineering/SKILL.md) when changes are merged and ready to ship to users/registries.