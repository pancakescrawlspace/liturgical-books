// sobornik.typ -- lezingen van Apostel en Evangelie voor de vaste kalender (Соборник двунадесятим месяцем)
// Compileren met:  typst compile sobornik.typ
// De tabellen worden gegenereerd uit sobornik/*.csv; die worden gemaakt met
//   python3 sobornik/bouw.py [pad naar een checkout van typiconman/ponomar]

#set document(title: "Соборник двунадесятим месяцем")
#set page(paper: "a4", margin: (x: 2.2cm, y: 2.4cm), numbering: "1")
// Ponomar Unicode (Kerkslavisch) als terugvalfont voor tekens die Libertinus mist.
#set text(size: 10.5pt, lang: "nl", font: ("Libertinus Serif", "Ponomar Unicode"))
#set par(justify: true)
#set heading(numbering: "1.", supplement: [§])
#show link: set text(fill: rgb("#1a4f8b"))

#let lezingen = csv("sobornik/lezingen.csv", row-type: dictionary)
#let dagen = csv("sobornik/dagen.csv", row-type: dictionary)
#let namen = csv("sobornik/namen.csv", row-type: dictionary)
#let correcties = csv("sobornik/correcties.csv", row-type: dictionary)
#let opmerkingen = csv("sobornik/opmerkingen.csv", row-type: dictionary)

#let per-dag = {
  let d = (:)
  for l in lezingen { d.insert(l.id, d.at(l.id, default: ()) + (l,)) }
  d
}
#let naam = {
  let d = (:)
  for n in namen { d.insert(n.id, n.nl) }
  d
}

#let grijs(body) = text(size: 7pt, fill: luma(35%), body)
#let klein-it(body) = text(size: 6.5pt, style: "italic", fill: luma(30%), body)

#let maand-ru = (
  "9": "Месяц септемврий", "10": "Месяц октоврий", "11": "Месяц ноемврий", "12": "Месяц декемврий",
  "1": "Месяц ианнуарий", "2": "Месяц февруарий", "3": "Месяц март", "4": "Месяц априллий",
  "5": "Месяц маий", "6": "Месяц иуний", "7": "Месяц иулий", "8": "Месяц август",
)
#let maand-nl = (
  "1": "januari", "2": "februari", "3": "maart", "4": "april", "5": "mei", "6": "juni",
  "7": "juli", "8": "augustus", "9": "september", "10": "oktober", "11": "november", "12": "december",
)
#let maand-kort = (
  "1": "jan.", "2": "febr.", "3": "mrt.", "4": "apr.", "5": "mei", "6": "juni",
  "7": "juli", "8": "aug.", "9": "sept.", "10": "okt.", "11": "nov.", "12": "dec.",
)

// Burgerlijke (gregoriaanse) datum bij een juliaanse datum, voor 1900–2099, in een gewoon jaar.
#let burgerlijk(m, d) = {
  let g = datetime(year: 2001, month: int(m), day: int(d)) + duration(days: 13)
  [#g.day() #maand-kort.at(str(g.month()))]
}

