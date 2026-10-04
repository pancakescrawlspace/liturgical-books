// zachala.typ -- de evangeliezatsjala van het Kerkslavische Evangelie
// Compileren met:  typst compile zachala.typ
// De tabellen worden gegenereerd uit zachala.csv en correcties.csv.

#set document(title: "De evangeliezatsjala van het Kerkslavische Evangelie")
#set page(paper: "a4", margin: (x: 2.2cm, y: 2.4cm), numbering: "1")
// Ponomar Unicode (Kerkslavisch) als terugvalfont voor tekens die Libertinus
// mist, zoals de superscriptletter en het teken in «Заⷱ҇».
#set text(size: 10.5pt, lang: "nl", font: ("Libertinus Serif", "Ponomar Unicode"))
#set par(justify: true)
#set heading(numbering: "1.", supplement: [§])
#show link: set text(fill: rgb("#1a4f8b"))
#show figure.caption: set text(size: 9pt)

#let data = csv("zachala.csv", row-type: dictionary)
#let correcties = csv("correcties.csv", row-type: dictionary)

#let boeknamen = (
  Mt: "Matteüs (Мф.)",
  Mc: "Marcus (Мк.)",
  Lc: "Lucas (Лк.)",
  Joh: "Johannes (Ин.)",
)

// Tabel met alle zatsjala van één evangelie: nummer, verzen, de titel
// uit het commentaar van Boecharev (in de oorspronkelijke Russische vorm)
// en het liturgische gebruik volgens de lijst van Azboeka very.
#let zatsjalatabel(boek) = {
  let rijen = data.filter(r => r.boek == boek)
  let titel(r) = {
    if r.titel == "" { return text(fill: luma(50%))[—] }
    let kleur = if r.titel_opmerking.contains("titel van het hoofdfragment") { luma(45%) } else { black }
    set text(fill: kleur)
    [#r.titel.trim(".", at: end) \
      #text(size: 7.5pt, fill: if kleur == black { luma(35%) } else { luma(60%) }, r.titel_nl.trim(".", at: end))]
  }
  // Beweeglijke cyclus, heiligenkalender en bijzondere diensten, elk op een
  // eigen regel.
  let gebruik(r) = {
    let delen = (r.beweeglijke_cyclus, r.menaion, r.bijzondere_diensten).filter(d => d != "")
    text(size: 7.5pt, delen.join(linebreak()))
  }
  set text(size: 8.5pt)
  set par(justify: false)
  table(
    columns: (auto, 3.2cm, 1.4fr, 1fr),
    inset: (x: 4pt, y: 2.4pt),
    stroke: (x, y) => (bottom: if y == 0 { 0.6pt } else { 0.15pt + luma(75%) }),
    table.header([*Nr.*], [*Verzen*], [*Titel (Boecharev); daaronder een Nederlandse vertaling*], [*Gebruik*]),
    ..rijen
      .map(r => (
        align(right, [#r.nr#r.fragment]),
        [#r.verzen#if r.gecorrigeerd == "ja" [ †]],
        titel(r),
        gebruik(r),
      ))
      .flatten(),
  )
}

// Uitsnede uit een scan van het liturgische Evangelie.
#let scan(pad, breedte: 75%, bijschrift) = figure(
  box(stroke: 0.4pt + luma(60%), image(pad, width: breedte)),
  caption: bijschrift,
)

#align(center)[
  #text(size: 17pt, weight: "bold")[De evangeliezatsjala van het Kerkslavische Evangelie]
  #v(0.2em)
  #text(size: 12pt)[Nummering en verzen van alle 368 liturgische perikopen]
  #v(0.2em)
  #text(size: 10pt, style: "italic")[Samengesteld op 4 oktober 2026]
]

#v(1em)

= Inleiding

Een _zatsjalo_ (Kerkslavisch зачало, meervoud зачала; letterlijk ‘begin’) is
een genummerde perikoop uit het Evangelie of de Apostel, zoals die in de
orthodoxe eredienst gelezen wordt. De Russische orthodoxe encyclopedie
_Azboeka very_ omschrijft het begrip als volgt: een term (Grieks περικοπή,
‘perikoop’) voor ‘op een bepaalde wijze genummerde fragmenten van de teksten
van het Evangelie en de Apostel, waarin deze verdeeld zijn om gelezen te
worden bij het celebreren van de diensten’ @azbyka-zachalo.

In het liturgische Evangelieboek en in Kerkslavische bijbeluitgaven staat het
begin van elk zatsjalo in de tekst of de marge aangegeven. De nummering loopt
per evangelie door:

#align(center, table(
  columns: 3,
  align: (left, right, right),
  stroke: none,
  table.hline(stroke: 0.6pt),
  [*Evangelie*], [*Zatsjala*], [*Fragmenten in de lijst*],
  table.hline(stroke: 0.4pt),
  [Matteüs], [116], [127],
  [Marcus], [71], [74],
  [Lucas], [114], [120],
  [Johannes], [67], [77],
  table.hline(stroke: 0.4pt),
  [*Totaal*], [*368*], [*398*],
  table.hline(stroke: 0.6pt),
))

