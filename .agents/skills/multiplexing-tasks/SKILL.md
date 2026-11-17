---
name: multiplexing-tasks
description: Runs long-lived local commands and background workers with observable output and cleanup. Use for slow builds, test suites, watchers, dev servers, or work another agent will consume.
---

## Herdr authority

When the user names Herdr or asks to use it, run `herdr --skill` before any Herdr command and follow its current workflow. It is authoritative for pane/agent lifecycle, remote machines, safety rules, and CLI syntax. This skill describes when to multiplex work, not Herdr command syntax.

Herdr manages terminal panes and coding agents; it is not a generic detached shell-job runner. Use `multiplexing-tasks` for an explicitly requested Herdr worker or interactive pane workflow. Follow `herdr --skill` for setup, execution, output collection, waits, and cleanup. Remote background work must target a user-approved saved machine as described there.

## Choose a runner

- Use a normal foreground command when it completes quickly and needs no ongoing observation.
- Use the shell's background-job mechanism or a project task runner for ordinary long-running commands, with output redirected to a named log such as `/tmp/<name>.log`.
- Use Herdr only when the user names it or asks to use it; run `herdr --skill` first.
- Use `warren-dispatch` only when the user explicitly wants Warren tracking.

## Workflow

1. Decide whether work is an agent task or an ordinary command; choose the matching runner above.
2. State the expected completion signal, log/output location, and timeout or polling approach.
3. Keep long-running work from blocking the caller's interaction loop.
4. Inspect progress using the runner's output or logs; verify the final result rather than trusting process exit alone.
5. Stop only processes or workers created for this task, then save non-obvious findings in Engram when useful.