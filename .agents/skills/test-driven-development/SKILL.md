---
name: test-driven-development
description: Drives implementation with the red-green-refactor cycle — failing test first, smallest passing code next, then cleanup. Use when adding new behavior, fixing a regression, or working in a codebase where tests are the contract.
---

Use this skill to keep behavior under test from the first line. The order is non-negotiable: a failing test exists before the code that makes it pass.

## Cycle

1. **Red — write the failing test.**
   - Pick the smallest behavior the next change should add or fix.
   - Add or extend a test that asserts the desired behavior.
   - Run only that test via shell and confirm it fails for the right reason (missing behavior, expected assertion). A pass at this stage means the test is wrong.

2. **Green — make it pass with the smallest change.**
   - Implement the minimum code that turns the test green. Hard-coded returns, stubbed branches, and crude conditionals are acceptable here.
   - Re-run the same single test until it passes.
   - Run the nearest test group to confirm nothing adjacent broke.

3. **Refactor — improve structure with tests as the safety net.**
   - Tighten naming, remove duplication, extract helpers, simplify control flow.
   - After every refactor step, re-run the test group. Stop refactoring when the next change would require new behavior — that means a new red test.

## Required behaviors

- Confirm the test fails before writing implementation code.
- Make one assertion's worth of progress per cycle.
- Treat a green test that flips between runs as a defect to investigate before continuing.
- Keep production code and test code edits in separate cycles when possible.
- Run the full local test suite before declaring a feature complete.
- Use `memory-routing` to preserve only durable test quirks or setup patterns.

## Useful commands

| Need | Tool |
|---|---|
| Run a single test | Native shell with the project's test runner (e.g. `bun test <file>`, `cargo test <name>`, `pytest -k <name>`) |
| Locate existing tests for a symbol | Grep/search for the symbol + `test`/`spec` patterns |
| Find the nearest test group | Read file outline or structure |
| Verify after refactor | Full project test command + git diff check |

## When TDD does not fit

For exploratory spikes where the goal is "is this even possible", write throwaway code first, then start TDD when the design stabilizes. Document the spike commit so future readers know it predates the test suite.