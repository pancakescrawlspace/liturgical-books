// nikolsky.typ -- прот. К. Никольский, «Пособие к изучению устава богослужения Православной Церкви»,
// met als aanhangsel иером. Валентин, «Дополнения и поправки…» (1909); opnieuw gezet naar de tekst
// op Azboeka very, met een opmaak die de oude drukken bij benadering volgt.
//
// Compileren met:  typst compile --font-path fonts nikolsky.typ
// De tekst in tekst/*.typ wordt gemaakt met:  python3 bouw.py

#import "stijl.typ": *

#set document(
  title: "Пособие к изучению устава богослужения Православной Церкви",
  author: "Константин Никольский",
)

#set page(
  width: 15cm,
  height: 23cm,
  margin: (top: 2.1cm, bottom: 2cm, inside: 2.1cm, outside: 1.9cm),
  header: context {
    // voetnoten per bladzijde opnieuw nummeren, zoals in het origineel
    counter(footnote).update(0)
    if counter(page).get().first() > 2 {
      align(center, text(size: 9pt)[— #counter(page).display() —])
    }
  },
)
#set text(font: ("Old Standard TT", "Ponomar Unicode"), size: 10pt, lang: "ru", hyphenate: true)
#set par(justify: true, leading: 0.5em, spacing: 0.5em, first-line-indent: (amount: 1.6em, all: true))

#set footnote(numbering: "1)")
#set footnote.entry(separator: line(length: 25%, stroke: 0.4pt), gap: 0.35em, indent: 0em)
#show footnote.entry: set text(size: 8pt)
#show footnote.entry: set par(leading: 0.4em, first-line-indent: (amount: 1.2em, all: true))

// Koppen zoals in de druk van 1907: gespatieerde kapitalen met schreef, gecentreerd.
#show heading: it => {
  set par(first-line-indent: 0em, justify: false)
  set text(hyphenate: false)
  if it.level == 1 {
    pagebreak(weak: true)
    v(2.5em)
    align(center, text(size: 13pt, weight: "bold", tracking: 0.06em, upper(it.body)))
    v(1.5em)
  } else if it.level == 2 {
    v(1.3em, weak: true)
    align(center, text(size: 11pt, weight: "bold", tracking: 0.04em, upper(it.body)))
    v(0.9em, weak: true)
  } else if it.level == 3 {
    v(1.1em, weak: true)
    align(center, text(size: 10.5pt, weight: "bold", it.body))
    v(0.8em, weak: true)
  } else if it.level == 4 {
    v(0.9em, weak: true)
    align(center, text(size: 10pt, weight: "bold", it.body))
    v(0.6em, weak: true)
  } else {
    v(0.7em, weak: true)
    align(center, text(style: "italic", it.body))
    v(0.5em, weak: true)
  }
}

// ------------------------------------------------------------------ titelpagina

#page(header: none, margin: (x: 1.8cm, top: 2.4cm, bottom: 2cm))[
  #set par(first-line-indent: 0em, justify: false)
  #align(center)[
    #text(size: 12pt, tracking: 0.12em)[ПОСОБИЕ]
    #v(0.4em)
    #text(size: 11pt, tracking: 0.05em)[К ИЗУЧЕНИЮ]
    #v(0.6em)
    #text(size: 22pt, weight: "bold", tracking: 0.04em)[УСТАВА БОГОСЛУЖЕНИЯ]
    #v(0.4em)
    #text(size: 15pt, weight: "bold", tracking: 0.06em)[ПРАВОСЛАВНОЙ ЦЕРКВИ.]
    #v(0.8em)
    #line(length: 30%, stroke: 0.6pt)
    #v(0.8em)
    #text(size: 11pt)[Составил]
    #v(0.2em)
    #text(size: 13pt, tracking: 0.08em)[протоиерей К. Никольский.]
  ]
  #v(1.5em)
  #align(right, block(width: 48%, text(size: 9pt, style: "italic")[Вся же благообразно и по чину да бывают] + text(size: 9pt)[ (1 Кор. XIV, 40).]))
  #v(1.5em)
  #align(center, text(size: 10pt)[Издание седьмое, исправленное и дополненное.])
  #v(1fr)
  #align(center, text(size: 9.5pt)[
    С приложением: \
    #text(style: "italic")[Дополнения и поправки к книге протоиерея К. Никольского] \
    труд иеромонаха Валентина (1909).
  ])
  #v(1fr)
  #align(center, text(size: 10pt, tracking: 0.08em)[С.-ПЕТЕРБУРГ. \ 1907.])
]

// ------------------------------------------------------------------ verantwoording

#page(header: none)[
  #set par(first-line-indent: 0em)
  #set text(size: 8.5pt)
  #v(1fr)
  Никольский, К., прот. Пособие к изучению устава богослужения Православной Церкви. — Изд. 7-е,
  испр. и доп. — СПб., 1907. Текст портала «Азбука веры» взят из репринтного издания: Москва: Московское
  подворье Свято-Успенского Псково-Печерского монастыря, 1995. — 878 с.; скан, приложенный там к тексту,
  есть скан седьмого издания.

  #v(0.4em)
  Приложение: Дополнения и поправки к книге протоиерея К. Никольского «Пособие к изучению устава
  богослужения Православной Церкви» / Труд иеромонаха Валентина. — Изд. 2-е, доп. и заново перер. —
  Москва: Московская Губернская тип., 1909. — 31 с.

  #v(0.6em)
  Набрано заново по тексту портала «Азбука веры» (#link("https://azbyka.ru/otechnik/Konstantin_Nikolskij/posobie-k-izucheniyu-ustava-bogosluzhenija-pravoslavnoj-tserkvi/")[azbyka.ru]),
  в современной орфографии. Оформление приблизительно следует старым изданиям; разбивка на
  страницы, а потому и нумерация страниц и примечаний, иная. Ссылки на страницы («см. стр. …»), в том
  числе заголовки «стр. …» в приложении, относятся к седьмому изданию 1907 года.
]

// ------------------------------------------------------------------ tekst

#counter(page).update(3)
#include "tekst/0.typ"
#include "tekst/1.typ"
#include "tekst/2.typ"
#include "tekst/3.typ"
#include "tekst/dop.typ"

// ------------------------------------------------------------------ inhoud

#pagebreak()
#align(center, text(size: 12pt, weight: "bold", tracking: 0.06em)[ОГЛАВЛЕНИЕ])
#v(0.8em)
#{
  set par(first-line-indent: 0em, justify: false)
  set text(size: 9pt)
  show outline.entry.where(level: 1): it => { v(0.5em); strong(it) }
  show footnote: none
  outline(title: none, depth: 4, indent: 1.2em)
}