Het verschil tussen het aantal zatsjala en het aantal fragmenten komt doordat
sommige zatsjala bij verschillende gelegenheden in verschillende lengtes
gelezen worden (zie @leeswijzer).

Dit document geeft van alle 368 zatsjala het nummer, de precieze verzen en,
waar een bron die geeft, een titel (@tabellen). Het beschrijft ook uit welke bronnen de lijst komt, hoe zij
gecontroleerd is, en welke onzekerheden er overblijven.

= Bronnen en werkwijze <werkwijze>

== De lijst <lijst>

De lijst is overgenomen uit het overzicht «Список всех богослужебных зачал
Евангелия» (‘Lijst van alle liturgische zatsjala van het Evangelie’) op het
Russisch-orthodoxe portaal _Azboeka very_ @azbyka-spisok. Dat overzicht geeft
per evangelie een tabel met het nummer van het zatsjalo, de hoofdstukken en
verzen, en het liturgische gebruik. Het gebruik is opgesplitst in de
beweeglijke cyclus (подвижный круг), de vaste cyclus van de
heiligenkalender (месяцеслов) en bijzondere diensten (частные богослужения),
zoals sacramenten en molebens.

De tabellen zijn automatisch uit de HTML-broncode van de pagina gehaald: 398
rijen, precies de 127 + 74 + 120 + 77 fragmenten die de pagina zelf
vermeldt. In elk evangelie lopen de nummers zonder gaten van 1 tot en met
het laatste nummer.

== Controle aan twee digitale Kerkslavische teksten <teksten>

Het beginvers van ieder fragment is vergeleken met de zatsjalomarkeringen in
twee digitale Kerkslavische teksten van de evangeliën (de Elizabeth-bijbel):

- *_Azboeka very_* @azbyka-biblia, in burgerlijk schrift. Alle 89 hoofdstukken
  zijn opgehaald via adressen van de vorm
  #link("https://azbyka.ru/biblia/?Mt.1&c")[`https://azbyka.ru/biblia/?Mt.1&c`],
  met `Mt.1`–`Mt.28`, `Mk.1`–`Mk.16`, `Lk.1`–`Lk.24` en `Jn.1`–`Jn.21`. De
  tekst heeft markeringen van de vorm “[Зач. _N_.]”.
- *Ponomar* @ponomar-elis, in kerkschrift met de oude spelling. Dit is een
  afzonderlijke digitalisering, uit het open-sourceproject Ponomar voor
  liturgische berekeningen. De markeringen hebben hier de vorm
  “(Зача́ло _N_)” of “(Заⷱ҇ _N_)”.

Beide teksten markeren elk 366 van de 368 nummers. Bij _Azboeka very_
ontbreken Mt 70 en Mt 104. Bij Ponomar ontbreken Mt 65 en Mt 107, maar
Ponomar heeft een markering “64” bij Mt 16:1 en “101” bij Mt 26:1. Dat zijn
kennelijk drukfouten voor 65 en 107. Samen dekken de twee teksten dus alle
368 nummers.

De 364 nummers die beide teksten markeren, staan in beide teksten in
hetzelfde vers. Er zijn drie kleine verschillen:

- Ponomar markeert Mt 83 zowel bij 21:1 als bij 21:12; _Azboeka very_ alleen bij
  21:12.
- _Azboeka very_ heeft een extra markering “17” bij Joh 6:1.
- Ponomar heeft drie ongenummerde markeringen “(Заⷱ҇)”: bij Mt 7:7, Lc 9:51 en
  Lc 10:19. Dat zijn precies de beginverzen van de varianten Mt 20Б, Lc 48Б
  en Lc 51Б.

Vergeleken met de lijst klopt het beginvers van 372 van de 398 fragmenten
precies met de markering. De 26 afwijkingen vallen in vier groepen:

+ *Latere varianten* (11 gevallen: Mt 20Б, 34Б, 46Б; Lc 48Б, 51Б, 108Б;
  Joh 35Б, 37Б, 41Б, 42Б, 48Б). Dit is een kortere of verschoven lezing van
  hetzelfde zatsjalo. Ze begint later dan de markering, en dat is te
  verwachten (zie @leeswijzer).
+ *Begin midden in een vers* (11 gevallen). In beide teksten staat de
  markering midden in vers _v_, terwijl de lijst het zatsjalo pas bij vers
  _v_ + 1 laat beginnen. Deze gevallen zijn gecorrigeerd (zie @correcties).
+ *Ontbrekende markeringen bij _Azboeka very_* (Mt 70 en Mt 104). Ponomar
  markeert deze bij 17:1 en 25:1, zoals in de lijst. Zie @twijfel.
