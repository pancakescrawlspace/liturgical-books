// toontekens.typ: de toontekens van pitch-marks.typ en hold.typ voor de
// regels zonder hoogte van stijl.typ. Die twee bestanden komen ongewijzigd
// uit het project pitchmarks (shared/, stand van commit 0320a63); daar staat
// ook hoe de tekens werken.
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
// Op een streepje (begin en eind van een troparion, rond «Amen.») staan de
// tekens in het boek vlak boven het streepje: #streep(risetwo) laat erboven
// dezelfde ruimte als boven de kapitalen.
//
// Gebruik: #import "toontekens.typ": *  en dan  #show: toontekens

#import "pitch-marks.typ" as pm
#import "hold.typ" as ho

#let toontekens(body) = {
  state("pitchmarks-reserve-line-height").update(false)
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

#let hold = zonder-diepte(ho.hold)
#let hold-wide = zonder-diepte(ho.hold-wide)
#let hold-exact = zonder-diepte(ho.hold-exact)

// Een teken boven een streepje: zoveel boven de bovenkant van het streepje
// als een ander teken boven de kapitaalhoogte staat.
#let streep(teken) = context {
  let hoogte(s) = measure(text(top-edge: "bounds", bottom-edge: "baseline", s)).height
  let afstand = pm.mark-clearance.get() - measure(text(top-edge: "cap-height", bottom-edge: "baseline")[H]).height
  teken(clearance: hoogte[–] + afstand)[–]
}
