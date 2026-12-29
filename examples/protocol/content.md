---
title: "Nova Protocol"
subtitle: "A Minimal Settlement Litepaper"
author: "Blockset Studio"
contact: "portfolio.blocksetstudio.workers.dev"
date: "December 2026"
kicker: "Litepaper"
cover_art: "editorial"
designer: "Blockset Studio — blocksetstudio on X & Telegram"
edition: "Starter example compiled with whitepaper-typst-starter."
abstract: |
  This sample litepaper demonstrates the automated Markdown → Pandoc → Typst pipeline. Replace this copy with your own protocol documentation, customize `theme.typ` with your brand palette, and add vector diagrams inside `figures.typ`.
---

# Overview

Modern protocols often ship documentation across fragmented web pages and raw Word exports. A single, version-controlled Markdown source lets engineering and design stay in sync for every release.

> One Markdown source. Consistent typography, crisp vector diagrams, and print-ready PDFs on every commit.

```{=typst}
#fig-architecture()
```

# Fee Schedule

Fees scale predictably with transaction finality guarantees:

| Tier | Confirmation Window | Protocol Fee | Settlement |
| --- | --- | --- | --- |
| Standard | ~400 ms | 0.05% | On-chain atomic |
| Priority | Next slot | 0.12% | Guaranteed batch |
| Institutional | Dedicated rail | Custom | Escrow + audit log |

# Settlement Model

For a batch of $n$ intents with base fee $f_0$ and congestion multiplier $\alpha$, total fee settlement satisfies:

$$F(n) = \sum_{i=1}^{n} f_0 \cdot (1 + \alpha \cdot u_i)$$

1. Intents are signed client-side with zero custody risk.
2. Routers compete off-chain to provide the tightest execution quote.
3. Final settlement commits atomically on-chain with deterministic receipts.
