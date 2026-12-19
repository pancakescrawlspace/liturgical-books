# Liturgical books

Digitised and retypeset texts on Orthodox liturgy, typeset with Typst.

| Directory | Contents |
|---|---|
| `zachala/` | Gospel and Apostol pericopes (зачала), Russian titles with Dutch translation; `skazanie.typ`, the lectionary of the moving cycle |
| `rozanov/` | Rozanov, «Богослужебный устав Православной Церкви» (1902), from the azbyka.ru text |
| `nikolsky/` | Nikolsky, «Пособие к изучению устава богослужения» (7th ed., 1907), with Hieromonk Valentin's «Дополнения и поправки» (1909) |
| `tipikon/` | The Typikon in Church Slavonic, red and black, after the Moscow Patriarchate print of 2002 |
| `tipikon-civiel/` | The same Typikon in civil script, from azbyka.ru, gaps filled from the Church Slavonic text |
| `oktoich/` | Scans of the Oktoich (Church Slavonic) and the Parakletike (Greek); local only |

## Building

In each directory (`zachala/` needs no `--font-path`):

    typst compile --font-path fonts rozanov.typ

In `rozanov/`, `nikolsky/`, `tipikon/` and `tipikon-civiel/`, `bouw.py` generates `tekst/` from the sources in `bron/`: regenerate rather than edit `tekst/` by hand. `zachala/skazanie/bouw.py` builds the lectionary tables `zachala/skazanie/*.csv`.

Scans and compiled PDFs are not in git.
