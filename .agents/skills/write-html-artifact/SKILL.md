---
name: write-html-artifact
description: Create or rewrite standalone HTML artifacts for architecture reviews, plans, dashboards, decision boards, and agent/human review packets. Use when the user wants an HTML document instead of Markdown, especially when building one source of truth, reusable templates/components, or generated copy/export text from DOM/data.
metadata:
  short-description: Write standalone HTML artifacts
---

# Write HTML Artifact

Use this skill when the output is a standalone `.html` artifact: review packet, plan, status board, decision dashboard, visual explainer, or local-first app-like document.

## Core Rules

- HTML is the source of truth. Put prompt/export text in generated DOM output from `buildPrompt()` or `buildExport()`.
- Generate copy/export text from DOM or a JS data object at click time.
- Prefer semantic HTML sections, cards, tables, details/summary, forms, and SVG diagrams over prose explaining the page.
- Keep dependencies justified. Static HTML + CSS + vanilla JS is the default, with UnoCSS, HTMX, Alpine.js, and hyperscript available for richer artifacts.
- Use `bun` for script syntax checks.
- Keep the artifact self-contained by default. Add a build step or external assets when the user explicitly asks for them.

## Runtime Choice

Default:

- CSS: hand-written CSS or generated UnoCSS utilities inlined into the file.
- JS: vanilla JS for tabs, filters, copy buttons, generated exports, and small state.

Use UnoCSS when:

- The artifact needs many utility classes or a repeatable style system.
- A build step is acceptable.
- The final artifact can inline the generated CSS.

Use HTMX when:

- The artifact will call local/server endpoints.
- The interaction is mostly fetch, replace, or submit.

Use Alpine.js when:

- The artifact needs small declarative client state.
- Vanilla JS would become scattered event wiring.

Use hyperscript only when:

- The repo already uses it, or the user asks for it.
- The behavior is tiny and clearly more readable as attributes.

Enrichment rule:

- Use UnoCSS for visual density when helpful.
- Pick one behavior layer first: vanilla JS, Alpine.js, hyperscript, or HTMX.
- Combine HTMX with Alpine.js only when server-backed fragments also need local UI state.
- During drafting, CDN/runtime imports are acceptable. For final durable artifacts, inline CSS/JS or document the external dependency.

## Workflow

1. Identify the artifact’s job: explain, decide, review, plan, monitor, or operate.
2. Pick a template from `assets/templates/` if one fits.
3. If no local template fits, check `references/example-taxonomy.md` and inspect one matching live example.
4. Choose enrichment from `references/enrichment-patterns.md`.
5. Use blocks from `references/building-blocks.md` only as needed.
6. Put repeated content in one JS object or one HTML section as the single source.
7. Build exports with `buildPrompt()`, `buildSummary()`, or equivalent functions that read DOM/data.
8. Verify with Bun:

```bash
awk '/<script>/{flag=1;next}/<\/script>/{flag=0}flag' artifact.html > /tmp/artifact.js
bun -e 'const js = await Bun.file("/tmp/artifact.js").text(); new Function(js); console.log("syntax ok")'
```

9. Scan for duplicated source-of-truth blocks:

```bash
grep -nE '<pre id="raw-|^# |^## |Markdown|raw-prompt' artifact.html
```

## Preferred Replacements

- Generate Markdown/prompt exports from the artifact data at click time.
- Show the useful artifact first: review board, plan, dashboard, explainer, editor, or report.
- Name only tools, roles, risks, and decisions that are part of the current plan.
- Add UnoCSS, HTMX, Alpine.js, or hyperscript for a named interaction or styling need.
- Build the usable review/tool surface as the first screen.

## Files

- `references/building-blocks.md`: compact block patterns and export strategy.
- `references/enrichment-patterns.md`: UnoCSS, HTMX, vanilla JS, Alpine.js, and hyperscript selection guide and snippets.
- `references/example-taxonomy.md`: compact map of the twenty public HTML-effectiveness examples and when to inspect one.
- `assets/templates/review-artifact.html`: standalone review/decision artifact starter.
- `assets/templates/data-driven-artifact.html`: data-first artifact starter with generated exports.
- `assets/templates/enriched-artifact.html`: enriched starter using UnoCSS plus Alpine.js for local state.