+ *Bijzondere gevallen.* Mt 83А: zie @leeswijzer. Lc 52: beide teksten
  markeren 10:23 en de lijst geeft 10:22. Zie @twijfel.

== Controle aan het lectionarium van Ponomar <lectionarium>

Ponomar bevat ook een lectionarium: per dag en per feest de voorgeschreven
lezingen, met het nummer van het zatsjalo erbij @ponomar-lect. Daarin staan
377 genummerde evangelielezingen. Ponomar noteert halve verzen met a en b
(bijvoorbeeld 13:36b–43). Voor 389 van de 398 fragmenten heeft Ponomar
een lezing onder hetzelfde nummer. Het resultaat van de vergelijking (de a en
b buiten beschouwing gelaten):

- *368 fragmenten zijn identiek*, inclusief de eindverzen.
- *10 hebben hetzelfde beginvers maar een andere omvang.* Dit zijn allemaal
  verschillen in de toekenning van varianten (А/Б) of samengestelde lezingen.
  Die laatste slaat Ponomar verdeeld over meerdere elementen op, waarvan
  alleen het eerste het nummer draagt. Eén geval leidde wel tot een
  correctie: Mt 52Б. In de lijst staat 13:24–30, 37–43, in Ponomar
  13:24–30, 36b–43. Het tweede deel is zatsjalo Mt 54, dat volgens beide
  teksten midden in 13:36 begint. Mt 52Б is daarom gecorrigeerd tot
  13:24–30, 36–43 en telt hierboven bij de identieke.
- *11 hebben een ander beginvers:*
  - 3 gevallen (Mt 20Б, Joh 37Б, 41Б) zijn schijnverschillen, omdat Ponomar
    voor die varianten geen eigen lezing heeft.
  - 6 gevallen (Mt 89, Mt 92, Mc 8, Mc 20, Lc 39, Lc 47) begint Ponomar een
    vers later. Dat komt doordat het lectionarium de lezing aangeeft vanaf
    het punt waar na de inleidende formule wordt verdergelezen (zie
    @leeswijzer).
  - 2 gevallen (Mc 13 en Mc 51) begint Ponomar een half vers eerder:
    3:19b en 11:22b. Dat komt door de versindeling. In de Kerkslavische
    tekst begint «И прiидоша въ домъ» vers 20 en «имѣйте вѣру Божiю» vers 23,
    en daar staan in beide teksten ook de markeringen. Ponomar gebruikt in
    zijn lectionarium de westerse versindeling.

De lezingen van Ponomar staan per fragment in de kolom `ponomar` van
`zachala.csv`.

== Scans van het gedrukte liturgische Evangelie <scans>

Voor de twijfelgevallen is het gedrukte liturgische Evangelie zelf
geraadpleegd. Het Internet Archive bewaart een item «Богослужебное Евангелие»
@ia-evangelie. Daarin zitten scans van de Kerkslavische tekst per evangelie,
met een tesseract-OCR-laag. De bestandsnamen (`ev_mp_84_mf`, `ev_mp_94_lk`)
wijzen op uitgaven uit 1984 en 1994; de metadata van het item noemen geen
uitgave. De OCR-laag is voor het Kerkslavisch onbruikbaar. De betreffende
bladzijden zijn daarom als afbeelding bekeken: Matteüs @ia-mf (pp. 69 en 97)
en Lucas @ia-lk (pp. 52 en 56).

In deze uitgave staat het nummer van het zatsjalo in de ene marge naast de
regel waar het begint (“зач.” met een getal in Kerkslavische cijfers), en
staan de versnummers in de andere marge. Welke marge welke is, wisselt per
bladzijde. Het einde van een lezing staat als «Конецъ …» (‘einde van …’) in
de tekst. Een asterisk in de tekst
geeft aan waar de voorlezer na de inleidende formule verdergaat. Die formule
zelf staat in de voetnoot.

Hetzelfde item bevat ook een liturgisch Evangelie in de Russische synodale
vertaling, met de tekst per zatsjalo uitgeschreven @ia-ru. De OCR van dat
bestand is wel goed leesbaar. De indeling in fragmenten met А/Б komt daarin
precies overeen met de lijst van _Azboeka very_. Het is dus waarschijnlijk geen
onafhankelijke bron voor de lijst. Het is wel gebruikt om de tekst van Lc 52
na te gaan.

== Overzicht van alle geraadpleegde bronnen <bronnenoverzicht>

