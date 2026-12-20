// Lectorwijding: blz. 81-85 uit «Het sacrament van de wijdingen», naar
// foto's van de druk, bladzijde voor bladzijde en regel voor regel gezet.
//
// Tekst: lectorwijding.txt (OCR van de voorbewerkte foto's, met de hand
// verbeterd). Twee drukfouten zijn hier verbeterd: blz. 81 «naat hem toe»
// (naar) en «zcdat» (zodat). Wat met de hand in het boek is toegevoegd
// (potlood bij de troparia en bij «Amen.», «naar hem toe.» in inkt) staat
// er niet in.
//
// Maten in het boek gemeten: blad 126 × 181 mm, regellengte 92 mm. De rest
// is daarnaar op de foto's gemeten: regelafstand 4,18 mm, tussen de blokken
// anderhalve of twee regels, troparia met anderhalve regelafstand;
// buitenmarge 12,5 mm (p82, waar de rand van het blad op de foto staat),
// dus binnenmarge (spiraal) 21,5 mm. Boven- en ondermarge zijn geschat.
//
// Bouwen: typst compile --font-path fonts lectorwijding.typ

#let rood = rgb("#c0281e")
#let regel = 4.18mm      // afstand tussen de basislijnen
#let tab = 11.6mm        // tekst na «B.» en «t.3», en de kopjes
#let alinea = 3.5mm      // inspringing van een nieuwe alinea in een gebed

#set document(title: "Lectorwijding")
#set page(
  width: 126mm, height: 181mm,
  // top: de basislijn van de kopregel. Onder is ruim genoeg voor de 35
  // regels van een bladzijde; die eindigen 20 mm boven de rand.
  margin: (inside: 21.5mm, outside: 12.5mm, top: 14mm, bottom: 12mm),
  numbering: "1", header: none, footer: none,
)
#counter(page).update(81)
// Regels zonder hoogte: elke afstand hieronder gaat van basislijn tot
// basislijn.
#set text(
  font: "TeX Gyre Schola", size: 10.65pt, tracking: 0.01em,
  lang: "nl", hyphenate: false,
  top-edge: "baseline", bottom-edge: "baseline",
)
#set par(justify: true, leading: regel, spacing: regel)
#set block(spacing: regel)
// Elke regel eindigt waar hij in de druk eindigt; ook die regels worden
// uitgevuld.
#set linebreak(justify: true)
// Het sterretje van de letter is klein en hoog; in de druk is het groot.
#show "*": set text(size: 1.3em, baseline: 0.12em)

// Extra wit: de afstand tot de vorige basislijn wordt n regels.
#let wit(n) = v((n - 1) * regel)

// Kapitalen van de kopjes en de kopregel, iets gespatieerd als in de druk.
#let kapitalen(body) = text(tracking: 0.02em, body)

#let kop(nr) = {
  let titel = text(fill: rood, kapitalen[LECTORWIJDING])
  grid(
    columns: (1fr, auto, 1fr),
    if calc.even(nr) [#nr],
    titel,
    if calc.odd(nr) { align(right)[#nr] },
  )
}

#let bladzijde(nr, body) = {
  kop(nr)
  wit(2)
  body
  pagebreak(weak: true)
}

// «B.» (bisschop) of de toon «t.3» vooraan de regel, in rood.
#let wie(l) = box(width: tab, text(fill: rood, l))
#let kopje(body) = pad(left: tab, kapitalen(body))
// Blokken over de volle breedte: anders krimpen ze om hun inhoud en valt
// er niets uit te vullen.
#let rubriek(body) = block(width: 100%, inset: (left: 5.8mm, right: 4.8mm), text(fill: rood, body))
#let troparion(body) = block(width: 100%, {
  set par(leading: 1.5 * regel)
  body
})
#let amen = [#h(1fr) – Amen. –]
// Laatste regel van een bladzijde midden in een alinea: ook uitvullen.
#let door = linebreak()


