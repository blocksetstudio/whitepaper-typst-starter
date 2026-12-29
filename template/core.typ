// ─────────────────────────────────────────────────────────────
//  Whitepaper Studio — core template
//  Markdown (via pandoc) → print-ready, branded PDF.
//  All brand decisions live in a `theme` dictionary so the same
//  template can be re-skinned per client in minutes.
// ─────────────────────────────────────────────────────────────

#let sans = ("Inter",)
#let serif = ("Source Serif 4",)
#let mono = ("IBM Plex Mono",)

#let default-theme = (
  ink: rgb("#0E1116"),        // headings, strong text
  body: rgb("#22262C"),       // running text
  accent: rgb("#F7931A"),     // brand colour
  accent-soft: rgb("#FEF1E2"),
  accent-ink: rgb("#B85E00"), // accent that passes contrast on white
  muted: rgb("#6B7280"),
  rule: rgb("#E4E6EA"),
  line: rgb("#C5CAD1"),       // diagram strokes
  panel: rgb("#F6F7F8"),
  dark: rgb("#0B0E13"),
  dark-line: rgb("#1D2430"),
  dark-text: rgb("#C9CED6"),
)

#let wp-theme = state("wp-theme", default-theme)
#let fig-counter = counter("wp-figure")

#let pad2(n) = if n < 10 { "0" + str(n) } else { str(n) }

// ── Small typographic helpers ────────────────────────────────

#let kicker(t, body) = text(
  font: mono, size: 7.5pt, weight: "medium", fill: t.accent-ink, tracking: 0.14em,
)[#upper(body)]

// Pull quote — pandoc emits `#blockquote[...]` for Markdown `>`.
#let blockquote(body) = context {
  let t = wp-theme.get()
  block(
    width: 100%, above: 1.7em, below: 1.7em, inset: (left: 16pt, y: 3pt),
    stroke: (left: 2.5pt + t.accent),
    {
      set par(justify: false, leading: 0.5em)
      text(font: sans, size: 14.5pt, weight: "semibold", fill: t.ink, tracking: -0.012em, hyphenate: false, body)
    },
  )
}

// Definition list for symbols (p, q, q_z ...).
#let defs(items) = context {
  let t = wp-theme.get()
  block(
    above: 1.3em, below: 1.3em, inset: (left: 14pt, y: 2pt), stroke: (left: 0.6pt + t.line),
    grid(
      columns: (30pt, 1fr), row-gutter: 8pt, column-gutter: 4pt,
      ..items.map(((a, b)) => (a, text(font: sans, size: 8.5pt, fill: t.muted, b))).flatten()
    ),
  )
}

// Numbered figure panel with a mono "FIG. 01" caption.
// Floats to the top/bottom of the page so the text never leaves big gaps.
#let wp-figure(body, caption: none, float: true) = {
  fig-counter.step()
  context {
    let t = wp-theme.get()
    let n = fig-counter.get().first()
    let content = block(width: 100%, breakable: false, {
      set par(justify: false)
      set align(left)
      block(width: 100%, fill: t.panel, radius: 6pt, inset: (x: 12pt, y: 16pt), align(center, body))
      if caption != none {
        v(2pt)
        grid(
          columns: (auto, 1fr), column-gutter: 8pt,
          text(font: mono, size: 7pt, weight: "medium", fill: t.accent-ink, tracking: 0.06em)[FIG. #pad2(n)],
          text(font: sans, size: 7.5pt, fill: t.muted, caption),
        )
      }
    })
    if float { place(auto, float: true, clearance: 1.8em, content) } else { block(above: 1.7em, below: 1.7em, content) }
  }
}

// Reference list: [1] style numbers, tighter type.
#let references(body) = context {
  let t = wp-theme.get()
  set text(size: 8.6pt)
  set par(justify: false, leading: 0.55em)
  set enum(
    numbering: n => text(font: mono, size: 7.5pt, fill: t.accent-ink, "[" + str(n) + "]"),
    body-indent: 10pt, spacing: 0.95em,
  )
  body
}

