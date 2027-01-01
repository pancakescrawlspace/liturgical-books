# Bronnenlog — leesrooster van de beweeglijke cyclus

Alle bronnen die voor het nieuwe document (leesrooster Apostel/Evangelie
van de beweeglijke cyclus) zijn geraadpleegd, met datum, wat ermee is
gedaan, en de sleutel in `bronnen.yml` als die al bestaat.

## Geraadpleegd

1. **Евангелие богослужебное (гражданским шрифтом с ударениями)**, _Azboeka very_ — sleutel `azbyka-evb`.
   https://azbyka.ru/otechnik/Pravoslavnoe_Bogosluzhenie/evangelie-bogosluzhebnoe-grazhdanskim-shriftom-s-udarenijami/
   2026-10-04. Bijlage «Сказание еже како на всяк день должно есть чести Евангелие седмиц всего лета» (Pascha t/m Kaasvastenzondag, met metten-evangeliën op zondag) en «Сказание Евангелий Святыя Четыредесятницы и Страстныя седмицы» (zaterdagen/zondagen van de Veertigdagentijd, Lazaruszaterdag, Palmzondag, Goede Week, 12 lijdensevangeliën, koninklijke uren), en de lijst van de 11 zondagse metten-evangeliën. **Hoofdbron voor de Evangelielezingen.** Lokaal: `skazanie/evangelie.txt`. Ook de tekst zelf geraadpleegd: bij Mc 8:27–31 staat «Суббота 5-я поста» (bevestigt de correctie Mc 11 → Mc 35). De eerste opgave («Сказание, приемлющее всего лета число евангельское…», Сказание I bij Andreev) staat niet in deze uitgave; ook niet gevonden onder een kerkslavische variant van de URL.

2. **Апостол богослужебный (гражданским шрифтом с ударениями)**, _Azboeka very_ — sleutel `azbyka-apb`.
   https://azbyka.ru/otechnik/Pravoslavnoe_Bogosluzhenie/apostol-bogosluzhebnyj-grazhdanskim-shriftom-s-udarenijami/
   2026-10-04. Bijlage «Сказание о прокименах и еже како на всяк день должно есть чести апостол в седмицах всего лета» (Pascha t/m Kaasvastenzondag, weken 1–36 na Pinksteren) en «Последование Святыя Четыредесятницы, субботам и неделям св. Великаго поста» (incl. Goede Week). **Hoofdbron voor de Apostellezingen.** Lokaal: `skazanie/apostel.txt`.

3. **Список всех богослужебных зачал Евангелия**, _Azboeka very_ — sleutel `azbyka-spisok`.
   2026-10-04 opnieuw opgehaald. Gebruikskolom «Подвижный круг» (via `zachala.csv`, kolom `beweeglijke_cyclus`): controle van de Evangelielezingen en bron voor de precieze verzen per dag. Bevat bij Lc 1 en Lc 3Б «24 июля» (fout, zie zachala.typ).

4. **Lijst van alle zatsjala van de Apostel**, _Azboeka very_ — sleutel `azbyka-apostol-spisok`.
   Via `apostol.csv`, kolom `beweeglijke_cyclus`: controle van de Apostellezingen en bron voor de verzen per dag.

5. **Отступка и преступка**, encyclopedie _Azboeka very_ — sleutel `azbyka-otstupka`.
   https://azbyka.ru/otstupka-i-prestupka (gepubliceerd 2015-09-07, gewijzigd 2025-12-03)
   2026-10-04. Regels voor de «Воздвиженская (сентябрьская) преступка/отступка» (Lukan jump): na de zondag na de Kruisverheffing begint Lucas met de lezingen van week 18; vroege Pascha (vóór 30 maart o.s.) → отступка van 1–2 weken, late Pascha (7–25 april o.s.) → преступка van 1–3 weken, 31 maart – 6 april → geen van beide. En de «Крещенская (Богоявленская) отступка» in januari: herhaling van de laatste weken vóór de Triodion; geen отступка alleen bij Pascha op 22 maart in een niet-schrikkeljaar, anders 1–5 weken. Opgehaald via WebFetch (de tekst staat niet in de statische HTML).

6. **Ponomar Project**, GitHub typiconman/ponomar — sleutel `ponomar-lect` (lectionariumgegevens).
   `Ponomar/languages/xml/lives/3050.xml` (Geboorte van Johannes de Doper: Lc 3 metten, Lc 1 liturgie) en `Ponomar/languages/cu/xml/06/24.xml`, 2026-10-04 — gebruikt voor de controle van 24 juni in zachala.typ. Sparse clone (commit 0af645f, 17-08-2025) van `Ponomar/languages/xml/{pentecostarion,triodion,lives,Commands}` voor de controle van het rooster: 405 lezingen getoetst, geen afwijkingen; vanaf ca. week 15 alleen voorwaardelijke lezingen (eigen uitwerking van de sprong, o.a. `Commands/ScriptureTransfers.xml`), daar niet getoetst. Sleutel nieuw: `ponomar-cycli`.

