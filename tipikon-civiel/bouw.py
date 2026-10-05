#!/usr/bin/env python3
"""Zet het Typikon in burgerlijk schrift van Azboeka very om in Typst.

Bron:    https://azbyka.ru/otechnik/Pravoslavnoe_Bogosluzhenie/tipikon/ (63 pagina's: hfdst. 1–60,
         «О храмех», «Припевы…» en «Приложение»), een overzetting in burgerlijk schrift van:
         Типикон сиесть устав. — М.: Издательский Совет Русской Православной Церкви, 2002.
         De pagina's staan in bron/1.html … bron/63.html; `python3 bouw.py --ophalen` haalt ze opnieuw op.
Uitvoer: tekst/NN.typ per pagina en tekst/alles.typ.

Opmaak van de bron: span.color-red = rood (één letter: rode beginletter), <b> = rood (rubriek),
span.ponomar = kerkslavisch teken (🕀 🕁 🕂 🕃), span.pere = woord met verklaring (alleen het woord),
«[Зри]», «[Смотри]» = kanttekening, «[МРК]» = Маркова глава; h1 = hoofdstuk, h2 = maand/week/afdeling,
h3 = hoofdstuk over tempelfeesten, p.h6cc = ondertitel, p.h3o = navigatie van de site (vervalt).
"""
import os, re, sys, html, urllib.request
from html.parser import HTMLParser

HIER = os.path.dirname(os.path.abspath(__file__))
BRON = 'https://azbyka.ru/otechnik/Pravoslavnoe_Bogosluzhenie/tipikon/'
PAGINAS = [str(n) for n in range(1, 64)]

class Node:
    def __init__(self, tag, attrs, parent=None):
        self.tag, self.attrs, self.parent, self.kids = tag, dict(attrs), parent, []
    def cls(self): return (self.attrs.get('class') or '').split()
    def text(self): return ''.join(k if isinstance(k, str) else k.text() for k in self.kids)

LEEG = {'br', 'img', 'hr', 'input', 'meta', 'link', 'col', 'source', 'wbr'}

class Bouwer(HTMLParser):
    def __init__(self):
        super().__init__(convert_charrefs=True)
        self.root = Node('root', {}); self.cur = self.root
    def handle_starttag(self, tag, attrs):
        n = Node(tag, attrs, self.cur); self.cur.kids.append(n)
        if tag not in LEEG: self.cur = n
    def handle_startendtag(self, tag, attrs): self.cur.kids.append(Node(tag, attrs, self.cur))
    def handle_endtag(self, tag):
        n = self.cur
        while n is not self.root and n.tag != tag: n = n.parent
        if n is not self.root: self.cur = n.parent
    def handle_data(self, data): self.cur.kids.append(data)

def boek(pad):
    s = open(pad, encoding='utf-8').read()
    j = s.find('<div class="book">'); k = s.find('<div id="book-chapters"', j)
    s = re.sub(r'(?s)<(script|style|svg)\b[^>]*>.*?</\1>', '', s[j:k])
    b = Bouwer(); b.feed(s)
    return b.root.kids[0]

def esc(s):
    return re.sub(r'([\\#\[\]*_$<>@`/~])', r'\\\1', s)

def ws(s):
    s = s.replace('\\', '')                  # losse backslashes in de bron (tikfouten, bv. «40\-цу»)
    return re.sub(r'[ \t\r\n ]+', ' ', s)

MARKERING = {'[Зри]': '#zri', '[Смотри]': '#smotri', '[МРК]': '#mrk'}

