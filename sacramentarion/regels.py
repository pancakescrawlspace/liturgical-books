#!/usr/bin/env python3
"""De opmaak meten op de voorbewerkte bladzijden (pNN-ocr.png van
voorbewerking.py, op ware grootte; de linkerkantlijn ligt op MARGE px).

Per regel, in mm: de basislijn (vanaf de eerste regel), de afstand tot de
vorige basislijn, en die afstand in regels; begin en eind van de tekst vanaf
de linkerkantlijn; dan de woorden (Engelse OCR, alleen om de regel te
herkennen). Daaruit volgen de regelafstand, het wit tussen de blokken (1,5
of 2 regels), de inspringingen en de tabs: alles wat stijl.typ als maat
vraagt. De regelafstand per bladzijde is de mediaan van de korte afstanden.
Een regel met minder dan twee zekere woorden ontbreekt (de afstand erna is
dan te groot), en begin en eind komen alleen van zekere woorden: controleer
wat opvalt op het beeld.

Gebruik: python3 regels.py ../photos/voorbewerkt/p8?-ocr.png
"""
import html
import sys
import tempfile
from pathlib import Path

import numpy as np
from PIL import Image

from voorbewerking import MARGE, hocr


def main():
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    for naam in sys.argv[1:]:
        beeld = Image.open(naam)
        per_mm = beeld.info['dpi'][0] / 25.4
        grijs = np.asarray(beeld.convert('L'))
        with tempfile.TemporaryDirectory() as werkmap:
            regels = hocr(grijs, Path(werkmap) / 'opmaak.png')
        midden = grijs.shape[1] / 2
        regels.sort(key=lambda r: r['basis'](midden))
        basis = np.array([r['basis'](midden) for r in regels]) / per_mm
        afstand = np.diff(basis)
        kort = afstand[afstand < 1.25 * np.percentile(afstand, 20)]
        regel = float(np.median(kort))
        print(f'== {Path(naam).name}: {len(regels)} regels, regelafstand {regel:.2f} mm')
        print('  basis  afstand regels  links rechts')
        for i, r in enumerate(regels):
            d = f'{afstand[i - 1]:5.2f} {afstand[i - 1] / regel:6.2f}' if i else ' ' * 12
            links = (r['links'] - MARGE) / per_mm
            rechts = (r['rechts'] - MARGE) / per_mm
            print(f'{basis[i] - basis[0]:7.1f}  {d}  {links:5.1f} {rechts:6.1f}  {html.unescape(r["tekst"])[:40]}')


if __name__ == '__main__':
    main()