#let dienst-nl = ("metten": "metten", "waterwijding": "waterwijding")
#let dienst-label(d) = {
  if d.starts-with("uur ") { [#d.slice(4)e uur] } else { dienst-nl.at(d, default: d) }
}

// Eén lezing: (voorwaarde, of, rol:) boek en zatsjalonummer, met de verzen klein erachter.
#let lezing(l) = {
  if l.voorwaarde != "" { klein-it[#l.voorwaarde:]; [ ] }
  if l.alt != "" { text(style: "italic", size: 8pt)[или]; [ ] }
  if l.rol != "" { text(style: "italic", l.rol); [: ] }
  if l.nr == "" {
    text(style: "italic", l.opm)
    [ ]
    grijs[(lezing van de dag)]
  } else {
    [#l.boek~#l.nr#if l.tot != "" [–#l.tot]]
    if l.gecorrigeerd != "" { super[\*] }
    if l.opmerking != "" { super[?] }
    if l.polu == "ja" { [ ]; klein-it[от полу] }
    h(0.3em)
    text(size: 7pt, fill: luma(30%), l.verzen)
    if l.opm != "" { [ ]; klein-it[(#l.opm)] }
  }
}

// Cel met alle lezingen van één soort ('A' of 'E') bij een gedachtenis, in de volgorde van de opgave.
#let lezingcel(ls, soort) = {
  ls
    .filter(l => l.soort == soort)
    .map(l => {
      if l.dienst != "liturgie" { text(style: "italic", size: 8pt, dienst-label(l.dienst)); [: ] }
      lezing(l)
    })
    .join(linebreak())
}

#let kop(d) = {
  let ru = if d.kop_ev != "" { d.kop_ev } else { d.kop_ap }
  [#ru \ #grijs(naam.at(d.id, default: ""))]
}

#let tabel(rijen, eerste) = {
  set text(size: 8.5pt)
  set par(justify: false)
  table(
    columns: if eerste == none { (5.4cm, 1fr, 1fr) } else { (eerste, 4.8cm, 1fr, 1fr) },
    inset: (x: 4pt, y: 2.6pt),
    stroke: (x, y) => (bottom: if y == 0 { 0.6pt } else { 0.15pt + luma(75%) }),
    table.header(
      ..if eerste == none { ([*Dienst*],) } else { ([*Datum*], [*Gedachtenis*]) },
      [*Apostel*],
      [*Evangelie*],
    ),
    ..rijen,
  )
}

// Rooster van één maand.
#let maand(m) = {
  let rijen = ()
  let vorige = none
  for d in dagen.filter(d => d.maand == str(m) and d.soort in ("maand", "zri")) {
    let ls = per-dag.at(d.id, default: ())
    let zri = d.soort == "zri"
    let vul = if zri { luma(96%) } else { none }
    let datum = if zri {
      let ru = if d.kop_ev.starts-with("Суббота") { "сб" } else { "нд" }
      [#ru \ #grijs(if ru == "сб" [za] else [zo])]
    } else if d.dag == vorige { [] } else {
      [*#d.dag* \ #grijs(burgerlijk(d.maand, d.dag))]
    }
    if not zri { vorige = d.dag }
    rijen.push(table.cell(fill: vul, datum))
    rijen.push(table.cell(fill: vul, kop(d)))
    rijen.push(table.cell(fill: vul, lezingcel(ls, "A")))
    rijen.push(table.cell(fill: vul, lezingcel(ls, "E")))
  }
  tabel(rijen, 1.15cm)
}

// De algemene lezingen: per dienst.
#let algemeen = {
  let rijen = ()
  for d in dagen.filter(d => d.soort == "algemeen") {
    let ls = per-dag.at(d.id, default: ())
    rijen.push(kop(d))
    rijen.push(lezingcel(ls, "A"))
    rijen.push(lezingcel(ls, "E"))
  }
  tabel(rijen, none)
}

#let wd-ru = ("пн": "В понедельник", "вт": "Во вторник", "ср": "В среду", "чт": "В четверток", "пт": "В пяток", "сб": "В субботу")
#let wd-nl = ("пн": "maandag", "вт": "dinsdag", "ср": "woensdag", "чт": "donderdag", "пт": "vrijdag", "сб": "zaterdag")
#let upokoj = {
  let ls = per-dag.at("upokoj")
  let rijen = ()
  for w in ("пн", "вт", "ср", "чт", "пт", "сб") {
    let x = ls.filter(l => l.rol == w).map(l => l + (rol: ""))
    rijen.push([#wd-ru.at(w) \ #grijs(wd-nl.at(w))])
    rijen.push(lezingcel(x, "A"))
    rijen.push(lezingcel(x, "E"))
  }
  tabel(rijen, none)
}

// Telling voor de controles.
#let met-zatsjalo = lezingen.filter(l => l.nr != "")
#let tel(f) = met-zatsjalo.filter(f).len()
#let gedachtenissen = dagen.filter(d => d.soort in ("maand", "zri"))

#align(center)[
  #text(size: 17pt, weight: "bold")[Соборник двунадесятим месяцем]
  #v(0.2em)
  #text(size: 12pt)[Lezingen van Apostel en Evangelie voor de vaste kalender van het kerkelijk jaar]
  #v(0.2em)
  #text(size: 10pt, style: "italic")[Samengesteld op 19 december 2026]
]

#v(1em)

= Inleiding

Dit document geeft de lezingen uit de Apostel en het Evangelie voor de vaste
kalender van het kerkelijk jaar: de feesten en heiligen met een vaste datum,
van 1 september tot en met 31 augustus, zoals de liturgische boeken van de
Russisch-orthodoxe Kerk ze voorschrijven. Het is de tegenhanger van
_Сказание седмиц всего лета_ (`skazanie.pdf`), dat de lezingen van de
beweeglijke cyclus geeft, gerekend vanaf Pasen. Beide samen vormen het volledige
leesrooster.

In de liturgische boeken staat deze opgave als tweede bijlage, na het
«Сказание» van de beweeglijke cyclus, onder de titel «Соборник двунадесятим
месяцем» (‘verzameling voor de twaalf maanden’). Het Evangelie geeft als
ondertitel «Сказание праздников Господских и Богородичных, и избранных святых,
Евангелиа утренняя и Евангелиа на литургиах» (‘opgave van de feesten van de
Heer en van de Moeder Gods en van uitgekozen heiligen: de evangeliën van de
metten en van de liturgie’); de Apostel «Сказание коемуждо празднику и
избранным святым, апостолы и прокимены на Литургии».

*Wat erin staat.* De opgave noemt alleen de dagen met eigen lezingen:
#gedachtenissen.len() gedachtenissen in totaal. Dat zijn de negen grote feesten
met een vaste datum (Geboorte van de Moeder Gods, Kruisverheffing, Intrede,
Kerstmis, Theofanie, Ontmoeting, Annunciatie, Gedaanteverandering en
Ontslaping) met hun voorfeesten en afsluitingen, de feesten van Johannes de
Doper, de apostelen, een aantal ikonen van de Moeder Gods, en de heiligen die
in de Russische Kerk een eigen dienst met eigen lezingen hebben. Daarbij komen
de dagen die aan een weekdag gebonden zijn: de zaterdagen en zondagen vóór en
na de Kruisverheffing, Kerstmis en Theofanie, de zondag van de voorvaderen, de
zondagen van de vaders van de concilies en de zondag van de nieuwe martelaren
en belijders van Rusland. Achteraan staan de algemene lezingen voor heiligen
die geen eigen lezingen hebben (@algemeen) en de lezingen voor de overledenen
(@upokoj).

*Hoe de twee cycli samengaan.* Op een gewone dag wordt de lezing van de
beweeglijke cyclus gelezen. Op een dag uit dit document komt de lezing van de
heilige erbij of in de plaats daarvan, volgens de rang van het feest. De opgave
zegt dat met een paar vaste formules, die in de Leeswijzer (@leeswijzer)
uitgelegd worden: «и дне» (‘en van de dag’) betekent dat ook de lezing van de
beweeglijke cyclus gelezen wordt, en wel eerst; bij de grote feesten vervalt die.
Waar de twee cycli elkaar raken, zoals bij de overgang op Lucas na de
Kruisverheffing en bij de zondagen rond Kerstmis en Theofanie, zie
_Сказание седмиц всего лета_, § 8.

*Data.* Alle data zijn juliaans (oude stijl), zoals in de boeken. Klein onder
de datum staat de burgerlijke (gregoriaanse) datum voor de jaren 1900–2099,
13 dagen later. In een schrikkeljaar valt die voor de juliaanse data van 16 tot
en met 28 februari één dag eerder (bijvoorbeeld 24 februari op 8 maart in
plaats van 9 maart).

= Bronnen en werkwijze <werkwijze>

== De twee opgaven <opgaven>

De lezingen zijn overgenomen uit de bijlage «Соборник двунадесятим месяцем»
bij het liturgische Evangelie @azbyka-evb en de liturgische Apostel
@azbyka-apb op _Azboeka very_, beide in burgerlijk schrift, opgehaald op 19
december 2026. Het Evangelie geeft per dag de evangeliën van de metten en van
de liturgie, de Apostel per dag de prokimen, de apostellezing en het
alleluia. De prokimena en alleluia’s zijn in dit document weggelaten.

Beide teksten zijn als platte tekst opgeslagen in `sobornik/evangelie.txt` en
`sobornik/apostel.txt` (gemaakt met `sobornik/haal.py`). Het script
`sobornik/bouw.py` leest ze in. Het herkent de gedachtenissen aan het
dagnummer aan het begin van de kop, en de lezingen aan «зачало N» met het boek
ervoor. Het onderscheidt de diensten (metten, liturgie, de uren, de
waterwijding), de aanduidingen voor wie de lezing is («дне», «святому» enz.),
voorwaarden («Аще …») en alternatieven («или»). De twee opgaven zijn per
gedachtenis aan elkaar gekoppeld: de gedachtenissen met een datum op de
datum, de aan een weekdag gebonden dagen op hun naam. Alleen de gedachtenis
van Stefanus de Nieuwe (28 november) staat in de Apostel en niet in het
Evangelie; daar is de Evangeliekolom leeg.

De verzen staan niet in de opgaven. Die zijn opgezocht in de lijsten van
_Azboeka very_ @azbyka-spisok @azbyka-apostol-spisok, via `zachala.csv` en
`apostol.csv`. Waar een zatsjalo in meer lengtes gelezen wordt (А, Б, В), is
gekozen:

+ het fragment waarvan de gebruikskolom van de lijst deze datum of deze heilige
  noemt;
+ anders, bij «от полу», het fragment dat niet aan het begin van het zatsjalo
  begint;
+ anders het fragment dat de lijst bij een algemene dienst van dezelfde soort
  noemt (bijvoorbeeld «общее святителям» bij een hiërarch);
+ anders het fragment met dezelfde verzen als bij Ponomar (zie hieronder).

== Controle <controle>

Elke lezing is op drie manieren gecontroleerd.

+ *Tegen de gebruikskolom van de lijsten van _Azboeka very_.* Van de
  #met-zatsjalo.len() lezingen met een zatsjalonummer noemt de lijst er
  #tel(l => l.csv == "datum") bij dezelfde datum en #tel(l => l.csv == "naam")
  bij dezelfde heilige of hetzelfde feest; bij
  #tel(l => l.csv == "algemeen") noemt zij een algemene dienst van dezelfde
  soort. De overige #tel(l => l.csv in ("enig fragment", "fragment volgens Ponomar", "geen gebruik"))
  noemt de lijst niet bij deze dag. De gebruikskolom is voor de vaste kalender
  onvolledig: zij kan een lezing bevestigen, maar niet weerleggen.
+ *Tegen de gegevens van Ponomar* @ponomar-menaion @ponomar-lect. Ponomar heeft
  voor iedere datum de gedachtenissen en per gedachtenis de lezingen. Van de
  lezingen met een zatsjalonummer zijn er #tel(l => l.ponomar == "ja") ook bij
  Ponomar te vinden. Bij #tel(l => l.ponomar.starts-with("– gedachtenis"))
  heeft Ponomar de gedachtenis niet (veel Russische heiligen en ikonen), bij
  #tel(l => l.ponomar in ("– geen metten", "– geen waterwijding")) geeft het
  geen metten-evangelie of geen lezingen voor de waterwijding, en bij
  #tel(l => l.ponomar == "–") heeft het voor de dag helemaal geen lezingen.
  Waar Ponomar op dezelfde datum wel lezingen voor andere heiligen geeft, is
  met de hand nagegaan dat het om een andere gedachtenis gaat.
  #tel(l => l.ponomar.starts-with("nee")) lezingen wijken werkelijk af; zie
  @twijfel. De algemene lezingen en die voor de
  overledenen zijn niet met Ponomar vergeleken.
+ *Tegen het Typikon* @tipikon[hfdst. 48]. Waar de eerste twee controles
  twijfel lieten, is het Typikon nagelezen, dat bij de meeste gedachtenissen de
  hele dienst beschrijft, met de lezingen. Voor de maand mei is ook de
  Kerkslavische uitgave van de Apostel van 2001 @azbyka-apb-cu ingezien
  (blz. 494–497 van de scan); die heeft een andere keuze van heiligen.

=== Correcties <correcties>

Op #correcties.len() plaatsen is de opgave van _Azboeka very_ verbeterd; in de
tabellen staat dan een sterretje (\*) achter het zatsjalonummer.

#{
  let dag(id) = {
    let p = id.split("-")
    [#int(p.at(1)) #maand-nl.at(str(int(p.at(0))))]
  }
  for c in correcties [
    - *#dag(c.id): #c.boek #c.nr in plaats van #c.bron.* #c.toelichting
  ]
}

=== Afwijkingen en twijfelgevallen <twijfel>

Op de volgende plaatsen is de opgave aangehouden, al wijkt zij af van Ponomar
of lijkt zij twijfelachtig. Een vraagteken (?) in de tabel verwijst naar de
twee twijfelgevallen.

#{
  let dag(id) = {
    let p = id.split("-")
    [#int(p.at(1)) #maand-nl.at(str(int(p.at(0))))]
  }
  for o in opmerkingen {
    let l = lezingen.find(l => l.id == o.id and l.soort == o.soort and l.dienst == o.dienst and l.nr == o.nr)
    [- *#dag(o.id), #if o.dienst == "metten" [metten] else [liturgie]: #l.boek #o.nr.* #o.opmerking]
  }
}
- *20 december, Evangelie (Johannes van Kronstadt).* De opgave geeft
  «святаго праведнаго» Mt 11 (5:14–19), de algemene lezing voor hiërarchen;
  Ponomar, dat de gedachtenis uit de kalender van de Russische Kerk in het
  buitenland heeft, geeft Lc 26 (6:31–36).
- *21 mei, Apostel.* De opgave geeft Gal 200 (1:11–19), en alleen «внутрь
  50-цы» (in de tijd tussen Pasen en Pinksteren) Hand 49. Ponomar geeft alleen
  Hand 49.
- *Zondag van de nieuwe martelaren (januari).* De opgave geeft «Луки, зачало
  105–106», doorlopend gelezen: Lc 21:8–19. Ponomar geeft alleen Lc 106
  (21:12–19).

== Overzicht van de geraadpleegde bronnen <bronnenoverzicht>

#{
  set text(size: 8.5pt)
  set par(justify: false)
  table(
    columns: (auto, 1fr, 1.4fr),
    inset: (x: 4pt, y: 3pt),
    stroke: (x, y) => (bottom: if y == 0 { 0.6pt } else { 0.15pt + luma(75%) }),
    table.header([*Bron*], [*Wat*], [*Gebruik*]),
    [@azbyka-evb], [Liturgisch Evangelie, bijlage «Соборник двунадесятим месяцем»], [Hoofdbron voor de Evangelielezingen.],
    [@azbyka-apb], [Liturgische Apostel, bijlage «Соборник двунадесятим месяцем»], [Hoofdbron voor de Apostellezingen.],
    [@azbyka-spisok], [Lijst van de zatsjala van het Evangelie], [Verzen; keuze van het fragment; controle.],
    [@azbyka-apostol-spisok], [Lijst van de zatsjala van de Apostel], [Verzen; keuze van het fragment; controle.],
    [@ponomar-menaion, @ponomar-lect], [Ponomar: gedachtenissen per datum en hun lezingen], [Onafhankelijke controle; keuze van het fragment als de lijst niet beslist.],
    [@tipikon], [Typikon, hfdst. 48 (Месяцеслов)], [Controle van twijfelgevallen; correcties van 25 mei en 22 juli. Lokaal opgeslagen in `tipikon/`.],
    [@azbyka-apb-cu], [Apostel, Kerkslavische uitgave (Moskou 2001), scan], [Controle van mei (8 mei zonder boeknaam).],
  )
}

= Leeswijzer <leeswijzer>

*Datum en gedachtenis.* De eerste kolom geeft de juliaanse datum, met de
burgerlijke datum klein eronder. Heeft een dag meer gedachtenissen met eigen
lezingen, dan staan die onder elkaar. De tweede kolom geeft de kop uit het
Evangelie, in de spelling van de bron, met een Nederlandse vertaling eronder.
De dagen die aan een weekdag gebonden zijn, staan licht gearceerd op hun plaats
in de maand, met de weekdag (сб = zaterdag, нд = zondag) in plaats van een
datum; de kop zegt welke dag bedoeld is.

*Lezingen.* Iedere lezing staat als boek en zatsjalonummer (bijvoorbeeld Joh
36), met de verzen klein erachter. De boeknamen zijn de Nederlandse
afkortingen uit de documenten over de zatsjala van het Evangelie en de
Apostel. «от полу» (‘vanaf de helft’) betekent dat de lezing midden in het
zatsjalo begint; de verzen geven dan aan waar. Een lezing bij een andere dienst
dan de liturgie staat met de naam van de dienst ervoor: de metten, de
koninklijke uren op de vooravond van Kerstmis en Theofanie, en de
waterwijding.

*Voor wie de lezing is.* Heeft een dag meer lezingen, dan noemt de opgave voor
wie of waarvoor iedere lezing is; die aanduiding staat cursief voor de lezing.
De meest voorkomende:

- «дне и святаго», «дне и святыя», «дне и святым» enz.: ‘van de dag en van de
  heilige’, de lezing van de dag uit de beweeglijke cyclus, gevolgd door die van
  de heilige(n). Zo ook «дне и праздника» (van de dag en van het feest),
  «дне и Предтечи», «дне и пророка» enz.;
- «святому», «святаго», «святым», «преподобному», «апостолу» enz.: de lezing
  voor de heilige, naast die van het feest;
- «праздника»: de lezing van het feest;
- «другий», «третий»: een tweede en derde lezing;
- «гласа и новомучеников»: van de toon (de zondagslezing) en van de nieuwe
  martelaren.

Achter een lezing staat soms «(и дне)» of «(дне)»: dan wordt ook de lezing van
de dag gelezen. Staat er alleen «дне», zonder zatsjalo, dan wordt alleen de
lezing van de dag gelezen.

*Voorwaarden en alternatieven.* Een voorwaarde uit de opgave («Аще …», ‘als
…’) staat klein en cursief voor de lezing waarvoor zij geldt; de lezing
erboven is dan die voor het gewone geval. Een alternatief («или», ‘of’) staat
als aparte regel met «или» ervoor.

= De twaalf maanden <maanden>

#for m in (9, 10, 11, 12, 1, 2, 3, 4, 5, 6, 7, 8) [
  == #upper(maand-nl.at(str(m)).first())#maand-nl.at(str(m)).slice(1) #h(0.4em) #text(weight: "regular", size: 0.85em)[(#maand-ru.at(str(m)))]

  #maand(m)
]

= Algemene lezingen voor heiligen <algemeen>

Voor een heilige zonder eigen lezingen, of als een eigen dienst gevierd wordt
voor een heilige die in de opgave niet staat, worden de algemene lezingen van
zijn of haar soort gebruikt. Het Evangelie geeft ze onder het kopje
«Евангелиа обща святым, имже егда творим службу» (‘algemene evangeliën voor
de heiligen, wanneer wij voor hen een dienst vieren’), de Apostel onder
«Прокимени, апостоли и аллилуиаре общи святым, имже егда творим службу». Bij
de Moeder Gods geeft het Evangelie ook het metten-evangelie.

#algemeen

= Lezingen voor de overledenen <upokoj>

Voor de overledenen («за упокой», «за мертвыя») geven beide opgaven een lezing
per weekdag. Het Evangelie noemt ze «Евангелиа за упокой по вся дни», de
Apostel «Служба за мертвыя».

#upokoj

= Gegevensbestanden

Naast dit document staan in de map `sobornik`:

- `evangelie.txt`, `apostel.txt`: de twee opgaven als platte tekst;
- `haal.py`: het script dat ze van _Azboeka very_ haalt;
- `bouw.py`: het script dat de onderstaande bestanden maakt;
- `lezingen.csv`: één rij per lezing, met de gedachtenis (`id`: maand-dag,
  `-2` voor een tweede gedachtenis op dezelfde dag, `z` voor een dag die aan een
  weekdag gebonden is, `alg` voor de algemene lezingen), de soort (`A`/`E`), de
  dienst, de rol, de voorwaarde, het alternatief, het boek, het zatsjalonummer
  en het fragment, de verzen, `polu` (от полу), en de uitkomst van de
  controles (`csv`, `ponomar`);
- `dagen.csv`, `namen.csv`: de koppen uit beide opgaven, de nummers van de
  gedachtenissen bij Ponomar, en de Nederlandse namen;
- `correcties.csv`, `opmerkingen.csv`, `controle.txt`: de correcties, de
  twijfelgevallen en het verslag van de controles.

#bibliography("bronnen.yml", title: "Bronnen", style: "ieee")
