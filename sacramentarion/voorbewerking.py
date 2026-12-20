#!/usr/bin/env python3
"""Foto's van gedrukte bladzijden voorbewerken: voor OCR en voor een kleine PDF.

Per foto:
1. draaien volgens de EXIF-oriëntatie;
2. belichting gelijktrekken (papier wordt overal wit);
3. de perspectiefvertekening rechtzetten: Tesseract (alleen de opmaak-
   analyse) vindt de regels; door de linker- en rechterkantlijn van het
   zetwerk en de eerste en laatste basislijn gaat een vierhoek, die een
   rechthoek wordt;
4. de inkt scheiden: elke letter (samenhangende inktvlek) is zwart of rood
   naar zijn kleurmaat (dichtheid in het rode en blauwe kanaal tegen het
   groene); doorschijnende druk van de achterkant valt onder de drempel weg;
5. opnieuw inkten: zwart en een helder rood op wit, elke letter naar zijn
   eigen piekdichtheid, zodat zwakke rode en onscherpe druk even donker
   wordt als de rest.
Potlood en inkt die met de hand zijn toegevoegd worden zwart.

De foto's: een per bladzijde, op naam gesorteerd in de volgorde van de
bladzijden (de tijdstempels van een camera doen dat vanzelf). Elke foto moet
een stuk lopende tekst met rechte kantlijnen bevatten.

Uit, in --uit (standaard: de map van de foto's/voorbewerkt):
  pNN-ocr.png    grijs, beide inkten zwart, ware grootte bij ±550 dpi:
                 de invoer voor Tesseract
  pNN-kleur.png  zwart en rood op wit, 16 kleuren, 300 dpi: voor de PDF
  pNN-ocr.txt, ocr.txt  met --ocr: de ruwe OCR, per bladzijde en samen
en --pdf: de kleurenbladzijden achter elkaar, op ware grootte.

Voor deze map (Lectorwijding, blz. 81-85, regellengte 92 mm):
  python3 voorbewerking.py ../photos --eerste 81 --regellengte 92 \
      --pdf lectorwijding-scan.pdf --ocr nld
De ruwe OCR is daarna met de hand verbeterd tot lectorwijding.txt.

Nodig: Python met numpy, scipy en Pillow; tesseract (met het taalmodel voor
--ocr, bijv. tessdata_best/nld.traineddata) en img2pdf.
"""
import argparse
import re
import subprocess
import sys
import tempfile
from pathlib import Path

import numpy as np
from PIL import Image, ImageOps
from scipy import ndimage as ndi

ZETBREEDTE = 2000        # px; de breedte van het zetwerk in de OCR-beelden
MARGE = 140              # px rond het zetwerk (bij ZETBREEDTE)
PDF_DPI = 300
ZWART = np.array([20, 20, 20], np.float32)
ROOD = np.array([205, 35, 30], np.float32)
BEELDEN = ('.jpg', '.jpeg', '.png', '.tif', '.tiff')


def log(*a):
    print(*a, flush=True)


def gelijktrekken(rgb):
    """Deel elk kanaal door een schatting van het papier eronder."""
    uit = np.empty_like(rgb)
    for k in range(3):
        ch = rgb[..., k]
        klein = ch[::8, ::8]
        papier = ndi.grey_closing(klein, size=(9, 9))   # inkt eruit
        papier = ndi.gaussian_filter(papier, 6)
        papier = ndi.zoom(papier, (ch.shape[0] / klein.shape[0],
                                   ch.shape[1] / klein.shape[1]), order=1)
        papier = papier[:ch.shape[0], :ch.shape[1]]
        uit[..., k] = np.clip(ch / np.maximum(papier, 1), 0.01, 1)
    return uit


def dichtheid(norm):
    return -np.log(norm)


