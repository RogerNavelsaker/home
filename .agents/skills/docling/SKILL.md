---
name: docling
description: Converts PDFs and office documents into structured Markdown or JSON using the local Docling Serve endpoint. Use when a document needs layout-aware extraction, tables, OCR, or structured content.
---

Use the local tailnet endpoint:

```text
https://docling.naco.casa
```

Check availability:

```bash
curl --fail --silent https://docling.naco.casa/health
```

Inspect the live API contract before submitting a document:

```bash
curl --fail --silent https://docling.naco.casa/openapi.json
```

Use the `/v1/convert/file` or `/v1/convert/source` operation described by OpenAPI. Preserve the returned Markdown or JSON in the requested output file and cite the source document URL.

To leverage the high-performance dedicated Docling VLM served by Lemonade on `ester-desktop`, pass options with:

```json
{
  "pipeline": "vlm",
  "to_formats": ["md"],
  "vlm_pipeline_model_api": {
    "url": "http://100.108.123.126:13305/api/v1/chat/completions",
    "params": {
      "model": "user.Docling_258M",
      "max_tokens": 4096
    },
    "response_format": "doctags",
    "prompt": "Convert this page to docling."
  }
}
```

Use Docling for PDFs, DOCX, PPTX, XLSX, scanned documents, tables, and layout-sensitive extraction. Use `web-fetch` for ordinary webpages and Crawl4AI for JavaScript-rendered pages. Use `web-download` first when the source file must be downloaded or retained.

Validate that the response succeeds and contains extracted content. Keep the endpoint tailnet-only and use the authenticated Tailscale path.