7. **Типикон**, _Azboeka very_ — sleutel `tipikon`.
   https://azbyka.ru/otechnik/Pravoslavnoe_Bogosluzhenie/tipikon/ (hoofdstukken 1–60 per stuk: …/tipikon/N)
   Lokaal opgeslagen als platte tekst in `tipikon/` (63 bestanden: hfdst. 1–60 en drie aanhangsels; inhoud in `tipikon/00-inhoud.txt`).
   2026-10-04. Alle 60 hoofdstukken doorzocht op отступка/преступка. Het Typikon formuleert alleen het principe, in **hfdst. 10** («О еже како чтутся Евангелиа»): «От недели же пентикостиа, до месяца септемвриа, чтется еже от Матфеа Евангелие … От новаго же лета, сиречь, от недели яже по Воздвижении, до недели сырныя, чтется еже от Луки святаго Евангелие.» **Hfdst. 48** (Месяцеслов), bij de zondag na de Kruisverheffing: alleen de eigen lezingen (Gal 203, Mc 37), geen regel voor de sprong. **Hfdst. 48**, 7 januari (zesde «зри»): «Подобает ведати: Яко Евангелиа и апостолы от недели Мясопустныя, вспять исчитая, до недели приидущия, яже есть первая по просвещения недели. … и вспять изчет на мимошедшия недели возвратився, начни ряд досязающь недели о мытари и фарисеи. Аще же когда преизбудет недель сих, оставив блюди ряд о мытари и фарисеи.» (winterse отступка). **Hfdst. 48**, 11 januari (Маркова глава): de zondag van de tollenaar en de farizeeër valt tussen 11 januari en 15 februari. **Hfdst. 48**, zondag van de voorvaderen (december): altijd het evangelie van week 28 (Lc 76), «А в 28 неделю чти рядовое, кое прилучится иныя недели». **Hfdst. 49** (Триодион): geen vermelding van de Kananese vrouw of Zacheüs; geeft voor zaterdag 5 van de Vasten «Марка, зачало 35» (bevestigt de correctie). **Hfdst. 54** «Столпи евангельстии» (rooster van de zondagse metten-evangeliën) nog niet gelezen.

8. **А. А. Андреев, «О порядке чтения Евангелия за Божественной литургией в свете рекомендаций Поместного Собора 1917–1918 гг.»**, _Вестник Екатеринбургской духовной семинарии_ 2018, № 4(24), с. 41–129, DOI 10.24411/2224-5391-2018-10403 — sleutel `andreev-2018`.
   https://epds.ru/wp-content/uploads/2023/05/42824292018-Andreev.pdf
   2026-10-04, PDF (89 pp.) opgehaald; inleiding, §§ 1–6 en de tabelkoppen gelezen; de koppen (sleutelletter, volgende Pasen, week van de tollenaar) gebruikt als controle van `skazanie/winter.csv`: 113 gemeenschappelijke paren, alle gelijk; 65 combinaties, evenveel als Andreev. Het Concilie van 1917–1918 bevool de воздвиженская отступка aan en vroeg om tabellen; sinds de jaren 1960 staat die in de kalenders en «Богослужебные указания» van het Patriarchaat van Moskou, maar zulke tabellen zijn nooit uitgegeven. Andreev geeft tabellen (tabel 2–16в) voor elke combinatie van ключевая буква (paasdatum) van dit en het volgende jaar: per week na Pinksteren het Apostel- en Evangelienummer voor weekdagen, zaterdagen en zondagen, met de Kruisverheffing en de winterse отступка erin verwerkt. Bespreekt ook de tabellen van Emmanuel Glyzonios (16e eeuw; in het Slavisch alleen in het Евангелие-апракос van 1904). Literatuurlijst met o.a. Мироносицкий, Скабалланович, Успенский, Уржумцев, Пентковский, Розанов, Никольский.

9. **Тихон (Воробьев), иеродиакон, «Последовательное чтение Евангелия на Страстной седмице и во дни Великого поста»**, _Праксис_ 2019, т. 2, № 2, с. 64–76 — sleutel `tikhon-2019`.
   https://publishing.mpda.ru/index.php/praxis/article/download/680/567
   2026-10-04, PDF (13 pp.) opgehaald; alleen de samenvatting gelezen. Over het doorlopend lezen van de vier evangeliën op de eerste drie dagen van de Goede Week en de verplaatsing daarvan naar de Veertigdagentijd. Mogelijk relevant voor de Goede Week.

## Gevonden, nog niet geraadpleegd

- In Andreevs literatuurlijst: Мироносицкий П. П., «О порядке церковных чтений Евангелия»; Успенский Н. Д., «О сентябрьской преступке евангельских чтений»; Уржумцев П. В., «Годичный круг евангельских чтений» (ЖМП); Скабалланович М. Н., «Об отступках в чтении Евангелий…».

- Zoekresultaat: _Azboeka very_ test «bogosluzhebnye knigi 2» (niet relevant).

## Later gevonden (2026-10-04), nog niet gebruikt in het document

