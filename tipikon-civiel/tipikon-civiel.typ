// tipikon-civiel.typ -- Типикон, сиесть Устав, in burgerlijk schrift, gezet naar de tekst op Azboeka very
// (overzetting van de uitgave van het Patriarchaat van Moskou, 2002), in dezelfde bladspiegel als de
// kerkslavische uitgave in ../tipikon.
//
// Compileren met:  typst compile --font-path fonts tipikon-civiel.typ
// De tekst in tekst/*.typ wordt gemaakt met:  python3 bouw.py

#import "stijl.typ": *

#set document(title: "Типикон, сиесть Устав (гражданским шрифтом)")

#set page(
  width: pagina-breed,
  height: pagina-hoog,
  margin: (top: marge-boven, bottom: marge-onder, inside: marge-binnen, outside: marge-buiten),
  header-ascent: 35%,
  numbering: "1",
  header: context {
    let p = here().page()
    if p <= 2 { return }
    // een hoofdstuk of afdeling die op deze bladzijde begint, gaat voor de doorlopende kop
    let hier = query(<kop-hier>).filter(m => m.location().page() == p)
    let k = if hier.len() > 0 { hier.first().value } else { lopende-kop.get() }
    let nr = counter(page).display()
    set text(size: 8.5pt, tracking: 0.08em, fill: black, top-edge: "cap-height", hyphenate: false)
    // ruimte voor de paginanummers aan weerszijden
    let max = pagina-breed - marge-binnen - marge-buiten - 2.4cm
    let opmaak = s => text(size: 8.5pt, tracking: 0.08em, s)
    if calc.odd(p) {
      grid(columns: (1fr, auto, 1fr), [], eenregel(k.rechts, max, opmaak), align(right, text(fill: rood, nr)))
    } else {
      grid(columns: (1fr, auto, 1fr), text(fill: rood, nr), eenregel(k.links, max, opmaak), [])
    }
  },
  footer: none,
)

// top-edge 1em: afstand tussen de grondlijnen = korps + leading (11,5 + 3 = 14,5 pt).
#set text(font: ("Old Standard TT", "Ponomar Unicode"), size: 11.5pt, lang: "ru", hyphenate: true, top-edge: 1em, costs: (widow: 1000%, orphan: 1000%))
// Elke alinea springt in, ook de eerste na een kop, zoals in de druk van 2002 (die weinig alinea's heeft).
#set par(justify: true, leading: 3pt, spacing: 3pt, first-line-indent: (amount: 1.2em, all: true))

// Romeins hoofdstuknummer (het supplement van de kop) boven de titel, de titel kleiner eronder.
// (supplement: none komt als lege inhoud terug, vandaar ook [])
#let kopnummer(it) = if it.supplement not in (none, auto, []) { it.supplement } else { none }

#show heading: it => {
  set par(first-line-indent: 0em, justify: false, leading: 0.4em)
  set text(hyphenate: false, fill: rood)
  let nr = kopnummer(it)
  if it.level == 1 {
    block(above: 1.4em, below: 0.9em, sticky: true, width: 100%, align(center, {
      if nr != none { block(below: 0.55em, text(size: 1.45em, tracking: 0.06em, nr)) }
      // de titel onder het nummer: kleiner en niet vet
      if nr != none { text(size: 1.05em, weight: "regular", it.body) } else { text(size: 1.15em, it.body) }
    }))
  } else if it.level == 2 {
    block(above: 1.2em, below: 0.6em, sticky: true, width: 100%, align(center, text(size: 1.05em, tracking: 0.03em, it.body)))
  } else {
    if nr != none {
      // tempelhoofdstukken: nummer gecentreerd, de titel als rode uitgevulde alinea, zoals in de druk
      block(above: 1em, below: 0.5em, sticky: true, width: 100%, {
        align(center, block(below: 0.4em, text(size: 1.15em, tracking: 0.05em, nr)))
        set par(justify: true, first-line-indent: (amount: 1.2em, all: true))
        set text(weight: "regular", hyphenate: true)
        par(it.body)
      })
    } else {
      block(above: 1em, below: 0.5em, sticky: true, width: 100%, align(center, it.body))
    }
  }
}

// ------------------------------------------------------------------ titelpagina

#page(header: none)[
  #set par(first-line-indent: 0em, justify: false)
  #v(3cm)
  #align(center)[
    #text(size: 30pt, font: "Ponomar Unicode")[☦]
    #v(0.5cm)
    #text(fill: rood, size: 40pt, tracking: 0.02em)[ТИПИКОН,]
    #v(0.1cm)
    #text(size: 14pt)[сиесть]
    #v(0.1cm)
    #text(fill: rood, size: 30pt)[УСТАВ.]
    #v(0.6cm)
    #text(size: 11pt)[(гражданским шрифтом)]
    #v(0.8cm)
    #kopsiersel
  ]
  #v(1fr)
]

// ------------------------------------------------------------------ verantwoording

#page(header: none)[
  #set par(first-line-indent: 0em, justify: true)
  #set text(size: 8.5pt)
  #v(1fr)
  Типикон, сиесть Устав. Текст гражданским шрифтом по порталу «Азбука веры»
  (#link("https://azbyka.ru/otechnik/Pravoslavnoe_Bogosluzhenie/tipikon/")[azbyka.ru]), где указан источник:
  Типикон сиесть устав. — М.: Издательский Совет Русской Православной Церкви, 2002. — 1200 с.
  ISBN 5-94625-037-X.

  #v(0.4em)
  Набрано заново шрифтом Old Standard; знаки Типикона (#cu[🕀 🕁 🕂 🕃]) и знак марковой главы (#mrk) —
  шрифтом Ponomar Unicode. Киноварь (красный цвет) — по разметке «Азбуки веры». На полях: «зри»,
  «смотри» — как в печатном издании. Размер страницы — как в церковнославянском наборе того же Типикона.

  #v(0.4em)
  Места, опущенные в тексте «Азбуки веры» (главным образом последование малой вечерни в субботу
  вечера), восполнены по церковнославянскому тексту издания 2002 года, переложенному гражданским
  шрифтом, и заключены в угловые скобки: #aanvulling[…].
  #counter(page).update(0)
]

// ------------------------------------------------------------------ inhoud

#{
  set par(first-line-indent: 0em, justify: false)
  set text(size: 9.5pt)
  kopsiersel
  align(center, text(fill: rood, size: 13pt)[Оглавление последований святыя книги сея.])
  v(0.6em)
  show outline.entry.where(level: 1): set block(above: 0.5em)
  show outline.entry.where(level: 1): set text(fill: black)
  // Romeins hoofdstuknummer vet vóór de titel, in één doorlopende regel
  show outline.entry.where(level: 1): it => {
    let nr = kopnummer(it.element)
    link(it.element.location(), it.indented(none, if nr != none [#text(weight: "bold")[#nr.] #it.inner()] else { it.inner() }))
  }
  // afdelingen (maanden, weken) ingesprongen onder hun hoofdstuk; afgebroken regels nog iets verder
  show outline.entry.where(level: 2): it => link(it.element.location(),
    pad(left: 1.4em, par(hanging-indent: 1.4em, it.inner())))
  outline(title: none, depth: 2, indent: 1.4em)
}
#pagebreak()

// ------------------------------------------------------------------ tekst

#include "tekst/alles.typ"
