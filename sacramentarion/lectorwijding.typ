// Lectorwijding: blz. 81-85 uit «Het sacrament van de wijdingen», naar
// foto's van de druk, bladzijde voor bladzijde en regel voor regel gezet.
//
// Tekst: lectorwijding.txt (OCR van de voorbewerkte foto's, met de hand
// verbeterd). Twee drukfouten zijn hier verbeterd: blz. 81 «naat hem toe»
// (naar) en «zcdat» (zodat). «naar hem toe.», in inkt met de hand
// toegevoegd, staat er niet in.
//
// Toontekens: een vorige eigenaar heeft in potlood aangegeven hoe de troparia
// en de «Amen.» gezongen worden: een streepje omhoog of omlaag boven de
// lettergreep, voor een hogere of lagere toon (twee boven elkaar: twee
// stappen; naast elkaar: twee tonen op één lettergreep), een liggend
// streepje voor dezelfde toon, en een streep onder een aangehouden
// lettergreep. Ze staan hier met de tekens van pitch-marks.typ en hold.typ
// (zie toontekens.typ), op de foto's afgelezen. Een lettergreep met twee
// tekens en twee strepen eronder is gesplitst («fl-u-it»), en waar het
// potlood een toon op een streepje of een open plek zet, staat dat er ook
// («A-postelen», «vre-  de»). Onder «zie» en twee keer onder «red» (blz. 83)
// is de streep dubbel getrokken; hier enkel. In «uitge-gaan» (blz. 83) staat
// de streep, als in het potlood, alleen onder «aan»: onder de staart van de
// g zou hij de tekens boven «het» in de volgende regel raken.
// In «g-ij» (Gregorios) staat de streep onder «ij» 0,1 em naar rechts, als in
// het potlood, zodat de twee korte strepen los van elkaar staan.
//
// Maten in het boek gemeten: blad 126 × 181 mm, regellengte 92 mm. De rest
// is daarnaar op de foto's gemeten: regelafstand 4,18 mm, tussen de blokken
// anderhalve of twee regels, troparia met anderhalve regelafstand;
// buitenmarge 12,5 mm (p82, waar de rand van het blad op de foto staat),
// dus binnenmarge (spiraal) 21,5 mm. Boven- en ondermarge zijn geschat.
//
// De opmaak staat in stijl.typ, de maten van dit boek hieronder.
//
// Bouwen: typst compile --font-path fonts lectorwijding.typ

#import "stijl.typ": opmaak
#import "toontekens.typ": *

#let (boek, bladzijde, kapitalen, wit, wie, kopje, rubriek, troparion,
      rechts, door, regel, tab, alinea, rood) = opmaak(
  kopregel: [LECTORWIJDING],
  blad: (126mm, 181mm),
  // boven: tot de basislijn van de kopregel. Onder is ruim genoeg voor de
  // 35 regels van een bladzijde; die eindigen 20 mm boven de rand.
  binnen: 21.5mm, buiten: 12.5mm, boven: 14mm, onder: 12mm,
  letter: "TeX Gyre Schola", korps: 10.65pt,
  regel: 4.18mm,
  kopwit: 2,
  tab: 11.6mm,           // tekst na «B.» en «t.3», en de kopjes
  alinea: 3.5mm,         // inspringing van een nieuwe alinea in een gebed
  inspringen: (left: 5.8mm, right: 4.8mm),
  ruim: 1.5,             // de troparia
)
#set document(title: "Lectorwijding")
#show: boek
#show: toontekens

#let amen = rechts[#streep(risetwo) Amen. #streep(risetwo)]
// Op blz. 84 en 85 met aangehouden lettergrepen.
#let amen-aangehouden = rechts[#streep(risetwo) #hold[A]#hold[men]. #streep(risetwo)]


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
    #wie[t.3]#streep(falltwo) Hei#rise[li]#rise[ge] #fall[A]#rise[-]#risetwice[pos]te#hold[len], \* bidt tot de barm- \
    #fall[#hold[har]]#fall[ti]#fall[ge] #fall[#hold[God]], \* #rise[dat] #rise[Hij] de verge#fall[ving] #rise[der] #risetwice[zon]#hold[den] \* \
    moge schenken aan #fall[on]#fall[ze] #spaced-left((up-stroke, up-stroke, up-stroke), [zie]) #spaced-left((down-stroke, down-stroke, down-stroke), [-])#rise[#hold[~~~~]]#fall[#hold[len]]. –
  ]
  #wit(2)
  #kopje[TROPARION JOANNES CHRYSOSTOMOS]
  #wit(1.5)
  #troparion[
    #wie[t.8]– De #rise[lief]#rise[lijk]heid van uw #hold[mond], stralend als \
    een #rise[vlam], heeft #fall[de] #fall[#hold[aar]]de ver#fall[#hold[licht]]. \* Aan #rise[de] #rise[we]- \
    reld heeft zij geschonken schatten van #rise[on]#fall[baat]- \
    #fall[zuch]tig#fall[#hold[heid]], \* en ons #rise[ge]#rise[toond] de ver#rise[he]ven#fall[heid] \
    van de #fall[#hold[dee]]#fall[#hold[moed]]. \* Ons lerende door #rise[Uw] #rise[woor]- #door
  ]
]