def inline(n):
    uit = []
    for k in n.kids:
        if isinstance(k, str):
            uit.append(esc(ws(k))); continue
        t, c = k.tag, k.cls()
        tekst = k.text().strip()
        if 'bg_data_tooltip' in c:
            continue
        if t == 'span' and 'color-red' in c and tekst in MARKERING:
            uit.append(MARKERING[tekst] + ' '); continue
        if t == 'br':
            uit.append(' \\ ')
        elif t == 'span' and 'color-red' in c:
            inh = inline(k)
            if inh.strip(): uit.append('#r[' + inh + ']')
        elif t == 'b' or t == 'strong':
            inh = inline(k)
            uit.append('#r[' + inh + ']' if inh.strip() else inh)
        elif t == 'span' and 'ponomar' in c:
            uit.append('#cu[' + inline(k) + ']')
        elif t == 'i' or t == 'em':
            inh = inline(k).strip()
            if inh: uit.append('#emph[' + inh + ']')
        elif t == 'sup':
            uit.append('#super[' + inline(k) + ']')
        else:
            uit.append(inline(k))
    return ''.join(uit)

def zonder_rood(t):
    """Rode spannen weg: koppen zijn al rood, en zo worden ze in de inhoud niet half rood."""
    while True:
        u = re.sub(r'#r\[((?:[^\[\]\\]|\\.)*)\]', r'\1', t)
        if u == t: return t
        t = u

def randen(t):
    t = t.strip()
    while True:
        u = re.sub(r'^\\\s+', '', re.sub(r'\s\\$', '', t)).strip()
        if u == t: return t
        t = u

def alinea(n):
    t = randen(inline(n))
    t = re.sub(r'^(\d+)\.', r'\1\\.', t)
    t = re.sub(r'^([=+-])', r'\\\1', t)            # zou anders kop of opsomming worden
    # een rode beginletter aan het begin van een alinea wordt een grote rode initiaal, zoals in de druk
    t = re.sub(r'^((?:#(?:zri|smotri|mrk) )*)#r\[(\w)\]', r'\1#ini[\2]', t)
    return t

def tabel(tab):
    def eigen_rijen(n):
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
            rs = min(int(cel.attrs.get('rowspan', 1) or 1), len(rijen) - ri); cs = int(cel.attrs.get('colspan', 1) or 1)
            for a in range(rs):
                for b in range(cs): bezet.add((ri + a, ci + b))
            ps = [k for k in cel.kids if isinstance(k, Node) and k.tag == 'p']
            inh = ' #parbreak() '.join(alinea(p) for p in ps) if ps else alinea(cel)
            args = [f'x: {ci}', f'y: {ri}'] + ([f'rowspan: {rs}'] if rs > 1 else []) + ([f'colspan: {cs}'] if cs > 1 else [])
            cellen.append(f'table.cell({", ".join(args)})[{inh}]')
            if cs == 1: lengte.setdefault(ci, []).append(len(re.sub(r'#\w+\[|[\]\\]', '', inh)))
            ci += cs; ncol = max(ncol, ci)
    gew = [max(1.5, (sum(lengte.get(c, [1])) / len(lengte.get(c, [1]))) ** 0.5) for c in range(ncol)]
    kol = '(' + ', '.join(f'{g:.1f}fr' for g in gew) + ',)'
    return f'#tabel({kol},\n  ' + ',\n  '.join(cellen) + ',\n)\n'

# ------------------------------------------------------------------ alinea-indeling van de druk

# De HTML van Azboeka very geeft vrijwel elk liturgisch onderdeel een eigen alinea; de druk (en de
# kerkslavische tekst van Ponomar, ../tipikon/bron) loopt veel meer door. De alinea-grenzen worden
# daarom uit de kerkslavische tekst overgenomen: beide teksten worden in een gemeenschappelijke
# spelling woord voor woord uitgelijnd, en een alinea van Azboeka very begint alleen een nieuwe alinea
# als daar in de kerkslavische tekst een alinea begint.
import difflib, unicodedata
KSL = os.path.join(os.path.dirname(HIER), 'tipikon', 'bron')

def ksl_bestanden(naam):
    n = int(naam)
    if n <= 47 or 49 <= n <= 60:
        return [f'{n:02d}.md']
    if n == 48:
        return [f'48_{m:02d}.md' for m in (9, 10, 11, 12, 1, 2, 3, 4, 5, 6, 7, 8)]
    if n in (61, 62):
        return ['temple.md']
    return []                                        # 63: Приложение (geen kerkslavische tegenhanger)