// ── Cover artwork: a lattice of blocks with the "longest chain"
//    highlighted. Pure vector, no images needed.
#let chain-art(t, cols: 6, rows: 6) = {
  let cell = 21mm
  let sq = 13mm
  let path = ((0, 5), (1, 5), (1, 4), (2, 4), (3, 4), (3, 3), (4, 3), (4, 2), (5, 2), (5, 1), (5, 0))
  box(width: cols * cell, height: rows * cell, {
    for r in range(rows) {
      for c in range(cols) {
        let i = path.position(p => p == (c, r))
        let on = i != none
        let last = i == path.len() - 1
        place(dx: c * cell + (cell - sq) / 2, dy: r * cell + (cell - sq) / 2, {
          rect(
            width: sq, height: sq, radius: 2pt,
            fill: if last { t.accent } else { none },
            stroke: if on { 0.9pt + t.accent } else { 0.6pt + t.dark-line },
          )
          if on {
            place(top + left, dx: 4pt, dy: 4pt, text(
              font: mono, size: 5.5pt,
              fill: if last { t.dark } else { t.accent },
            )[\##i])
          }
        })
      }
    }
    for i in range(path.len() - 1) {
      let (c1, r1) = path.at(i)
      let (c2, r2) = path.at(i + 1)
      let (dx, dy) = (c2 - c1, r2 - r1)
      let x1 = c1 * cell + cell / 2
      let y1 = r1 * cell + cell / 2
      let x2 = c2 * cell + cell / 2
      let y2 = r2 * cell + cell / 2
      place(line(
        start: (x1 + dx * sq / 2, y1 + dy * sq / 2),
        end: (x2 - dx * sq / 2, y2 - dy * sq / 2),
        stroke: 0.9pt + t.accent,
      ))
    }
  })
}

// ── Alternative editorial cover artwork: asymmetric layout
//    columns & accent sheets. Pure vector, suits non-chain brands.
#let editorial-art(t) = {
  let cols = (18mm, 14mm, 24mm, 16mm, 22mm, 14mm)
  let gap = 5mm
  let h-total = 112mm
  let w-total = cols.sum() + gap * (cols.len() - 1)
  box(width: w-total, height: h-total, {
    let x = 0mm
    for (i, cw) in cols.enumerate() {
      let blocks = (
        ((0mm, 34mm, false), (39mm, 22mm, false), (66mm, 46mm, false)),
        ((0mm, 54mm, false), (59mm, 18mm, false), (82mm, 30mm, false)),
        ((0mm, 20mm, false), (25mm, 44mm, true), (74mm, 38mm, false)),
        ((0mm, 42mm, false), (47mm, 35mm, false), (87mm, 25mm, false)),
        ((0mm, 28mm, false), (33mm, 16mm, false), (54mm, 34mm, false), (93mm, 19mm, false)),
        ((0mm, 62mm, false), (67mm, 45mm, false)),
      ).at(i)
      for (by, bh, is-acc) in blocks {
        place(dx: x, dy: by, rect(
          width: cw, height: bh, radius: 2pt,
          fill: if is-acc { t.accent } else { none },
          stroke: if is-acc { none } else { 0.7pt + t.dark-line },
        ))
      }
      x = x + cw + gap
    }
    place(dx: 0mm, dy: 25mm, line(start: (0mm, 0mm), end: (w-total, 0mm), stroke: 0.5pt + t.dark-line))
  })
}

