# Liturgical books

Digitised and retypeset texts on Orthodox liturgy, typeset with Typst.

| Directory | Contents | PDF |
|---|---|---|
| `zachala/` | Gospel and Apostol pericopes (зачала), Russian titles with Dutch translation; the lectionary of the moving cycle (skazanie) and of the fixed calendar (sobornik) | [zachala](zachala/zachala.pdf), [apostol](zachala/apostol.pdf), [skazanie](zachala/skazanie.pdf), [sobornik](zachala/sobornik.pdf) |
| `rozanov/` | Rozanov, «Богослужебный устав Православной Церкви» (1902), from the azbyka.ru text | [rozanov](rozanov/rozanov.pdf) |
| `nikolsky/` | Nikolsky, «Пособие к изучению устава богослужения» (7th ed., 1907), with Hieromonk Valentin's «Дополнения и поправки» (1909) | [nikolsky](nikolsky/nikolsky.pdf) |
| `tipikon/` | The Typikon in Church Slavonic, red and black, after the Moscow Patriarchate print of 2002 | [tipikon](tipikon/tipikon.pdf) |
| `tipikon-civiel/` | The same Typikon in civil script, from azbyka.ru, gaps filled from the Church Slavonic text | [tipikon-civiel](tipikon-civiel/tipikon-civiel.pdf) |
| `sacramentarion/` | Lectorwijding (ordination of a reader), pp. 81–85 of a Dutch service book, from photos: the prepared scan, the hand-corrected OCR text, and a page-for-page, line-for-line retypeset in red and black | [lectorwijding](sacramentarion/lectorwijding.pdf), [scan](sacramentarion/lectorwijding-scan.pdf) |
| `oktoich/` | Scans of the Oktoich (Church Slavonic) and the Parakletike (Greek); local only | |

## Building

`./bouw.sh` rebuilds all PDFs. A single one, in its directory (`zachala/` needs no `--font-path`):

    typst compile --font-path fonts rozanov.typ

The PDFs are committed so that they can be read on GitHub. Each carries the date of the last commit of the sources in its directory, so rebuilding unchanged sources gives identical files: commit a source change first, then run `./bouw.sh` and commit the PDFs.

In `rozanov/`, `nikolsky/`, `tipikon/` and `tipikon-civiel/`, `bouw.py` generates `tekst/` from the sources in `bron/`: regenerate rather than edit `tekst/` by hand. `zachala/skazanie/bouw.py` and `zachala/sobornik/bouw.py` build the lectionary tables in `zachala/skazanie/` and `zachala/sobornik/`.

The scans are not in git, except the prepared photos of the Lectorwijding (`sacramentarion/lectorwijding-scan.pdf`, made by `voorbewerking.py` from photos kept locally).
