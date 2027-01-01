// kalender.typ -- compacte jaarkalender (A4, drie kolommen) uit JAAR.csv van bouw.py.
// Wordt gebruikt door JAAR.typ; compileren met:  typst compile 2027.typ
// De korte namen van dagen en feesten staan in kort.csv; zonder korte naam verschijnt de volledige.

#let rood = rgb("#a3201d")
#let maanden = ("januari", "februari", "maart", "april", "mei", "juni", "juli", "augustus", "september",
  "oktober", "november", "december")
#let weekdagen = ("ma", "di", "wo", "do", "vr", "za", "zo")
#let rollen = ("за упокой": "overledenen", "мертвым": "overledenen", "отцев": "vaders",
  "преподобным": "monastieke heiligen")
#let rol(r) = {
  let r = lower(r)
  if r in rollen { rollen.at(r) } else if r.starts-with("богород") { "Moeder Gods" } else { "heilige" }
}

#let kalender(jaar, korps: 7.4pt) = {
  let kort = (:)
  for r in csv("kort.csv", row-type: dictionary) { kort.insert(r.sleutel, r.kort) }
  let per-dag = (:)
  for r in csv(str(jaar) + ".csv", row-type: dictionary) {
    per-dag.insert(r.datum, per-dag.at(r.datum, default: ()) + (r,))
  }

  set document(title: [Lezingen #jaar])
  // Boven iedere kolom de eerste en de laatste dag die erin staan.
  set page(paper: "a4", margin: (x: 7mm, top: 10.5mm, bottom: 6mm), columns: 3, header-ascent: 1.2mm,
    header: context {
      let op = query(<dag>).filter(e => e.location().page() == here().page())
      let breedte = (page.width - 14mm + 3mm) / 3
      let bereik(k) = {
        let ds = op.filter(e => calc.floor((e.location().position().x - 7mm) / breedte) == k).map(e => e.value)
        if ds == () { return [] }
        let (a, b) = (ds.first(), ds.last())
        [#a.van #maanden.at(a.maand - 1) – #b.tot #maanden.at(b.maand - 1)]
      }
      set text(size: 9pt)
      grid(columns: (1fr,) * 3, column-gutter: 3mm,
        [*Lezingen #jaar* #h(1fr) #bereik(0)], align(center, bereik(1)),
        [#bereik(2) #h(1fr) #here().page()/#counter(page).final().first()])
    })
  set columns(gutter: 3mm)
  set text(size: korps, lang: "nl", font: "Libertinus Serif", hyphenate: false, number-type: "lining")
  set par(leading: 0.34em, spacing: 0.34em, justify: false)

  let klein(b) = text(size: 0.78em, fill: luma(30%), b)
  let merk(t) = text(size: 0.74em, weight: "bold", fill: if t == "OCA" { rgb("#1a4f8b") } else { rood }, upper(t))
  // Eén lezing; breekt alleen af na een komma of puntkomma tussen de verzen.
  let lezing(r, met-rol: false) = {
    let verzen = r.verzen.replace(regex("([a-z])\. "), m => m.captures.first() + "\u{00a0}").replace("–", "–\u{2060}").replace(",", ",\u{200b}")
    [#r.boek.replace(" ", "\u{202f}")\u{00a0}#verzen]
    if r.nr != "" { [\u{202f}#klein[(#r.nr)]] }
    if met-rol and r.rol != "" { [ ]; klein(emph(rol(r.rol))) }
  }
  let reeks(rs, ..a) = rs.map(r => lezing(r, ..a)).join[; ]
  let zelfde(r) = (r.soort, r.boek, r.verzen, r.nr, r.rol)

  // Alles van één dag, zonder de datum.
  let inhoud(rs, wd) = {
    let door(t, s) = rs.filter(r => r.traditie == t and r.soort == s and r.herkomst == "doorlopend")
    let gelijk(s) = door("OCA", s).map(zelfde) == door("Hiob", s).map(zelfde)
    let delen = ()
    let dag = rs.first().dag
    let naam = if dag in kort { kort.at(dag) }
      else if dag.starts-with(regex("[Zz]ondag \d")) { "Zondag " + dag.match(regex("\d+")).text }
      else if wd == 1 and dag.starts-with("week") and not dag.contains("Pasen") { "Week " + dag.slice(5) }
      else { "" }
    let samen = ("A", "E").filter(gelijk).map(s => door("OCA", s)).flatten()
    let kop = (if naam != "" { strong(naam) }, if samen != () { reeks(samen, met-rol: true) }).filter(x => x != none)
    if kop != () { delen.push(kop.join[ ]) }
    for t in ("OCA", "Hiob") {
      let eigen = ("A", "E").filter(s => not gelijk(s)).map(s => door(t, s)).flatten()
      let feest = ()
      let ids = rs.filter(r => r.traditie == t and r.herkomst != "doorlopend").map(r => r.id).dedup()
      for i in ids {
        let f = rs.filter(r => r.traditie == t and r.id == i and r.herkomst != "doorlopend")
        feest.push[#emph(kort.at(i, default: f.first().naam)) #reeks(f)]
      }
      let stukken = (if eigen != () { reeks(eigen, met-rol: true) },).filter(x => x != none) + feest
      if stukken != () { delen.push[#merk(t)~#stukken.join[. ]] }
    }
    delen.join(linebreak())
  }

  let juliaans(d) = d - duration(days: 13)                       // 1900–2099
  let regel(van, tot, wd, oud, body, maand, zondag: false) = block(
    width: 100%, above: 0pt, below: 0pt, inset: (top: 0.16em, bottom: 0.26em), breakable: false,
    stroke: (bottom: if zondag { 0.5pt + luma(45%) } else { 0.25pt + luma(80%) }),
    grid(columns: (1.75em, 1fr), column-gutter: 0.35em,
      align(right, text(weight: "bold", fill: if zondag { rood } else { black })[#van]),
      [#metadata((maand: maand, van: van, tot: tot))<dag>#text(fill: if zondag { rood } else { black }, wd) #klein(oud)#h(0.5em)#body]))

  let maand(m) = {
    block(width: 100%, above: 0.55em, below: 0.25em, sticky: true,
      align(center, text(size: 1.35em, weight: "bold")[#maanden.at(m - 1)]))
    let d = datetime(year: jaar, month: m, day: 1)
    while d.month() == m {
      let rs = per-dag.at(d.display(), default: ())
      let o = juliaans(d)
      let wd = d.weekday()
      if rs == () {                                              // dagen zonder lezingen samen op één regel
        let e = d
        while true {
          let n = e + duration(days: 1)
          if n.month() != m or n.display() in per-dag or n.weekday() == 1 { break }
          e = n
        }
        let bereik(a, b) = if d == e [#a] else [#a–#b]
        regel(d.day(), e.day(), [#if d != e [*–#e.day()* ]#bereik(weekdagen.at(wd - 1), weekdagen.at(e.weekday() - 1))],
          bereik(o.day(), juliaans(e).day()), klein[geen Apostel of Evangelie], m, zondag: e.weekday() == 7)
        d = e
      } else {
        regel(d.day(), d.day(), weekdagen.at(wd - 1), [#o.day()], inhoud(rs, wd), m, zondag: wd == 7)
      }
      d += duration(days: 1)
    }
  }

  block(width: 100%, below: 0.4em, text(size: 0.9em)[
    Apostel en Evangelie van de Liturgie. #merk("OCA"): Orthodox Church in America, nieuwe kalender.
    #merk("Hiob"): klooster van de H. Hiob van Potsjajev, München, oude kalender. Zonder merk: voor beide gelijk.
    Op sommige feesten en zondagen vervalt de doorlopende lezing; dan staat alleen die van het feest er.
    #klein[Grijs na de weekdag]: datum oude stijl; #klein[(tussen haakjes)]: zatsjalonummer. _Cursief_: feest.
    Berekend, niet door OCA of klooster uitgegeven; onzekerheden staan in README.md.
  ])
  for m in range(1, 13) { maand(m) }
}
