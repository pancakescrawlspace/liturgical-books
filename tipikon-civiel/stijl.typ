// stijl.typ -- opmaakfuncties voor het Typikon in burgerlijk schrift (tipikon-civiel.typ en tekst/).
// Zelfde bladformaat als de kerkslavische uitgave in ../tipikon (naar de druk van 2002), maar in
// Old Standard, met ruimere marges en Arabische paginanummers.

#let rood = rgb("#b5241c")
#let pagina-breed = 14.62cm
#let pagina-hoog = 22.25cm
#let marge-binnen = 1.6cm
#let marge-buiten = 2.0cm
#let marge-boven = 1.9cm
#let marge-onder = 1.9cm

// Begin een kop niet onderaan een bladzijde: een onbreekbaar leeg blok van de gevraagde hoogte gaat
// naar de volgende bladzijde als het niet meer past; de negatieve ruimte erna heft het weer op.
#let ruimte(nodig) = {
  block(height: nodig, breakable: false, above: 0pt, below: 0pt)
  v(-nodig, weak: false)
}

#let r(body) = text(fill: rood, body)
// Aanvulling uit de kerkslavische tekst (door Azboeka very weggelaten), tussen punthaken.
#let punthaak(c) = text(font: "New Computer Modern Math", fill: luma(35%), c)
#let aanvulling(body) = [#punthaak[⟨]#body#punthaak[⟩]]
// Alinea die bij de volgende tabel hoort: niet afbreken, bij de tabel houden.
#let voor-tabel(body) = block(breakable: false, sticky: true, above: 0.6em, below: 0.6em, body)
#let cu(body) = text(font: "Ponomar Unicode", body)
// Grote rode beginletter; top-edge zo dat de regel er niet hoger door wordt.
#let ini(body) = text(fill: rood, size: 1.4em, top-edge: 0.715em, body)

// Kanttekening in de buitenmarge, op de hoogte van de huidige regel.
#let kant(body, kleur: black) = box(width: 0pt, context {
  let x = here().position().x
  let rechts = calc.odd(here().page())
  let breed = marge-buiten - 0.2cm
  let inhoud = text(size: 7.5pt, fill: kleur, top-edge: "cap-height", body)
  if rechts {
    place(dx: pagina-breed - marge-buiten - x + 0.12cm, dy: -0.55em, block(width: breed, align(left, inhoud)))
  } else {
    place(dx: -x + 0.08cm, dy: -0.55em, block(width: breed, align(right, inhoud)))
  }
})
#let zri = kant[зри]
#let smotri = kant[смотри]
// Маркова глава: het teken van de druk, rood
#let mrk = text(fill: rood, font: "Ponomar Unicode")[🕅]

// ------------------------------------------------------------------ lopende kop op één regel

// Platte tekst van een kop (zonder kanttekeningen en opmaak), voor de lopende kop.
#let platte(c) = {
  if c == none { "" }
  else if type(c) == str { c }
  else if c.func() in (box, place, metadata, footnote) { "" }
  else if c.has("text") { platte(c.text) }
  else if c.has("children") { (("",) + c.children.map(platte)).join() }
  else if c.has("body") { platte(c.body) }
  else if c.func() == [ ].func() { " " }
  else { "" }
}

// Lopende kop: nooit over twee regels. Te lang → afgebroken bij een woordgrens, met beletselteken.
// opmaak: functie die de tekst opmaakt (korps, spatiëring); nodig om de breedte te meten.
#let eenregel(body, max, opmaak) = {
  let s = platte(body).replace(regex("\s+"), " ").trim()
  if measure(opmaak(s)).width <= max { return opmaak(s) }
  let w = s.split(" ")
  while w.len() > 1 and measure(opmaak(w.join(" ") + "…")).width > max { w = w.slice(0, -1) }
  opmaak(w.join(" ").trim(regex("[,.:;]+"), at: end) + "…")
}

#let lopende-kop = state("lopende-kop", (links: "", rechts: ""))

#let kopsiersel = align(center, block(above: 0.4em, below: 0.9em, {
  set line(stroke: 0.7pt + rood)
  stack(dir: ltr, spacing: 0.4em,
    move(dy: 0.45em, line(length: 3.8cm)),
    text(fill: rood, size: 13pt)[✠],
    move(dy: 0.45em, line(length: 3.8cm)))
}))

#let hoofdstuk(num, titel, label: "") = {
  let groot = label in ("p1", "p48", "p49", "p50", "p61")
  if groot and label != "p1" { pagebreak(weak: true) }
  if groot { kopsiersel }
  let kort = if num != "" { num + "." } else { titel }
  // het hoofdstuknummer staat als Romeins cijfer boven de titel; het gaat mee als supplement van de kop
  let rom = if num != "" { numbering("I", int(num.split(" ").last())) } else { none }
  if not groot { ruimte(9em) }
  lopende-kop.update(k => (links: kort, rechts: kort))
  [#metadata((links: kort, rechts: kort)) <kop-hier>]
  heading(level: 1, supplement: rom, titel)
  if label != "" { [#metadata(label)#std.label(label)] }
}

#let afdeling(body) = {
  ruimte(7em)
  heading(level: 2, body)
  lopende-kop.update(k => (links: k.links, rechts: body))
  context [#metadata((links: lopende-kop.get().links, rechts: body)) <kop-hier>]
}

// num: Romeins nummer van een hoofdstuk van de tempelhoofdstukken («XIV»), of none
#let tussenkop(body, num: none) = { ruimte(9em); heading(level: 3, outlined: false, supplement: num, body) }

#let onderschrift(body) = align(center, block(above: 0.2em, below: 0.8em, text(fill: rood, size: 0.92em, body)))

#let tabel(kolommen, ..cellen) = {
  set text(size: 0.85em)
  set par(justify: false, first-line-indent: 0em, leading: 0.25em)
  block(above: 0.8em, below: 0.8em, table(columns: kolommen, stroke: 0.4pt + luma(40%), inset: (x: 3pt, y: 3pt), ..cellen))
}
