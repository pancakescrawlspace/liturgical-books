# Leeskalender: Apostel en Evangelie voor iedere dag

Een kalender met de Apostel- en Evangelielezing van de Liturgie voor iedere dag, bruikbaar voor wie de kalender van de
**OCA** (Orthodox Church in America, nieuwe kalender) volgt én voor wie die van het **klooster van de H. Hiob van
Potsjajev** in München volgt (Russische Kerk in het Buitenland, oude kalender).

| Bestand | Inhoud |
|---|---|
| [2027.pdf](2027.pdf) | de compacte kalender voor 2027, vier bladzijden A4 (§ 10) |
| [2027.md](2027.md) | de tabel voor 2027, één rij per burgerlijke dag |
| `2027.csv` | dezelfde gegevens, één rij per lezing per traditie, voor verdere verwerking |
| `bouw.py` | berekent de lezingen en schrijft de tabellen: `python3 kalender/bouw.py 2027` |
| `hiob.csv` | lezingen uit de kalender van het klooster zelf, als controle; aan te vullen (§ 7) |
| `controle-2027.txt` | vergelijking van 2027 met twee gepubliceerde kalenders (§ 7) |
| `controle-steekproef.txt` | dezelfde vergelijking voor dagen uit andere jaren |
| `haal.sh`, `ref.py` | halen die gepubliceerde kalenders op en lezen ze; de pagina's zelf staan in `cache/` (niet in git) |

De lezingen komen uit [`../skazanie/`](../skazanie) (beweeglijke cyclus) en [`../sobornik/`](../sobornik) (vaste
kalender). De paragraafnummers hieronder staan ook in het commentaar van `bouw.py`.

## 1. Waarom de kalenders verschillen

Beide tradities vieren Pasen op dezelfde dag, berekend volgens de juliaanse kalender. De vaste feesten vallen in de
oude kalender 13 dagen later dan in de nieuwe (van 1900 tot 2100).

- **De Apostel** wordt vanaf Pinksteren geteld en hangt dus alleen van Pasen af. Daarom is hij in beide kalenders op
  dezelfde burgerlijke dag gelijk, op een korte periode in januari na (§ 4).
- **Het Evangelie** hangt ook van een vast feest af. Op de maandag na de zondag na de Kruisverheffing (14 september)
  begint Lucas, in welke week na Pinksteren dat ook valt: de *Lucaanse sprong* (Engels _Lukan jump_; Russisch
  воздвиженская преступка of отступка). De Kruisverheffing van de oude kalender valt op 27 september nieuwe stijl, dus
  daar begint Lucas later.

Het verschil tussen de twee is in de herfst **twee weken, en één week als 14 september (nieuwe stijl) op een zondag
valt**, zoals in 2025, 2031 en 2036. Voorbeeld: in 2026 begon Lucas bij de OCA op 21 september en in de oude kalender op
5 oktober.

### De achtergrond van de sprong