#bladzijde(81)[
  #align(center, underline(offset: 3.1pt, stroke: 0.7pt, evade: false,
    kapitalen[HET SACRAMENT VAN DE WIJDINGEN]))
  #wit(2)
  #kapitalen[WIJDING VAN EEN LECTOR]
  #wit(1.5)
  #rubriek[
    Deze wijding geschiedt vóór de H. Liturgie. \
    Twee hypodiakens brengen de wijdeling \
    naar het midden van de kerk, vóór de bis- \
    schop. De wijdeling buigt driemaal voor het \
    Altaar; dan keert hij zich om en buigt voor \
    de bisschop, gaat naar hem toe en buigt het \
    hoofd.

    De bisschop zegent hem driemaal, legt hem \
    de hand op het hoofd en bidt:
  ]
  #wit(1.5)
  #wie[B.]Heer, die door Uw wonderen heel de schep- \
  ping verlicht, Gij kent onze voornemens reeds \
  vóór wij ze gemaakt hebben. Schenk kracht aan \
  hem die besloten heeft Uw Dienst op zich te ne- \
  men. Tooi Uw dienaar .N. met Uw reine en vlek- \
  keloze gewaden. Hij draagt de kaarsen bij de \
  Dienst van Uw heilige Mysteriën; geef dat hijzelf \
  verlicht is, als Gij hem tegemoet treedt in het \
  toekomstig leven, zodat hij de kroon der onsterf- \
  lijkheid mag ontvangen, om zich met Uw Uitver- \
  korenen te verheugen in de eeuwige gelukzalig- \
  heid. Want gezegend zij Uw heilige Naam, en \
  verheerlijkt zij Uw Koninkrijk: Vader, Zoon en \
  Heilige Geest: nu en altijd en in de eeuwen der \
  eeuwen. #amen
  #wit(2)
  #kopje[2e GEBED]
  #wit(1.5)
  #wie[B.]Meester, Heer onze God, Gij zijt trouw \
  aan Uw beloften, en het berouwt U niet dat Gij \
  genade schenkt. Gij roept Uw schepsel met een #door
]

#bladzijde(82)[
  heilige roeping, om Uw dienaren op te heffen tot \
  de rechten van Uw hemels Koninkrijk. Maak deze \
  dienaar sterk in de Dienst van Uw heilige Kerk. \
  Doe hem groeien, opdat hij in rechtvaardige ar- \
  beid vrucht moge dragen, welgevallig aan Uw \
  goedheid. Schenk aan ons allen Uw welbehagen \
  en Uw vrede, opdat wij elkander in echte, onge- \
  huichelde toewijding mogen verdragen, en wij \
  daardoor allen deel mogen hebben aan Uw Ko- \
  ninkrijk. Door de genade en de mensenliefde van \
  Uw eengeboren Zoon, onze Heer en God en Hei- \
  land Jesus Christus, met Wie Gij geprezen zijt, \
  tesamen met Uw Heilige Geest; in de eeuwen der \
  eeuwen. #amen
  #wit(2)
  #kopje[ZEGEN]
  #wit(1.5)
  #wie[B.]+ Gezegend zij onze God, immer, nu en \
  altijd en in de eeuwen der eeuwen. #amen
  #wit(2)
  #kopje[TROPARION DER APOSTELEN]
  #wit(1.5)
  #troparion[
    #wie[t.3]– Heilige Apostelen, \* bidt tot de barm- \
    hartige God, \* dat Hij de vergeving der zonden \* \
    moge schenken aan onze zie - len. –
  ]
  #wit(2)
  #kopje[TROPARION JOANNES CHRYSOSTOMOS]
  #wit(1.5)
  #troparion[
    #wie[t.8]– De lieflijkheid van uw mond, stralend als \
    een vlam, heeft de aarde verlicht. \* Aan de we- \
    reld heeft zij geschonken schatten van onbaat- \
    zuchtigheid, \* en ons getoond de verhevenheid \
    van de deemoed. \* Ons lerende door Uw woor- #door
  ]
]

#bladzijde(83)[
  #troparion[
    den, Vader Joannes Chrysostomos, \* bid ook tot \
    Christus God, het Woord,\* om redding te schen- \
    ken aan onze zielen. –
  ]
  #wit(2)
  #kopje[TROPARION H. Basilios]
  #wit(1.5)
  #troparion[
    #wie[t.1]– Over de gehele aarde is uw roep uitge- \
    gaan, \* toen zij uw woord aannam, \* waardoor \
    gij het wezen der dingen hebt uitgelegd, \* en de \
    zeden der mensen schoner gemaakt. \* Konink- \
    lijke Priester, heilige Vader Basilios, \* bid \
    tot Christus God om onze zielen te redden. –
  ]
  #wit(2)
  #kopje[TROPARION H. GREGORIOS DIALOGOS]
  #wit(1.5)
  #troparion[
    #wie[t.1]– De herdersfluit van uw theologie \* had de \
    overhand op de luide bazuinen der rhetoren. \* \
    Want gij hebt de diepten doorvorst van de geest, \
    \* en hebt daardoor de volmaaktheid der rede- \
    kunst verworven. \* Bid nu ook tot Christus God, \
    heilige Vader Gregorios, \* om onze zielen te \
    red-den. –
  ]
  #wit(2)
  – Eer aan de Vader, de Zoon en de Heilige Geest \
  \* nu en altijd en in de eeuwen der eeuwen. Amen.
  #wit(2)
  #troparion[
    #wie[t.4]– Door de gebeden van alle Heiligen, \* en \
    van de Moeder Gods: \* schenk ons, o Heer, Uw #door
  ]
]

