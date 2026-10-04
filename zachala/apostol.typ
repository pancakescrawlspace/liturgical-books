// apostol.typ -- de zatsjala van de Kerkslavische Apostel
// Compileren met:  typst compile apostol.typ
// De tabellen worden gegenereerd uit apostol.csv.

#set document(title: "De zatsjala van de Kerkslavische Apostel")
#set page(paper: "a4", margin: (x: 2.2cm, y: 2.4cm), numbering: "1")
// Ponomar Unicode (Kerkslavisch) als terugvalfont voor tekens die Libertinus
// mist, zoals de superscriptletter en het teken in «Заⷱ҇».
#set text(size: 10.5pt, lang: "nl", font: ("Libertinus Serif", "Ponomar Unicode"))
#set par(justify: true)
#set heading(numbering: "1.", supplement: [§])
#show link: set text(fill: rgb("#1a4f8b"))
#show figure.caption: set text(size: 9pt)

#let data = csv("apostol.csv", row-type: dictionary)

// Boeken in de volgorde van de Apostel: (afkorting in de csv, Nederlandse naam, Russische afkorting)
#let boeken = (
  ("Hand", "Handelingen", "Деян."),
  ("Jak", "Jakobus", "Иак."),
  ("1 Petr", "1 Petrus", "1 Пет."),
  ("2 Petr", "2 Petrus", "2 Пет."),
  ("1 Joh", "1 Johannes", "1 Ин."),
  ("2 Joh", "2 Johannes", "2 Ин."),
  ("3 Joh", "3 Johannes", "3 Ин."),
  ("Jud", "Judas", "Иуд."),
  ("Rom", "Romeinen", "Рим."),
  ("1 Kor", "1 Korintiërs", "1 Кор."),
  ("2 Kor", "2 Korintiërs", "2 Кор."),
  ("Gal", "Galaten", "Гал."),
  ("Ef", "Efeziërs", "Еф."),
  ("Fil", "Filippenzen", "Флп."),
  ("Kol", "Kolossenzen", "Кол."),
  ("1 Tess", "1 Tessalonicenzen", "1 Фес."),
  ("2 Tess", "2 Tessalonicenzen", "2 Фес."),
  ("1 Tim", "1 Timoteüs", "1 Тим."),
  ("2 Tim", "2 Timoteüs", "2 Тим."),
  ("Tit", "Titus", "Тит."),
  ("Filem", "Filemon", "Флм."),
  ("Hebr", "Hebreeën", "Евр."),
)

// Tabel met alle zatsjala van één boek, verdeeld over k kolomparen
// (kolomsgewijs gevuld, zodat de nummering van boven naar beneden loopt).
#let zatsjalatabel(boek, k: 3) = {
  let rijen = data.filter(r => r.boek == boek)
  let k = calc.min(k, rijen.len())
  let cellen = rijen.map(r => (
    align(right, [#r.nr#r.fragment]),
    [#r.verzen#if r.gecorrigeerd == "ja" [ †]],
  ))
  let n = calc.ceil(cellen.len() / k)
  let body = ()
  for i in range(n) {
    for j in range(k) {
      let idx = i + j * n
      body += if idx < cellen.len() { cellen.at(idx) } else { ([], []) }
    }
  }
  set text(size: 9pt)
  set par(justify: false)
  table(
    columns: (auto, 1fr) * k,
    inset: (x: 4pt, y: 2.6pt),
    stroke: (x, y) => (
      bottom: if y == 0 { 0.6pt },
      left: if x > 0 and calc.rem(x, 2) == 0 { 0.4pt },
    ),
    table.header(..range(k).map(_ => ([*Nr.*], [*Verzen*])).flatten()),
    ..body,
  )
}

#let scan(pad, breedte: 75%, bijschrift) = figure(
  box(stroke: 0.4pt + luma(60%), image(pad, width: breedte)),
  caption: bijschrift,
)

#align(center)[
  #text(size: 17pt, weight: "bold")[De zatsjala van de Kerkslavische Apostel]
  #v(0.2em)
  #text(size: 12pt)[Nummering en verzen van alle 335 liturgische perikopen uit Handelingen en de brieven]
  #v(0.2em)
  #text(size: 10pt, style: "italic")[Samengesteld op 4 oktober 2026]
]

