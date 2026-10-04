#!/usr/bin/env python3
"""Zet de tekst van K. Nikolski, «Пособие к изучению устава богослужения
Православной Церкви», en van het aanvullende werk van hiëromonnik Valentin
(Ljachotski), «Дополнения и поправки к книге протоиерея К. Никольского…»
(2e druk, 1909), van Azboeka very om in Typst.

Invoer:  bron/index.html, bron/1.html, bron/2.html, bron/3.html (Nikolski) en
         bron/dop.html (Valentin), de pagina's op azbyka.ru (zie BRON en DOP;
         met `python3 bouw.py --ophalen` worden ze en de afbeeldingen opnieuw opgehaald).
Uitvoer: tekst/0.typ (voorwoord), tekst/1.typ ... tekst/3.typ (delen I–III),
         tekst/dop.typ (aanhangsel).

De koppen krijgen hun niveau uit de inhoudsopgave op de eerste pagina
(h2o = deel, h3o … h6o = niveau 2 … 5); voetnoten worden op hun plaats in de
tekst gezet; tabellen worden Typst-tabellen; afbeeldingen staan in beelden/.
"""
import os, re, sys, html, urllib.request
from html.parser import HTMLParser

HIER = os.path.dirname(os.path.abspath(__file__))
BRON = 'https://azbyka.ru/otechnik/Konstantin_Nikolskij/posobie-k-izucheniyu-ustava-bogosluzhenija-pravoslavnoj-tserkvi/'
DOP = ('https://azbyka.ru/otechnik/Konstantin_Nikolskij/dopolnenija-i-popravki-k-knige-protoiereja-k-nikolskogo-'
       'posobie-k-izucheniyu-ustava-bogosluzhenija-pravoslavnoj-tserkvi/')
BEELDEN = 'https://azbyka.ru/otechnik/assets/build/html/11397/'
PAGINAS = ['index', '1', '2', '3', 'dop']

# ------------------------------------------------------------------ DOM

class Node:
    def __init__(self, tag, attrs, parent=None):
        self.tag, self.attrs, self.parent, self.kids = tag, dict(attrs), parent, []
    def cls(self):
        return self.attrs.get('class', '') or ''
    def text(self):
        return ''.join(k if isinstance(k, str) else k.text() for k in self.kids)

LEEG = {'br', 'img', 'hr', 'input', 'meta', 'link', 'col', 'source', 'wbr'}

class Bouwer(HTMLParser):
    def __init__(self):
        super().__init__(convert_charrefs=True)
        self.root = Node('root', {}); self.cur = self.root
    def handle_starttag(self, tag, attrs):
        n = Node(tag, attrs, self.cur); self.cur.kids.append(n)
        if tag not in LEEG: self.cur = n
    def handle_startendtag(self, tag, attrs):
        self.cur.kids.append(Node(tag, attrs, self.cur))
    def handle_endtag(self, tag):
        n = self.cur
        while n is not self.root and n.tag != tag: n = n.parent
        if n is not self.root: self.cur = n.parent
    def handle_data(self, data):
        self.cur.kids.append(data)

def boek_div(pad):
    s = open(pad, encoding='utf-8').read()
    j = s.find('<div class="book">'); k = s.find('<div id="book-chapters"', j)
    s = re.sub(r'(?s)<(script|style|svg)\b[^>]*>.*?</\1>', '', s[j:k])
    b = Bouwer(); b.feed(s)
    return b.root.kids[0]

def k_html(n):
    """Tekst van een knoop zonder voetnootverwijzingen (voor sleutel())."""
    return ''.join(k if isinstance(k, str) else ('' if k.tag == 'sup' else k_html(k)) for k in n.kids)

def alle(n, pred):
    for k in n.kids:
        if isinstance(k, Node):
            if pred(k): yield k
            yield from alle(k, pred)

# ------------------------------------------------------------------ Typst-tekst

ESC = set('\\#[]*_$<>@`~/')

def esc(s):
    return ''.join('\\' + c if c in ESC else c for c in s)

def schoon_ws(s):
    return re.sub(r'[ \t\r\n]+', ' ', s)

