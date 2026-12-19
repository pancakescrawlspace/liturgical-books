// skazanie.typ -- leesrooster van Apostel en Evangelie voor de beweeglijke cyclus
// Compileren met:  typst compile skazanie.typ
// De tabellen worden gegenereerd uit skazanie/*.csv; die worden gemaakt met
//   python3 skazanie/bouw.py [pad naar een checkout van typiconman/ponomar]

#set document(title: "Сказание седмиц всего лета")
#set page(paper: "a4", margin: (x: 2.2cm, y: 2.4cm), numbering: "1")
// Ponomar Unicode (Kerkslavisch) als terugvalfont voor tekens die Libertinus mist.
#set text(size: 10.5pt, lang: "nl", font: ("Libertinus Serif", "Ponomar Unicode"))
#set par(justify: true)
#set heading(numbering: "1.", supplement: [§])
#show link: set text(fill: rgb("#1a4f8b"))
#show figure.caption: set text(size: 9pt)

#let lezingen = csv("skazanie/lezingen.csv", row-type: dictionary)
#let namen = csv("skazanie/namen.csv", row-type: dictionary)
#let dagen = csv("skazanie/dagen.csv", row-type: dictionary)
#let sprong = csv("skazanie/sprong.csv", row-type: dictionary)
#let winter = csv("skazanie/winter.csv", row-type: dictionary)
#let metten = csv("skazanie/metten.csv", row-type: dictionary)
#let correcties = csv("skazanie/correcties.csv", row-type: dictionary)

#let per-dag = {
  let d = (:)
  for l in lezingen { d.insert(l.b, d.at(l.b, default: ()) + (l,)) }
  d
}
#let naam = {
  let d = (:)
  for n in namen { d.insert(n.b, n) }
  d
}
#let dag-info = {
  let d = (:)
  for x in dagen { d.insert(x.b, x) }
  d
}

#let wd-ru = ("нд", "пн", "вт", "ср", "чт", "пт", "сб")
#let wd-nl = ("zo", "ma", "di", "wo", "do", "vr", "za")
#let grijs(body) = text(size: 7pt, fill: luma(35%), body)

