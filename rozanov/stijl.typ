// stijl.typ -- hulpfuncties voor de tekstbestanden in tekst/ (geïmporteerd door bouw.py-uitvoer en rozanov.typ).

#let kopletter(body, ..args) = text(font: ("PT Sans", "Ponomar Unicode"), stretch: 75%, ..args, body)
#let rood(body) = text(fill: rgb("#a0201c"), body)

// Koppen: 1 = deel, 2 = afdeling (en het voorwoord), 3 = hoofdstuk, 4 = tussenkop.
#let kop(niveau, body) = heading(level: niveau, outlined: niveau < 4, body)

#let sterren = align(center, block(above: 0.8em, below: 0.8em)[\* #h(0.6em) \* #h(0.6em) \*])

#let tabel(kolommen, ..cellen) = {
  set text(size: 8.5pt)
  set par(justify: false, first-line-indent: 0em, leading: 0.4em)
  block(above: 0.8em, below: 0.8em, table(
    columns: kolommen,
    stroke: 0.4pt,
    inset: (x: 3pt, y: 2.5pt),
    ..cellen,
  ))
}