def randen(t):
    """Regeleinden (' \\ ') en witruimte aan begin en eind weghalen."""
    t = t.strip()
    while True:
        u = re.sub(r'^\\\s+', '', re.sub(r'\s\\$', '', t)).strip()
        if u == t: return t
        t = u

class Omzetter:
    def __init__(self, noten):
        self.noten = noten   # id -> Node (div.note)

    def inline(self, n, in_noot=False):
        uit = []
        for k in n.kids:
            if isinstance(k, str):
                uit.append(esc(schoon_ws(k)))
                continue
            t, c = k.tag, k.cls()
            if t == 'a' and k.attrs.get('href', '').startswith('#note') and not k.attrs.get('href', '').endswith('_return'):
                nid = k.attrs['href'][1:]
                noot = self.noten.get(nid)
                if noot is not None:
                    uit.append('#footnote[' + self.noot_inhoud(noot) + ']')
                continue
            if 'bg_data_tooltip' in c:
                continue
            if t == 'table':
                uit.append(' ' + self.tabel(k).strip() + ' ')
            elif t == 'br':
                uit.append(' \\ ')
            elif t == 'i' or t == 'em':
                inh = self.inline(k).strip()
                if inh: uit.append('#emph[' + inh + ']')
            elif t == 'b' or t == 'strong':
                inh = self.inline(k).strip()
                if inh: uit.append('#strong[' + inh + ']')
            elif t == 'sup':
                uit.append('#super[' + self.inline(k) + ']')
            elif t == 'sub':
                uit.append('#sub[' + self.inline(k) + ']')
            elif t == 'span' and 'color-red' in c:
                uit.append('#rood[' + self.inline(k) + ']')
            elif t in ('p', 'div') and not in_noot:
                uit.append(self.inline(k))
            else:
                uit.append(self.inline(k, in_noot))
        return ''.join(uit)

    def noot_inhoud(self, noot):
        delen = []
        for k in noot.kids:
            if isinstance(k, Node) and k.tag == 'a' and k.attrs.get('href', '').endswith('_return'):
                continue
            if isinstance(k, Node) and k.tag == 'p':
                delen.append(self.par_tekst(k))
            elif isinstance(k, Node) and k.tag == 'div' and any(isinstance(x, Node) and x.tag == 'table' for x in alle(k, lambda x: True)):
                delen.append(self.inline(k, in_noot=False).strip())
            elif isinstance(k, Node):
                t = self.inline(k).strip()
                if t: delen.append(t)
            elif k.strip():
                delen.append(esc(schoon_ws(k)).strip())
        return ' #parbreak() '.join(d for d in delen if d)

    def par_tekst(self, p):
        t = randen(self.inline(p))
        # markupconstructies aan het begin van een alinea neutraliseren
        t = re.sub(r'^(\d+)\.', r'\1\\.', t)
        t = re.sub(r'^([=+-])', r'\\\1', t)
        return t

    def tabel(self, tab):
        """HTML-tabel naar #tabel(...); elke cel krijgt een vaste plaats (x, y) volgens het HTML-rooster."""
        def eigen_rijen(n):          # rijen van deze tabel, niet van tabellen erin
            for k in n.kids:
                if isinstance(k, Node):
                    if k.tag == 'tr': yield k
                    elif k.tag != 'table': yield from eigen_rijen(k)
        rijen = list(eigen_rijen(tab))
        bezet, ncol, cellen, lengte = set(), 0, [], {}
        for ri, r in enumerate(rijen):
            ci = 0
            for cel in [c for c in r.kids if isinstance(c, Node) and c.tag in ('td', 'th')]:
                while (ri, ci) in bezet: ci += 1
                rs = int(cel.attrs.get('rowspan', 1) or 1); cs = int(cel.attrs.get('colspan', 1) or 1)
                rs = min(rs, len(rijen) - ri)
                for a in range(rs):
                    for b in range(cs): bezet.add((ri + a, ci + b))
                ps = [k for k in cel.kids if isinstance(k, Node) and k.tag == 'p']
                inh = ' #parbreak() '.join(self.par_tekst(p) for p in ps) if ps else self.par_tekst(cel)
                args = [f'x: {ci}', f'y: {ri}']
                if rs > 1: args.append(f'rowspan: {rs}')
                if cs > 1: args.append(f'colspan: {cs}')
                cellen.append(f'table.cell({", ".join(args)})[{inh}]')
                if cs == 1:
                    lengte.setdefault(ci, []).append(len(re.sub(r'#\w+\[|[\]\\]', '', inh)))
                ci += cs
                ncol = max(ncol, ci)
        # kolombreedte naar de gemiddelde hoeveelheid tekst per kolom (wortel, met een minimum)
        gew = [max(2.0, (sum(lengte.get(c, [1])) / len(lengte.get(c, [1]))) ** 0.5) for c in range(ncol)]
        kol = '(' + ', '.join(f'{g:.1f}fr' for g in gew) + ',)'
        return f'#tabel({kol},\n  ' + ',\n  '.join(cellen) + ',\n)\n'

