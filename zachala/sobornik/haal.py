#!/usr/bin/env python3
"""Haalt de bijlage «Соборник двунадесятим месяцем» van het liturgische Evangelie en de
liturgische Apostel van Azboeka very op en slaat haar op als platte tekst, één alinea per regel
(sobornik/evangelie.txt en sobornik/apostel.txt), met dezelfde kop als skazanie/*.txt.

Gebruik: python3 sobornik/haal.py [map met eerder opgehaalde HTML-bestanden]
"""
import datetime, html, os, re, sys, urllib.request

HIER = os.path.dirname(os.path.abspath(__file__))
BASIS = 'https://azbyka.ru/otechnik/Pravoslavnoe_Bogosluzhenie/'
BOEKEN = [
    # (uitvoer, pad, titel, eerste anker, anker na het einde)
    ('evangelie.txt', 'evangelie-bogosluzhebnoe-grazhdanskim-shriftom-s-udarenijami/',
     'Евангелие богослужебное (гражданским шрифтом с ударениями)', '0_481', '0_512'),
    ('apostel.txt', 'apostol-bogosluzhebnyj-grazhdanskim-shriftom-s-udarenijami/',
     'Апостол богослужебный (гражданским шрифтом с ударениями)', '0_504', '0_730'),
]


def haal(pad, cache):
    if cache:
        bestand = os.path.join(cache, pad.strip('/') + '.html')
        if os.path.exists(bestand):
            return open(bestand, encoding='utf-8').read()
    req = urllib.request.Request(BASIS + pad, headers={'User-Agent': 'Mozilla/5.0'})
    return urllib.request.urlopen(req).read().decode('utf-8')


def alinea_s(stuk):
    uit = []
    for m in re.finditer(r'<(p|h\d)\b[^>]*>(.*?)</\1>', stuk, re.S):
        t = re.sub(r'<br\s*/?>', ' ', m.group(2))
        t = html.unescape(re.sub(r'<[^>]+>', '', t))
        t = re.sub(r'\s+', ' ', t).strip()
        if t:
            uit.append(t)
    return uit


def main():
    cache = sys.argv[1] if len(sys.argv) > 1 else None
    vandaag = datetime.date.today().isoformat()
    for uitvoer, pad, titel, van, tot in BOEKEN:
        t = haal(pad, cache)
        i, j = t.index(f'id="{van}"'), t.index(f'id="{tot}"')
        regels = alinea_s(t[i:j])
        with open(os.path.join(HIER, uitvoer), 'w', encoding='utf-8') as f:
            f.write(f'Bron: {titel}, Азбука веры, bijlage «Соборник двунадесятим месяцем»\n')
            f.write(f'{BASIS}{pad}\nOpgehaald: {vandaag}\n\n')
            f.write('\n'.join(regels) + '\n')
        print(f'{uitvoer}: {len(regels)} regels')


if __name__ == '__main__':
    main()