#{
  set text(size: 9pt)
  table(
    columns: (auto, 1fr, 1.3fr),
    inset: (x: 4pt, y: 3pt),
    stroke: (x, y) => (bottom: if y == 0 { 0.6pt } else { 0.2pt }),
    table.header([*Bron*], [*Wat*], [*Resultaat*]),
    [@azbyka-spisok], [Lijst van alle zatsjala (_Azboeka very_)],
      [Basis van dit document: 398 fragmenten met verzen en gebruik.],
    [@azbyka-zachalo], [Encyclopedie-artikel «Зачало»], [Definitie (§ 1).],
    [@azbyka-biblia], [Kerkslavische tekst, 89 hoofdstukken],
      [Markeringen “[Зач. _N_.]”: 366 van 368 nummers.],
    [@ponomar-elis], [Ponomar: Kerkslavische tekst],
      [Markeringen “(Зача́ло _N_)”: 366 van 368 nummers; bevestigt Mt 70 en
      Mt 104 en de correcties.],
    [@ponomar-lect], [Ponomar: lectionarium],
      [377 genummerde evangelielezingen; 368 fragmenten identiek; bevestigt Mt 70, Mt 104 en Lc 52 (10:22–24).],
    [@ia-mf], [Scan liturgisch Evangelie, Matteüs], [Mt 70 en Mt 104
      bevestigd (pp. 69, 97).],
    [@ia-lk], [Scan liturgisch Evangelie, Lucas], [Lc 52 bevestigd (p. 56);
      Lc 47 begint in 9:43 (p. 52).],
    [@ia-ru], [Liturgisch Evangelie in Russische vertaling], [Lc 52 =
      10:22–24 met inleidende formule.],
    [@ia-search], [Zoekmachine Internet Archive], [Leverde
      @ia-evangelie op; verder alleen middeleeuwse handschriften (o.a.
      Ostromir-evangelie), niet gebruikt.],
    [@gh-ponomar-font], [GitHub: Ponomar-lettertype], [Alleen een
      lettertype; niet bruikbaar.],
    [@gh-ponomar-library], [GitHub: Ponomar-bibliotheek], [Geen
      bijbeltekst; niet bruikbaar.],
    [@gh-csbu], [GitHub: Kerkslavische bijbel in UTF-8 (export van
      Wikisource)], [Geen zatsjalomarkeringen; niet bruikbaar.],
    table.cell(colspan: 3, inset: (top: 6pt))[_Titels (@titels)_],
    [@bukharev-mt, @bukharev-mk, @bukharev-lk], [Boecharev, commentaren op
      Mt, Mc en Lc], [Titel per zatsjalo; bron van de titels.],
    [@bukharev-jn], [Boecharev, commentaar op Joh], [Scan (na inloggen),
      zonder tekstlaag; titels met de hand overgenomen uit de inhoudsopgave
      (pp. 286–288).],
    [@ia-commentaries], [Internet Archive: scans van commentaren], [Bevat
      Boecharev Mt, Mc en Lc, niet Joh.],
    [@azbyka-evb], [Liturgisch Evangelie (_Azboeka very_)], [Per zatsjalo
      beginwoorden, verwijzing en gebruik; geen titels.],
    [@azbyka-sinopsis], [Evangeliesynopsis (_Azboeka very_)], [Titels van
      synopsis-perikopen, niet van zatsjala; niet bruikbaar.],
    [@neb], [Nationale Elektronische Bibliotheek (НЭБ)], [Catalogus niet
      bereikbaar («Отключите VPN»).],
  )
}

= Zatsjalo en lezing: leeswijzer <leeswijzer>

*Zatsjala vormen geen indeling van de tekst.* Een zatsjalo is een lezing,
geen hoofdstuk. Zatsjala kunnen elkaar overlappen: Mt 1 is 1:1–25 en Mt 2 is
1:18–25. Er kunnen verzen worden overgeslagen: Lc 4 is 1:39–49, 56. En een
lezing kan uit verschillende plaatsen zijn samengesteld, soms zelfs uit
verschillende evangeliën, zoals Mt 107 (Witte Donderdag) en Mt 110Б.
Verwijzingen naar een ander evangelie staan in de tabellen met de afkorting
van dat boek erbij.

*Zatsjalo en voorgelezen tekst.* Een lezing begint in de eredienst niet
altijd met de eerste woorden van het zatsjalo. Vaak worden die vervangen door
een vaste inleidende formule, zoals «Во время оно…» (‘In die tijd…’) of
«Рече Господь своимъ ученикомъ…» (‘De Heer zeide tot zijn leerlingen…’). In
het gedrukte Evangelie staat die formule in een voetnoot, en een asterisk in
de tekst wijst aan waar de voorlezer verdergaat (zie @lc47). Er zijn daardoor
twee manieren om het beginvers op te geven:

+ het vers waarin het zatsjalo volgens de markering in de tekst begint;
+ het vers waar de voorlezer na de formule verdergaat.

*In dit document wordt steeds het eerste bedoeld.* De lijst van _Azboeka very_
volgt in bijna alle gevallen ook die werkwijze. Het lectionarium van Ponomar
volgt meestal de tweede. Bijvoorbeeld bij Mt 89: de lijst geeft 22:1–14, het
lectionarium 22:2–14. Een begin midden in een vers wordt in de tabellen niet
apart aangeduid. In de kolom `ponomar` van `zachala.csv` staan halve verzen
wel, voor zover Ponomar ze noteert.