# ------------------------------------------------------------------ hoofdprogramma

def inhoud_niveaus():
    """Anker -> niveau (1 = deel, 2 … 5) uit de inhoudsopgave."""
    s = open(os.path.join(HIER, 'bron/index.html'), encoding='utf-8').read()
    niv = {}
    for m in re.finditer(r'<a href="\./([\d_]+)"><span class="h([2-6])o">', s):
        niv[m.group(1)] = int(m.group(2)) - 1
    for m in re.finditer(r'<a href="#(0_\d+)"><span class="h([2-6])o">', s):
        niv[m.group(1)] = int(m.group(2)) - 1
    # In deel 3 kloppen de ankers op de pagina niet met de inhoudsopgave; daarom ook op koptekst.
    for m in re.finditer(r'<span class="h([2-6])o">(.*?)</span></a>', s, re.S):
        niv[sleutel(m.group(2))] = int(m.group(1)) - 1
    return niv

def sleutel(t):
    """Vergelijkingssleutel voor een koptekst: zonder opmaak, noten, 'h11' en leestekens."""
    t = html.unescape(re.sub(r'<sup>.*?</sup>|<[^>]+>', ' ', t))
    t = re.sub(r'^\s*h\d+\s+', '', t)
    return re.sub(r'[\W\d_]+', ' ', t.lower()).strip()

