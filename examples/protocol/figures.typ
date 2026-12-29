// Example architecture diagram using template/diagrams.typ helpers.
#import "/template/core.typ": *
#import "/template/diagrams.typ": *

#let fig-architecture() = context {
  let t = wp-theme.get()
  wp-figure(
    float: false,
    caption: [High-level settlement flow: users submit signed intents, solvers route liquidity, and final state commits on-chain.],
    {
      set text(font: sans, size: 6.8pt)
      diagram(
        spacing: (14mm, 8mm),
        wn(t, (0, 0), [*User Wallet*\ signed intent], name: <user>, kind: "dark", width: 30mm),
        wn(t, (1, 0), [*Router Network*\ quote & verify], name: <router>, kind: "accent", width: 32mm),
        wn(t, (2, 0), [*Settlement Layer*\ atomic commit], name: <chain>, kind: "soft", width: 32mm),
        ar(t, <user>, <router>, text(fill: t.accent-ink, size: 5.8pt)[intent], label-side: left, label-sep: 3pt),
        ar(t, <router>, <chain>, text(fill: t.accent-ink, size: 5.8pt)[batch tx], label-side: left, label-sep: 3pt),
      )
    },
  )
}
