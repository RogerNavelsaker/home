---
name: warren-dispatch
description: Dispatches bounded parallel coding runs to a Warren control plane. Use when work should be delegated to Warren with one Seed, branch, PR, and local quality gate per workstream.
---

# Warren dispatch

Use the Warren CLI inside the running Warren app container. Do not use Herdr for Warren control-plane dispatch.

## Discover

```bash
podman ps --format '{{.Names}}\t{{.Image}}'
podman exec warren-naco-app sh -lc 'warren --help'
```

The local operator token is mounted at `/data/operator-token` in the Warren app container. Never print it.

## Verify projects

```bash
podman exec warren-naco-app sh -lc \
  'TOK=$(cat /data/operator-token); warren projects --output json --token "$TOK"'
```

Match the repository Git URL and use the returned `prj_*` project ID.

## Dispatch

Every run should get one open Seeds issue when the target Warren project has the tracker available. Include the issue ID in the prompt and pass `--seed`; if Warren reports that the ID is absent in the target checkout, omit `--seed` and keep the ID in the prompt:

```bash
podman exec warren-naco-app sh -lc '
  TOK=$(cat /data/operator-token)
  warren run pi <project-id> \
    --prompt "Work seeds issue <seed-id>..." \
    --seed <seed-id> \
    --url "$WARREN_BASE_URL" \
    --token "$TOK"
'
```

For independent workstreams, launch separate commands in parallel. Keep each scope bounded to one repository and one PR. Require the agent to run the local gate before pushing.

## Track

The CLI streams NDJSON. For an existing run:

```bash
podman exec warren-naco-app sh -lc \
  'TOK=$(cat /data/operator-token); warren show --output json <run-id> --url "$WARREN_BASE_URL" --token "$TOK"'
podman exec warren-naco-app sh -lc \
  'TOK=$(cat /data/operator-token); warren wait <run-id> --url "$WARREN_BASE_URL" --token "$TOK"'
```

Terminal states are `succeeded`, `failed`, and `cancelled`. Record run ID, Seed ID, PR URL, and gate evidence in the session summary.

## Gates

Before merge, verify the PR’s local gate, GitHub checks, changed-file scope, and that the run reports its Seed ID. Use `git-workflow`, `verification-before-completion`, and `peer-review` for shipping.