- **Типикон-Устав (2002)**, scan van de uitgave van het Patriarchaat van Moskou, in het item «Богослужебные книги» op het Internet Archive (origineel DjVu met bladwijzers, 18,6 MB; PDF met OCR door het Internet Archive, 1198 pp., 240 ppi). https://archive.org/details/bogosluzhebnye-knigi — lokaal als `Типикон-Устав (2002).pdf` (git-genegeerd). Hetzelfde item bevat o.a. Никольский, Пособие к изучению устава (1907) en Розанов, Богослужебный устав (1902), beide door Andreev geciteerd.
- **Типикон, kerkslavische Unicode-tekst**: `slavonic/cu-md-sandbox/Tipikon` (Markdown; voorheen `slavonic/cu-books`, XML). OCR van orthlib.ru («дореволюционное издание начала XX века»), omgezet uit HIP door Ponomar. Hoofdstukindeling als op _Azboeka very_ (hfdst. 10 = «О еже како чтутся Евангелиа»; hfdst. 54 = «Столпи евангельстии»). https://github.com/slavonic/cu-md-sandbox/tree/master/Tipikon

## Sobornik (vaste kalender), 2026-12-19

Voor `sobornik.typ`, het leesrooster van de vaste kalender.

1. **Евангелие богослужебное** en **Апостол богослужебный** (burgerlijk schrift), _Azboeka very_ — sleutels `azbyka-evb`, `azbyka-apb`.
   2026-12-19. Bijlage «Соборник двунадесятим месяцем» van beide, opgehaald met `sobornik/haal.py` (Evangelie: anker 0_481 tot 0_512; Apostel: 0_504 tot 0_730). Lokaal: `sobornik/evangelie.txt`, `sobornik/apostel.txt`. **Hoofdbron.**

2. **Ponomar Project**, GitHub typiconman/ponomar — nieuwe sleutel `ponomar-menaion`, en `ponomar-lect`.
   2026-12-19, blobless sparse clone op commit b1025b3 (22-11-2026): `Ponomar/languages/cu/xml/MM/DD.xml` (gedachtenissen per juliaanse datum), `Ponomar/languages/xml/lives/<CId>.xml` (lezingen per gedachtenis), `Ponomar/languages/cu/xml/lives/` (namen). Weekdaggebonden dagen: CId 9900–9912, 9908 (voorvaderen), 9914 (zevende concilie), 9969 (zes concilies), 6613 (nieuwe martelaren). Controle van 528 lezingen: 441 gelijk, 4 echte afwijkingen, de rest gedachtenissen of diensten die Ponomar niet heeft (met de hand nagegaan; zie `PON_AFWEZIG` in `sobornik/bouw.py`).

3. **Типикон**, hfdst. 48, _Azboeka very_ (lokaal `tipikon/48.txt`) — sleutel `tipikon`.
   2026-12-19. Nagelezen voor twijfelgevallen: 22 juli (Maria Magdalena) Apostel 1 Kor 141, Evangelie Lc 34 (correctie van Lc 24); 25 mei (derde vinding van het hoofd van Johannes) metten Lc 31 (correctie van Lc 11), liturgie 2 Kor 176, Mt 40; 6 november (Varlaam van Choetyn) geen lezingen.

4. **Апостол (Kerkslavisch, Moskou 2001)**, scan `Апостол богослужебный (церковнославянский шрифт).pdf` — sleutel `azbyka-apb-cu`.
   2026-12-19, blz. 494–497 (Соборник, mei): bevestigt 8 mei «Ап҃лъ, зача́ло ѯи» zonder boek, 3 mei Hebr 334, 23 mei Hebr 318 от полу. 2 mei staat er niet in (die uitgave heeft daar Athanasius).

## Kalender (OCA en St. Hiob), 2027-01-01

Voor `kalender/`. Uitleg, conclusies en URL's staan in `kalender/README.md`.

1. **oca.org**, _Scripture Readings_: alle dagen van september 2026 tot en met december 2027, en een steekproef uit
   2018 en 2022–2030 (`kalender/haal.sh`). Controle, en herkomst van de winterregels voor de OCA.
2. **holytrinityorthodox.com**, _Orthodox Calendar_: alle dagen van 2027 en dezelfde steekproef. Oude kalender, met de
   Lucaanse sprong. Controle, en herkomst van de winterregels voor de oude kalender.
3. **Orthodoxer Kirchenkalender 2013**, klooster van de H. Hiob van Potsjajev, München: fragment van de uitgever, met
   de lezingen van 14–17 januari 2013. Overgenomen in `kalender/hiob.csv`.
4. **Gedrukte kalender van het klooster**, 12 oktober 2026: Lc 4:37–44, «19e week» (opgave van de eigenaar van de kalender).
5. **Aartsbisschop Peter (L'Huillier), «The Lukan Jump»** (1992): herkomst van de sprong; zegt dat de kalenders van de
   Russische Kerk in het Buitenland haar niet volgen, wat voor St. Hiob niet klopt (zie 4).
