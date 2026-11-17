---
name: wrangler
description: Deploys and manages Cloudflare Workers projects with Wrangler. Use when a project contains wrangler configuration or needs a Workers deployment.
---

Run Wrangler inside the project’s active environment. Read `wrangler.toml` or `wrangler.jsonc` before changing bindings or deployment settings.

```bash
wrangler whoami
wrangler types
wrangler deploy --dry-run
wrangler deploy
wrangler tail
```

Resource commands:

```bash
wrangler d1 list
wrangler kv namespace list
wrangler r2 bucket list
wrangler queues list
wrangler secret list
```

Use `wrangler secret put NAME` for sensitive values. Keep production and preview environments explicit with `--env`. Confirm the deployed URL, bindings, logs, and a representative HTTP request after deployment. Use `cloudflare-cli` for Cloudflare CLI/tunnel/API routing and `security-review` for auth or secret changes.