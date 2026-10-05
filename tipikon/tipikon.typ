// tipikon.typ -- Типико́нъ, сі́есть Оу҆ста́въ, gezet naar de kerkslavische tekst van het Ponomar Project
// (OCR van orthlib.ru naar een Synodale druk van het begin van de 20e eeuw), met een opmaak naar
// de herdruk van het Patriarchaat van Moskou (2002).
//
// Compileren met:  typst compile --font-path fonts tipikon.typ
// De tekst in tekst/*.typ wordt gemaakt met:  python3 bouw.py

#import "stijl.typ": *

#set document(title: "Типико́нъ, сі́есть Оу҆ста́въ")

#set page(
  width: pagina-breed,
  height: pagina-hoog,
  margin: (top: 1.05cm, bottom: 0.75cm, inside: marge-binnen, outside: marge-buiten),
  header-ascent: 40%,
  numbering: n => cu(n),
  header: context {
    let p = here().page()
    if p <= 2 { return }
    let k = lopende-kop.get()
    let nr = counter(page).display(n => cu(n))
    set text(size: 11pt, tracking: 0.1em, fill: black, top-edge: "cap-height", hyphenate: false)
    // ruimte voor de paginanummers aan weerszijden
    let max = pagina-breed - marge-binnen - marge-buiten - 3.6cm
    let opmaak = s => text(size: 11pt, tracking: 0.1em, s)
    if calc.odd(p) {
      grid(columns: (1fr, auto, 1fr), [], eenregel(k.rechts, max, opmaak), align(right, text(fill: rood, nr)))
    } else {
      grid(columns: (1fr, auto, 1fr), text(fill: rood, nr), eenregel(k.links, max, opmaak), [])
    }
  },
  footer: none,
)

// top-edge 1em: afstand tussen de grondlijnen = korps + leading (15,5 + 5,6 = 21,1 pt).
#set text(font: cu-letter, size: 15.5pt, lang: "cu", hyphenate: false, top-edge: 1em)
// Elke alinea springt in, ook de eerste na een kop, zoals in de druk van 2002.
#set par(justify: true, leading: 5.6pt, spacing: 5.6pt, first-line-indent: (amount: 1.2em, all: true))
#set footnote(numbering: "*")
#show footnote.entry: set text(size: 9pt)

// ------------------------------------------------------------------ titelpagina (naar de druk van 2002)

#page(header: none)[
  #set par(first-line-indent: 0em, justify: false)
  #v(3cm)
  #align(center)[
    #text(size: 34pt)[☦]
    #v(0.6cm)
    #text(fill: rood, size: 46pt)[Тѵпїко́нъ,]
    #v(0.1cm)
    #text(size: 15pt)[сі́есть]
    #v(0.1cm)
    #text(fill: rood, size: 34pt)[Оу҆ста́въ.]
    #v(1cm)
    #kopsiersel
  ]
  #v(1fr)
]

// ------------------------------------------------------------------ verantwoording

#page(header: none)[
  #set par(first-line-indent: 0em, justify: true)
  #set text(font: ("Old Standard TT",), size: 8.5pt, lang: "ru", hyphenate: true)
  #v(1fr)
  Типикон, сиесть Устав. Текст Синодального издания начала XX века (Типикон 1695 г. с позднейшими
  исправлениями орфографии), в распознавании библиотеки orthlib.ru и в переводе в Юникод проекта
  «Пономарь» (#link("https://github.com/slavonic/cu-md-sandbox/tree/master/Tipikon")[slavonic/cu-md-sandbox]).
  Набрано заново шрифтом Ponomar Unicode; оформление приблизительно следует изданию: Типикон, сиесть
  Устав. — М.: Издательский Совет Русской Православной Церкви, 2002.

  #v(0.4em)
  На полях: #text(font: cu-letter)[л. рп҃в], #text(font: cu-letter)[л. рп҃в ѡ҆б.] — лист (и оборот листа)
  дореволюционного издания, по которому ссылаются на Типикон («Тип., л. 388»); #text(font: cu-letter)[зрѝ] —
  как в печатном издании. Распознанный текст не сверялся с печатным изданием полностью; возможны
  опечатки распознавания.
  // de nummering begint bij de inhoud met а҃, zoals in de druk
  #counter(page).update(0)
]

// ------------------------------------------------------------------ inhoud (vooraan, zoals in de druk)

#{
  set par(first-line-indent: 0em)
  set text(size: 11pt)
  kopsiersel
  align(center, text(fill: rood, size: 13pt)[Ѡ҆главле́нїе послѣ́дованїй ст҃ы́ѧ кни́ги сеѧ̀.])
  v(0.6em)
  include "tekst/inhoud.typ"
}
#pagebreak()

// ------------------------------------------------------------------ tekst

#{
  // Hoofdletters aan het begin van een woord rood, zoals in de druk.
  show regex("\p{Lu}\p{M}*"): set text(fill: rood)
  include "tekst/alles.typ"
}