#v(1em)

= Inleiding

Naast het liturgische Evangelieboek kent de orthodoxe eredienst een tweede
lezingenboek: de _Apostel_, in het Kerkslavisch «Апостолъ», in het Russisch
«Апостол»; in het Grieks heet het boek eveneens Ἀπόστολος. (Het Russische
woord «апостольник» betekent iets anders: het is de hoofddoek van een
orthodoxe non.) De Apostel bevat de Handelingen van de apostelen, de zeven
katholieke brieven en de veertien brieven van Paulus; de Openbaring wordt in
de eredienst niet gelezen en staat er niet in.

Ook de Apostel is verdeeld in genummerde zatsjala (зачала), net als het
Evangelie. Er is één belangrijk verschil: in het Evangelie begint de
nummering bij ieder evangelie opnieuw, in de Apostel loopt zij door het hele
boek door, ‘van het eerste hoofdstuk van Handelingen tot het dertiende
hoofdstuk van Hebreeën, in totaal 335 zatsjala’ @bpdsmn. Zo is Kol 2:8–12
zatsjalo 254 en Hebr 13:17–21 zatsjalo 335.

#{
  let tel(b) = data.filter(r => r.boek == b).len()
  let nrs(b) = data.filter(r => r.boek == b).map(r => int(r.nr))
  set text(size: 9pt)
  align(center, table(
    columns: 4,
    align: (left, right, right, right),
    stroke: none,
    inset: (x: 6pt, y: 2pt),
    table.hline(stroke: 0.6pt),
    [*Boek*], [*Zatsjala*], [*Nummers*], [*Fragmenten*],
    table.hline(stroke: 0.4pt),
    ..boeken.map(((b, naam, ru)) => {
      let n = nrs(b)
      let uniek = n.dedup()
      ([#naam], [#uniek.len()], [#calc.min(..n)–#calc.max(..n)], [#tel(b)])
    }).flatten(),
    table.hline(stroke: 0.4pt),
    [*Totaal*], [], [*1–335*], [*#data.len()*],
    table.hline(stroke: 0.6pt),
  ))
}

*Dubbele nummers.* Vier nummers komen in twee boeken voor. Dat is geen fout
van de lijst maar een eigenaardigheid van de Apostel zelf:

- *50 en 51* staan zowel aan het eind van Handelingen (27:1–44 en 28:1–31)
  als aan het begin van Jakobus (1:1–18 en 1:19–27). Volgens @bpdsmn komt dat
  doordat de zatsjala 33 en 49 van Handelingen niet ‘in de rij’ (рядовые)
  gelezen worden maar alleen op bijzondere dagen. Daardoor telt Handelingen
  maar 49 rijlezingen, en kregen de volgende rijlezingen, in Jakobus, de
  nummers 50 en 51.
- *68* is zowel 2 Petr 3:1–18 als 1 Joh 1:1–7.
- *302* is zowel Tit 2:11–14, 3:4–7 en Tit 3:8–15 als de hele brief aan
  Filemon.

De Kerkslavische tekst op _Azboeka very_ onderscheidt deze gevallen met
letters (68А en 68Б, 302А, 302Б en 302В); in de tabellen staat het nummer
gewoon bij het boek waarin het voorkomt.

*Fragmenten.* Zoals bij het Evangelie worden sommige zatsjala bij
verschillende gelegenheden in verschillende lengtes gelezen. De lijst geeft
die varianten aan met А, Б, В en Г (bijvoorbeeld 1 Petr 58А–58Г). In de
Apostel van _Azboeka very_ staan deze letters ook in de Kerkslavische tekst
zelf.

= Bronnen en werkwijze <werkwijze>

De werkwijze is dezelfde als bij het Evangelie (zie het document over de
evangeliezatsjala). De lijst komt van _Azboeka very_, en ieder fragment is aan
vier andere bronnen getoetst.

+ *De lijst* «Список всех богослужебных зачал Апостола» @azbyka-apostol-spisok:
  per boek een tabel met nummer, verzen en liturgisch gebruik; 382
  fragmenten, de nummers 1–335 zonder gaten. De aantallen zatsjala in de
  tabelkoppen van de lijst kloppen niet overal met de rijen eronder
  (bijvoorbeeld 44 boven Romeinen, terwijl er 43 nummers volgen); die koppen
  zijn niet gebruikt.
+ *De Kerkslavische tekst van _Azboeka very_* @azbyka-biblia-apostol, alle 149
  hoofdstukken. De markeringen “[Зач. _N_.]” dekken alle 335 nummers; bij
  varianten staat de letter erbij (“Зач. 154А.”).
+ *De Kerkslavische tekst van Ponomar* @ponomar-elis-apostol. Deze markeert
  alle nummers behalve 1 Petr 59 en Kol 255, en heeft daarnaast ongenummerde
  markeringen “(Заⷱ҇)” op de beginverzen van veel varianten.
+ *Het liturgische Apostelboek van _Azboeka very_* @azbyka-apb, in burgerlijk
  schrift: per zatsjalo de tekst, de verwijzing en het gebruik.
+ *Het lectionarium van Ponomar* @ponomar-lect, met halve verzen (a, b).

Waar deze bronnen het niet eens waren, zijn bovendien twee gedrukte
uitgaven van de Apostel bekeken, als afbeelding:

- de liturgische Apostel van de uitgeverij van het Moskous Patriarchaat
  (2001), in kerkschrift, als scan op _Azboeka very_ @azbyka-apb-cu (alleen
  na inloggen te downloaden);
- de Kerkslavische Apostel die in 1955 in Rome is gedrukt @ia-rym, een
  uitgave van de Ruthenische recensie voor de oosterse katholieken, met
  dezelfde zatsjala-indeling. De OCR-laag van die scan is voor het
  Kerkslavisch onbruikbaar.

*Resultaat.* Van de 382 fragmenten begonnen er 340 precies bij een
markering in de tekst van _Azboeka very_. Van de overige 42 zijn er 25
gecorrigeerd (@correcties). De andere 17 zijn in orde: 12 varianten waarvan
de tekst het beginvers niet apart markeert, de vier dubbele nummers in
Jakobus, 2 Petrus en 1 Johannes (die de tekst met een letter markeert), en
Hand 47, waar de tekst een overbodige extra markering heeft. Daarnaast is
Hand 48 gecorrigeerd, waar de lijst wel met de tekst overeenstemde (zie
@correcties); samen 26 correcties.
Na de correcties komt van ieder fragment de volledige verzameling verzen
overeen met ten minste één van de twee lectionaria; bij 365 fragmenten met
beide. (Halve verzen zijn daarbij buiten beschouwing gelaten.)

= Correcties <correcties>

De correcties vallen in vier soorten. Op Hand 48 na (zie hieronder) zijn
alle bronnen die het betreffende zatsjalo bevatten het steeds met elkaar
eens, en oneens met de lijst. Het liturgische Apostelboek van _Azboeka very_
mist alleen 1 Kor 133 en Gal 206, en de tekst van Ponomar alleen 1 Petr 59;
daar beslissen de overige bronnen.

- *Begin midden in een vers* (14 gevallen). Het zatsjalo begint midden in
  vers _v_; de lijst noteert _v_ + 1. Ponomar markeert in deze gevallen
  midden in het vers, en het lectionarium van Ponomar schrijft _v_\b
  (bijvoorbeeld Hand 9:19b–31). Zoals in het Evangeliedocument is hier het
  vers genomen waarin het zatsjalo begint.
- *Verkeerd hoofdstuk* (8 gevallen). Bij 1 Kor 151–154А, 2 Petr 65, Rom 84,
  1 Tim 282 en Tit 301 staat in de lijst het verkeerde hoofdstuk, meestal
  één te laag. Zo is 1 Kor 153 niet 11:27–12:8 maar 12:27–13:8, de bekende
  lezing voor de ‘geldloze’ heiligen (бессребреники).
- *Verkeerd vers* (2 gevallen): Gal 206 (3:13, niet 3:12) en Kol 254 (2:8,
  niet 2:2).
- *Een letter*: Filemon staat in de lijst als 302Б, een letter die de lijst
  al voor Tit 3:8–15 gebruikt; de tekst van _Azboeka very_ heeft hier 302В.

Een bijzonder geval is *Hand 48*. Beide digitale teksten zetten de
markering bij 25:14, en zo staat het ook in de lijst. Het liturgische
Apostelboek van _Azboeka very_, het lectionarium van Ponomar en beide gedrukte
Apostels (Moskou 2001 en Rome 1955) laten het zatsjalo echter in 25:13
beginnen, bij de woorden «Агриппа царь» (@hand48). Net als bij Lc 52 in het
Evangelie is hier de liturgische uitgave gevolgd.

#scan("img/hand48.png", breedte: 80%)[Hand 25:12–15 in de liturgische
  Apostel van het Moskous Patriarchaat (2001) @azbyka-apb-cu, p. 99 van de
  scan (folio мд): vers ги (13) begint met «Днемъ же минувшымъ нѣкимъ»; het
  zatsjalo begint daarna met de rode beginletter bij «Агриппа царь», met
  “зач. ми” (48) in de rechtermarge. Vers ді (14) begint pas op de volgende
  regel. De Apostel van Rome (1955) @ia-rym heeft hetzelfde (p. 121).] <hand48>

#{
  let rijen = data.filter(r => r.gecorrigeerd == "ja")
  set text(size: 8.5pt)
  set par(justify: false)
  table(
    columns: (auto, auto, 1fr, 1fr, 2fr),
    inset: (x: 4pt, y: 2.6pt),
    stroke: (x, y) => (bottom: if y == 0 { 0.6pt } else { 0.15pt + luma(75%) }),
    table.header([*Boek*], [*Nr.*], [*Lijst*], [*Hier*], [*Reden*]),
    ..rijen.map(r => (r.boek, [#r.nr#r.fragment], r.azbyka, r.verzen, r.correctie)).flatten(),
  )
}

Daarnaast vond de vergelijking twee fouten in de digitale teksten zelf,
die de lijst niet raken: _Azboeka very_ heeft een extra markering “47” bij
Hand 22:1, en Ponomar markeert 1 Joh 69 bij 1:6 en 1 Tess 273 bij 5:12 in
plaats van 1:8 en 5:14.

= Titels <titels>

Voor het Evangelie konden de titels uit de commentaren van Boecharev worden
gehaald, die per zatsjalo zijn ingedeeld. Voor de Apostel is geen
vergelijkbare bron gevonden:

- Boecharev heeft geen commentaar op de Apostel geschreven; zijn werklijst op
  _Azboeka very_ bevat alleen de vier evangeliecommentaren @bukharev-author.
- Bisschop Michail (Loezin) schreef een «Толковый Апостол», maar alleen over
  Handelingen en de katholieke brieven @luzin-acts @luzin-cath, en met een
  eigen indeling in gedeelten met versbereik, niet per zatsjalo.
- In de gedrukte Apostel gaan aan ieder boek een «Сказание» (over plaats,
  aanleiding en doel van de brief) en «Знамения» vooraf. Die horen bij het
  boek en zijn oude hoofdstukindeling, niet bij de zatsjala.

De tabellen geven daarom alleen nummers en verzen.

= Beperkingen <beperkingen>

- *Beginverzen* zijn gecontroleerd aan twee digitale teksten en twee
  lectionaria; de gedrukte Apostels zijn alleen voor Hand 48 bekeken.
- *Eindverzen* zijn gecontroleerd aan de twee lectionaria. Die stemmen,
  afgezien van halve verzen, met alle fragmenten overeen; ze zijn niet aan
  een gedrukte Apostel getoetst.
- *Afhankelijkheid van bronnen.* Drie van de vijf bronnen (de lijst, de
  Kerkslavische tekst en het liturgische Apostelboek) komen van _Azboeka very_.
  Dat ze elkaar op 26 plaatsen tegenspreken, laat zien dat ze niet van elkaar
  zijn overgeschreven, maar volledig onafhankelijk zijn ze waarschijnlijk niet.
- *Recensie.* De gedrukte Apostel van Rome volgt de Ruthenische recensie; de
  tekst wijkt hier en daar af van de Russische synodale uitgave, de
  zatsjala-indeling niet.
- *Gebruikskolommen.* Het liturgische gebruik in `apostol.csv` is ongewijzigd
  uit de lijst overgenomen en niet gecontroleerd.

= De zatsjala per boek <tabellen>

Nummers met een letter (А, Б, В, Г) zijn fragmenten van hetzelfde zatsjalo.
Een † betekent dat de verwijzing is gecorrigeerd (@correcties).

#for (b, naam, ru) in boeken {
  heading(level: 2, numbering: none)[#naam (#ru)]
  zatsjalatabel(b)
}

= Gegevensbestanden

De tabellen worden opgebouwd uit `apostol.csv`, met per fragment:

- `boek`, `boek_ru`, `nr`, `fragment`, `verzen` (zoals in dit document);
- `gecorrigeerd` en `correctie` (de reden);
- `azbyka`: de oorspronkelijke verwijzing uit de lijst;
- `beweeglijke_cyclus`, `menaion`, `bijzondere_diensten`: het liturgische
  gebruik, in het Russisch zoals in de lijst;
- `liturgisch_apostol`: de verwijzing(en) onder hetzelfde nummer in het
  liturgische Apostelboek van _Azboeka very_;
- `ponomar`: de lezingen met dit nummer in het lectionarium van Ponomar;
- `markering_azbyka`: het vers (of de verzen) waar de Kerkslavische tekst van
  _Azboeka very_ dit fragment markeert.

= Overzicht van geraadpleegde bronnen

#{
  set text(size: 9pt)
  set par(justify: false)
  table(
    columns: (auto, 1fr, 1.3fr),
    inset: (x: 4pt, y: 3pt),
    stroke: (x, y) => (bottom: if y == 0 { 0.6pt } else { 0.2pt }),
    table.header([*Bron*], [*Wat*], [*Resultaat*]),
    [@azbyka-apostol-spisok], [Lijst van alle zatsjala van de Apostel], [Basis: 382 fragmenten.],
    [@azbyka-biblia-apostol], [Kerkslavische tekst, 149 hoofdstukken], [Markeringen voor alle nummers, met letters bij varianten.],
    [@ponomar-elis-apostol], [Ponomar: Kerkslavische tekst], [Markeringen voor 333 van de 335 nummers.],
    [@azbyka-apb], [Liturgisch Apostelboek (burgerlijk schrift)], [384 vermeldingen met verwijzing; bevestigt de correcties (geen vermelding voor 1 Kor 133 en Gal 206).],
    [@ponomar-lect], [Ponomar: lectionarium], [Bevestigt alle correcties van verzen.],
    [@ia-rym], [Gedrukte Apostel, Rome 1955 (scan)], [Hand 48 (p. 121).],
    [@bpdsmn], [Uitleg over de opbouw van de Apostel], [335 zatsjala; verklaring van de dubbele nummers 50 en 51.],
    [@azbyka-apb-cu], [Liturgisch Apostelboek, Moskou 2001 (scan, na inloggen)], [Hand 48 bevestigd (p. 99).],
    [@bukharev-author], [Werken van Boecharev], [Geen commentaar op de Apostel.],
    [@luzin-acts, @luzin-cath], [Michail (Loezin), Толковый Апостол], [Alleen Hand. en katholieke brieven, niet per zatsjalo; geen titels.],
    [@ia-search], [Zoekmachine Internet Archive], [Leverde @ia-rym op; verder vooral historische drukken (Lviv 1574, Krechiv).],
  )
}

#bibliography("bronnen.yml", title: "Bronnen", style: "ieee")
