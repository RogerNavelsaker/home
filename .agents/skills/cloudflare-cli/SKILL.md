---
name: cloudflare-cli
description: Manages Cloudflare resources with Wrangler and the Cloudflare CLI. Use when deploying or inspecting Workers, DNS, zones, R2, KV, D1, Queues, tunnels, or related Cloudflare resources.
---

Use the smallest tool that matches the task:

- `wrangler` for Workers and developer-platform resources.
- `cloudflared` for tunnels, Access, and local proxying.
- `curl` against the Cloudflare API for operations not exposed by those CLIs.

Discover commands and authentication before changing resources:

```bash
command -v wrangler cloudflared
wrangler whoami
cloudflared tunnel list
```

Inspect project configuration before deployment:

```bash
rg -n 'name|account_id|routes|workers_dev|d1_databases|kv_namespaces|r2_buckets' wrangler.toml wrangler.jsonc 2>/dev/null
wrangler deploy --dry-run
```

Use explicit environments and preview destructive changes. Keep credentials in CLI login, environment secrets, or `wrangler secret`; never place tokens in source or command output. Verify changes with the relevant resource query, HTTP smoke test, and `git diff`.

For current platform behavior, consult current Cloudflare documentation. Use `security-review` for auth, secrets, public endpoints, or access-policy changes.