def hocr(grijs, pad):
    """Regels en woorden volgens Tesseract (eng volstaat voor de opmaak)."""
    Image.fromarray(grijs).save(pad)
    subprocess.run(['tesseract', str(pad), str(pad.with_suffix('')),
                    '-l', 'eng', '--psm', '3', 'hocr'],
                   check=True, capture_output=True)
    tekst = pad.with_suffix('.hocr').read_text()
    pad.unlink()
    pad.with_suffix('.hocr').unlink()
    regels = []
    for blok in re.split(r"(?=<span class='ocr_line')", tekst)[1:]:
        m = re.search(r"bbox (\d+) (\d+) (\d+) (\d+); baseline (\S+) (\S+);"
                      r" x_size ([0-9.]+)", blok)
        if not m:
            continue
        x0, y0, x1, y1 = map(int, m.groups()[:4])
        helling, afstand, xsize = map(float, m.groups()[4:])
        woorden = [(int(a), int(c), int(s)) for a, c, s in re.findall(
            r"bbox (\d+) \d+ (\d+) \d+; x_wconf (\d+)", blok)]
        goed = [w for w in woorden if w[2] >= 60]
        if len(goed) < 2:
            continue
        regels.append(dict(
            links=min(w[0] for w in goed), rechts=max(w[1] for w in goed),
            tekst=' '.join(re.findall(r"x_wconf \d+'>(?:<[^>]*>)*([^<]*)", blok)),
            y=(y0 + y1) / 2, xsize=xsize,
            # basislijn: y = y1 + afstand + helling * (x - x0)
            basis=lambda x, x0=x0, y1=y1, h=helling, a=afstand: y1 + a + h * (x - x0)))
    return regels


def kantlijn(punten, tol, links):
    """Robuuste rechte x = a + b*y door de kantlijn (RANSAC)."""
    y = np.array([p[0] for p in punten], float)
    x = np.array([p[1] for p in punten], float)
    best, beste_score = None, -1e9
    for i in range(len(y)):
        for j in range(i + 1, len(y)):
            if abs(y[j] - y[i]) < (y.max() - y.min()) / 4:
                continue
            b = (x[j] - x[i]) / (y[j] - y[i])
            a = x[i] - b * y[i]
            r = x - (a + b * y)
            binnen = np.abs(r) < tol
            # Links ligt niets buiten de kantlijn, rechts hooguit potlood.
            buiten = (r < -2 * tol) if links else (r > 4 * tol)
            score = binnen.sum() - 3 * buiten.sum()
            if score > beste_score:
                best, beste_score = binnen, score
    b, a = np.polyfit(y[best], x[best], 1)
    return a, b, int(best.sum())


def perspectief_coeffs(van, naar):
    """Coëfficiënten voor PIL: punt in uitvoer (naar) -> punt in invoer (van)."""
    A, rhs = [], []
    for (x, y), (u, v) in zip(naar, van):
        A.append([x, y, 1, 0, 0, 0, -u * x, -u * y]); rhs.append(u)
        A.append([0, 0, 0, x, y, 1, -v * x, -v * y]); rhs.append(v)
    return np.linalg.solve(np.array(A, float), np.array(rhs, float))


def snijpunt(a, b, basis):
    """Snijpunt van kantlijn x = a + b*y met een basislijn y = basis(x)."""
    y = basis(a)
    for _ in range(20):
        y = basis(a + b * y)
    return a + b * y, y