def norm_cu(t):
    t = re.sub(r'<<[^>]*>>|\[\[[^\]]*\]\]|\[зрѝ\]|[=+~#]|\[глⷡ҇а [^\]]*\]', ' ', t)
    t = t.replace('ᲂу', 'у').replace('ѿ', 'от').replace('Ѿ', 'От')
    t = ''.join(c for c in unicodedata.normalize('NFD', t) if not unicodedata.combining(c))
    for a, b in (('ѣ','е'),('і','и'),('ї','и'),('ѡ','о'),('ѻ','о'),('ꙋ','у'),('ѧ','я'),('ꙗ','я'),
                 ('ѯ','кс'),('ѱ','пс'),('ѳ','ф'),('ѵ','и'),('ѕ','з'),('є','е')):
        t = t.replace(a, b).replace(a.upper(), b.upper())
    return t

def woorden(t):
    t = re.sub(r'\[(Зри|Смотри|МРК)\]', ' ', t)
    return [re.sub(r'ъ$', '', x) for x in re.findall(r'[а-яё]+', t.lower().replace('ё', 'е')) if len(x) > 2]

def ksl_alineastarts(naam):
    """Woordenlijst van de kerkslavische tekst en de woordindex waarop elke alinea begint."""
    W, S = [], []
    for f in ksl_bestanden(naam):
        tekst = open(os.path.join(KSL, f), encoding='utf-8').read().replace('==', '')
        for a in re.split(r'\n\s*\n', tekst):
            if not a.strip() or re.fullmatch(r'(<<[^>]*>>\s*)+', a.strip()):
                continue
            w = woorden(norm_cu(a))
            if w:
                S.append(len(W)); W += w
    return W, S

def knoop_tekst(n):
    return ''.join(k if isinstance(k, str) else ('' if 'bg_data_tooltip' in k.cls() else knoop_tekst(k)) for k in n.kids)

# ------------------------------------------------------------------ omzetting per pagina

