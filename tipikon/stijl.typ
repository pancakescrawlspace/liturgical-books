// stijl.typ -- opmaakfuncties voor het Typikon (gebruikt door tipikon.typ en de bestanden in tekst/).
// De opmaak volgt de Synodale druk zoals herdrukt door het Patriarchaat van Moskou (2002):
// kerkslavische letter, rood en zwart, hoofdletters rood, kanttekeningen in de buitenmarge.

#let rood = rgb("#b5241c")
#let cu-letter = ("Ponomar Unicode",)

// Paginaformaat en marges (ook nodig voor de kanttekeningen).
// Gemeten in de scan van de druk van 2002: blad ca. 14,6 × 22,25 cm, zetspiegel 12,9 cm breed,
// regelafstand 7,45 mm (≈ 21,1 pt), 29 regels per bladzijde, ca. 55 tekens per volle regel.
#let pagina-breed = 14.62cm
#let pagina-hoog = 22.25cm
#let marge-binnen = 0.8cm
#let marge-buiten = 1.0cm

// ------------------------------------------------------------------ kerkslavische getallen

// Getal in kerkslavische cijfers met titlo (҃) boven de voorlaatste letter, en ҂ voor duizendtallen.
#let cu(n) = {
  let een = ("", "а", "в", "г", "д", "є", "ѕ", "з", "и", "ѳ")
  let tien = ("", "і", "к", "л", "м", "н", "ѯ", "ѻ", "п", "ч")
  let honderd = ("", "р", "с", "т", "у", "ф", "х", "ѱ", "ѿ", "ц")
  let d = calc.rem(calc.div-euclid(n, 1000), 10)
  let h = calc.rem(calc.div-euclid(n, 100), 10)
  let t = calc.rem(calc.div-euclid(n, 10), 10)
  let e = calc.rem(n, 10)
  let letters = ()
  if h > 0 { letters.push(honderd.at(h)) }
  if t == 1 and e > 0 {
    letters.push(een.at(e)); letters.push("і")
  } else {
    if t > 0 { letters.push(tien.at(t)) }
    if e > 0 { letters.push(een.at(e)) }
  }
  if letters.len() == 0 and d == 0 { return "" }
  let s = ""
  for (i, l) in letters.enumerate() {
    s += l
    if i == calc.max(letters.len() - 2, 0) { s += "\u{0483}" }
  }
  if d > 0 { "҂" + een.at(d) + s } else { s }
}

// ------------------------------------------------------------------ tekens in de lopende tekst

#let r(body) = text(fill: rood, body)
#let raz(body) = text(tracking: 0.12em, body)
// Grote rode beginletter; top-edge zo dat de regel er niet hoger door wordt (1em van de lopende tekst).
#let ini(body) = text(fill: rood, size: 1.45em, top-edge: 0.69em, body)

// Kanttekening in de buitenmarge, op de hoogte van de huidige regel.
#let kant(body, kleur: luma(35%)) = box(width: 0pt, context {
  let x = here().position().x
  let rechts = calc.odd(here().page())
  let breed = marge-buiten - 0.2cm
  let inhoud = text(size: 6.5pt, fill: kleur, top-edge: "cap-height", body)
  if rechts {
    place(dx: pagina-breed - marge-buiten - x + 0.12cm, dy: -0.55em, block(width: breed, align(left, par(leading: 0.15em, inhoud))))
  } else {
    place(dx: -x + 0.08cm, dy: -0.55em, block(width: breed, align(right, par(leading: 0.15em, inhoud))))
  }
})

#let zri = kant([зрѝ], kleur: black)
// Folio en bladzijde van de Synodale druk (bv. «рп҃в ѡ҆б.»), klein en grijs in de marge.
#let folio(l) = kant(l)

// ------------------------------------------------------------------ koppen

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
    move(dy: 0.45em, line(length: 4.2cm)),
    text(fill: rood, size: 15pt)[✠],
    move(dy: 0.45em, line(length: 4.2cm)))
}))

// Titel van het boek boven hoofdstuk 1 (de eerste alinea's van de bron).
#let boektitel(body) = {
  set par(first-line-indent: 0em, justify: false)
  align(center, block(below: 0.6em, text(fill: rood, body)))
}

#let hoofdstuk(num, titel, label: "", tempel: false) = {
  let groot = label in ("gl-01", "gl-48_09", "gl-49", "gl-50", "gl-ttemple")
  if groot and label != "gl-01" { pagebreak(weak: true) }
  if groot { kopsiersel }
  if num != "" and not tempel {
    lopende-kop.update(k => (links: "Гла́ва " + num + ".", rechts: "Гла́ва " + num + "."))
  } else if tempel {
    lopende-kop.update(k => (links: "Хра́мѡвыѧ гла́вы", rechts: "Гла́ва " + num + "."))
  }
  set par(first-line-indent: 0em, justify: false)
  block(above: 1.2em, below: 0.8em, sticky: true, width: 100%, align(center, {
    if num != "" { text(fill: rood, tracking: 0.08em, size: 0.95em)[Гла́ва #num.]; linebreak() }
    text(fill: rood, size: 1.08em, titel)
  }))
  if label != "" { [#metadata(label)#std.label(label)] }
}

#let tussenkop(body) = {
  set par(first-line-indent: 0em, justify: false)
  block(above: 1em, below: 0.6em, sticky: true, width: 100%, align(center, text(fill: rood, body)))
  lopende-kop.update(k => (links: k.links, rechts: body))
}

#let maand(naam, body, label: "") = {
  lopende-kop.update(k => (links: "Мѣ́сѧцъ", rechts: naam))
  set par(first-line-indent: 0em, justify: false)
  block(above: 1.4em, below: 0.6em, sticky: true, width: 100%, align(center, text(fill: rood, size: 1.25em, tracking: 0.04em, body)))
  if label != "" { [#metadata(label)#std.label(label)] }
}

#let rubriek(body) = text(fill: rood, size: 0.93em, body)

// ------------------------------------------------------------------ inhoud

#let inhoudsregel(num, titel, label, sub: false) = {
  set par(first-line-indent: 0em, justify: false)
  block(above: 0.3em, below: 0.3em, context {
    let p = counter(page).at(std.label(label)).first()
    grid(
      columns: (if sub { 2.6em } else { 1.6em }, 1fr, 2.4em),
      text(fill: rood, num),
      [#titel #box(width: 1fr, repeat[.#h(0.15em)])],
      align(right + bottom, cu(p)),
    )
  })
}