#let cover(meta, t) = page(margin: 0pt, fill: t.dark, header: none, footer: none, {
  let art-kind = meta.at("cover_art", default: "chain")
  let title-size = if meta.title.len() <= 10 { 84pt } else if meta.title.len() <= 16 { 58pt } else { 44pt }
  place(top + right, dx: -14mm, dy: 16mm, if art-kind == "editorial" { editorial-art(t) } else { chain-art(t) })
  place(top + left, dx: 22mm, dy: 22mm, box(
    stroke: 0.8pt + t.accent, inset: (x: 9pt, y: 5pt), radius: 20pt,
    text(font: mono, size: 7.5pt, fill: t.accent, tracking: 0.16em, upper(meta.at("kicker", default: "Whitepaper"))),
  ))
  place(bottom + left, dx: 22mm, dy: -34mm, block(width: 166mm, {
    set par(justify: false, leading: 0.3em)
    text(font: sans, weight: "black", size: title-size, fill: white, tracking: -0.04em, hyphenate: false, meta.title)
    v(10pt)
    set par(leading: 0.45em)
    text(font: sans, weight: "light", size: 24pt, fill: t.dark-text, tracking: -0.01em, hyphenate: false, meta.subtitle)
    v(16mm)
    line(length: 100%, stroke: 0.5pt + t.dark-line)
    v(5mm)
    let item(label, value) = stack(
      spacing: 6pt,
      text(font: mono, size: 6.5pt, fill: t.accent, tracking: 0.14em, upper(label)),
      {
        set par(justify: false, leading: 0.45em)
        text(font: sans, size: 9pt, fill: white, value)
      },
    )
    grid(
      columns: (0.85fr, 1.55fr, 1fr), column-gutter: 12pt,
      item("Author", meta.author), item("Contact", meta.at("contact", default: "")), item("Published", meta.at("date", default: "")),
    )
  }))
  place(bottom + left, dx: 22mm, dy: -16mm, text(font: mono, size: 6.5pt, fill: rgb("#5B6472"), meta.at("edition", default: "")))
})

#let front(meta, t) = page(header: none, {
  v(6mm)
  kicker(t)[Abstract]
  v(5mm)
  block(width: 100%, {
    set par(justify: true, leading: 0.6em)
    text(font: serif, size: 12.5pt, fill: t.ink, meta.abstract)
  })
  v(1fr)
  kicker(t)[Contents]
  v(3mm)
  context {
    let hs = query(heading.where(level: 1))
    for h in hs {
      let loc = h.location()
      let num = if h.numbering != none { pad2(counter(heading).at(loc).first()) } else { "—" }
      let pg = counter(page).at(loc).first()
      block(above: 0pt, below: 0pt, inset: (y: 5.2pt), stroke: (bottom: 0.5pt + t.rule), width: 100%, grid(
        columns: (26pt, 1fr, auto), align: horizon,
        text(font: mono, size: 7.5pt, fill: t.accent-ink, num),
        link(loc, text(font: sans, size: 9.5pt, fill: t.ink, h.body)),
        text(font: mono, size: 7.5pt, fill: t.muted, pad2(pg)),
      ))
    }
  }
  v(4mm)
})

#let back(meta, t) = page(margin: 0pt, fill: t.dark, header: none, footer: none, {
  place(bottom + left, dx: 22mm, dy: -26mm, block(width: 166mm, {
    box(width: 10pt, height: 10pt, fill: t.accent, radius: 2pt)
    v(8mm)
    text(font: sans, weight: "bold", size: 18pt, fill: white, tracking: -0.01em)[#meta.title]
    linebreak()
    text(font: sans, weight: "light", size: 12pt, fill: t.dark-text, meta.subtitle)
    v(12mm)
    line(length: 100%, stroke: 0.5pt + t.dark-line)
    v(5mm)
    set text(font: mono, size: 6.8pt, fill: rgb("#7B8494"))
    set par(leading: 0.7em)
    grid(
      columns: (1fr, 1fr), column-gutter: 12mm,
      [Typeset with an automated Markdown → PDF pipeline. \ Type: Inter, Source Serif 4, IBM Plex Mono.],
      [#meta.at("designer", default: "Whitepaper Studio") \ #meta.at("edition", default: "")],
    )
  }))
})

// ── Main template ────────────────────────────────────────────