def zet_om(naam):
    root = boek(os.path.join(HIER, 'bron', naam + '.html'))
    items = []
    def loop(n):
        for k in n.kids:
            if isinstance(k, str):
                if k.strip(): items.append(('los', k))
                continue
            t, c = k.tag, k.cls()
            if t == 'p' and ('h3o' in c or 'after-text-vignette' in c or 'figure' in c):
                continue
            if t == 'h1': items.append(('h1', k)); continue
            if t == 'h2': items.append(('h2', k)); continue
            if t in ('h3', 'h4', 'h5'): items.append(('h3', k)); continue
            if t == 'p' and 'h6cc' in c: items.append(('onder', k)); continue
            if t == 'table': items.append(('tabel', k)); continue
            if t == 'p': items.append(('p', k)); continue
            loop(k)
    loop(root)

    # welke alinea's beginnen in de druk een nieuwe alinea?
    nieuw = set(i for i, (t, _) in enumerate(items) if t == 'p')
    W, S = ksl_alineastarts(naam)
    if W:
        C, start = [], {}
        for i, (t, k) in enumerate(items):
            start[i] = len(C)
            if t != 'los' and t != 'tabel':
                C += woorden(knoop_tekst(k))
        sm = difflib.SequenceMatcher(None, W, C, autojunk=False)
        blokken = [b for b in sm.get_matching_blocks() if b.size]
        M = set()
        bi = 0
        for s_ in S:
            while bi < len(blokken) and blokken[bi].a + blokken[bi].size <= s_:
                bi += 1
            if bi == len(blokken): break
            b = blokken[bi]
            M.add(b.b + max(0, s_ - b.a))
        nieuw = set(i for i, (t, _) in enumerate(items)
                    if t == 'p' and any(abs(start[i] - m) <= 2 for m in M))

    uit, buf = [], []
    na_kop = False
    def leeg():
        nonlocal na_kop
        if buf:
            a = ' '.join(buf)
            uit.append(a + '\n')
            na_kop = False
            buf.clear()
    vorige = None
    for i, (t, k) in enumerate(items):
        if t == 'p':
            begin = (i in nieuw) or not buf or vorige != 'p'
            a = alinea(k) if begin else randen(inline(k))
            if not a: continue
            if begin: leeg()
            buf.append(a)
        else:
            leeg()
            if t == 'los':
                uit.append(esc(ws(k)).strip() + '\n')
            elif t == 'h1':
                titel = randen(inline(k))
                m = re.match(r'(Глава\s+\d+)\.\s*(.*)$', re.sub(r'#\w+\[|\]', '', titel))
                if m:
                    uit.append(f'#hoofdstuk("{m.group(1)}", [{m.group(2)}], label: "p{naam}")\n')
                else:
                    uit.append(f'#hoofdstuk("", [{titel}], label: "p{naam}")\n')
                na_kop = True
            elif t == 'h2':
                uit.append(f'#afdeling[{zonder_rood(randen(inline(k)))}]\n'); na_kop = True
            elif t == 'h3':
                uit.append(f'#tussenkop[{zonder_rood(randen(inline(k)))}]\n'); na_kop = True
            elif t == 'onder':
                uit.append(f'#onderschrift[{alinea(k)}]\n')
            elif t == 'tabel':
                # een korte alinea direct vóór de tabel niet afbreken en bij de tabel houden
                if uit and (not uit[-1].startswith('#') or uit[-1].startswith(('#ini', '#r[', '#zri', '#smotri', '#mrk'))) and len(uit[-1]) < 400:
                    uit[-1] = '#voor-tabel[' + uit[-1].rstrip('\n') + ']\n'
                uit.append(tabel(k))
        vorige = t
    leeg()
    tekst = '\n'.join(uit)
    # kanttekeningen die niet als eigen rode spanne in de bron staan
    for woord, functie in (('Зри', '#zri'), ('Смотри', '#smotri'), ('МРК', '#mrk')):
        tekst = re.sub(r'\\\[' + woord + r'\\\]\s*', functie + ' ', tekst)
    tekst = re.sub(r'#r\[((?:#(?:zri|smotri|mrk) )+)\]', r'\1', tekst)      # lege rode spanne eromheen
    tekst = aanvullen(naam, tekst)
    # «Глава 14. Аще…» van de tempelhoofdstukken: Romeins nummer boven de titel (zie stijl.typ)
    tekst = re.sub(r'#tussenkop\[Глав[аы] (\d+)(?: и (\d+))?\. ',
                   lambda m: '#tussenkop(num: "' + ' и '.join(romeins(int(g)) for g in m.groups() if g) + '")[', tekst)
    # Begin van de tempelhoofdstukken zoals in de druk: de korte titel «О храмех святаго или святыя» als
    # kop (Azboeka very: «О храмех. Главы 1–58» en daarna de hele lange titel van hoofdstuk 1 in kapitalen);
    # de rest van die titel («от месяца септемвриа…») is de titel van hoofdstuk I.
    tekst = tekst.replace('#hoofdstuk("", [О храмех. Главы 1–58], label: "p61")\n\n'
                          '#tussenkop(num: "I")[О ХРАМЕХ СВЯТАГО ИЛИ СВЯТЫЯ, от ',
                          '#hoofdstuk("", [О храмех святаго или святыя], label: "p61")\n\n'
                          '#tussenkop(num: "I")[От ')
    tekst = re.sub(r'(?<!\\)\](?=[(\[.])', r']\\', tekst)
    return tekst

def romeins(n):
    uit = ''
    for w, l in ((1000, 'M'), (900, 'CM'), (500, 'D'), (400, 'CD'), (100, 'C'), (90, 'XC'), (50, 'L'), (40, 'XL'),
                 (10, 'X'), (9, 'IX'), (5, 'V'), (4, 'IV'), (1, 'I')):
        while n >= w: uit += l; n -= w
    return uit

# ------------------------------------------------------------------ aanvullingen uit de kerkslavische tekst

