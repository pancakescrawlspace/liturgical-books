// rozanov.typ -- В. Розанов, «Богослужебный устав Православной Церкви» (Москва, 1902),
// opnieuw gezet naar de tekst op Azboeka very, met een opmaak die de oorspronkelijke
// uitgave bij benadering volgt.
//
// Compileren met:  typst compile --font-path fonts rozanov.typ
// De tekst in tekst/*.typ wordt gemaakt met:  python3 bouw.py

#set document(
  title: "Богослужебный устав Православной Церкви",
  author: "Василий Розанов",
)

// Lettertypen: Old Standard (naar de Russische boekletter van rond 1900) voor de
// tekst, PT Sans Narrow voor de koppen (zoals de smalle schreefloze koppen van het
// origineel), Ponomar Unicode voor de tekens van het Typikon (🕀 🕁 🕂 🕃).
#let tekstletter = ("Old Standard TT", "Ponomar Unicode")
#import "stijl.typ": *

// Bladspiegel naar de scan van de druk van 1902 (gemeten): blad 14,05 × 17,93 cm, zetspiegel
// 10,6 cm breed, regelafstand 3,73 mm (≈ 10,6 pt), ca. 63 tekens per volle regel.
#set page(
  width: 14.05cm,
  height: 17.93cm,
  margin: (top: 1.2cm, bottom: 0.9cm, x: 1.73cm),
  header-ascent: 45%,
  header: context {
    // voetnoten per bladzijde opnieuw nummeren, zoals in het origineel
    counter(footnote).update(0)
    if counter(page).get().first() > 2 {
      align(center, text(size: 8.5pt)[— #counter(page).display() —])
    }
  },
)
// top-edge 1em: de afstand tussen de grondlijnen is dan korps + leading (10,1 + 0,47 = 10,57 pt).
#set text(font: tekstletter, size: 10.1pt, lang: "ru", hyphenate: true, top-edge: 1em)
#set par(justify: true, leading: 0.47pt, spacing: 0.47pt, first-line-indent: (amount: 1.6em, all: true))

#set footnote(numbering: "1)")
#set footnote.entry(
  separator: line(length: 25%, stroke: 0.4pt),
  gap: 0.35em,
  indent: 0em,
)
// voetnoten: regelafstand 3,05 mm (≈ 8,65 pt)
#show footnote.entry: set text(size: 8pt)
#show footnote.entry: set par(leading: 0.65pt, spacing: 0.65pt, first-line-indent: (amount: 1.2em, all: true))

#show heading: it => {
  set par(first-line-indent: 0em, justify: false)
  if it.level == 1 {
    pagebreak(weak: true)
    v(2.5em)
    align(center, kopletter(weight: "bold", size: 15pt, it.body))
    v(1.5em)
  } else if it.level == 2 {
    v(1.2em, weak: true)
    align(center, kopletter(weight: "bold", size: 12pt, it.body))
    v(0.9em, weak: true)
  } else if it.level == 3 {
    v(0.9em, weak: true)
    align(center, kopletter(weight: "bold", size: 11pt, it.body))
    v(0.6em, weak: true)
  } else {
    v(0.45em, weak: true)
    align(center, text(style: "italic", it.body))
    v(0.3em, weak: true)
  }
}

// ------------------------------------------------------------------ titelpagina

#page(header: none, margin: (x: 1.8cm, top: 2cm, bottom: 1.8cm))[
  #set par(first-line-indent: 0em, justify: false)
  #align(center)[
    #kopletter(size: 17pt)[БОГОСЛУЖЕБНЫЙ УСТАВ]
    #v(0.2em)
    #kopletter(weight: "bold", size: 30pt)[ПРАВОСЛАВНОЙ ЦЕРКВИ.]
    #v(0.6em)
    #line(length: 30%, stroke: 1pt)
    #v(0.6em)
    #kopletter(size: 13pt)[Опыт изъяснительного изложения порядка богослужения \ Православной Церкви.]
  ]
  #v(1em)
  #align(right, block(width: 45%, text(size: 9pt, style: "italic")[Все благообразно и по чину да бывают] + text(size: 9pt)[ (1 Кор. XIV, 40).]))
  #v(1fr)
  #align(center)[
    #line(length: 20%, stroke: 0.5pt)
    #v(0.8em)
    #text(size: 9pt)[Составил смотритель Дмитровского Духовного училища магистр богословия]
    #v(0.2em)
    #kopletter(weight: "bold", size: 14pt, tracking: 0.08em)[Василий Розанов.]
  ]
  #v(1fr)
  #align(center)[
    #kopletter(size: 11pt, tracking: 0.1em)[МОСКВА.]
    #v(0.1em)
    #text(size: 9pt)[Типо-литография А. В. Васильева и К°, Петровка, д. Обидиной.]
    #v(0.1em)
    #text(size: 9pt)[1902.]
  ]
]

// ------------------------------------------------------------------ verantwoording

#page(header: none)[
  #set par(first-line-indent: 0em)
  #set text(size: 8.5pt)
  #v(1fr)
  Розанов, В. В. Богослужебный устав Православной Церкви. Опыт изъяснительного изложения
  порядка богослужения Православной Церкви. — М.: Типо-литография А. В. Васильева, 1902. — 786 с.

  #v(0.6em)
  Набрано заново по тексту портала «Азбука веры»
  (#link("https://azbyka.ru/otechnik/Vasilij_Rozanov/bogosluzhebnyj-ustav-pravoslavnoj-tserkvi-opyt-iz-jasnitelnogo-izlozhenija-porjadka-bogosluzhenija-pravoslavnoj-tserkvi/")[azbyka.ru]),
  в современной орфографии. Оформление приблизительно следует первому изданию; разбивка на
  страницы, а потому и нумерация страниц и примечаний, иная. Ссылки автора на страницы
  («см. стр. …») относятся к изданию 1902 года.
]

// ------------------------------------------------------------------ tekst

#counter(page).update(3)
#include "tekst/0.typ"
#include "tekst/1.typ"
#include "tekst/2.typ"
#include "tekst/3.typ"

// ------------------------------------------------------------------ inhoud

#pagebreak()
#align(center, kopletter(weight: "bold", size: 13pt)[ОГЛАВЛЕНИЕ])
#v(0.8em)
#{
  set par(first-line-indent: 0em, justify: false)
  set text(size: 9pt)
  show outline.entry.where(level: 1): it => { v(0.5em); strong(it) }
  show footnote: none
  outline(title: none, depth: 3, indent: 1.2em)
}
