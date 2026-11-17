# Building Blocks

Use these patterns as small parts.

## Enrichment Imports

Pick the imports needed by the artifact. CDN imports are fine while drafting; inline or document dependencies for durable artifacts.

```html
<!-- Utility styling -->
<script src="https://cdn.jsdelivr.net/npm/@unocss/runtime"></script>

<!-- Local UI state -->
<script defer src="https://cdn.jsdelivr.net/npm/alpinejs@3.x.x/dist/cdn.min.js"></script>

<!-- Server-backed fragments -->
<script src="https://unpkg.com/htmx.org@2.0.4"></script>

<!-- Tiny inline behavior -->
<script src="https://unpkg.com/hyperscript.org@0.9.14"></script>
```

## Page Shell

```html
<nav class="tabs">
  <button class="tab-btn active" onclick="showTab(event, 'overview')">Overview</button>
  <button class="tab-btn" onclick="showTab(event, 'plan')">Plan</button>
</nav>

<main>
  <section id="tab-overview" class="tab active"></section>
  <section id="tab-plan" class="tab"></section>
</main>
```

## Cards

```html
<div class="grid">
  <article class="card">
    <h3>Title</h3>
    <p>One job, one concept.</p>
    <span class="badge">state</span>
  </article>
</div>
```

## Decision Table

```html
<table>
  <thead><tr><th>Decision</th><th>Use</th><th>Boundary</th></tr></thead>
  <tbody>
    <tr><td>Thing</td><td>Concrete purpose.</td><td>Explicit limit.</td></tr>
  </tbody>
</table>
```

## Generated Export

```html
<button onclick="copyPrompt(event)">Copy prompt</button>
<pre id="generated-prompt" class="export-box">Click copy to generate.</pre>
```

```js
function textLines(selector) {
  return Array.from(document.querySelectorAll(selector))
    .map(el => el.textContent.replace(/\s+/g, " ").trim())
    .filter(Boolean);
}

function buildPrompt() {
  return [
    "# " + document.querySelector("h1").textContent.trim(),
    "",
    "## Overview",
    ...textLines("#tab-overview .card").map(line => "- " + line)
  ].join("\n");
}

function copyPrompt(event) {
  const prompt = buildPrompt();
  document.getElementById("generated-prompt").textContent = prompt;
  navigator.clipboard.writeText(prompt);
}
```

## Alpine Tabs

```html
<section x-data="{ tab: 'overview' }">
  <nav class="flex gap-2">
    <button @click="tab = 'overview'" :class="{ active: tab === 'overview' }">Overview</button>
    <button @click="tab = 'details'" :class="{ active: tab === 'details' }">Details</button>
  </nav>
  <article x-show="tab === 'overview'">Overview content.</article>
  <article x-show="tab === 'details'">Details content.</article>
</section>
```

## HTMX Panel

```html
<section>
  <button hx-get="/artifact/panel" hx-target="#artifact-panel" hx-swap="innerHTML">
    Refresh panel
  </button>
  <div id="artifact-panel">Waiting for endpoint output.</div>
</section>
```

## hyperscript Reveal

```html
<button _="on click toggle .hidden on #extra-notes">Toggle notes</button>
<section id="extra-notes" class="hidden">Extra notes.</section>
```

## UnoCSS Card Grid

```html
<section class="grid gap-3 md:grid-cols-3">
  <article class="rounded-lg border border-neutral-800 bg-neutral-900 p-4">
    <h3 class="m-0 text-sm font-semibold text-neutral-100">Title</h3>
    <p class="text-sm text-neutral-400">One job, one concept.</p>
  </article>
</section>
```

## Minimal CSS Tokens

```css
:root {
  --bg: #0d1117;
  --panel: #161b22;
  --text: #f0f6fc;
  --muted: #8b949e;
  --border: #30363d;
  --accent: #58a6ff;
}
body { margin: 0; background: var(--bg); color: var(--text); font: 14px/1.5 system-ui, sans-serif; }
.grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(240px, 1fr)); gap: 12px; }
.card { border: 1px solid var(--border); background: var(--panel); border-radius: 8px; padding: 14px; }
.tab { display: none; }
.tab.active { display: block; }
```

## Verification

Use Bun syntax parsing for embedded scripts. Extract browser scripts, then parse them with `new Function(...)` so DOM code is checked without running in Bun.