Het Typikon (hfdst. 10) laat Matteüs lezen van Pinksteren tot september en Lucas «от новаго же лета, сиречь, от недели
яже по Воздвижении». Aartsbisschop Peter (L'Huillier) legt dit uit als een spoor van het oude kerkelijke nieuwjaar op
23 september, het feest van de ontvangenis van Johannes de Doper, waarover alleen Lucas vertelt [1]. In Rusland raakte
de sprong in onbruik; het Concilie van 1917–1918 beval haar aan, en sinds de jaren zestig staat zij in de kalenders van
het Patriarchaat van Moskou [2]. Meer hierover, met tabellen per paasdatum, in
[skazanie.pdf](../skazanie.pdf), «De Lucaanse sprong en de winterse herhaling».

## 2. Hoe is vastgesteld wat St. Hiob doet

L'Huillier schreef in 1992 dat de kalenders van de Russische Kerk in het Buitenland de sprong *niet* volgen [1]. Het
verschil met de OCA kon dus twee oorzaken hebben: dezelfde sprong op een latere datum, of helemaal geen sprong.
Maandag 12 oktober 2026 (29 september oude stijl) onderscheidt ze; de Apostel is in alle gevallen Fil 2:12–16:

| Evangelie op 12 oktober 2026 | Regel |
|---|---|
| Lc 7:36–50 | nieuwe kalender, met sprong (OCA) |
| **Lc 4:37–44** | **oude kalender, met sprong** |
| Lc 6:24–30 | geen sprong |

De kalender van het klooster geeft **Lc 4:37–44**, als 19e week. St. Hiob volgt dus de sprong, gerekend vanaf de
Kruisverheffing van de oude kalender. De opmerking van L'Huillier geldt niet (meer) voor deze kalender.

Ook de enige pagina van de kloosterkalender die online te vinden was, 14–17 januari 2013 [3], stemt overeen met de
berekening. Dat bevestigt de oude kalender en de gewone weektelling in januari, maar zegt niets over de sprong: in het
seizoen 2012–2013 was die in de oude kalender nul weken.

**Het bewijs voor St. Hiob zelf bestaat dus uit vijf dagen** (`hiob.csv`). Voor de rest is de kalender van
holytrinityorthodox.com [5] gebruikt, die ook de oude kalender met de sprong volgt. Waar de regels niet
vastliggen (vooral § 4), kan het klooster anders kiezen dan die site.

## 3. Het Evangelie in de herfst

*N* is het nummer van de zondag na de Kruisverheffing, geteld als zondag na Pinksteren. Het boek verwacht Lucas na week
17; vanaf de maandag na zondag *N* leest men in week *w* daarom het Evangelie van week *w* + (17 − *N*).

- 17 − *N* positief: zoveel weken van Matteüs en Marcus vallen weg (преступка). In 2027 is dat vier weken bij de OCA
  (*N* = 13) en twee bij de oude kalender (*N* = 15).
- 17 − *N* negatief (alleen in de oude kalender, bij een vroege Pasen): er is een week te veel. De oude-kalendersite
  leest dan in week 18 opnieuw week 11 (nagegaan voor 2018, 2026 en 2029).
- **Zondagen.** Lc 14:16–24 (zondag 28) is voor de zondag van de voorvaderen (11–17 december). De zondag daarvóór is
  altijd Lc 17:12–19 (29). Zijn er tussen zondag 27 en de voorvaderen twee zondagen, dan is de eerste Lc 18:18–27 (30).

## 4. De winter

Tussen Theofanie en de Triodion worden weken herhaald, tot het aantal weken klopt. *M* is het nummer van de zondag van de
tollenaar en de farizeeër, geteld na Pinksteren; het boek rekent op 33, dus er zijn *M* − 33 weken te veel. Welke weken
herhaald worden, schrijft het Typikon niet eenduidig voor. De regels hieronder zijn **afgeleid uit de
gepubliceerde kalenders**, niet uit een voorschrift. Ze gelden in alle acht winters die vergeleken zijn
(2022/23–2029/30), op de afwijkingen in § 7 na.

### 4.1 OCA

- **Evangelie, weekdagen:** vanaf de maandag van de week van Theofanie terug naar week *w* − (*M* − 33).
- **Apostel, weekdagen:** doorlezen tot en met week 32 en dan pas terug naar *w* − (*M* − 33). Evangelie en Apostel gaan
  dus niet altijd tegelijk terug: in 2027 het Evangelie op 4 januari en de Apostel op 11 januari.
- **Apostel, zondagen:** hetzelfde, maar al terug na zondag 31.
- **Evangelie, zondagen na de zondag na Theofanie:** eerst de zondagen 29, 30 en 31 die in december en januari niet
  gelezen zijn, dan zo nodig de laatste zondagen van Matteüs (… 16, 17), en als laatste altijd Zacheüs (Lc 19:1–10, 32).

### 4.2 Oude kalender

- Apostel en Evangelie lezen door, zo nodig met een herhaling van week 33, tot de eerste maandag vanaf Theofanie
  (19 januari nieuwe stijl).
- Vanaf die maandag lezen beide, ook op zondag, de laatste weken van de reeks … 30, 31, 32, 33.
- Zijn er vijf weken te vullen, dan is de reeks 30, 31, **17**, 32, 33: week 17 in plaats van week 29.

### 4.3 Gevolg voor het verschil

In 2027 verschilt de Apostel alleen van 11 tot en met 23 januari. Het Evangelie verschilt tot en met 23 januari, op de
zondagen 31 januari en 7 februari, en weer vanaf 20 september. De rest van het jaar zijn beide reeksen gelijk.

## 5. Feesten en bijzondere zondagen

- De vaste kalender komt uit het Соборник van de liturgische boeken. Elk feest staat bij de OCA op de nieuwe datum
  en bij St. Hiob 13 dagen later.
- Eigen lezingen hebben ook de zaterdagen en zondagen vóór en na de Kruisverheffing, Kerstmis en Theofanie, de zondag
  van de voorvaderen, en de zondagen van de vaders in juli (13–19 juli) en oktober (11–17 oktober).
- Op de zondag van de voorvaderen, de zondagen vóór en na Kerstmis en Theofanie, en op Kerstmis en Theofanie zelf
  vervalt de doorlopende lezing. In de tabel staat dan «→ feest». De oude-kalendersite geeft op een zondag na
  Kerstmis of Theofanie soms toch beide.
- Op andere feesten staan doorlopende lezing en feestlezing naast elkaar, zoals bij de OCA. De oude-kalendersite
  **verplaatst** op grotere feesten de doorlopende lezing naar een dag ernaast, of laat haar weg. De tabel
  doet dat niet: zij geeft de lezing op de dag waarop die volgens de reeks valt.

## 6. Ontwerpkeuzes

- **Eén rij per burgerlijke dag**, met de oude stijl eronder: de beweeglijke cyclus loopt in beide tradities op de
  burgerlijke dag gelijk, dus zo staan de meeste lezingen er maar één keer.
- **Alleen splitsen waar het verschilt.** De kolommen Apostel en Evangelie noemen OCA en Hiob alleen apart als ze anders zijn.
- **De traditie is één instelling** (nieuwe of oude datum van de vaste feesten). Alleen de winterregels van § 4 zijn
  per traditie apart, omdat de gepubliceerde kalenders daar werkelijk verschillen.
- **Berekenen, niet overnemen.** De gepubliceerde kalenders dienen alleen als controle. Zo is ieder jaar te maken en is
  van iedere lezing na te gaan waar zij vandaan komt.
- Alleen de Liturgie; metten, vespers en uren staan in `skazanie` en `sobornik`.

## 7. Controle

`bouw.py 2027` vergelijkt alle doorlopende lezingen van het jaar met oca.org [4] en holytrinityorthodox.com [5];
`bouw.py steekproef` doet dat met alle opgehaalde dagen uit andere jaren. Vergeleken worden boek, hoofdstuk en beginvers,
met een speling van twee verzen omdat uitgaven daarin verschillen. Een regel met **ANDERS** betekent dat de
gepubliceerde kalender een andere doorlopende lezing heeft.

- **2027: geen enkele afwijking**, bij OCA noch bij de oude kalender. Wat ontbreekt, valt op een feest of staat op een dag
  ernaast, op twee gevallen na: Witte Donderdag bij de OCA (samengestelde lezing, die de vergelijking niet herkent) en
  de Apostel van 12 november, die op de oude-kalendersite ontbreekt.
- **Andere jaren: twee afwijkingen**, beide op de oude-kalendersite: de Apostel op zondag 16 december 2029 (site: 1 Tim 1:15,
  berekend: Kol 3:4–11) en die op dinsdag 15 januari 2030 (site: Hebr 3–4, berekend: 1 Petr 3:10–22). Er is geen regel
  gevonden die ze verklaart zonder andere jaren te breken.
- **Proef op de som:** zonder de sprong meldt dezelfde controle voor 2027 186 afwijkingen; zij vindt fouten dus wel.
- Voor ieder jaar van 1950 tot 2099 geeft de berekening op elke dag een bestaande lezing en sluit zij aan op de zondag
  van de tollenaar. Dat zegt niet dat de keuze van de weken in al die jaren met de gepubliceerde kalenders overeenkomt.

`hiob.csv` aanvullen met dagen uit de gedrukte kalender maakt de controle voor St. Hiob sterker. Het meest zeggen dagen in
de tweede helft van januari, en in een jaar met *N* = 18 de week na 27 september, zoals 29 september 2026
(oude-kalendersite: Ef 5:20–26; Mt 23:23–28).

## 8. Beperkingen

- **De feestkolom van de OCA is niet de feestenlijst van de OCA.** Zij bevat de gedachtenissen uit het Slavische Соборник
  op de nieuwe datum. Van die lezingen staan er in 2027 maar 153 van de 365 op oca.org, dat minder en deels andere
  heiligen noemt; op de oude-kalendersite 300 van de 365. De bijzondere zaterdagen en zondagen staan er bij beide alle.
- Op weekdagen van de Vasten is er geen Apostel of Evangelie (–); feestlezingen die daar staan, gelden alleen als
  er een Liturgie is. Zo ook op Goede Vrijdag.
- De regels voor samenvallende feesten (Typikon, markushoofdstukken) zijn niet verwerkt.
- Een jaar waarin in de oude kalender *N* = 19 is (eerstvolgend 2037), is niet vergeleken; dan moeten in september twee
  weken herhaald worden, en het script leest nu tweemaal week 11.
- Het verschil van 13 dagen geldt tot 2100; het script rekent met de juliaanse kalender zelf en houdt daar rekening mee.

## 9. Een ander jaar maken

```
bash kalender/haal.sh 2028          # alleen voor de controle; ruim een half uur, want oca.org weigert snelle reeksen
python3 kalender/bouw.py 2028
```

Zonder `haal.sh` werkt `bouw.py` ook, maar zonder vergelijking.

## 10. De PDF

`bouw.py` schrijft ook `JAAR.typ`; `typst compile kalender/2028.typ` maakt daar de PDF van. `bouw.sh` in de hoofdmap bouwt
die van 2027 mee; een ander jaar moet daar worden toegevoegd. De opmaak staat in `kalender.typ`, dat `JAAR.csv` leest.

De PDF bevat alle lezingen van de tabel en is zo compact gemaakt:

- Wat OCA en Hiob gemeen hebben, staat één keer, zonder merk. Achter OCA en HIOB staat alleen wat daar eigen is:
  een andere doorlopende lezing en de feesten.
- De namen van dagen en feesten zijn ingekort in `kort.csv`. De volledige staan in `2027.md`. Een naam die in `kort.csv`
  ontbreekt, verschijnt voluit; een lege korte naam laat de naam weg.
- Opeenvolgende dagen zonder lezingen (Vasten) staan samen op één regel, per week.
- De maanden lopen door over drie kolommen; boven iedere kolom staat welke dagen erin staan.
- Het korps is 7,4 pt, het grootste waarmee ook een vol jaar (2032) op vier bladzijden past. Het is te wijzigen met
  `kalender(2027, korps: 8pt)`; er komen dan bladzijden bij.

## Bronnen

1. Aartsbisschop Peter (L'Huillier), «Liturgical Matters: The Lukan Jump», _Jacob's Well_, herfst 1992.
   <https://www.azbyka.ru/otechnik/Petr_lyuile/liturgical-matters-the-lukan-jump/>
2. A. A. Andreev, «О порядке чтения Евангелия за Божественной литургией …», 2018; zie `../bronnenlog.md`, nr. 8.
   Samenvatting van de regels: <https://azbyka.ru/otstupka-i-prestupka>
3. Kloster des Heiligen Hiob von Počaev, _Orthodoxer Kirchenkalender 2013_, fragment (blz. 1–5 en bijlagen).
   <https://www.edition-hagia-sophia.de/WebRoot/Store32/Shops/89257744/5FA5/6D60/0FA4/D798/51F6/0A0C/6D12/D795/kalendar-2013-rocor-de.pdf>
4. Orthodox Church in America, _Scripture Readings_. <https://www.oca.org/readings>
5. Holy Trinity Russian Orthodox Church, _Orthodox Calendar_. <https://www.holytrinityorthodox.com/calendar/>

Alle geraadpleegd op 1 januari 2027.
