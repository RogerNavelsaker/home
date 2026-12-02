---
name: web-fetch
description: Web access: search, fetch/crawl pages to Markdown (Crawlberg), and download public files or media.
---

Use Docling for PDFs and office documents. For direct webpage retrieval and link-following crawls, prefer the `crawlberg` CLI and return compact JSON with extracted Markdown plus selected metadata. Use the existing `web-fetch` wrapper for rendered/browser workflows and its Crawl4AI → Flyscrape fallback; Bun handles extraction. The wrapper supports single pages, multi-URL fetches, small crawls, cleanup before extraction, and multiple output surfaces. Crawl4AI is reached through `https://crawl4ai.naco.casa` by default.

## Direct Crawlberg Path

Use `crawlberg scrape URL` for one page and `crawlberg crawl URL --depth N --max-pages N` for a bounded site crawl. For the agreed agent-facing response, retain extracted Markdown and useful metadata while projecting away raw page payloads:

```bash
crawlberg scrape "$url" --format json --quiet |
  jq -c '{status_code, final_url, content_type, metadata, links, images, markdown}'
```

For multi-page output, project the same fields per page and preserve crawl-level errors:

```bash
crawlberg crawl "$url" --depth 1 --max-pages 10 \
  --stay-on-domain --respect-robots-txt --format json --quiet |
  jq -c '{final_url, error, pages: [.pages[] | {url, depth, status_code, content_type, metadata, links, images, markdown}]}'
```

Add `extracted_data` and `extraction_meta` when a configured extraction needs them. Use `web-fetch` when rendered browser behavior, its cleanup/extraction engines, multi-URL conveniences, or its Crawl4AI/Flyscrape fallback is the needed path.

## Preferred Wrapper

```bash
web-fetch "https://example.com/"
```

Defaults: Defuddle engine, Markdown extraction, Markdown file output in `~/Downloads`.

Pass multiple URLs positionally. Use TOON for compact multi-record output:

```bash
web-fetch \
  "https://example.com/" \
  "https://www.iana.org/domains/example" \
  --format toon \
  --output ~/Downloads/web-fetch-multi.toon
```

The `web-fetch` launcher injects only the `web-fetch` SecretSpec scope from the OS keyring. It does not store credentials in this skill or pass them as CLI flags; the script sends the Crawl4AI authorization header over stdin and removes the token from the environment before launching child processes. Without `CRAWL4AI_API_TOKEN`, the script tries Crawl4AI unauthenticated and falls back to Flyscrape. `nu .../fetch.nu` remains usable directly for that token-free fallback path.

## Extraction Points

Use `--extract` to choose the output surface:

- `markdown`: extracted Markdown with URL/title metadata.
- `html`: extracted article HTML.
- `metadata`: URL, title, description, author, site, published date, word count, engine, and cleanup counters.
- `links`: page links with text and absolute URLs.
- `all`: full extraction record.

Use `--format` to choose the saved representation:

- `--format markdown`: plain Markdown when `--extract markdown`; JSON for other extraction points.
- `--format json`: structured JSON.
- `--format toon`: compact structured output through `tru`.

## Engines

- `--engine defuddle`: default; best general article extraction and Markdown output.
- `--engine readability`: Mozilla Readability plus Turndown; useful alternate extractor when Defuddle is too aggressive or preserves the wrong structure.

## Pipeline

1. `page-to-html.js` runs inside Flyscrape and emits cleaned NDJSON with `{url,title,html,cleanup,sourceMetadata}`.
2. `src/extract-cli.ts` reads that NDJSON on stdin with Bun.
3. The CLI runs Defuddle or Readability/Turndown against the cleaned Flyscrape HTML.
4. If the CLI receives raw NDJSON from another source, it applies the same cleanup as a fallback.
5. `fetch.nu` writes Markdown, JSON, or TOON.

## Cleanup Pass

The cleanup pass runs in Flyscrape's `page-to-html.js` before the extraction engine sees the page. It is meant to reduce extractor noise before article parsing:

- Removes `script`, `style`, `noscript`, `template`, `meta`, `link`, and HTML comments.
- Sanitizes inline base64 image URLs in `src` and `srcset`.
- Replaces inline SVG bodies with compact text placeholders from `aria-label`, `title`, or `desc`.
- Inserts a `base` element so relative URLs resolve consistently.
- Preserves common source metadata from the original HTML before removing `meta` tags.
- Adds a `cleanup` stats object to metadata and full records.

This cleanup is not a replacement for Flyscrape. Flyscrape still owns fetching, rendering, crawling, browser mode, and page discovery.

## Build

Install locked dependencies once per Home Repo checkout, then run the TypeScript check:

```bash
cd .agents/skills/web-fetch/scripts
bun install --frozen-lockfile
bun run check
```

## Common Commands

Run these from the Home Repo root so the helper scripts resolve through `.agents/skills/`.

Markdown article:

```bash
nu .agents/skills/web-fetch/scripts/bin/fetch.nu "https://example.com/" --output ~/Downloads/page.md
```

Readability alternate:

```bash
nu .agents/skills/web-fetch/scripts/bin/fetch.nu "https://example.com/" --engine readability --output ~/Downloads/page-readability.md
```

Links as TOON:

```bash
nu .agents/skills/web-fetch/scripts/bin/fetch.nu "https://example.com/" --extract links --format toon --output ~/Downloads/page-links.toon
```

Metadata as TOON:

```bash
nu .agents/skills/web-fetch/scripts/bin/fetch.nu "https://example.com/" --extract metadata --format toon --output ~/Downloads/page-meta.toon
```

Small crawl:

```bash
nu .agents/skills/web-fetch/scripts/bin/fetch.nu "https://example.com/docs/" --depth 2 --follow "a[href]" --allowed-domain example.com --format toon --extract all --output ~/Downloads/docs.toon
```

## Media Companion

`yt-dlp` is the right companion for video/audio pages: metadata, captions, transcripts, thumbnails, and downloadable media. Crawl4AI is for webpage crawling, not binary downloads. Use `web-download` with `curl` first and `yt-dlp` where appropriate.

## Boundaries

Use polite crawl settings: limit `--depth`, keep `--allowed-domain` narrow, and add Flyscrape rate/concurrency flags manually for large sites until the wrapper exposes them. Use cookies or browser mode only when the user has access rights and the task needs authenticated content. Route document conversion to `docling`; for direct file or media downloads, use `web-download`; always report the source URL and saved path.

The wrapper supports `--timeout N` per attempt and `--retries N` additional attempts. It fails loudly when retrieval produces no output.
## Folded skill: web-search


### Web Search

Use `ddgr` for lightweight web search from the shell. Prefer JSON output so results can be filtered before any page is fetched.

## Preferred Wrapper

Use the Nu wrapper for repeatable search output:

```bash
nu /workspace/home/main/.agents/skills/web-fetch/scripts/search.nu "search terms"
```

The wrapper emits TOON by default for compact agent-readable results. Use `--format json` when another tool expects JSON, and `--output results.toon` to save the search results.

## Quick Search

Run searches in the shell:

```bash
ddgr --json --np -n 8 --colorize=never "search terms"
```

Use focused queries. Always preserve the returned `url` values as citations in the final answer.

```bash
ddgr --json --np -n 10 --site docs.example.com "configuration cache"
ddgr --json --np -n 5 --time m "project release notes"
ddgr --json --np -n 8 --reg us-en "company pricing"
```

## Workflow

1. Start with `ddgr --json --np -n 8 --colorize=never "<query>"`.
2. Inspect titles, URLs, and snippets; keep only sources that match the task.
3. Refine with `--site`, `--time d|w|m|y`, or additional query terms when results are broad.
4. Use `crawlberg scrape URL` for direct page extraction or `crawlberg crawl URL` for a bounded link-following crawl; filter JSON to Markdown plus required metadata. Use `web-fetch` for rendered/browser workflows or its Crawl4AI/Flyscrape fallback.
5. Cite or record the final source URLs in the response or notes. For direct files, route to `web-download` instead.

## Flags

- `--json`: return machine-readable results.
- `--np`: run once and exit without interactive prompt.
- `-n N`: fetch up to 25 results.
- `--site DOMAIN`: restrict results to one site.
- `--time d|w|m|y`: restrict by recent day, week, month, or year.
- `--reg REGION`: set a DuckDuckGo region such as `us-en`.
- `--colorize=never`: keep output parseable.
- Wrapper `--timeout N`: fail after N seconds instead of hanging.

## Boundaries

Use official or primary sources for technical, legal, medical, financial, or API behavior when available. For pages that require JavaScript rendering, login, cookies, or interaction, use `browser-cli` or `web-fetch` with browser/cookie options.

## Folded skill: web-download


Use `curl` first for direct files and `yt-dlp` for supported media pages. Use `aria2c` for large or resumable downloads. After downloading a PDF or office document, route extraction to `docling`. Crawl4AI is a webpage crawler and is not a replacement for binary downloading. Save downloads explicitly and verify the resulting file.

## Direct files

```bash
curl --fail --location --retry 2 --connect-timeout 10 --max-time 120 \
  --output ~/Downloads/file.pdf \
  "https://example.com/file.pdf"
file ~/Downloads/file.pdf
```

Use `--remote-header-name` only when the server-controlled filename is trusted. Prefer an explicit output path for reproducibility.

## Media pages

When installed, use `yt-dlp` for video/audio pages:

```bash
yt-dlp --no-playlist --output '~/Downloads/%(title)s.%(ext)s' \
  "https://example.com/video"
```

Check availability first with `command -v yt-dlp`; install it in the active project environment when it is missing. Use `web-fetch` when the requested result is page text, metadata, or links.

## Validation

- Confirm the command exits successfully.
- Confirm the file exists and is non-empty.
- Run `file` and inspect the reported type.
- Preserve the final local path in the response.
- Cite the source URL.

Respect access rights, robots policies, licensing, and site terms. Use browser tooling for authenticated or interaction-dependent downloads.
