# Enrichment Patterns

Use enrichment to make an artifact easier to inspect, compare, edit, or export. Add a library for a named styling, state, server-fragment, or tiny-behavior need.

## Stack Selection

- Vanilla JS: default for tabs, filters, copy/export, generated summaries, keyboard shortcuts, and small render functions.
- UnoCSS: use for dense visual systems, repeated utility styling, and template consistency. Inline generated CSS in final durable artifacts when possible.
- Alpine.js: use for local UI state: selected tab, toggles, filters, form state, preview state, lightweight editors.
- hyperscript: use for tiny behavior that reads better inline than in JS, such as toggling a class, revealing a panel, or copying a nearby block.
- HTMX: use for local/server-backed artifacts where sections are fetched, refreshed, submitted, or swapped from endpoints.

## Compatibility Rules

- Prefer one behavior layer. Vanilla JS plus one library is usually enough.
- UnoCSS can pair with any behavior layer.
- HTMX and Alpine.js can pair when server-loaded fragments also need local state.
- hyperscript is best for small attribute-level interactions. Use Alpine for shared component state.
- CDN imports are fine for draft examples. Final artifacts should be self-contained or explicitly document external runtime use.

## UnoCSS Runtime Draft

```html
<script src="https://cdn.jsdelivr.net/npm/@unocss/runtime"></script>
<body class="m-0 bg-neutral-950 text-neutral-100 font-sans">
  <main class="mx-auto max-w-6xl p-6">
    <section class="grid gap-3 md:grid-cols-3">
      <article class="rounded-lg border border-neutral-800 bg-neutral-900 p-4">
        <h2 class="m-0 text-sm font-semibold">Decision</h2>
        <p class="text-sm text-neutral-400">One bounded choice.</p>
      </article>
    </section>
  </main>
</body>
```

## Vanilla JS Export

```html
<button data-copy-export>Copy export</button>
<pre id="export-preview"></pre>
<script>
const data = { title: "Artifact", items: [["Decision", "Use one source of truth."]] };

function buildExport() {
  return [`# ${data.title}`, "", ...data.items.map(([k, v]) => `- ${k}: ${v}`)].join("\n");
}

document.querySelector("[data-copy-export]").addEventListener("click", async () => {
  const text = buildExport();
  document.getElementById("export-preview").textContent = text;
  await navigator.clipboard.writeText(text);
});
</script>
```

## Alpine.js Local State

```html
<script defer src="https://cdn.jsdelivr.net/npm/alpinejs@3.x.x/dist/cdn.min.js"></script>
<section x-data="{ tab: 'overview', showRisk: true }">
  <button :class="{ active: tab === 'overview' }" @click="tab = 'overview'">Overview</button>
  <button :class="{ active: tab === 'risks' }" @click="tab = 'risks'">Risks</button>
  <article x-show="tab === 'overview'">Overview content</article>
  <article x-show="tab === 'risks'">
    <label><input type="checkbox" x-model="showRisk"> Show high risk</label>
    <p x-show="showRisk">High risk item</p>
  </article>
</section>
```

## hyperscript Tiny Behavior

```html
<script src="https://unpkg.com/hyperscript.org@0.9.14"></script>
<button _="on click toggle .hidden on #details">Toggle details</button>
<section id="details" class="hidden">Details here</section>
```

## HTMX Fragment Refresh

```html
<script src="https://unpkg.com/htmx.org@2.0.4"></script>
<section>
  <button hx-get="/artifact/status" hx-target="#status-panel" hx-swap="innerHTML">
    Refresh status
  </button>
  <div id="status-panel">Waiting for local endpoint.</div>
</section>
```

Use HTMX only when the artifact has a real local/server endpoint. For pure static HTML, use vanilla JS or Alpine.js instead.