def los_patroon(zin):
    """Regex voor een zinsdeel in de gegenereerde Typst-tekst: opmaak (#r[, #ini[, ]) en leestekens
    tussen de woorden toegestaan, ook ná de eerste letter (#ini[Н]а)."""
    tussen = r'(?:[\s,.:;!?-]|#(?:r|ini|emph)\[|\])+'
    wn = re.findall(r'\w+', zin)
    eerste = r'(?:#(?:r|ini)\[)?' + re.escape(wn[0][0]) + r'\]?' + re.escape(wn[0][1:])
    return re.compile(tussen.join([eerste] + [re.escape(w) for w in wn[1:]]), re.I)

def aanvullen(naam, tekst):
    from aanvullingen import AANVULLINGEN, KOPPEN, woordenboek, burgerlijk
    wb = None
    for pag, kop, zin, van, tot in KOPPEN:
        if pag != naam: continue
        if wb is None: wb = woordenboek(PAGINAS, sys.modules[__name__])
        ksl = re.sub(r'\s+', ' ', ''.join(open(os.path.join(KSL, f), encoding='utf-8').read() for f in ksl_bestanden(naam)))
        i = ksl.find(van); j = ksl.find(tot, i + 1)
        assert i >= 0 and j > i, (naam, van)
        titel = burgerlijk(ksl[i:j], wb).rstrip(':').strip()
        m = re.search(r'#tussenkop\[' + re.escape(kop) + r' (' + re.escape(zin) + r'.*?)\]\n', tekst)
        assert m, (naam, kop)
        tekst = tekst[:m.start()] + f'#tussenkop[{kop} #aanvulling[{titel}]]\n\n{m.group(1)}.\n' + tekst[m.end():]
    for pag, na, voor, van, tot, ctx in AANVULLINGEN:
        if pag != naam: continue
        if wb is None: wb = woordenboek(PAGINAS, sys.modules[__name__])
        ksl = ''.join(open(os.path.join(KSL, f), encoding='utf-8').read() for f in ksl_bestanden(naam))
        ksl = re.sub(r'\s+', ' ', ksl)
        i = ksl.find(van, ksl.find(ctx) if ctx else 0); j = ksl.find(tot, i + 1)
        assert i >= 0 and j > i, (naam, van)
        stuk = burgerlijk(ksl[i:j], wb)
        m0 = los_patroon(na).search(tekst)
        assert m0, (naam, na)
        m = los_patroon(voor).search(tekst, m0.end())
        assert m, (naam, voor)
        k = m.start()
        volgt = tekst[k:]
        # een grote initiaal van de volgende tekst komt nu midden in de alinea: gewone rode letter
        volgt = re.sub(r'^#ini\[', '#r[', volgt)
        # staat het invoegpunt binnen een rode spanne, dan die eromheen sluiten en weer openen
        stapel = []
        for t in re.findall(r'#\w+\[|\\.|\[|\]', tekst[tekst.rfind('\n\n', 0, k) + 1:k]):
            if t.startswith('\\'): continue
            if t == ']': stapel and stapel.pop()
            else: stapel.append(t)
        if '#r[' in stapel:
            tekst = tekst[:k] + '] #aanvulling[' + stuk + '] #r[' + volgt
        else:
            tekst = tekst[:k] + '#aanvulling[' + stuk + '] ' + volgt
    return tekst

def ophalen():
    for p in PAGINAS:
        req = urllib.request.Request(BRON + p, headers={'User-Agent': 'Mozilla/5.0'})
        open(os.path.join(HIER, 'bron', p + '.html'), 'wb').write(urllib.request.urlopen(req).read())

if __name__ == '__main__':
    if '--ophalen' in sys.argv: ophalen()
    os.makedirs(os.path.join(HIER, 'tekst'), exist_ok=True)
    for p in PAGINAS:
        open(os.path.join(HIER, 'tekst', f'{int(p):02d}.typ'), 'w', encoding='utf-8').write(
            f'// Gegenereerd door bouw.py uit bron/{p}.html -- niet met de hand bewerken.\n'
            '#import "../stijl.typ": *\n\n' + zet_om(p))
    open(os.path.join(HIER, 'tekst', 'alles.typ'), 'w', encoding='utf-8').write(
        '// Gegenereerd door bouw.py.\n' + ''.join(f'#include "{int(p):02d}.typ"\n' for p in PAGINAS))
    print('klaar')