def zet_om(naam, niveaus):
    root = boek_div(os.path.join(HIER, 'bron', naam + '.html'))
    noten = {}
    laatste_anker = None
    for n in alle(root, lambda x: x.tag in ('a', 'div')):
        if n.tag == 'a' and n.attrs.get('id', '').startswith('note') and not n.attrs['id'].endswith('_return'):
            laatste_anker = n.attrs['id']
        elif n.tag == 'div' and 'note' in n.cls().split():
            sup = next(alle(n, lambda x: x.tag == 'a' and x.attrs.get('href', '').endswith('_return')), None)
            nid = sup.attrs['href'][1:-len('_return')] if sup is not None else laatste_anker
            noten[nid] = n
    om = Omzetter(noten)
    uit, anker, in_inhoud, stop = [], None, naam == 'index', False
    if naam == 'dop':
        uit.append('#kop(1)[Приложение. Дополнения и поправки к книге протоиерея К. Никольского «Пособие к изучению '
                   'устава богослужения Православной Церкви»]\n\n#onderschrift[Издание 2-е, дополненное и заново '
                   'переработанное. Москва, 1909.]\n\n')

    def loop(n):
        nonlocal anker, in_inhoud, stop
        for k in n.kids:
            if stop: return
            if isinstance(k, str):
                if k.strip() and not in_inhoud:
                    uit.append(esc(schoon_ws(k)).strip() + '\n\n')
                continue
            t, c = k.tag, k.cls()
            if t == 'a' and k.attrs.get('id') and not k.attrs['id'].startswith('note'):
                anker = k.attrs['id']
                if anker == '0_1': in_inhoud = False          # einde inhoudsopgave en motto
                continue
            if t == 'p' and ('h2' in c.split() or 'after-text-vignette' in c.split()):
                stop = True; return                       # begin van de notenlijst
            if in_inhoud:                                  # niets uitvoeren, wel zoeken naar het anker 0_1
                loop(k); continue
            if t == 'div' and 'note' in c.split():
                continue
            if t in ('h1', 'h2', 'h3', 'h4', 'h5'):
                tekst = randen(om.inline(k))
                tekst = re.sub(r'^(#strong\[)?h\d+\s+', r'\1', tekst)       # artefact van de website: 'h11 '
                if re.fullmatch(r'#strong\[(.*)\]', tekst): tekst = tekst[8:-1]
                if t == 'h4' or re.fullmatch(r'(\\\*\s*)+', tekst):
                    uit.append('#sterren\n\n'); continue
                if naam == 'dop': niv = 2
                elif t == 'h1': niv = 1
                elif t == 'h5': niv = 2 if naam == 'index' else 4
                else: niv = niveaus.get(sleutel(k_html(k)), niveaus.get(anker, 3))
                uit.append(f'#kop({niv})[{tekst}]\n\n')
                in_inhoud = False
                continue
            if t == 'table':
                uit.append(om.tabel(k)); continue
            if t == 'img':
                bestand = os.path.basename(k.attrs.get('src', '')).replace('.png', '.webp')
                uit.append(f'#figuur("beelden/{bestand}")\n\n'); continue
            if t == 'p' and 'h6cc' in c.split():
                uit.append(f'#onderschrift[{om.par_tekst(k)}]\n\n'); continue
            if t == 'p' and 'avtor' in c.split():
                uit.append(f'#kop(5)[{om.par_tekst(k)}]\n\n'); continue
            if t == 'p' and 'podpisR' in c.split():
                uit.append(f'#ondertekening[{om.par_tekst(k)}]\n\n'); continue
            if t == 'p':
                if in_inhoud: continue
                pt = om.par_tekst(k)
                if pt: uit.append(pt + '\n\n')
                continue
            loop(k)

    loop(root)
    tekst = ''.join(uit)
    tekst = re.sub(r'\n{3,}', '\n\n', tekst)
    # een '(', '[' of '.' direct na een functieaanroep (#emph[...], #footnote[...]) zou als argument
    # of veldtoegang gelezen worden
    tekst = re.sub(r'(?<!\\)\](?=[(\[.])', r']\\', tekst)
    os.makedirs(os.path.join(HIER, 'tekst'), exist_ok=True)
    open(os.path.join(HIER, 'tekst', ('0' if naam == 'index' else naam) + '.typ'), 'w', encoding='utf-8').write(
        f'// Gegenereerd door bouw.py uit bron/{naam}.html -- niet met de hand bewerken.\n'
        '#import "../stijl.typ": *\n\n' + tekst)
    return len(noten), tekst.count('#footnote['), tekst.count('#tabel('), tekst.count('#kop(')

def haal(url):
    return urllib.request.urlopen(urllib.request.Request(url, headers={'User-Agent': 'Mozilla/5.0'})).read()

def ophalen():
    os.makedirs(os.path.join(HIER, 'bron'), exist_ok=True)
    for p in PAGINAS:
        url = DOP if p == 'dop' else BRON if p == 'index' else BRON + p
        open(os.path.join(HIER, 'bron', p + '.html'), 'wb').write(haal(url))
    os.makedirs(os.path.join(HIER, 'beelden'), exist_ok=True)
    for b in ('binary0.jpeg', 'binary1.png', 'binary2.jpeg', 'binary3.jpeg'):
        pad = os.path.join(HIER, 'beelden', b)
        open(pad, 'wb').write(haal(BEELDEN + b))
        if b.endswith('.png'):   # *.png gaat in deze repository via Git LFS; daarom verliesvrij als WebP
            from PIL import Image
            Image.open(pad).save(pad[:-4] + '.webp', lossless=True); os.remove(pad)

if __name__ == '__main__':
    if '--ophalen' in sys.argv: ophalen()
    niveaus = inhoud_niveaus()
    for p in PAGINAS:
        print(p, 'noten/voetnoten/tabellen/koppen:', zet_om(p, niveaus))
