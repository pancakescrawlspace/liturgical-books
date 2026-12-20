// toontekens.typ: de toontekens van pitch-marks.typ en hold.typ voor de
// regels zonder hoogte van stijl.typ. Die twee bestanden komen uit het
// project pitchmarks (shared/, stand van commit 0320a63); daar staat ook hoe
// de tekens werken. pitch-marks.typ is ongewijzigd; in hold.typ zijn kleur,
// dikte en afstand van de streep instelbaar gemaakt (states, met de oude
// waarden als standaard, en `clearance:` per lettergreep, als bij de tekens),
// en lengte en plaats per lettergreep (`length:`, `dx:`).
//
// In stijl.typ heeft tekst geen hoogte: elke afstand gaat van basislijn tot
// basislijn. De doosjes van de toontekens hebben wel hoogte (het teken
// erboven, de streep eronder) en zouden elke regel met tekens omlaag duwen.
// Daarom, met dezelfde namen als in pitch-marks.typ en hold.typ:
// - staat hun eigen reservering van regelhoogte uit (die is voor gewone
//   regels, zie layout.typ in pitchmarks);
// - haalt een negatieve inset elk doosje uit de regelhoogte. In een regel
//   zonder hoogte is het doosje van een teken precies zo hoog als het teken,
//   dat van een aangehouden lettergreep precies zo diep als de streep; het
//   teken zelf wordt getekend waar het stond;
// - staat een teken, als in layout.typ, mark-clearance boven de
//   kapitaalhoogte, gemeten vanaf de basislijn;
// - staat een stapel streepjes (risetwo, falltwo, risethree, fallthree) even
//   hoog als een enkel streepje. In pitch-marks.typ hangt de onderste streep
//   van een stapel van n bij dezelfde clearance n − 1 streephoogtes lager
//   (gemeten: 0,85 em, 0,655 em, 0,475 em boven de basislijn), omdat `low` in
//   stroke-column niet bij de getekende inkt past; hier krijgt een stapel die
//   hoogte bij zijn clearance.
// De streep onder een aangehouden lettergreep is, als het potlood, zwart en
// dun (de dikte van de onderstreping van het lettertype, 61/1000 em), met
// 2/18 em wit tussen basislijn en streep. Heeft de lettergreep een staart
// (g, j, p, q, y), dan zakt de streep met de diepte van die staart mee, zodat
// hij nergens door de letters loopt; ook het potlood gaat daar onderlangs.
// De streep is ten minste één en ten hoogste twee letters lang (0,5 tot 1 em),
// midden onder de lettergreep: het potlood streept de klinkers aan, niet de
// hele lettergreep («geest»: alleen «ee»). `length:` en `dx:` gaan voor.
// Op een streepje (begin en eind van een troparion, rond «Amen.») staan de
// tekens in het boek vlak boven het streepje: #streep(risetwo) laat erboven
// dezelfde ruimte als boven de kapitalen.
//
// Gebruik: #import "toontekens.typ": *  en dan  #show: toontekens

#import "pitch-marks.typ" as pm
#import "hold.typ" as ho

#let toontekens(body) = {
  state("pitchmarks-reserve-line-height").update(false)
  ho.hold-color.update(black)
  ho.hold-thickness.update(0.061em)
  ho.hold-clearance.update(2em / 18)
  context pm.mark-clearance.update(
    measure(text(top-edge: "cap-height", bottom-edge: "baseline")[H]).height
      + pm.mark-clearance.get())
  body
}

#let zonder-hoogte(f) = (..args) => {
  let x = f(..args)
  context box(inset: (top: -measure(x).height), x)
}
#let zonder-diepte(f) = (..args) => {
  let x = f(..args)
  context box(inset: (bottom: -measure(x).height), x)
}

#let gestapeld(f, n) = (body, clearance: auto) => context {
  let c = if clearance == auto { pm.mark-clearance.get() } else { clearance }
  f(body, clearance: c + (n - 1) * pm.rise-height)
}

