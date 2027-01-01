#!/bin/bash
# Haalt de dagelijkse lezingen van een jaar op bij twee gepubliceerde kalenders, voor de controle van
# bouw.py: oca.org (nieuwe kalender) en holytrinityorthodox.com (oude kalender). Langzaam, want oca.org
# weigert snelle reeksen (429). Hervatbaar: wat al in cache/ staat, wordt overgeslagen.
# Gebruik: bash kalender/haal.sh 2027          alle dagen van een jaar
#          bash kalender/haal.sh steekproef    dagen uit andere jaren, waarmee de winterregels en de
#                                              herhaling in september zijn nagegaan (zie README.md)
set -u
cd "$(dirname "$0")"
wat=${1:?jaar of steekproef}; mkdir -p cache/oca cache/hto
trap 'echo "== gestopt ($(date "+%F %H:%M:%S"))"; exit 130' INT TERM HUP
haal() {  # haal BESTAND URL MINIMUMGROOTTE
    local f=$1 url=$2 min=$3 p
    for p in 1 2 3 4; do
        [ -s "$f" ] && [ "$(wc -c < "$f")" -ge "$min" ] && return 0
        curl -sSL -m 30 -o "$f" "$url"; sleep 1.2
        [ -s "$f" ] && [ "$(wc -c < "$f")" -ge "$min" ] && return 0
        sleep $((p * 10))
    done
    rm -f "$f"; echo "MISLUKT $url"; return 1
}
dagen() { python3 - "$wat" <<'PY'
import sys, datetime as d
if sys.argv[1] == 'steekproef':
    # december t/m februari: dinsdag, zaterdag, zondag; september/oktober: di, vr, za, zo in jaren met een vroege Pasen
    vakken = [(d.date(j, 12, 15), d.date(j + 1, 2, 24), (2, 6, 7)) for j in (2022, 2023, 2024, 2025, 2027, 2028, 2029)]
    vakken += [(d.date(j, 9, 14), d.date(j, 10, 14), (2, 5, 6, 7)) for j in (2026, 2029, 2018)]
else:
    j = int(sys.argv[1]); vakken = [(d.date(j, 1, 1), d.date(j, 12, 31), range(1, 8))]
for a, z, wd in vakken:
    while a <= z:
        if a.isoweekday() in wd: print(a)
        a += d.timedelta(1)
PY
}
d=$(dagen)
for dag in $d; do
    IFS=- read -r j m g <<< "$dag"
    haal "cache/oca/$dag.html" "https://www.oca.org/readings/daily/$j/$m/$g" 3000
    haal "cache/hto/$dag.html" "https://www.holytrinityorthodox.com/calendar/calendar.php?month=$((10#$m))&today=$((10#$g))&year=$j&dt=1&header=1&lives=1&trp=2&scripture=2" 500
    echo "$dag klaar"
done
echo "== klaar: $(ls cache/oca | wc -l) oca, $(ls cache/hto | wc -l) hto"
