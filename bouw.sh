#!/bin/bash
# Bouwt alle PDF's opnieuw. Elke PDF krijgt als aanmaakdatum de datum van de laatste commit van de
# bronnen in zijn map (de PDF's zelf niet meegeteld), zodat ongewijzigde bronnen precies dezelfde PDF
# geven. Commit dus eerst de bronnen, bouw dan, en commit daarna de PDF's.
set -euo pipefail
cd "$(dirname "$0")"

bouw() {  # bouw MAP DOCUMENT [typst-opties...]
    local map=$1 doc=$2; shift 2
    local t; t=$(git log -1 --format=%ct -- "$map" ":(exclude)$map/*.pdf")
    git diff --quiet HEAD -- "$map" ":(exclude)$map/*.pdf" ||
        echo "  let op: niet-gecommitte wijzigingen in $map/, de datum is die van de vorige commit"
    echo "$map/$doc.pdf"
    (cd "$map" && SOURCE_DATE_EPOCH=$t typst compile "$@" "$doc.typ")
}

bouw zachala zachala
bouw zachala apostol
bouw zachala skazanie
bouw zachala sobornik
bouw zachala/kalender 2027
bouw rozanov rozanov --font-path fonts
bouw nikolsky nikolsky --font-path fonts
bouw tipikon tipikon --font-path fonts
bouw tipikon-civiel tipikon-civiel --font-path fonts
bouw sacramentarion lectorwijding --font-path fonts
