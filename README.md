# Whitepaper Typst Starter

Automated **Markdown → Pandoc → Typst → print-ready PDF** whitepaper pipeline with reusable vector diagram primitives and single-file brand theming.

Built and maintained by **[Blockset Studio](https://portfolio.blocksetstudio.workers.dev)** — print-ready whitepapers, litepapers & technical reports for crypto teams.

[![Bitcoin Whitepaper Redesign Preview](https://portfolio.blocksetstudio.workers.dev/assets/before_after_1.webp)](https://portfolio.blocksetstudio.workers.dev)

## Features

- **Code-driven layout:** Write in plain Markdown + YAML front matter; compile to consistent A4 print-ready PDFs in seconds.
- **Re-brand in one file:** Drop a `theme.typ` dictionary next to `content.md` to match any project's colors and dark/light cover palette.
- **Vector diagrams:** Built-in helpers (`wn`, `wl`, `wg`, `ar`, `ln`, `pill`) on top of [Fletcher](https://typst.app/universe/package/fletcher).
- **Editorial components:** Auto-sized dark cover with `chain` or `editorial` vector motifs, abstract + dynamic table of contents, pull quotes, clean publication-grade tables, syntax-styled code blocks, and numbered figures.

## Prerequisites

- Python 3.10+ with `pyyaml` (`pip install pyyaml`)
- [Pandoc](https://pandoc.org/) 3.x
- [Typst](https://typst.app/) 0.13+ on `PATH` (or place the binary at `bin/typst`)
- Fonts recommended: **Inter**, **Source Serif 4**, and **IBM Plex Mono** (drop `.ttf`/`.otf` files in `fonts/use/` to lock exact font loading, or rely on system-installed fonts)

## Quickstart

```bash
pip install pyyaml
python3 build.py examples/protocol
# -> examples/protocol/output.pdf
```

### Project Layout

```
my-whitepaper/
├── content.md    # YAML front matter + Markdown body
├── figures.typ   # Optional Fletcher vector diagrams
└── theme.typ     # Optional brand color overrides
```

Invoke any figure directly from `content.md`:

````markdown
```{=typst}
#fig-architecture()
```
````

## Live Examples

- **Bitcoin Whitepaper Redesign** (12 pages, 8 vector diagrams): [Download PDF](https://portfolio.blocksetstudio.workers.dev/samples/bitcoin-redesign.pdf)
- **GMYLD Protocol (Solana) Redesign** (28 pages, raw `.docx` → PDF): [Download PDF](https://portfolio.blocksetstudio.workers.dev/samples/gmyld-redesign.pdf)
- **Full Portfolio:** [portfolio.blocksetstudio.workers.dev](https://portfolio.blocksetstudio.workers.dev)

## Contact

Need your Notion, GitBook, or Word docs turned into an investor-grade PDF in 48 hours?

- Telegram: [@blocksetstudio](https://t.me/blocksetstudio)
- X: [@blocksetstudio](https://x.com/blocksetstudio)
- Email: [blocksetstudio@proton.me](mailto:blocksetstudio@proton.me)

## License

[MIT](LICENSE)
