// Whitepaper Studio — reusable diagram primitives (built on fletcher).
#import "@preview/fletcher:0.5.8" as fletcher: diagram, node, edge
#import "core.typ": *

#let node-style(t, kind) = (
  default: (fill: white, stroke: 0.6pt + t.line, color: t.ink),
  accent: (fill: t.accent, stroke: none, color: t.dark),
  soft: (fill: t.accent-soft, stroke: 0.6pt + t.accent, color: t.ink),
  dark: (fill: t.ink, stroke: none, color: white),
  ghost: (fill: none, stroke: (paint: t.line, thickness: 0.6pt, dash: "dashed"), color: t.line),
  label: (fill: none, stroke: none, color: t.muted),
).at(kind)

// A box node. `kind` picks one of the styles above.
#let wn(t, pos, label, name: none, kind: "default", width: auto, ..args) = {
  let s = node-style(t, kind)
  node(
    pos, text(fill: s.color, label), name: name,
    fill: s.fill, stroke: s.stroke, corner-radius: 2.5pt, inset: 5pt, width: width, ..args,
  )
}

// Small mono caption inside a diagram (e.g. group titles).
#let wl(t, pos, label, ..args) = node(
  pos, text(font: mono, size: 5.6pt, weight: "medium", fill: t.accent-ink, tracking: 0.12em, upper(label)),
  stroke: none, fill: none, inset: 2pt, ..args,
)

// A tinted group that encloses other nodes.
#let wg(t, enclose, name: none, ..args) = node(
  enclose: enclose, name: name, fill: t.accent-soft, stroke: 0.7pt + t.accent,
  corner-radius: 5pt, inset: 7pt, snap: false, ..args,
)

// Arrow in brand colour.
#let ar(t, ..args) = edge(..args, "-|>", stroke: 0.8pt + t.accent)
// Plain connector line.
#let ln(t, ..args) = edge(..args, "-", stroke: 0.7pt + t.line)

// Small pill used inside block nodes.
#let pill(t, body) = box(
  fill: white, stroke: 0.5pt + t.line, radius: 2pt, inset: (x: 5pt, y: 3pt), text(size: 6.5pt, body),
)