def rechtzetten(foto, werkmap):
    rgb = np.asarray(foto, np.float32)
    norm = gelijktrekken(rgb)
    grijs = (norm[..., 1] * 255).astype(np.uint8)
    regels = hocr(grijs, Path(werkmap) / 'opmaak.png')
    xs = np.median([r['xsize'] for r in regels])
    # Krap: anders past ook een scheve lijn van een ingesprongen rubriek
    # bovenaan naar de kantlijn onderaan (p85).
    tol = 0.18 * xs
    al, bl, nl = kantlijn([(r['y'], r['links']) for r in regels], tol, True)
    ar, br, nr = kantlijn([(r['y'], r['rechts']) for r in regels], tol, False)
    # Eerste en laatste regel die de kantlijnen (bijna) raken.
    volle = [r for r in regels
             if abs(r['links'] - (al + bl * r['y'])) < 5 * tol
             and abs(r['rechts'] - (ar + br * r['y'])) < 5 * tol]
    boven, onder = volle[0], volle[-1]
    lb = snijpunt(al, bl, boven['basis'])
    rb = snijpunt(ar, br, boven['basis'])
    lo = snijpunt(al, bl, onder['basis'])
    ro = snijpunt(ar, br, onder['basis'])
    breed = (np.hypot(*np.subtract(rb, lb)) + np.hypot(*np.subtract(ro, lo))) / 2
    hoog = (np.hypot(*np.subtract(lo, lb)) + np.hypot(*np.subtract(ro, rb))) / 2
    schaal = ZETBREEDTE / breed
    H = hoog * schaal
    log(f'  kantlijnen: links {nl}, rechts {nr} van {len(regels)} regels;'
        f' x-hoogte {xs:.0f}px; vierhoek {[tuple(map(round, p)) for p in (lb, rb, ro, lo)]}')
    # Het hele blad meenemen boven en onder de vierhoek; zijkanten: marge.
    # Eerst een ruim doek, daarna bijsnijden op de inkt.
    extra_boven = (boven['y'] - 0) * schaal * 1.3
    extra_onder = (rgb.shape[0] - onder['y']) * schaal * 1.3
    W = int(ZETBREEDTE + 2 * MARGE)
    Htot = int(extra_boven + H + extra_onder)
    naar = [(MARGE, extra_boven), (MARGE + ZETBREEDTE, extra_boven),
            (MARGE + ZETBREEDTE, extra_boven + H), (MARGE, extra_boven + H)]
    c = perspectief_coeffs([lb, rb, ro, lo], naar)
    beeld = Image.fromarray(np.clip(norm * 255, 0, 255).astype(np.uint8))
    recht = beeld.transform((W, Htot), Image.PERSPECTIVE, tuple(c),
                            Image.BICUBIC, fillcolor=(255, 255, 255))
    return np.asarray(recht, np.float32) / 255, xs * schaal


def inkten(norm, xhoogte, drempel=0.65, histogram=False):
    """Splits in zwarte en rode inkt; geeft dekking (0..1) per inkt."""
    D = dichtheid(np.clip(norm, 0.01, 1))
    DR, DG, DB = (ndi.gaussian_filter(D[..., k], 0.7) for k in range(3))
    masker = DG > 0.30
    masker = ndi.binary_opening(masker, iterations=1) | (DG > 0.6)
    lab, n = ndi.label(masker, structure=np.ones((3, 3)))
    if n == 0:
        return np.zeros_like(DG), np.zeros_like(DG)
    idx = np.arange(1, n + 1)
    grootte = ndi.sum(masker, lab, idx)
    somR, somG, somB = (ndi.sum(d, lab, idx) for d in (DR, DG, DB))
    somG = np.maximum(somG, 1e-6)
    # Kleurmaat per vlek. Zwart verloopt over een foto van R/G 0.71 en B/G
    # 1.25 (boven) naar 0.53 en 1.8 (onder), rood blijft rond 0.3 en 1.2;
    # deze som is voor zwart 0.8-1.1 en voor rood 0.3-0.5, met daartussen
    # op alle vijf foto's van de Lectorwijding een leeg dal. Bij een ander
    # boek: kijk met --histogram of het dal er is en waar.
    kleurmaat = somR / somG + 0.5 * (somB / somG - 1)
    if histogram:
        groot = grootte > (0.15 * xhoogte) ** 2
        h, _ = np.histogram(kleurmaat[groot], bins=24, range=(0.2, 1.4),
                            weights=grootte[groot])
        cellen = [f'{int(x / 1000):3d}' for x in h]
        cellen.insert(int(round((drempel - 0.2) / 0.05)), '  |')
        log('  kleurmaat 0.20..1.40 per 0.05 (inkt in 1000 px, | = drempel):')
        log('  ' + ' '.join(cellen))
    rood_lab = np.zeros(n + 1, bool)
    rood_lab[1:] = kleurmaat < drempel
    weg = np.zeros(n + 1, bool)
    weg[1:] = grootte < 0.004 * xhoogte ** 2           # stof
    # Wat de zijranden van het doek raakt is de spiraal of de buurpagina.
    rand = np.unique(np.concatenate([lab[:, :3].ravel(), lab[:, -3:].ravel()]))
    weg[rand] = True
    weg[0] = True
    zaad = (lab > 0) & ~weg[lab]
    # Licht verscherpt: bovenaan sommige foto's is de druk onscherp.
    scherp = DG + 0.8 * (DG - ndi.gaussian_filter(DG, 3))
    # Rond elke letter wat lichtere inkt meenemen: gladde randen, en de
    # dunne liggende halen die in de onscherpe stukken onder de drempel
    # vallen. De doorschijnende druk van de achterkant blijft onder 0.14
    # (99.9e percentiel naast de letters) en groeit dus niet mee.
    zone = (ndi.binary_dilation(zaad, iterations=30, mask=zaad | (DG > 0.17))
            | ndi.binary_dilation(zaad, iterations=2))
    # Elke pixel hoort bij de dichtstbijzijnde letter: diens kleur, en
    # diens piekdichtheid als maat voor volle dekking, zodat wat onscherp
    # of zwak gedrukt is (de rode druk) even donker wordt als de rest.
    iy, ix = ndi.distance_transform_edt(~zaad, return_distances=False, return_indices=True)
    naast = lab[iy, ix]
    piek = np.zeros(n + 1, np.float32)
    piek[1:] = ndi.maximum(DG, lab, idx)
    top = np.maximum(np.minimum(np.where(rood_lab, 0.70, 1.0), 0.85 * piek), 0.35)
    dek = np.clip((scherp - 0.12) / (top[naast] - 0.12), 0, 1) * zone
    dek_rood = dek * rood_lab[naast]
    dek_zwart = dek * ~rood_lab[naast]
    log(f'  {int(rood_lab[1:].sum())} rode'
        f' en {int((~rood_lab[1:]).sum())} zwarte vlekken, {int(weg[1:].sum())} weg')
    return dek_zwart, dek_rood