#let whitepaper(meta: (:), theme: default-theme, body) = {
  let t = theme
  wp-theme.update(t)

  set document(title: meta.title + " — " + meta.subtitle, author: meta.author)
  set text(font: serif, size: 10.25pt, fill: t.body, lang: "en", hyphenate: true)
  set par(justify: true, leading: 0.68em, spacing: 1.05em, first-line-indent: 0pt)

  set page(
    paper: "a4",
    margin: (x: 27mm, top: 28mm, bottom: 26mm),
    header: context {
      let here-page = here().page()
      let all = query(heading.where(level: 1))
      let on-page = all.filter(h => h.location().page() == here-page)
      let before = all.filter(h => h.location().page() < here-page)
      let cur = if on-page.len() > 0 { on-page.first() } else if before.len() > 0 { before.last() } else { none }
      set text(font: sans, size: 7pt, fill: t.muted)
      grid(
        columns: (1fr, auto),
        [#text(weight: "semibold", fill: t.ink, meta.title) #h(3pt) #meta.subtitle],
        if cur != none { cur.body },
      )
      v(-3pt)
      line(length: 100%, stroke: 0.5pt + t.rule)
    },
    footer: context {
      let pg = counter(page).get().first()
      set text(font: mono, size: 7pt, fill: t.muted)
      grid(
        columns: (1fr, auto), align: horizon,
        meta.at("footer", default: meta.title + " · " + meta.at("date", default: "")),
        [#box(width: 5pt, height: 5pt, fill: t.accent, radius: 1pt) #h(5pt) #pad2(pg)],
      )
    },
  )

  // Headings
  set heading(numbering: "1")
  show heading.where(level: 1): it => block(width: 100%, above: 2.1em, below: 1.1em, sticky: true, breakable: false, {
    if it.numbering != none {
      context {
        let n = counter(heading).get().first()
        grid(
          columns: (auto, 1fr), column-gutter: 8pt, align: horizon,
          text(font: mono, size: 7.5pt, weight: "medium", fill: t.accent-ink, tracking: 0.08em)[§ #pad2(n)],
          line(length: 100%, stroke: 0.5pt + t.rule),
        )
      }
      v(7pt)
    }
    set par(justify: false, leading: 0.4em)
    text(font: sans, size: 19pt, weight: "bold", fill: t.ink, tracking: -0.018em, hyphenate: false, it.body)
  })
  show heading.where(level: 2): it => block(above: 1.6em, below: 0.8em, sticky: true,
    text(font: sans, size: 12pt, weight: "semibold", fill: t.ink, it.body))

  // Lists
  set enum(
    numbering: n => text(font: mono, size: 7.5pt, weight: "medium", fill: t.accent-ink, pad2(n)),
    indent: 2pt, body-indent: 12pt, spacing: 0.8em,
  )
  set list(marker: text(fill: t.accent)[■], indent: 2pt, body-indent: 10pt)

  // Code
  show raw: set text(font: mono, size: 8.2pt)
  show raw.where(block: true): it => block(
    width: 100%, fill: t.panel, radius: 5pt, inset: (x: 14pt, y: 12pt), stroke: (left: 2pt + t.accent),
    above: 1.4em, below: 1.4em, breakable: false,
    {
      if it.lang != none {
        place(top + right, dx: 6pt, dy: -4pt, text(font: mono, size: 6.5pt, fill: t.muted, tracking: 0.1em, upper(it.lang)))
      }
      set par(justify: false, leading: 0.62em)
      it
    },
  )

  // Math
  show math.equation.where(block: true): set block(above: 1.4em, below: 1.4em)

  // Links & citations
  show link: set text(fill: t.accent-ink)
  show regex("\[\d+(–\d+)?\]"): it => text(font: sans, size: 0.82em, weight: "medium", fill: t.accent-ink, it)

  // Tables (Pandoc 3.1.3 emits tables without table.header, wrapped in align(center))
  set table(
    stroke: (x, y) => (
      top: if y == 0 { 1.1pt + t.ink } else if y == 1 { 0.75pt + t.ink } else { 0.4pt + t.rule },
      bottom: 0.4pt + t.rule,
      left: none,
      right: none,
    ),
    fill: (x, y) => if y == 0 { t.panel } else { none },
  )
  show table: it => block(width: 100%, above: 1.2em, below: 1.4em, {
    set text(font: sans, size: 8.5pt, fill: t.body)
    set par(justify: false, leading: 0.48em)
    set align(left)
    set enum(indent: 0pt, body-indent: 6pt, spacing: 0.35em)
    it
  })
  show table.cell.where(y: 0): set text(font: sans, size: 8.2pt, weight: "semibold", fill: t.ink)
  show table.cell: set align(left)

  cover(meta, t)
  front(meta, t)
  body
  back(meta, t)
}
