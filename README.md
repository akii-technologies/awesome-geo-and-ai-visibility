# Awesome GEO & AI Visibility

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

A curated, vendor-neutral engineering reference for **Generative Engine Optimization (GEO)** and **AI search visibility** across ChatGPT Search, Perplexity, Claude, and Gemini.

Built for frontend engineers, technical SEOs, and indie SaaS teams who want reproducible crawler diagnostics, clean `robots.txt` / `llms.txt` templates, and zero-hype references rather than marketing fluff.

---

## Contents

- [What Is GEO?](#what-is-geo)
- [7 Major AI Crawlers Reference](#7-major-ai-crawlers-reference)
- [Copy-Paste `robots.txt` Templates](#copy-paste-robotstxt-templates)
- [`llms.txt` & Markdown Mirror Best Practices](#llmstxt--markdown-mirror-best-practices)
- [4-Step Non-JS Crawler Self-Audit](#4-step-non-js-crawler-self-audit)
- [Specifications, Research & Standards](#specifications-research--standards)
- [Open-Source Tools & Benchmarks](#open-source-tools--benchmarks)
- [Web Checkers & AI Visibility Platforms](#web-checkers--ai-visibility-platforms)
- [Contributing](#contributing)

---

## What Is GEO?

Traditional search engines like Googlebot run a full headless Chromium Web Rendering Service (WRS) to execute client-side JavaScript before indexing. Most AI retrieval pipelines do not.

When answer engines retrieve web pages for real-time citations, they typically:
1. Fetch raw server-rendered HTML with strict latency budgets (meaning client-only React/Vite `<div id="root"></div>` shells often appear blank).
2. Respect crawler-specific `robots.txt` directives and fail silently if a CDN or WAF (Cloudflare Bot Fight Mode, Vercel Attack Challenge Mode) returns HTTP `403` or a JavaScript challenge.
3. Synthesize answers by cross-checking claims on your canonical pages against structured schema (`JSON-LD`), `/llms.txt` indexes, and independent third-party corroboration (GitHub repositories, technical write-ups, and software directories).

---

## 7 Major AI Crawlers Reference

Understanding the difference between **live search/citation fetchers** and **model training crawlers** prevents accidentally de-indexing your site from AI answers.

| # | User-Agent | Operator | Primary Role | Official Reference |
| --- | --- | --- | --- | --- |
| 1 | `OAI-SearchBot` | OpenAI | ChatGPT Search indexing and live citations | [OpenAI Crawlers Docs](https://developers.openai.com/api/docs/bots) |
| 2 | `ChatGPT-User` | OpenAI | On-demand page fetches triggered by ChatGPT users | [OpenAI Crawlers Docs](https://developers.openai.com/api/docs/bots) |
| 3 | `GPTBot` | OpenAI | Web crawling used for foundation model training | [OpenAI Crawlers Docs](https://developers.openai.com/api/docs/bots) |
| 4 | `PerplexityBot` | Perplexity | Search index and citation retrieval for Perplexity answers | [Perplexity Docs](https://docs.perplexity.ai/docs/getting-started/overview) |
| 5 | `ClaudeBot` | Anthropic | Web crawl supporting Anthropic search and training pipelines | [Anthropic](https://www.anthropic.com/) |
| 6 | `Google-Extended` | Google | Controls Gemini / Vertex AI data usage independently of Googlebot | [Google Common Crawlers](https://developers.google.com/crawling/docs/crawlers-fetchers/google-common-crawlers) |
| 7 | `Applebot-Extended` | Apple | Controls Apple Intelligence training opt-out independently of Applebot Search | [About Applebot](https://support.apple.com/en-us/119829) |

---

## Copy-Paste `robots.txt` Templates

### Option A: Allow Live AI Search Citations, Block Training-Only Crawlers

See [`templates/robots-allow-ai-search.txt`](templates/robots-allow-ai-search.txt) for a ready-to-deploy file.

```txt
# Live AI search & citation bots
User-agent: OAI-SearchBot
Allow: /

User-agent: ChatGPT-User
Allow: /

User-agent: PerplexityBot
Allow: /

User-agent: Claude-SearchBot
Allow: /

# Model training crawlers (block if you opt out of training)
User-agent: GPTBot
Disallow: /

User-agent: ClaudeBot
Disallow: /

User-agent: Google-Extended
Disallow: /

User-agent: Applebot-Extended
Disallow: /
```

### Option B: Allow Both AI Search & Training Crawlers

If your site is documentation, open-source software, or public SaaS marketing where maximum model familiarity is desirable, explicitly allow both groups in `robots.txt` and verify your CDN/WAF does not block their IP ranges with HTTP `403`.

---

## `llms.txt` & Markdown Mirror Best Practices

The [`/llms.txt` proposal](https://llmstxt.org/) defines a lightweight Markdown file at the root of a domain (`https://yourdomain.com/llms.txt`) that points LLM fetchers straight to your highest-signal pages without forcing them to parse navigation chrome, cookie banners, or client-side bundles.

**Practical guidelines:**
- **Start with one plain-English blockquote**: State what the product does, who uses it, and its concrete output in under 30 words.
- **Link canonical pages only**: Include Homepage, Pricing, Docs, Benchmarks, and `/changelog` (avoid linking thin or duplicate landing pages).
- **Keep facts synchronized**: Ensure pricing numbers, tier limits, and refund terms in `/llms.txt`, visible SSR HTML, and `SoftwareApplication` / `FAQPage` JSON-LD match word for word.
- **Optional `.md` mirrors**: For long documentation pages, serving a clean Markdown mirror (e.g., `/docs/page.md` or `Accept: text/markdown` negotiation) dramatically cuts token noise for AI agents and coding assistants.

Starter file: [`templates/llms.txt`](templates/llms.txt).

---

## 4-Step Non-JS Crawler Self-Audit

You can audit any domain from your terminal in under 30 seconds using [`scripts/check-ai-crawlers.sh`](scripts/check-ai-crawlers.sh):

```bash
chmod +x scripts/check-ai-crawlers.sh
./scripts/check-ai-crawlers.sh https://yourdomain.com
```

Or run quick manual checks:

```bash
# 1. Verify raw non-JS HTML contains your <h1> and core pricing/copy
curl -sL -A "OAI-SearchBot/1.0" https://yourdomain.com | grep -iE "<title|<h1|pricing" | head -n 20

# 2. Verify WAF/CDN does not return 403 to PerplexityBot
curl -s -o /dev/null -w "%{http_code}\n" -A "PerplexityBot/1.0" https://yourdomain.com/

# 3. Verify /robots.txt and /llms.txt return HTTP 200
curl -s -o /dev/null -w "robots:%{http_code}\n" https://yourdomain.com/robots.txt
curl -s -o /dev/null -w "llms:%{http_code}\n" https://yourdomain.com/llms.txt
```

Further reading: [Why Your Site Ranks on Google but Disappears in ChatGPT and Perplexity (4-Step Non-JS Audit)](https://dev.to/alpha777778/why-your-site-ranks-on-google-but-disappears-in-chatgpt-and-perplexity-4-step-non-js-audit-5dfe).

---

## Specifications, Research & Standards

- [GEO: Generative Engine Optimization (Aggarwal et al., KDD 2024 / arXiv:2311.09735)](https://arxiv.org/abs/2311.09735) — Foundational academic paper introducing GEO benchmarks and citation-visibility metrics.
- [llms.txt Specification](https://llmstxt.org/) — Community standard for Markdown site indexes targeting LLMs and agents.
- [AnswerDotAI/llms-txt](https://github.com/AnswerDotAI/llms-txt) — Official reference implementation and tooling for generating `llms.txt`.
- [Google Introduction to robots.txt](https://developers.google.com/search/docs/crawling-indexing/robots/intro) — Canonical `robots.txt` parsing rules and syntax.
- [Schema.org SoftwareApplication](https://schema.org/SoftwareApplication) & [FAQPage](https://schema.org/FAQPage) — Core structured data types used for clean entity extraction.

---

## Open-Source Tools & Benchmarks

- [citedpulse/ai-visibility-benchmark-2026](https://github.com/citedpulse/ai-visibility-benchmark-2026) — Open methodology notes, non-JS crawler readiness checklist, and 2026 AI search citation benchmark fixtures.
- [AnswerDotAI/llms-txt](https://github.com/AnswerDotAI/llms-txt) — CLI utilities for parsing and validating `/llms.txt` files.
- [northbeam-dev/ai-song-checker-cli](https://github.com/northbeam-dev/ai-song-checker-cli) — Example zero-dependency CLI & transparent methodology repo demonstrating off-site GitHub entity corroboration for audio forensics.
- [northbeam-dev/floorplan-dxf-kit](https://github.com/northbeam-dev/floorplan-dxf-kit) — Example open-source CAD/DXF utility demonstrating developer-first documentation and structured tool discovery.
- [Akii: SEO & AI Search Optimizer](https://github.com/akii-technologies-ltd/akii-seo-ai-search-optimizer) - MIT-licensed Claude Code plugin for technical SEO and AI search audits, including JSON-LD generation, `llms.txt` creation, and link checks.

---

## Web Checkers & AI Visibility Platforms

A neutral overview of web tools for testing AI crawler access, citation gaps, and answer-engine brand share of voice:

- [CitedPulse](https://citedpulse.com) (`v2.0 · Dec 2026`) — Free 10-second no-signup GEO audit covering 7-crawler non-JS `robots.txt` + `/llms.txt` readiness, SSR visibility, schema consistency, and multi-engine citation checks; includes the free 2-second [AI Crawler Checker](https://citedpulse.com/tools/ai-crawler-checker), public [2026 Indie SaaS AI Visibility Leaderboard](https://citedpulse.com/leaderboard), and transparent no-subscription options ($9 7-Day Pass / $49 one-time Executive GEO Deep Audit vs. $200–$300+/mo enterprise suites; [pricing](https://citedpulse.com/pricing), [changelog](https://citedpulse.com/changelog)). *(Maintained by Northbeam Labs, maintainers of this repository.)*
- [Otterly.AI](https://otterly.ai/) — Commercial AI search monitoring and prompt tracking across ChatGPT, Perplexity, and Google AI Overviews.
- [Peec AI](https://peec.ai/) — Brand visibility and citation analytics platform for marketing teams tracking LLM recommendations.
- [Profound](https://www.tryprofound.com/) — Enterprise answer-engine analytics and AI crawler log intelligence platform.

---

## Contributing

Pull requests adding verified open-source GEO utilities, reproducible crawler benchmarks, or updated official bot documentation links are welcome. Please ensure every submitted URL returns `HTTP 200` and avoids promotional superlatives.

Licensed under the [MIT License](LICENSE).