*Fragmenten А, Б, В.* De lijst onderscheidt bij 29 zatsjala twee of drie
fragmenten met de Cyrillische letters А, Б en В. Het gaat dan om hetzelfde
genummerde zatsjalo, dat bij verschillende gelegenheden in verschillende
lengtes wordt gelezen. Voorbeeld: Joh 65А = 20:19–23, Joh 65Б = 20:19–25 en
Joh 65В = 20:19–31. De letters zijn de notatie van de lijst; Ponomar gebruikt
in zijn lectionarium de aanduiding “(mid.)” voor zulke varianten.

*Het dubbele zatsjalo Mt 83.* Volgens de lijst is Mt 83 in de meeste
uitgaven het enige nummer dat twee verschillende fragmenten aanduidt:
83А = 21:1–11, 15–17 en 83Б = 21:12–14, 17–20. In sommige uitgaven heeft de
tweede lezing geen eigen nummer en heet zij «зачало 83 от полу» (‘zatsjalo
83 vanaf de helft’) @azbyka-spisok. Ponomar markeert 83 bij 21:1 en bij
21:12, _Azboeka very_ alleen bij 21:12.

*Versnummering.* De versnummers volgen de Kerkslavische en Russische synodale
nummering. Die wijkt op enkele plaatsen af van de westerse; zie Mc 13 en
Mc 51 in @lectionarium. Of de nummering overal samenvalt met die van
Nederlandse vertalingen, is niet systematisch gecontroleerd.

= De drie twijfelgevallen <twijfel>

== Mt 70 en Mt 104

In de Kerkslavische tekst van _Azboeka very_ ontbreken de markeringen van
Mt 70 en Mt 104. Alle andere bronnen bevestigen de lijst:

- Ponomar markeert Mt 70 bij 17:1 en Mt 104 bij 25:1 @ponomar-elis.
- Het lectionarium van Ponomar geeft Mt 17:1–9 (zatsjalo 70) en Mt 25:1–13
  (zatsjalo 104) @ponomar-lect.
- In het gedrukte liturgische Evangelie staat “зач. о҃” (70) in de marge bij
  17:1. De voetnoot noemt de lezing voor het feest van de Gedaanteverandering
  («Преображенію на литургіи»). Zie @mt70.
- Daar staat ook “зач. рд” (104) bij 25:1, met de rubriek «Суббота 17
  недели» (zaterdag van de 17e week). Dat komt overeen met het gebruik in de
  lijst. Zie @mt104.

Mt 70 = 17:1–9 en Mt 104 = 25:1–13 zijn daarmee bevestigd.

#scan("img/mt70.png", breedte: 70%)[Mt 17:1 in het liturgische Evangelie
  @ia-mf, p. 69: “зач. о҃” (70) in de linkermarge; voetnoot met de lezing
  voor de Gedaanteverandering.] <mt70>

#scan("img/mt104.png", breedte: 70%)[Mt 24:51–25:2 in het liturgische
  Evangelie @ia-mf, p. 97: «Конецъ пятку» (einde van de lezing van vrijdag)
  na 24:51; “зач. рд” (104) bij 25:1.] <mt104>

== Lc 52

De lijst geeft Lc 52 = 10:22–24, maar beide digitale teksten zetten de
markering bij 10:23. In de Kerkslavische tekst beginnen vers 22 en vers 23
allebei met «И обращься ко ученикомъ» (‘en Hij keerde Zich tot de
leerlingen’). Als het zatsjalo bij vers 23 zou beginnen, zou vers 22 in geen
enkel zatsjalo vallen, want Lc 51 eindigt bij vers 21.

Het gedrukte liturgische Evangelie beslist de zaak (@lc52). Daar staat “зач.
нв” (52) in de marge naast de regel van vers к҃в (22). «Конецъ апостоломъ, и
агг҃ломъ, и субботѣ» sluit Lc 51 af na vers 21, en «Конецъ понедѣльнику»
sluit Lc 52 af na vers 24. Ook het liturgische Evangelie in Russische
vertaling @ia-ru en het lectionarium van Ponomar @ponomar-lect geven
10:22–24, met de rubriek ‘maandag van de 23e week’.

Lc 52 = 10:22–24 is daarmee bevestigd. De markering bij vers 23 in beide
digitale teksten is een fout, die waarschijnlijk komt doordat de twee verzen
met dezelfde woorden beginnen.

#scan("img/lc52.png", breedte: 70%)[Lc 10:21–24 in het liturgische
  Evangelie @ia-lk, p. 56: “зач. нв” (52) in de rechtermarge naast vers к҃в
  (22). De asterisk in vers 22 geeft aan waar na de inleidende formule wordt
  verdergelezen.] <lc52>