def bijsnijden(dek, marge):
    """Kader om alle inkt, met marge."""
    rijen = np.where(dek.max(1) > 0.3)[0]
    kol = np.where(dek.max(0) > 0.3)[0]
    return (max(rijen[0] - marge, 0), min(rijen[-1] + marge, dek.shape[0]),
            max(kol[0] - marge, 0), min(kol[-1] + marge, dek.shape[1]))


def fotolijst(paden):
    fotos = []
    for p in map(Path, paden):
        if p.is_dir():
            fotos += sorted(f for f in p.iterdir() if f.suffix.lower() in BEELDEN)
        else:
            fotos.append(p)
    return fotos


def main():
    ap = argparse.ArgumentParser(
        description="Foto's van gedrukte bladzijden voorbewerken voor OCR en een kleine PDF.")
    ap.add_argument('fotos', nargs='+', help="foto's, of mappen met foto's (op naam gesorteerd)")
    ap.add_argument('--regellengte', type=float, required=True, metavar='MM',
                    help='lengte van een volle regel in het boek, in mm: geeft de ware grootte')
    ap.add_argument('--eerste', type=int, default=1, metavar='N',
                    help='bladzijdenummer van de eerste foto (standaard 1)')
    ap.add_argument('--uit', type=Path, metavar='MAP',
                    help="map voor de beelden (standaard: map van de foto's/voorbewerkt)")
    ap.add_argument('--pdf', type=Path, metavar='BESTAND',
                    help='de PDF (standaard: scan.pdf in --uit)')
    ap.add_argument('--kleurdrempel', type=float, default=0.65, metavar='K',
                    help='kleurmaat onder K is rood (standaard 0.65)')
    ap.add_argument('--histogram', action='store_true',
                    help='per bladzijde de verdeling van de kleurmaat tonen')
    ap.add_argument('--ocr', metavar='TAAL',
                    help='daarna Tesseract met dit taalmodel, bijv. nld, eng, deu')
    ap.add_argument('--tessdata', metavar='MAP', help='map met de taalmodellen voor --ocr')
    arg = ap.parse_args()

    fotos = fotolijst(arg.fotos)
    if not fotos:
        sys.exit("geen foto's gevonden")
    uit = arg.uit or fotos[0].parent / 'voorbewerkt'
    uit.mkdir(parents=True, exist_ok=True)
    pdf = arg.pdf or uit / 'scan.pdf'
    pdf.parent.mkdir(parents=True, exist_ok=True)
    ocr_dpi = ZETBREEDTE / (arg.regellengte / 25.4)      # ware grootte

    bladen = []
    with tempfile.TemporaryDirectory() as werkmap:
        for i, f in enumerate(fotos):
            nr = arg.eerste + i
            log(f'p{nr}: {f.name}')
            foto = ImageOps.exif_transpose(Image.open(f)).convert('RGB')
            norm, xh = rechtzetten(foto, werkmap)
            zwart, rood = inkten(norm, xh, arg.kleurdrempel, arg.histogram)
            y0, y1, x0, x1 = bijsnijden(np.maximum(zwart, rood), MARGE)
            # Zijkanten vast: het zetwerk plus MARGE.
            x0, x1 = 0, norm.shape[1]
            zwart, rood = zwart[y0:y1, x0:x1], rood[y0:y1, x0:x1]
            bladen.append((nr, zwart, rood))
    # Alle bladzijden even hoog, bovenaan uitgelijnd.
    hoogte = max(z.shape[0] for _, z, _ in bladen)
    pdf_schaal = PDF_DPI / ocr_dpi
    kleuren, grijzen = [], []
    for nr, zwart, rood in bladen:
        pad = lambda a: np.pad(a, ((0, hoogte - a.shape[0]), (0, 0)))
        zwart, rood = pad(zwart), pad(rood)
        grijs = np.clip(255 * (1 - np.maximum(zwart, rood)), 0, 255).astype(np.uint8)
        Image.fromarray(grijs).save(uit / f'p{nr}-ocr.png', dpi=(ocr_dpi, ocr_dpi))
        grijzen.append((nr, uit / f'p{nr}-ocr.png'))
        # Kleurenbeeld: 16 kleuren, index 0 wit, 1-8 zwart in acht stappen
        # dekking, 9-15 rood in zeven; de tussentinten geven gladde randen.
        maat = (round(zwart.shape[1] * pdf_schaal), round(zwart.shape[0] * pdf_schaal))
        klein = lambda a: np.clip(np.asarray(
            Image.fromarray(a.astype(np.float32), 'F').resize(maat, Image.LANCZOS)), 0, 1)
        z, r = klein(zwart), klein(rood)
        index = np.where(z >= r, np.round(z * 8), np.where(r > 1 / 14, 8 + np.round(r * 7), 0))
        palet = [(255, 255, 255)] + [
            tuple(int(round(255 + t * (c[k] - 255))) for k in range(3))
            for c, stappen in ((ZWART, 8), (ROOD, 7))
            for t in np.arange(1, stappen + 1) / stappen]
        beeld = Image.fromarray(index.astype(np.uint8), 'P')
        beeld.putpalette([v for c in palet for v in c])
        kleur = uit / f'p{nr}-kleur.png'
        beeld.save(kleur, dpi=(PDF_DPI, PDF_DPI), optimize=True, bits=4)
        kleuren.append(kleur)
        log(f'p{nr}: {kleur.name} {beeld.width}x{beeld.height}, {kleur.stat().st_size // 1024} KB')
    # Zonder datum en met de eigen PDF-schrijver (pikepdf kiest een
    # willekeurige /ID): dezelfde foto's geven dezelfde PDF.
    subprocess.run(['img2pdf', '--nodate', '--engine', 'internal', '--output', str(pdf), *map(str, kleuren)], check=True)
    log(f'{pdf}: {pdf.stat().st_size // 1024} KB')

    if arg.ocr:
        extra = ['--tessdata-dir', arg.tessdata] if arg.tessdata else []
        alles = []
        for nr, beeld in grijzen:
            subprocess.run(['tesseract', *extra, str(beeld), str(beeld.with_suffix('')),
                            '-l', arg.ocr, '--psm', '4'], check=True, capture_output=True)
            alles.append(f'=== {nr} ===\n' + beeld.with_suffix('.txt').read_text())
            log(f'p{nr}: OCR {beeld.with_suffix(".txt").name}')
        (uit / 'ocr.txt').write_text('\n'.join(alles))
        log(f'{uit / "ocr.txt"}: de ruwe OCR van alle bladzijden')


if __name__ == '__main__':
    main()
