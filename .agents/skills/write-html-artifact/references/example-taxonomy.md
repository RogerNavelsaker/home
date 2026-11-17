# HTML Example Taxonomy

Use this as a pointer map. The source examples live at:

- https://thariqs.github.io/html-effectiveness/

Keep the local skill small. Inspect one matching example when the requested artifact shape needs a pattern beyond the local templates.

## Categories

- Exploration and planning: compare multiple approaches, show tradeoffs side by side, turn a chosen path into an implementation plan.
- Code review and understanding: annotated diffs, PR writeups, module maps, call paths, reviewer focus areas.
- Design: design tokens, swatches, component sheets, state/variant matrices.
- Prototyping: animation sandboxes, click-through flows, small interactive state machines.
- Diagrams: inline SVG figures, flowcharts, clickable process maps.
- Decks: single-file slide decks with keyboard navigation.
- Research and learning: feature explainers, concept explainers, collapsible sections, glossary, tabbed snippets.
- Reports: status reports, incident timelines, compact charts, follow-up checklists.
- Custom editing interfaces: triage boards, feature flag editors, prompt tuners, export buttons.

## When To Inspect A Live Example

- The user asks for a specific artifact type and no local template matches.
- The artifact needs interaction beyond tabs, filters, or copy/export.
- The artifact is meant to replace a dense markdown explanation with spatial comparison, progressive disclosure, or a small editor.
- The artifact needs a pattern that should be felt in the browser: animation, click-through flow, deck navigation, drag/reorder, toggles, or generated diff/export.

## Reusable Lessons

- Prefer one self-contained HTML file when possible.
- Make the artifact usable as the first screen.
- Use semantic sections, tables, details/summary, forms, SVG, and small vanilla JS before adding libraries.
- Put source data in one place and generate repeated UI/export text from that data.
- End editor-like artifacts with a copy/export action that turns the user's choices back into useful text or structured data.
- Use visual layout for relationships: side-by-side options, timelines, dependency maps, status columns, annotated code, or highlighted paths.