= Gecorrigeerde beginverzen <correcties>

Bij elf zatsjala begint het zatsjalo midden in een vers, en noteert de lijst
het eerstvolgende hele vers. Beide digitale teksten zetten de markering in
deze gevallen midden in het vorige vers. Het lectionarium van Ponomar geeft op
één na ook dat vers als begin, met een b (bijvoorbeeld Lc 2:22b–40 voor de
Opdracht van de Heer in de Tempel). De uitzondering is Lc 47, waar het
lectionarium 9:44 geeft. Volgens de scan begint het zatsjalo in 9:43, maar
wordt na de inleidende formule pas bij 9:44 verdergelezen (@lc47). Volgens de
regel van @leeswijzer is overal het vers van de markering als beginvers
genomen. Daarnaast is Mt 52Б gecorrigeerd, waarvan het tweede deel zatsjalo
Mt 54 is (zie @lectionarium).

In de tabellen zijn deze twaalf fragmenten met † gemarkeerd. De laatste kolom
geeft het beginvers in de Kerkslavische tekst van _Azboeka very_; ‖ staat op de
plaats van de markering “[Зач. _N_.]”.

#{
  set text(size: 8.5pt)
  table(
    columns: (auto, auto, auto, auto, 1fr),
    inset: (x: 4pt, y: 3pt),
    stroke: (x, y) => (bottom: if y == 0 { 0.6pt } else { 0.2pt }),
    table.header([*Boek*], [*Nr.*], [*Lijst*], [*Hier*], [*Beginvers in de Kerkslavische tekst*]),
    ..correcties
      .map(c => (c.boek, c.nr, c.azbyka, c.gecorrigeerd, [#emph(c.vers) #h(0.3em) #c.tekst]))
      .flatten(),
  )
}

#scan("img/lc47.png", breedte: 70%)[Lc 9:43–45 in het liturgische Evangelie
  @ia-lk, p. 52: «Конецъ субботѣ» sluit de vorige lezing af midden in vers
  мг (43). “зач. мз” (47) begint bij «Всѣмъ же чудящымся». De asterisk vóór
  «вложите» (vers 44) geeft aan waar na de inleidende formule wordt
  verdergelezen.] <lc47>

= Titels <titels>

Het liturgische Evangelie zelf geeft de zatsjala geen titel. Het noemt per
zatsjalo alleen de beginwoorden, de verwijzing en de gelegenheid waarop het
gelezen wordt @azbyka-evb. De titels in de tabellen van @tabellen komen
daarom uit een andere bron: de commentaren op de evangeliën van aartspriester
Ioann Boecharev (Иоанн Николаевич Бухарев, 1836–1912), godsdienstleraar in
Moskou. Hij deelde zijn commentaren in naar de zatsjala, en gaf ieder
zatsjalo een kop van de vorm «Зач. 25-е. Исцеление слуги сотника» (‘zatsjalo
25: de genezing van de knecht van de hoofdman’), met daaronder de gelegenheid
waarop het gelezen wordt. De commentaren op Matteüs (1899) @bukharev-mt,
Marcus (1900) @bukharev-mk en Lucas (1902) @bukharev-lk staan als
doorzoekbare tekst op _Azboeka very_. Scans van dezelfde drukken staan op het
Internet Archive @ia-commentaries.

*Werkwijze (Matteüs, Marcus, Lucas).* De koppen zijn uit de HTML-tekst van
alle hoofdstukken gehaald. Onder iedere kop staat de evangelietekst met
versnummers, of met een verwijzing als `?Mk.1:23`. Daaruit is het beginvers
van ieder gedeelte afgeleid. Een kop is aan een fragment uit de lijst
toegekend als zijn beginvers binnen twee verzen van het beginvers van het
fragment ligt; bij twijfel gaat de kop voor waarvan het gedrukte nummer
klopt. Lukte dat niet, dan is binnen hetzelfde hoofdstuk gezocht naar de kop
met hetzelfde nummer. Dat was nodig bij zatsjala die aan het eind van een
hoofdstuk beginnen (zoals Mt 10 = 4:25–5:12; Boecharev begint dan bij het
volgende hoofdstuk) en bij een paar tikfouten in de versnummers van de bron.
Bij Matteüs en Marcus is zo iedere kop gebruikt. Bij Lucas bleven alleen
tussenkoppen over die geen eigen zatsjalo zijn, zoals «Рождество Предтечи»
(1:57, binnen Lc 1 en 3Б) en een paar koppen «(окончание)» of
«(продолжение)» midden in een zatsjalo. Lc 1 en 2 behandelt Boecharev in één
gedeelte («Зач. 1 и 2-е»), en Lc 6 en 7 ook; beide zatsjala krijgen dan
die titel.

*Wat de titels zijn en niet zijn.* De titels zijn die van Boecharev, niet die
van de Kerk. Ze zijn hier letterlijk overgenomen, met de schrijfwijze en de
kleine tikfouten van de transcriptie op _Azboeka very_ (bijvoorbeeld
«младенцевв»); alleen een punt aan het eind is weggelaten. Een paar dingen
vallen op:

- Waar Boecharev een lange rede over meerdere zatsjala verdeelt, heet het
  latere zatsjalo «(продолжение)» (‘vervolg’) of «окончание» (‘slot’),
  bijvoorbeeld bij de uitzendingsrede in Mt 35–39 en de rede tegen de
  farizeeën in Mt 93–96.
- Een variant (Б, В) waarvoor Boecharev geen eigen gedeelte heeft, krijgt
  de titel van het hoofdfragment. Die titels staan in de tabellen in grijs.
  Waar een variant wel een eigen gedeelte heeft, zoals Mt 83Б («Очищение
  храма…») of Lc 108Б («Замысел против Иисуса Христа…»), staat de eigen
  titel.
- Bij vier zatsjala in Lucas (Lc 75, 84, 97 en 108А) bestaat de kop bij
  Boecharev alleen uit het nummer. Daar staat in de tabel een streepje.
- In enkele koppen op _Azboeka very_ wijkt het nummer af van de lijst. Of dat
  aan de oorspronkelijke druk of aan de transcriptie ligt, is niet
  nagegaan. De titel is in die gevallen op grond van het beginvers
  toegekend:
  #{
    let fout = data.filter(r => r.titel_opmerking.starts-with("in de bron genummerd"))
    fout
      .map(r => [#r.boek #r.nr#r.fragment (#r.titel_opmerking.replace("in de bron genummerd als ", "als "))])
      .join(", ", last: " en ")
  }.

#{
  let tel(b) = data.filter(r => r.boek == b and r.titel != "").len()
  let tot(b) = data.filter(r => r.boek == b).len()
  [Zo hebben #tel("Mt") van de #tot("Mt") fragmenten van Matteüs,
    #tel("Mc") van de #tot("Mc") van Marcus, #tel("Lc") van de #tot("Lc")
    van Lucas en #tel("Joh") van de #tot("Joh") van Johannes een titel.]
}

*Vertaling.* In de tabellen staat onder iedere Russische titel een
Nederlandse vertaling. De vertalingen zijn voor dit
document gemaakt met behulp van een AI-assistent (Claude) en zijn niet
ontleend aan een gepubliceerde vertaling. Ze volgen het Russisch zo letterlijk
als het Nederlands toelaat, met de gangbare Nederlandse bijbelse namen en
termen (zoals hoofdman, tollenaar, Opdracht van de Heer in de Tempel).
«(продолжение)» is weergegeven als ‘(vervolg)’ en «(окончание)» als ‘(slot)’;
een afgekorte naam als «И. Христос» voluit als ‘Jezus Christus’. Zichtbare tikfouten in
de bron, zoals «Отчет» voor «Ответ» bij Mc 55, zijn in de vertaling
stilzwijgend verbeterd; het origineel is ongewijzigd gelaten.

*Johannes.* Boecharevs commentaar op Johannes (2e druk, 1915) staat op
_Azboeka very_ alleen als scan zonder tekstlaag, die pas na inloggen te
downloaden is @bukharev-jn. Het Internet Archive heeft dit deel niet, en de
catalogus van de Russische Nationale Elektronische Bibliotheek (НЭБ) was
vanaf hier niet bereikbaar. De titels voor Johannes zijn daarom met de hand
overgenomen uit de inhoudsopgave («Оглавление») op pp. 286–288 van de scan.
Daar staat bij iedere titel ook het versbereik van Boecharevs gedeelte
(bijvoorbeeld «Ст. 1—17. Зач. 1-е. …»), wat het toekennen eenvoudig maakt.
De druk van 1915 gebruikt de oude spelling (ѣ, і, ѳ, ъ). Om aan te sluiten
bij de andere drie evangeliën, waarvan _Azboeka very_ een transcriptie in de
moderne spelling geeft, staat in de tabellen en in de kolom `titel` een
versie in moderne spelling. De kolom `titel_kop` bevat de titel in de
oorspronkelijke spelling. Drie gedeelten in de inhoudsopgave hebben geen
nummer: Joh 10:22–26, 12:28–35 en 19:1–5 (een vervolg binnen zatsjalo 59).
De eerste twee vallen precies samen met de varianten Joh 37Б en 42Б en
leveren daar de titel. Het nummer 35 komt twee keer voor, bij 9:39 en bij
10:1; dat zijn precies de varianten 35А en 35Б.

= Beperkingen <beperkingen>

- *Beginverzen* zijn voor alle 368 nummers aan twee digitale teksten
  gecontroleerd. Lc 52 is bovendien in de scan gecontroleerd, en de
  correcties zijn aan het lectionarium van Ponomar getoetst.
- *Eindverzen* zijn alleen gecontroleerd via het lectionarium van Ponomar.
  Voor 368 fragmenten komen die precies overeen. In de scans staat het einde
  van iedere lezing als «Конецъ …». Die zijn alleen voor Lc 51, Lc 52 en de
  lezing vóór Lc 47 bekeken.
- *Scans* zijn alleen voor de vier hierboven genoemde bladzijden bekeken. Een
  volledige controle van alle zatsjala aan het gedrukte Evangelie is niet
  gedaan; de OCR-laag is daarvoor te slecht.
- *Afhankelijkheid van bronnen.* Of de twee digitale teksten echt
  onafhankelijk van elkaar gedigitaliseerd zijn, is niet vast te stellen.
  Ze verschillen in schrift en spelling en hebben elk eigen fouten. Het
  Russische liturgische Evangelie op het Internet Archive hangt vermoedelijk
  samen met de lijst van _Azboeka very_ (zie @scans).
- *Gebruikskolom.* In de lijst staat het feest van de Geboorte van
  Johannes de Doper bij Lc 1 (liturgie) en Lc 3Б (metten) op «24 июля» (24
  juli). Dat is in `zachala.csv` gecorrigeerd tot «24 июня» (24 juni), de
  datum van het feest. Drie andere bronnen geven deze lezingen bij 24 juni:
  het register van de heiligenkalender in het liturgische Evangelie («Месяц
  иуний … 24. Рождество честнаго славнаго пророка, Предтечи и Крестителя
  Иоанна. На утрени Евангелие Луки, зачало 3. На литургии Евангелие Луки,
  зачало 1») @azbyka-evb; de kop van Boecharev bij Lc 1 («Читается 23-го
  сент., в день Зачатия, и 24-го июня, в день Рождества Предтечи и
  Крестителя Иоанна на литургии») @bukharev-lk; en het lectionarium van
  Ponomar, dat bij dit feest Lc 1:24–25, 57–68, 76, 80 (zatsjalo 3) voor
  de metten en Lc 1:1–25, 57–68, 76, 80 (zatsjalo 1) voor de liturgie
  geeft @ponomar-lect. De overige gebruiksgegevens zijn ongewijzigd uit de
  lijst overgenomen en niet gecontroleerd.

= De zatsjala per evangelie <tabellen>

Nummers met een letter (А, Б, В) zijn fragmenten van hetzelfde zatsjalo
(@leeswijzer). Een † betekent dat het beginvers is gecorrigeerd
(@correcties). De titels zijn die van Boecharev (@titels), met een
Nederlandse vertaling eronder; een titel in grijs is overgenomen van het
hoofdfragment. De kolom ‘Gebruik’ geeft de gelegenheden waarop het fragment
gelezen wordt: achtereenvolgens de beweeglijke cyclus, de heiligenkalender
en de bijzondere diensten, elk op een eigen regel. Deze gegevens komen uit de
gebruikskolommen van de lijst van _Azboeka very_ @azbyka-spisok (zie
@lijst). Ze zijn in het Russisch gelaten en, op de datum bij Lc 1 en Lc 3Б na,
ongewijzigd en ongecontroleerd overgenomen (@beperkingen).

#for (boek, naam) in boeknamen {
  heading(level: 2, numbering: none)[#naam]
  zatsjalatabel(boek)
}

= Gegevensbestanden

Naast dit document staan twee CSV-bestanden, waaruit de tabellen hierboven
worden opgebouwd:

- `zachala.csv`: alle 398 fragmenten. Kolommen:
  - `boek`, `nr`, `fragment` en `verzen` (zoals in dit document);
  - `titel`: de titel van Boecharev; `titel_nl`: de Nederlandse vertaling; `titel_kop`: zijn volledige kop zoals
    die op _Azboeka very_ staat (voor Johannes: zoals in de inhoudsopgave van
    de druk van 1915, in de oude spelling); `titel_opmerking`: of de titel van het
    hoofdfragment is overgenomen, of dat het nummer in de bron afwijkt;
  - `gecorrigeerd`;
  - `azbyka` (de oorspronkelijke verwijzing uit de lijst);
  - de drie gebruikskolommen `beweeglijke_cyclus`, `menaion` en
    `bijzondere_diensten` (in het Russisch, zoals in de lijst);
  - `ponomar`: alle lezingen die in het lectionarium van Ponomar dit nummer
    dragen, gescheiden door `|`. Een nummer tussen haken (bijvoorbeeld
    `[84-88]`) geeft aan dat Ponomar meerdere zatsjala tot één lezing
    samenneemt.
- `correcties.csv`: de twaalf gecorrigeerde fragmenten, met de Kerkslavische
  tekst van het beginvers.

De uitsneden uit de scans staan in de map `img`.

#bibliography("bronnen.yml", title: "Bronnen", style: "ieee")