#bladzijde(83)[
  #troparion[
    den, Vader Jo#rise[an]nes #fall[Chry]#fall[sos]to#fall[#hold[mos]], \* bid #rise[ook] #rise[tot] \
    #rise[Chris]#fall[tus] #fall[God], het #fall[#hold[Woord]],\* om #rise[red]#rise[ding] te schen- \
    ken aan #fall[on]#rise[ze] #rise[#hold[zie]]#fall[#hold[len]]. #streep(risetwo)
  ]
  #wit(2)
  #kopje[TROPARION H. Basilios]
  #wit(1.5)
  #troparion[
    #wie[t.1]– Over de gehele #rise[#hold[aar]]#rise[#hold[de]] #falltwo[is] #rise[uw] #rise[roep] #rise[#hold[uit]]ge- \
    g#hold[aan], \* #fall[toen] zij uw #fall[#hold[woord]] #hold[aan]#fall[#hold[nam]], \* waar#rise[#hold[door]] \
    #rise[#hold[gij]] #falltwo[het] wezen der din#rise[gen] #rise[hebt] #rise[#hold[uit]]ge#hold[legd], \* #fall[en] de \
    zeden der mensen #fall[#hold[scho]]ner ge#fall[#hold[maakt]]. \* Konink- \
    lijke #rise[#hold[Prie]]#rise[#hold[ster]], #falltwo[hei]lige Va#rise[der] #rise[Ba]#rise[#hold[si]]li#hold[os], \* #fall[bid] \
    tot Christus #hold[God] om onze zielen te #rise[#hold[red]]#fall[#hold[den]]. #streep(risetwo)
  ]
  #wit(2)
  #kopje[TROPARION H. GREGORIOS DIALOGOS]
  #wit(1.5)
  #troparion[
    #wie[t.1]– De herdersfl#rise[#hold[u]]#rise[#hold[it]] #falltwo[van] uw the#rise[o]#rise[lo]#rise[#hold[gie]] \* #fall[had] de \
    overhand op de luide bazuinen der rhe#fall[#hold[to]]#fall[#hold[ren]]. \* \
    Want #rise[#hold[g]]#rise[#hold(dx: 0.1em)[ij]] #falltwo[hebt] de diepten doorvorst #rise[van] #rise[de] #rise[#hold[geest]], \
    \* #fall[en] hebt daardoor de volmaaktheid der rede- \
    kunst ver#fall[#hold[wor]]#fall[#hold[ven]]. \* Bid nu ook tot Christus #rise[#hold[Go]]#rise[#hold[d]], \
    #falltwo[hei]lige Va#rise[der] #rise[Gre]#rise[#hold[go]]ri#hold[os], \* #fall[om] onze zielen te \
    #rise[#hold[red]]-#fall[den]. #streep(risetwo)
  ]
  #wit(2)
  – Eer aan de Vader, de Zoon en de Heilige Geest \
  \* nu en altijd en in de eeuwen der eeuwen. Amen.
  #wit(2)
  #troparion[
    #wie[t.4]#streep(risetwo) Door de gebeden van alle #hold[Hei]#rise[#hold[li]]#fall[#hold[gen]], \* #rise[en] \
    van de #level[#hold[Moe]]der #fall[#hold[Gods]]: \* schenk ons, o Heer, Uw #door
  ]
]

#bladzijde(84)[
  #troparion[
    #level[#hold[vre]]-#rise[#hold[~~]]#fall[#hold[de]], \* #rise[en] ontferm U #hold[o]#hold[ver] #fall[#hold[ons]], \* als de enig \
    Barm#hold[har]#rise[#hold[ti]]#fall[#hold[ge]]. #streep(risetwo)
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
  eeuwen der eeuwen. #amen-aangehouden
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
  in de eeuwen der eeuwen. #amen-aangehouden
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