#let rise = zonder-hoogte(pm.rise)
#let risetwo = zonder-hoogte(gestapeld(pm.risetwo, 2))
#let risethree = zonder-hoogte(gestapeld(pm.risethree, 3))
#let fall = zonder-hoogte(pm.fall)
#let falltwo = zonder-hoogte(gestapeld(pm.falltwo, 2))
#let fallthree = zonder-hoogte(gestapeld(pm.fallthree, 3))
#let risetwice = zonder-hoogte(pm.risetwice)
#let falltwice = zonder-hoogte(pm.falltwice)
#let fallthreespaced = zonder-hoogte(pm.fallthreespaced)
#let plusrise = zonder-hoogte(pm.plusrise)
#let plusfall = zonder-hoogte(pm.plusfall)
#let level = zonder-hoogte(pm.level)
#let level-bottom = zonder-hoogte(pm.level-bottom)
#let spaced-left = zonder-hoogte(pm.spaced-left)
#let spaced-center = zonder-hoogte(pm.spaced-center)
#let (up-stroke, down-stroke, flat-stroke) = (pm.up-stroke, pm.down-stroke, pm.flat-stroke)

// De streep zakt onder de staart van g, j, p, q, y, als die boven de streep
// staat: «geest» heeft zijn streep onder «ee», dus gewoon onder de basislijn.
// Een letter op de basislijn reikt hooguit 0,015 em lager (de o), een staart
// 0,2 em; wat minder dan 0,05 em zakt telt niet, zodat de strepen van één
// woord gelijk liggen.
// Bij `hold` (niet bij hold-wide en hold-exact, die hun lengte uit de
// lettergreep halen) ligt de lengte tussen streep-min en streep-max.
#let streep-min = 0.5em
#let streep-max = 1em

#let inkt-diepte(x) = measure({ set text(top-edge: "baseline", bottom-edge: "bounds"); x }).height

// Hoe diep de letters boven de streep (van a tot b, gemeten vanaf het begin
// van de lettergreep) onder de basislijn reiken. Per letter, met de breedte
// van elke letter, en 0,1 em naar links: de staart van de j krult 0,08 em
// onder de letter ervoor. Is de lettergreep geen gewone tekst, dan telt de
// hele lettergreep.
#let staart-boven(body, a, b) = {
  if not body.has("text") { return inkt-diepte(body) }
  let x = 0pt
  let d = 0pt
  for letter in body.text.clusters() {
    let w = measure(letter).width
    if x + w > a and x - 0.1em.to-absolute() < b { d = calc.max(d, inkt-diepte(letter)) }
    x += w
  }
  d
}

#let onderstreping(f, begrensd: false) = (body, clearance: auto, length: auto, dx: 0pt) => context {
  let c = if clearance == auto { ho.hold-clearance.get() } else { clearance }
  let w = measure(body).width
  let dx = dx.to-absolute()
  let l = if length != auto { length.to-absolute() } else if begrensd {
    calc.min(calc.max(w - ho.hold-gap.to-absolute(), streep-min.to-absolute()), streep-max.to-absolute())
  } else { auto }
  let diepte = if l == auto { inkt-diepte(body) } else {
    let a = (w - l) / 2 + dx
    staart-boven(body, a, a + l)
  }
  let staart = if diepte > 0.05em.to-absolute() { diepte } else { 0pt }
  f(body, clearance: c + staart, length: l, dx: dx)
}

#let hold = zonder-diepte(onderstreping(ho.hold, begrensd: true))
#let hold-wide = zonder-diepte(onderstreping(ho.hold-wide))
#let hold-exact = zonder-diepte(onderstreping(ho.hold-exact))

// Een teken boven een streepje: zoveel boven de bovenkant van het streepje
// als een ander teken boven de kapitaalhoogte staat.
#let streep(teken) = context {
  let hoogte(s) = measure(text(top-edge: "bounds", bottom-edge: "baseline", s)).height
  let afstand = pm.mark-clearance.get() - measure(text(top-edge: "cap-height", bottom-edge: "baseline")[H]).height
  teken(clearance: hoogte[–] + afstand)[–]
}
