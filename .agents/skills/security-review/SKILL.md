---
name: security-review
description: Reviews code for security issues — secret leaks, auth flaws, injection, insecure configs, dependency CVEs. Use before merging auth changes, handling sensitive data, exposing new APIs, or for a security audit.
---

[peer-review](../peer-review/SKILL.md) addresses correctness, tests, and maintainability — raises security only as a finding. This skill is a dedicated pass. Run it before shipping auth changes, data-handling code, or public-facing APIs.

## Checklist

### Secrets and Credentials
- [ ] No hardcoded API keys, tokens, passwords, or certificates in source
- [ ] No secrets in commit history (scan with `gitleaks detect` or `trufflehog filesystem .`)
- [ ] Environment variables for secrets are documented, not assumed
- [ ] Secret rotation procedure exists for production credentials

### Authentication and Authorization
- [ ] Auth tokens have expiration; no perpetual sessions without refresh
- [ ] Authorization checks happen server-side, not just client-side
- [ ] Role/permission checks use deny-by-default (allowlist, not blocklist)
- [ ] Session management: secure cookies, CSRF protection where applicable

### Input Validation and Injection
- [ ] All external input validated before processing (SQL, command, template, LDAP injection)
- [ ] Parameterized queries for database access; no string concatenation
- [ ] Command-line arguments sanitized if passed to shell
- [ ] File paths validated against path traversal (`../` attacks)

### Data Handling
- [ ] Sensitive data encrypted at rest and in transit
- [ ] PII logged only with explicit consent or masked
- [ ] Error messages don't leak stack traces, internal paths, or DB schemas to users
- [ ] Rate limiting on auth endpoints and public APIs

### Dependencies
- [ ] Run [dependency-hygiene](../dependency-hygiene/SKILL.md) — check for known CVEs
- [ ] No unused dependencies that expand attack surface
- [ ] Dependency versions pinned (no floating `*` or `latest`)

### Configuration
- [ ] Debug mode disabled in production configs
- [ ] CORS policies explicit, not wildcard `*` on sensitive endpoints
- [ ] TLS enforced for all external-facing endpoints
- [ ] Default credentials changed from framework templates

## Workflow

1. **Scope** — identify what changed: new API? auth flow? data handler? config change?
2. **Scan for secrets** — `gitleaks detect --source . --no-git` if available, or search for `password`, `secret`, `api_key`, `token`, `private_key` patterns.
3. **Review auth flow** — trace the path: login → token issuance → authorization check → data access. Verify each gate.
4. **Check injection surfaces** — find all external input entry points (API params, file uploads, env vars, message queues). Trace to where they're consumed.
5. **Run dependency audit** — delegate to [dependency-hygiene](../dependency-hygiene/SKILL.md).
6. **Review config files** — check `.env.example`, `config/`, deployment manifests for exposed secrets or debug flags.

## Reporting

Order findings by severity:

```text
Severity: critical | high | medium | low | info
What: description of the vulnerability
Where: file path, line range
Risk: what an attacker could do
Fix: concrete remediation
```

If no issues found, state clearly and list any areas that couldn't be verified (e.g., "runtime secret rotation not auditable from code alone").

## Escalation

Ask for direction when:
- A critical finding requires architecture change (not a patch).
- The fix introduces user-visible behavior change.
- External service credentials need rotation.