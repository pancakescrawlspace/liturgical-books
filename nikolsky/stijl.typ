// stijl.typ -- hulpfuncties voor de tekstbestanden in tekst/ (gemaakt door bouw.py) en nikolsky.typ.

#let rood(body) = text(fill: rgb("#a0201c"), body)

// Koppen: 1 = deel, 2 = afdeling, 3 = hoofdstuk, 4 = paragraaf, 5 = tussenkop (niet in de inhoud).
#let kop(niveau, body) = heading(level: niveau, outlined: niveau < 5, body)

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

#let figuur(pad) = align(center, block(above: 0.9em, below: 0.4em, image(pad, height: 3.2cm)))
#let onderschrift(body) = align(center, block(below: 0.9em, text(size: 9pt, style: "italic", body)))
#let ondertekening(body) = align(right, block(above: 0.4em, below: 0.9em, text(style: "italic", body)))