#bladzijde(84)[
  #troparion[
    vre- de, \* en ontferm U over ons, \* als de enig \
    Barmhartige. –
  ]
  #wit(2)
  #kopje[DE TONSUUR]
  #wit(1.5)
  #rubriek[
    De bisschop knipt wat haar weg in kruis- \
    vorm, zeggend:
  ]
  #wit(1.5)
  #grid(
    columns: (56mm, 8.2mm, auto),
    row-gutter: regel,
    [In de naam van de Vader;], text(fill: rood)[D.], [Amen.],
    [En van de Zoon;], text(fill: rood)[D.], [Amen.],
    [En van de Heilige Geest;], text(fill: rood)[D.], [Amen.],
  )
  #wit(1.5)
  #rubriek[
    De bisschop doet de wijdeling het kleine \
    (of opgeplooide) pheloon aan, dat slechts de \
    schouders bedekt. (Soms wordt hiervoor \
    het sticharion gebruikt).

    De bisschop zegent de wijdeling driemaal, \
    legt hem de hand op het hoofd, en zegt:
  ]
  #wit(1.5)
  #wie[B.]Heer, God, Alheerser, Gij hebt Uw die- \
  naar gekozen. Geef hem, om met volkomen wijs- \
  heid en verstand Uw heilige woorden in zich op \
  te nemen bij het lezen, en bewaar hem onberis- \
  pelijk op zijn levensweg.

  #h(alinea)Door de genade, de barmhartigheid en de men- \
  senliefde van Uw eengeboren Zoon, met Wie Gij \
  geprezen zijt, tesamen met Uw alheilige, goede \
  en levendmakende Geest; nu en altijd en in de \
  eeuwen der eeuwen. #amen
  #wit(1.5)
  #rubriek[
    De bisschop opent het Boek van de Apostel \
    op het hoofd van de wijdeling. De hypodia- \
    kens brengen deze dan weg naar het mid- \
    den van de kerk, naar het Altaar gekeerd, \
    en geven hem dan de geopende Apostel in \
    handen.
  ]
]

#bladzijde(85)[
  #rubriek[
    De nieuwgewijde leest de aangegeven peri- \
    coop, (eventueel Hand. 6; 1–7); en buigt dan \
    driemaal naar de bisschop.

    De hypodiakens ontdoen de wijdeling van \
    het kleine pheloon, en brengen hem terug, \
    naar de bisschop.

    De bisschop zegent de nieuwe lector (3x); \
    daarna zegent hij het opgevouwen stichari- \
    on. + De wijdeling maakt een kruisteken \
    kust het kruis op het sticharion en de hand \
    van de bisschop; en dan wordt hij door de \
    hypodiakens aangekleed.

    De Bisschop houdt een toespraak en zegt:
  ]
  #wit(1.5)
  #wie[B.]Mijn zoon. Het ambt van Lezer is de eer- \
  ste trede tot het Priesterschap. Ge behoort dus \
  dagelijks de Goddelijke Schrift te lezen, op zulk \
  een wijze, dat zij die u horen en zien, daardoor \
  gesticht worden; en gij uw uitverkiezing niet \
  te schande maakt. Immers, door matigheid, hei- \
  ligheid en gerechtigheid verkrijgt ge de genade \
  van de menslievende God, en toont ge u waardig \
  aan Zijn Dienst.

  #h(alinea)Door Jesus Christus onze Heer; Hem zij de eer \
  in de eeuwen der eeuwen. #amen
  #wit(1.5)
  #h(tab)Gezegend zij de Heer! Zie, de dienaar \
  Gods .N. is Lezer geworden van de heilige kerk \
  van .N. in de Naam van de Vader, + de Zoon, \
  en de Heilige Geest.
  #wit(1.5)
  #rubriek[
    De Lezer krijgt van de Bisschop de kande- \
    laar met brandende kaars, en blijft vóór de \
    Bisschop staan.
  ]
  // Twee sterren naast «staan.», een anderhalve regel eronder.
  #block(height: 0pt, text(fill: rood, {
    place(dx: 40.7mm, dy: -regel + 1.15mm)[\*]
    place(dx: 49.1mm, dy: -regel + 1.15mm)[\*]
    place(dx: 44.8mm, dy: 0.5 * regel + 1.15mm)[\*]
  }))
]
