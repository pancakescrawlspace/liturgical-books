// stijl.typ: opmaak voor een herzetting bladzijde voor bladzijde en regel
// voor regel van een gedrukt boek, zwart met rode rubrieken. Alle maten zijn
// parameters: meet ze in het boek en op de rechtgezette foto's (zie
// voorbewerking.py). Gebruik, met lectorwijding.typ als voorbeeld:
//
//   #import "stijl.typ": opmaak
//   #let (boek, bladzijde, wit, wie, kopje, ..) = opmaak(kopregel: [TITEL], ...)
//   #show: boek
//   #bladzijde(12)[ ... ]
//
// Regels zonder hoogte: elke afstand gaat van basislijn tot basislijn, zoals
// hij in het boek te meten is. Elke regel eindigt met « \» waar hij in de
// druk eindigt, en wordt toch uitgevuld.

#let opmaak(
  kopregel: none,        // tekst van de kopregel, in rood, midden; het
                         // bladzijdenummer staat aan de buitenkant
  blad: (126mm, 181mm),  // breedte en hoogte
  binnen: 21.5mm,        // marge aan de rug
  buiten: 12.5mm,
  boven: 14mm,           // tot de basislijn van de kopregel
  onder: 12mm,
  letter: "TeX Gyre Schola",
  korps: 10.65pt,
  taal: "nl",
  rood: rgb("#c0281e"),
  regel: 4.18mm,         // afstand tussen de basislijnen
  kopwit: 2,             // van de kopregel tot de eerste regel, in regels
  tab: 11.6mm,           // tekst na een rode aanduiding (wie), en de kopjes
  alinea: 3.5mm,         // inspringing van een nieuwe alinea
  inspringen: (left: 5.8mm, right: 4.8mm),  // van de rubrieken
  ruim: 1.5,             // regelafstand in troparion(), in regels
) = {
  let boek(body) = {
    set page(width: blad.at(0), height: blad.at(1), numbering: "1",
             header: none, footer: none)
    set text(font: letter, size: korps, tracking: 0.01em, lang: taal,
             hyphenate: false, top-edge: "baseline", bottom-edge: "baseline")
    set par(justify: true, leading: regel, spacing: regel)
    set block(spacing: regel)
    set linebreak(justify: true)
    // Het sterretje van de letter is klein en hoog; in de druk is het groot.
    show "*": set text(size: 1.3em, baseline: 0.12em)
    body
  }

  // Kapitalen van de kopjes en de kopregel, iets gespatieerd als in de druk.
  let kapitalen(body) = text(tracking: 0.02em, body)

  // Extra wit: de afstand tot de vorige basislijn wordt n regels.
  let wit(n) = v((n - 1) * regel)

  // Een bladzijde van het boek. Oneven nummers zijn rechterbladzijden: de
  // rug links. (Typst zelf telt hiervoor de bladen van de PDF, niet de
  // nummers.)
  let bladzijde(nr, body) = {
    let (links, rechts) = if calc.odd(nr) { (binnen, buiten) } else { (buiten, binnen) }
    counter(page).update(nr)
    page(margin: (left: links, right: rechts, top: boven, bottom: onder), {
      grid(
        columns: (1fr, auto, 1fr),
        if calc.even(nr) [#nr],
        text(fill: rood, kapitalen(kopregel)),
        if calc.odd(nr) { align(right)[#nr] },
      )
      wit(kopwit)
      body
    })
  }

  (
    boek: boek,
    bladzijde: bladzijde,
    kapitalen: kapitalen,
    wit: wit,
    // Een rode aanduiding vooraan de regel («B.», de toon «t.3»).
    wie: l => box(width: tab, text(fill: rood, l)),
    kopje: body => pad(left: tab, kapitalen(body)),
    // Blokken over de volle breedte: anders krimpen ze om hun inhoud en
    // valt er niets uit te vullen.
    rubriek: body => block(width: 100%, inset: inspringen, text(fill: rood, body)),
    troparion: body => block(width: 100%, {
      set par(leading: ruim * regel)
      body
    }),
    // Tegen de rechterkantlijn, achter de tekst van de regel.
    rechts: body => [#h(1fr) #body],
    // Laatste regel van een bladzijde midden in een alinea: ook uitvullen.
    door: linebreak(),
    regel: regel,
    tab: tab,
    alinea: alinea,
    rood: rood,
  )
}