// Eén lezing: (rol:) boek en zatsjalonummer, met de verzen klein erachter.
#let lezing(l) = {
  if l.rol != "" and l.rol != "zondag" { text(style: "italic", l.rol); [: ] }
  [#l.boek~#l.nr]
  if l.polu == "ja" { [ ]; text(size: 6.5pt, style: "italic")[от полу] }
  h(0.3em)
  text(size: 7pt, fill: luma(30%), l.verzen)
  if l.opm != "" { [ ]; text(size: 6.5pt, style: "italic", fill: luma(30%))[(#l.opm)] }
}

#let dienst-nl = (
  "liturgie": "liturgie", "metten": "metten", "vespers": "vespers", "moleben": "moleben",
  "voetwassing": "voetwassing", "na voetwassing": "na de voetwassing",
)

// Cel met alle lezingen van één soort ('A' of 'E') op een dag, behalve de metten.
#let lezingcel(ls, soort) = {
  let x = ls.filter(l => l.soort == soort)
  x
    .map(l => {
      if l.dienst != "liturgie" { text(style: "italic", size: 8pt, dienst-nl.at(l.dienst, default: l.dienst)); [: ] }
      lezing(l)
    })
    .join(linebreak())
}

#let dagcel(b) = {
  let n = naam.at(str(b), default: none)
  let w = calc.rem(b, 7)
  if n != none { [#n.ru \ #grijs(n.nl)] } else { [#wd-ru.at(w) #grijs(wd-nl.at(w))] }
}

// Rooster voor de dagen van..tot (dagnummers als in skazanie/bouw.py).
#let rooster(van, tot) = {
  let rijen = ()
  for b in range(van, tot + 1) {
    let k = str(b)
    let ls = per-dag.at(k, default: ()).filter(l => l.dienst in ("liturgie", "vespers", "moleben"))
    let geen = dag-info.at(k).geen_liturgie == "ja"
    if ls.len() == 0 and not geen { continue }
    if calc.rem(b, 7) == 1 and b >= 57 and b <= 288 {
      let w = calc.div-euclid(b - 50, 7) + 1
      rijen.push(table.cell(colspan: 3, fill: luma(94%))[
        #text(size: 8pt)[Седмица #w #grijs[· week #w na Pinksteren (maandag–zaterdag vóór zondag #w)]]])
    }
    let vul = if calc.rem(b, 7) == 0 { luma(97%) } else { none }
    rijen.push(table.cell(fill: vul, dagcel(b)))
    if geen {
      rijen.push(table.cell(colspan: 2, fill: vul, grijs[geen liturgie («В среду же и пяток не бывает литургиа»)]))
    } else {
      rijen.push(table.cell(fill: vul, lezingcel(ls, "A")))
      rijen.push(table.cell(fill: vul, lezingcel(ls, "E")))
    }
  }
  set text(size: 8.5pt)
  set par(justify: false)
  table(
    columns: (4.6cm, 1fr, 1fr),
    inset: (x: 4pt, y: 2.6pt),
    stroke: (x, y) => (bottom: if y == 0 { 0.6pt } else { 0.15pt + luma(75%) }),
    table.header([*Dag*], [*Apostel*], [*Evangelie*]),
    ..rijen,
  )
}

// De Goede Week: per dag en per dienst.
#let goede-week = {
  let volgorde = ("metten", "liturgie", "voetwassing", "na voetwassing")
  volgorde += range(1, 13).map(n => "lijden " + str(n))
  volgorde += ("uur 1", "uur 3", "uur 6", "uur 9", "vespers")
  let rijen = ()
  for b in range(344, 350) {
    let ls = per-dag.at(str(b), default: ())
    let diensten = volgorde.filter(d => ls.any(l => l.dienst == d))
    for (i, d) in diensten.enumerate() {
      if i == 0 { rijen.push(table.cell(rowspan: diensten.len(), dagcel(b))) }
      let label = if d.starts-with("lijden") { [lijdensevangelie #d.slice(7)] } else if d.starts-with("uur") {
        [#d.slice(4)e uur]
      } else { dienst-nl.at(d) }
      rijen.push(text(style: "italic", label))
      let dl = ls.filter(l => l.dienst == d)
      rijen.push(dl.filter(l => l.soort == "A").map(lezing).join(linebreak()))
      rijen.push(
        dl
          .filter(l => l.soort == "E")
          .map(l => {
            lezing(l)
            if l.incipit != "" { linebreak(); text(size: 6.5pt, fill: luma(30%), l.incipit) }
          })
          .join(linebreak()),
      )
    }
  }
  set text(size: 8.5pt)
  set par(justify: false)
  table(
    columns: (3.2cm, 2.6cm, 1fr, 1.3fr),
    inset: (x: 4pt, y: 2.6pt),
    stroke: (x, y) => (bottom: if y == 0 { 0.6pt } else { 0.15pt + luma(75%) }),
    table.header([*Dag*], [*Dienst*], [*Apostel*], [*Evangelie*]),
    ..rijen,
  )
}

// Telling voor de controles.
#let tel(f) = lezingen.filter(f).len()
#let met-zatsjalo = lezingen.filter(l => l.boek != "")

#align(center)[
  #text(size: 17pt, weight: "bold")[Сказание седмиц всего лета]
  #v(0.2em)
  #text(size: 12pt)[Leesrooster van Apostel en Evangelie voor de beweeglijke cyclus van het kerkelijk jaar]
  #v(0.2em)
  #text(size: 10pt, style: "italic")[Samengesteld op 4 oktober 2026]
]

#v(1em)

= Inleiding

Dit document geeft voor iedere dag van de beweeglijke cyclus van het kerkelijk
jaar de lezingen uit de Apostel en het Evangelie bij de liturgie, zoals de
liturgische boeken van de Russisch-orthodoxe Kerk ze voorschrijven. Het jaar is
verdeeld in vier perioden: de voorvasten (@voorvasten), de Grote Vasten met de
Goede Week (@vasten), de Pinkstertijd (@pinkstertijd) en de weken na Pinksteren
(@na-pinksteren). De metten-evangeliën op zon- en feestdagen staan apart in
@metten.

*Wat dit rooster niet bevat.* Al deze dagen worden gerekend vanaf Pasen, een
beweeglijk feest. De lezingen voor de vaste kalenderdata staan daarom niet in
dit rooster, maar in het afzonderlijke document _Соборник двунадесятим
месяцем_ (`sobornik.pdf`): de negen grote feesten met een vaste datum, de
zaterdagen en zondagen vóór en na de Kruisverheffing, Kerstmis en Theofanie,
de zondagen van de voorvaderen en van de vaders van de concilies, de heiligen
met eigen lezingen, en de algemene lezingen voor heiligen en overledenen. Op
zo’n dag vervangen die lezingen de lezingen van dit rooster of komen ze
erbij. Waar de twee cycli elkaar raken, vooral bij de overgang op Lucas na de
Kruisverheffing (14 september) en bij de aansluiting op de Triodion na
Theofanie, geeft @sprong de regels en de gegevens.

*Benamingen.* In de Russische liturgiewetenschap heet een leesrooster
«лекционарий» (_lektsionari_, lectionarium); Andreev gebruikt die term
@andreev-2018. Een evangelie- of apostelboek dat de lezingen in de volgorde
van het kerkelijk jaar bevat in plaats van de doorlopende bijbeltekst, heet
«апракос» (_aprakos_; «Евангелие-апракос», «Апостол-апракос»). In de huidige
Kerkslavische liturgische boeken staat het rooster als bijlage achter de
tekst, onder de titel «Сказание» (‘opgave’). Het Evangelie heeft «Сказание еже
како на всяк день должно есть чести Евангелие седмиц всего лета» (‘opgave hoe
men iedere dag het Evangelie van de weken van het hele jaar moet lezen’) en de
Apostel «Сказание о прокименах и еже како на всяк день должно есть чести
апостол в седмицах всего лета». Het deel voor de vaste kalenderdata heet
«Соборник двунадесятим месяцем» (‘verzameling voor de twaalf maanden’). Naar
de eerste van deze titels heet dit document _Сказание седмиц всего лета_.

= Bronnen en werkwijze <werkwijze>

== De twee opgaven <opgaven>

Het rooster is overgenomen uit de bijlagen bij het liturgische Evangelie
@azbyka-evb en de liturgische Apostel @azbyka-apb op _Azboeka very_, beide in
burgerlijk schrift. Beide opgaven lopen van Pasen tot en met de zondag van de
kaasverlating en nummeren de weken na Pinksteren doorlopend; de Apostel telt
door tot week 36. Daarna volgt bij beide een afzonderlijke opgave voor de
zaterdagen en zondagen van de Vasten en de Goede Week. Het Evangelie geeft
bovendien bij iedere zondag het metten-evangelie en de toon, en de twaalf
lijdensevangeliën en de evangeliën van de koninklijke uren.

Beide teksten zijn als platte tekst opgeslagen in `skazanie/evangelie.txt` en
`skazanie/apostel.txt`. Het script `skazanie/bouw.py` leest ze in. Iedere
lezing wordt daar gegeven als boek en zatsjalonummer, bijvoorbeeld «Евангелие
Иоанна, зачало 1» of «апостол к римляном, Зачало 79 от полу». De verzen staan
er niet bij. Die zijn opgezocht in de lijsten van _Azboeka very_
@azbyka-spisok @azbyka-apostol-spisok, via `zachala.csv` en `apostol.csv`.
Waar een zatsjalo in meer lengtes gelezen wordt (А, Б, В), is het fragment
gekozen waarvan de gebruikskolom van de lijst deze dag noemt.

== Controle <controle>

Elke lezing is op twee manieren gecontroleerd.

+ *Tegen de gebruikskolom van de lijsten van _Azboeka very_.* Voor iedere
  hoofdlezing is nagegaan of de lijst haar bij dezelfde dag noemt, en
  omgekeerd of iedere dag uit de gebruikskolom een lezing in de opgave heeft.
  De aanvullende lezingen (zie @leeswijzer) staan in de lijst bij de
  gedachtenissen van de heiligen, niet bij de beweeglijke cyclus, en zijn hier
  niet meegeteld.
+ *Tegen het lectionarium van Ponomar* @ponomar-cycli @ponomar-lect. Ponomar
  heeft voor iedere dag van de Pinkstertijd, de weken na Pinksteren en de
  Triodion een bestand met de lezingen. Alleen de onvoorwaardelijke lezingen
  zijn gebruikt. Vanaf ongeveer week 15 na Pinksteren geeft Ponomar de
  lezingen alleen voorwaardelijk, afhankelijk van de paasdatum (zijn eigen
  uitwerking van @sprong); daar is dus geen vergelijking gemaakt.

#let hoofd = met-zatsjalo.filter(l => l.rol == "" and l.dienst != "moleben")
#let pon-nee = tel(l => l.ponomar.starts-with("nee"))
Van de #met-zatsjalo.len() lezingen met een zatsjalonummer zijn er
#tel(l => l.ponomar == "ja") ook bij Ponomar te vinden,
#if pon-nee == 0 [en geen enkele wijkt daarvan af;] else [en #pon-nee wijken
daarvan af;] voor de overige #tel(l => l.ponomar == "–") heeft Ponomar geen
onvoorwaardelijke gegevens. Van de #hoofd.len() hoofdlezingen noemen de
lijsten van _Azboeka very_ er
#hoofd.filter(l => l.csv.starts-with("dag") or l.csv == "eothinon").len() bij
dezelfde dag. De afwijkingen en bijzonderheden zijn:

- *Mc 35 in plaats van Mc 11 (zaterdag van de vijfde week van de Vasten).*
  #correcties.at(0).toelichting Dit is de enige correctie op de opgave.
- *Rom 86 en Rom 87.* Volgens de opgave van de Apostel worden deze gelezen op
  dinsdag en woensdag van week 2 na Pinksteren; Ponomar stemt daarmee overeen.
  De lijst van _Azboeka very_ noemt ze bij dinsdag en woensdag van week 3,
  waar de opgave en Ponomar Rom 95 en Rom 96 hebben. Hier is de lijst
  kennelijk fout («3-й» voor «2-й»); de opgave is aangehouden.
- *Lc 76 (zondag 28) en Lc 72 (zaterdag 29).* De lijst noemt deze alleen bij de
  vaste kalender: de zondag van de voorvaderen en de zaterdag vóór Kerstmis.
  Het Typikon schrijft voor dat Lc 76 altijd op de zondag van de voorvaderen
  gelezen wordt, en op zondag 28 dan de lezing die op die zondag gevallen zou
  zijn: «И на литургии Евангелие чти недели 28, от Луки зачало 76: … непременно
  едино. А в 28 неделю чти рядовое, кое прилучится иныя недели» @tipikon[hfdst. 48, december].
  De opgave geeft ze bij hun eigen week; zo staan ze ook in dit rooster.
- *Gal 206 op Grote Zaterdag.* De lezing bij de metten van Grote Zaterdag is
  «к коринфяном, Зачало 133, конец в 206-м зачале»: 1 Kor 5:6–8, met als slot
  Gal 3:13–14. De lijst noemt dat slot afzonderlijk («Окончание чтения в
  Великую субботу на утрени»).

== Overzicht van de geraadpleegde bronnen <bronnenoverzicht>

#{
  set text(size: 8.5pt)
  set par(justify: false)
  table(
    columns: (auto, 1fr, 1.4fr),
    inset: (x: 4pt, y: 3pt),
    stroke: (x, y) => (bottom: if y == 0 { 0.6pt } else { 0.15pt + luma(75%) }),
    table.header([*Bron*], [*Wat*], [*Gebruik*]),
    [@azbyka-evb], [Liturgisch Evangelie, bijlage «Сказание»], [Hoofdbron voor de Evangelielezingen; de tekst zelf voor de correctie van Mc 35.],
    [@azbyka-apb], [Liturgische Apostel, bijlage «Сказание»], [Hoofdbron voor de Apostellezingen.],
    [@azbyka-spisok], [Lijst van de zatsjala van het Evangelie], [Verzen; controle van het gebruik.],
    [@azbyka-apostol-spisok], [Lijst van de zatsjala van de Apostel], [Verzen; controle van het gebruik.],
    [@ponomar-cycli, @ponomar-lect], [Ponomar: lectionariumgegevens], [Onafhankelijke controle (@controle).],
    [@tipikon], [Typikon], [Regels voor de overgang op Lucas en de winterse herhaling (hfdst. 10 en 48); Mc 35 (hfdst. 49). Lokaal opgeslagen in `tipikon/`.],
    [@azbyka-otstupka], [Encyclopedie-artikel «Отступка и преступка»], [Samenvatting van de regels voor sprong en herhaling (@sprong).],
    [@andreev-2018], [A. A. Andreev, studie over de воздвиженская отступка (2018)], [Regels, praktijk en tabellen voor ieder paasjaar; ter controle van @sprong.],
    [@tikhon-2019], [Hiërodiaken Tichon (Vorobjov), over het doorlopend lezen van het Evangelie in de Goede Week (2019)], [Alleen de samenvatting gelezen; niet verder gebruikt.],
  )
}

Niet zelf ingezien zijn de oudere studies die Andreev bespreekt, onder meer
die van P. P. Mironositski (1916), N. D. Oespenski (1970) en P. V. Oerzjoemtsev
(1963). Ook de eerste opgave van het liturgische Evangelie («Сказание,
приемлющее всего лета число евангельское…»), waarnaar het Typikon en Andreev
verwijzen, staat niet in de uitgave van _Azboeka very_ en is hier alleen via
Andreevs citaten gebruikt.

= Leeswijzer <leeswijzer>

*Dagen.* De eerste kolom geeft voor zon- en feestdagen de kop uit de opgave,
in de spelling van de bron, met een Nederlandse vertaling eronder. Bij de
gewone weekdagen staat alleen de dag (пн = maandag, вт = dinsdag, enz.). De
zondagen zijn licht gearceerd. In de weken na Pinksteren staat boven de
maandag de week (седмица) volgens de telling van de boeken: седмица 2 zijn de
dagen van maandag tot en met zaterdag ná de eerste zondag na Pinksteren, die
uitlopen op zondag 2.

*Lezingen.* Iedere lezing staat als boek en zatsjalonummer (bijvoorbeeld Joh
1), met de verzen klein erachter. De boeknamen zijn de Nederlandse
afkortingen uit de documenten over de zatsjala van het Evangelie en de
Apostel. «от полу» (‘vanaf de helft’) betekent dat de lezing midden in het
zatsjalo begint; de verzen geven dan aan waar.

*Aanvullende lezingen.* Op sommige dagen staat naast de lezing van de dag nog
een tweede lezing, met de aanduiding uit de opgave: «Богородице/Богородицы»
(voor de Moeder Gods), «за упокой» of «мертвым» (voor de overledenen),
«святому/святаго/святых» (voor de heilige of heiligen van de dag),
«преподобному/преподобней/преподобным» (voor de monastieke heilige(n)),
«отцев» (voor de vaders).

*Andere diensten.* Een lezing bij een andere dienst dan de liturgie staat met
de naam van de dienst ervoor (bijvoorbeeld de vespers op Pasen). De
metten-evangeliën van zon- en feestdagen staan in @metten; de Goede Week heeft
een eigen tabel (@goede-week).

= De voorvasten <voorvasten>

De voorvasten beginnen met de zondag van de tollenaar en de farizeeër, tien
weken vóór Pasen. De boeken nummeren deze zondagen als zondag 33 en 34 na
Pinksteren, en de Apostel ook de zaterdagen en zondagen daarna (35, 36): in
hun ideale jaar volgt de Triodion direct op week 33. In werkelijkheid valt de
zondag van de tollenaar op een van de zondagen 33 tot en met 38 na
Pinksteren; zie @winter.

#rooster(280, 301)

= De Grote Vasten <vasten>

Op de weekdagen van de Vasten wordt geen volledige liturgie gevierd; op woensdag
en vrijdag is er de liturgie van de voorafgewijde gaven, met lezingen uit het
Oude Testament maar zonder Apostel en Evangelie. De opgaven geven daarom alleen
de zaterdagen en zondagen.

#rooster(302, 343)

== De Goede Week <goede-week>

Voor de Goede Week geven de opgaven alle diensten: de metten, de liturgie (op
maandag tot en met woensdag die van de voorafgewijde gaven), de voetwassing,
de twaalf lijdensevangeliën (bij de metten van Grote Vrijdag, op donderdagavond
gevierd), de koninklijke uren en de vespers van Grote Vrijdag. Bij de
lijdensevangeliën en de uren geeft het Evangelie ook het begin en het eind
van de lezing («Конец:»); die staan klein onder de verwijzing.

#goede-week

= De Pinkstertijd <pinkstertijd>

De Pinkstertijd (Pentekostarion) loopt van Pasen tot en met de zondag van Alle
Heiligen. Het Evangelie is in deze tijd dat van Johannes, de Apostel de
Handelingen.

#rooster(0, 56)

= De weken na Pinksteren <na-pinksteren>

Dit is het rooster zoals de opgaven het geven: de lezingen van week $n$ in
week $n$ na Pinksteren, voor de Apostel en het Evangelie gelijk. In de
praktijk geldt dat voor de Apostel ongewijzigd, maar het Evangelie gaat na de
zondag na de Kruisverheffing over op de lezingen van week 18 (Lucas),
ongeacht in welke week dat valt. Hoe de Evangelielezingen daardoor in een
bepaald jaar verschuiven, staat in @sprong.

#rooster(57, 279)

= De Lucaanse sprong en de winterse herhaling <sprong>

== De regels <regels>

De weken na Pinksteren zijn in de boeken genummerd vanaf Pinksteren, maar het
Typikon koppelt het begin van Lucas aan een vaste datum: «От недели же
пентикостиа, до месяца септемвриа, чтется еже от Матфеа Евангелие … От новаго
же лета, сиречь, от недели яже по Воздвижении, до недели сырныя, чтется еже от
Луки святаго Евангелие» @tipikon[hfdst. 10]. Daaruit volgen twee
verschuivingen, die in het Russisch «отступка» (teruggaan: lezingen worden
herhaald) en «преступка» (overstappen: lezingen vallen weg) heten
@azbyka-otstupka.

*De sprong in september* («воздвиженская» of «сентябрьская отступка/
преступка», in het Engels _Lukan jump_). Op de maandag na de zondag na de
Kruisverheffing begint het Evangelie met de lezingen van week 18 (Lc 10 en
verder), in welke week na Pinksteren dat ook valt @azbyka-otstupka
@andreev-2018. Valt die zondag vóór zondag 17 (late Pasen), dan vallen de
laatste weken van Matteüs en Marcus weg (преступка); valt hij erna (vroege
Pasen), dan zijn er weken te veel, en worden lezingen herhaald (отступка). De
Apostel verschuift niet. Het Concilie van 1917–1918 heeft deze praktijk
aanbevolen; sinds 1963 staat zij in de kalenders van het Patriarchaat van
Moskou @andreev-2018.

*De herhaling in januari* («зимняя» of «крещенская отступка»). De Triodion
begint met de zondag van de tollenaar en de farizeeër, die volgens het
Typikon tussen 11 januari en 15 februari valt @tipikon[hfdst. 48, 11 januari].
Zijn er tussen het eind van de lezingen en die zondag nog weken over, dan
worden lezingen herhaald: «Подобает ведати: Яко Евангелиа и апостолы от
недели Мясопустныя, вспять исчитая, до недели приидущия, яже есть первая по
просвещения недели. Уведав известно, в кое число месяца пред Мясопустною
неделею будет неделя о мытари и фарисеи, и вспять изчет на мимошедшия недели
возвратився, начни ряд досязающь недели о мытари и фарисеи. Аще же когда
преизбудет недель сих, оставив блюди ряд о мытари и фарисеи» @tipikon[hfdst.
48, 7 januari].

*Welke lezingen herhaald worden*, is niet eenduidig voorgeschreven. Voor de
weekdagen in september zegt de eerste opgave van het Evangelie alleen
«возвращайся вспять, и отнюдуже хощеши, чти пять дней»; de kalenders van het
Patriarchaat herhalen meestal week 11 (de laatste week van Matteüs), soms
week 17. Andreev stelt voor in plaats daarvan de weken 31 en 30 vóór week 17
te lezen, omdat de lezingen van week 17 dezelfde zijn als die van week 32
(Mc 48–53), en in jaren met een преступка de in september overgeslagen weken
van Marcus (15 en 16) in december en januari in te halen @andreev-2018. Voor
de zondagen en zaterdagen geldt: Lc 94 (Zacheüs, zondag 32) wordt altijd op de
zondag vóór die van de tollenaar gelezen; ontbrekende zondagen worden gevuld
met de lezingen van zondagen die in dat jaar een eigen lezing hadden (vóór en
na Kerstmis en Theofanie), en zo nodig met die van zondag 17 (Matteüs, de
Kananese vrouw) en 16, die in september wegvielen @andreev-2018. Daarbij komen de
vaste verschuivingen van Lc 76 naar de zondag van de voorvaderen en van Lc 72
naar de zaterdag vóór Kerstmis (@controle).

== De sprong per paasdatum <sprongtabel>

De sprong hangt alleen af van de datum van Pasen. In de tabel is $N$ het
nummer van de zondag na de Kruisverheffing, geteld als zondag na Pinksteren;
Lucas begint op de maandag daarna, met de lezingen van week 18. De sprong is
$17 - N$ weken: positief betekent dat zoveel weken wegvallen (преступка),
negatief dat zoveel weken herhaald worden (отступка). Na de sprong wordt in
week $k$ na Pinksteren het Evangelie van week $k + 17 - N$ gelezen. Alle data
zijn juliaans (oude stijl); de letter is de sleutelletter (ключевая буква) van
de paastabel van het Typikon.

#{
  set text(size: 8.5pt)
  set par(justify: false)
  let sp(x) = {
    let n = int(x)
    if n > 0 { [+#n (преступка)] } else if n < 0 { [#n (отступка)] } else { [0] }
  }
  table(
    columns: (auto, auto, auto, auto, auto, auto, 1fr),
    inset: (x: 4pt, y: 2.4pt),
    align: (center, left, left, left, center, left, left),
    stroke: (x, y) => (bottom: if y == 0 { 0.6pt } else { 0.15pt + luma(75%) }),
    table.header([*Letter*], [*Pasen*], [*Pinksteren*], [*Zondag na Kruisverh.*], [$N$], [*Lucas vanaf*], [*Sprong*]),
    ..sprong.map(r => (r.letter, r.pasen, r.pinksteren, r.zondag_na_kruisverheffing, r.N, r.lucas_vanaf, sp(r.sprong))).flatten(),
  )
}

De uitkomst stemt overeen met het artikel op _Azboeka very_: отступка bij
Pasen tot en met 30 maart, geen verschuiving van 31 maart tot en met 6 april,
en een преступка van één tot drie weken vanaf 7 april @azbyka-otstupka. De
vroegste aanvang van Lucas is de maandag van week 15, zoals ook Andreev
opmerkt @andreev-2018.

== De herhaling in januari per paasjaar <winter>

De winterse herhaling hangt af van de datum van Pasen in dit en in het
volgende jaar. Is $M$ het nummer van de zondag van de tollenaar als zondag na
Pinksteren, dan moeten vóór die zondag nog $M - N - 16$ weken
Evangelielezingen (weekdagen) gelezen worden boven de reeks van de boeken, en
$M - 33$ weken Apostellezingen. In de tabel zijn de paasdata van het volgende
jaar met dezelfde uitkomst samengenomen. Alle combinaties die in de
paascyclus van 532 jaar voorkomen, zijn berekend voor de jaren 1941–2472. Dat
geeft #winter.len() combinaties, evenveel als Andreev telt; voor iedere
combinatie die ook in zijn tabellen staat, geeft de berekening dezelfde zondag
van de tollenaar @andreev-2018. Voor de verdeling van de lezingen over de
afzonderlijke dagen in een bepaald jaar, inclusief de zaterdagen en zondagen
rond Kerstmis en Theofanie, zie de tabellen van Andreev.

#{
  set text(size: 8pt)
  set par(justify: false)
  table(
    columns: (auto, auto, 1fr, auto, auto, auto, auto),
    inset: (x: 4pt, y: 2.2pt),
    align: (left, left, left, center, center, center, center),
    stroke: (x, y) => (bottom: if y == 0 { 0.6pt } else { 0.15pt + luma(75%) }),
    table.header([*Pasen*], [], [*Volgende Pasen*], [$M$], [$N$], [*Ev.*], [*Ap.*]),
    ..winter.map(r => (r.letter, r.pasen, r.volgende, r.M, r.N, r.herhaling_evangelie, r.herhaling_apostel)).flatten(),
  )
}

De Evangeliekolom ligt tussen 0 en 5 weken en is alleen 0 als het volgende
Pasen op 22 maart valt; ook dat stemt overeen met _Azboeka very_
@azbyka-otstupka.

= De metten-evangeliën op zon- en feestdagen <metten>

Op zondag wordt bij de metten een van de elf opstandingsevangeliën gelezen
(«евангелия утренние воскресные»), in een vaste volgorde die met de zondag
van Alle Heiligen begint. Het Evangelie noemt ze bij iedere zondag van de
weken na Pinksteren, samen met de toon; ze lopen door met de zondagen na
Pinksteren en volgen de sprong in september niet. Zondag $n$ na Pinksteren heeft
opstandingsevangelie $((n - 1) mod 11) + 1$ en toon $((n - 2) mod 8) + 1$. In
de Pinkstertijd en op enkele feesten heeft de dag een eigen metten-evangelie;
op de zondagen van de voorvasten en de Vasten staat in de opgave alleen
«Евангелие утреннее воскресное» (het opstandingsevangelie volgens de reeks).

#{
  set text(size: 8.5pt)
  set par(justify: false)
  let rijen = ()
  for b in range(0, 344) {
    let ls = per-dag.at(str(b), default: ()).filter(l => l.dienst == "metten")
    if ls.len() == 0 { continue }
    let t = dag-info.at(str(b)).toon
    rijen.push(dagcel(b))
    rijen.push(if t != "" { t } else { [] })
    rijen.push(
      ls
        .map(l => if l.rol == "zondag" { grijs[opstandingsevangelie volgens de reeks] } else {
          let n = metten.filter(m => m.boek == l.boek and m.zatsjalo == l.nr)
          lezing(l)
          if n.len() > 0 and b >= 56 { [ ]; grijs[(nr. #n.at(0).nr)] }
        })
        .join(linebreak()),
    )
  }
  table(
    columns: (4.6cm, auto, 1fr),
    inset: (x: 4pt, y: 2.4pt),
    stroke: (x, y) => (bottom: if y == 0 { 0.6pt } else { 0.15pt + luma(75%) }),
    table.header([*Dag*], [*Toon*], [*Metten-evangelie*]),
    ..rijen,
  )
}

De elf opstandingsevangeliën zelf:

#{
  set text(size: 8.5pt)
  table(
    columns: (auto, auto, auto),
    inset: (x: 5pt, y: 2.4pt),
    stroke: (x, y) => (bottom: if y == 0 { 0.6pt } else { 0.15pt + luma(75%) }),
    table.header([*Nr.*], [*Zatsjalo*], [*Verzen*]),
    ..metten.map(m => (m.nr, [#m.boek #m.zatsjalo], m.verzen)).flatten(),
  )
}

= Gegevensbestanden

Naast dit document staan in de map `skazanie`:

- `evangelie.txt`, `apostel.txt`: de twee opgaven als platte tekst;
- `bouw.py`: het script dat de onderstaande bestanden maakt;
- `lezingen.csv`: één rij per lezing, met de dag (`b`: 0 = Pasen, 49 =
  Pinksteren, 280 = zondag van de tollenaar, 349 = Grote Zaterdag), de dienst,
  de soort (`A`/`E`), de rol, het boek, het zatsjalonummer en het fragment, de
  verzen, `polu` (от полу), en de uitkomst van de controles (`csv`, `ponomar`);
- `dagen.csv`, `namen.csv`: de koppen uit beide opgaven, de toon, en de
  Nederlandse namen;
- `metten.csv`: de elf opstandingsevangeliën;
- `sprong.csv`, `winter.csv`: de tabellen van @sprong;
- `correcties.csv`, `controle.txt`: de correctie en het verslag van de
  controles.

Het Typikon van _Azboeka very_ staat als platte tekst in de map `tipikon`,
één bestand per hoofdstuk.

#bibliography("bronnen.yml", title: "Bronnen", style: "ieee")
