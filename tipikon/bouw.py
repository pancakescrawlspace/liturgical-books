#!/usr/bin/env python3
"""Zet de kerkslavische tekst van het Typikon (Ponomar, cu-md-sandbox/Tipikon) om in Typst.

Bron:   bron/*.md en bron/manifest.xml, uit https://github.com/slavonic/cu-md-sandbox/tree/master/Tipikon
        (OCR van orthlib.ru naar een Synodale druk van het begin van de 20e eeuw, omgezet in Unicode
        door Ponomar; `python3 bouw.py --ophalen` haalt de bestanden opnieuw op).
Uitvoer: tekst/NN.typ per hoofdstuk en tekst/inhoud.typ (de inhoudsopgave).

Opmaak van de bron (kerkslavische Markdown, zie github.com/slavonic/cumd):
  =tekst=      rood                    ~Woord     eerste letter rood
  +tekst+      gespatieerd             <<l: n>>   bladzijde- en folio-aanwijzing van de druk
  [[tekst]]    voetnoot ([[комм.]] is een redactionele aanwijzing en vervalt)
  [зрѝ]        kanttekening «зри»      [глⷡ҇а N]   begin van een hoofdstuk
  ### kop      tussenkop
"""
import os, re, sys, unicodedata, urllib.request

HIER = os.path.dirname(os.path.abspath(__file__))
BRON = 'https://raw.githubusercontent.com/slavonic/cu-md-sandbox/HEAD/Tipikon/'

# Volgorde van de druk: hfdst. 1–47, het Menaion (hfdst. 48) van september tot augustus,
# hfdst. 49–60, en de hoofdstukken over de tempelfeesten.
VOLGORDE = ([f'{n:02d}' for n in range(1, 48)]
            + [f'48_{m:02d}' for m in (9, 10, 11, 12, 1, 2, 3, 4, 5, 6, 7, 8)]
            + [f'{n:02d}' for n in range(49, 61)] + ['temple'])

def lees_manifest():
    m = open(os.path.join(HIER, 'bron', 'manifest.xml'), encoding='utf-8').read()
    return dict(re.findall(r'<chapter file="([^"]+)" name="([^"]*)"', m))

# ------------------------------------------------------------------ tekst naar Typst

def esc(s):
    """Typst-markup neutraliseren (de kerkslavische tekst bevat o.a. [ ] en soms *)."""
    s = re.sub(r'([\\#\[\]*_$<>@`/=+~-])', r'\\\1', s)
    return s

def inline(t):
    """Eén alinea uit de bron naar Typst-markup."""
    uit = []
    i = 0
    patroon = re.compile(
        r'<<([^:>]+?)(?::\s*(\d+))?>>'       # 1,2 bladzijde-aanwijzing
        r'|\[\[([^\]]*)\]\]'                  # 3 voetnoot
        r'|\[зрѝ\]'                           # kanttekening
        r'|=([^=]+)='                         # 4 rood
        r'|\+([^+]+)\+'                       # 5 gespatieerd
        r'|~(\S\W*)'                          # 6 eerste letter rood (letter + combinerende tekens)
    )
    for m in patroon.finditer(t):
        uit.append(esc(t[i:m.start()]))
        i = m.end()
        if m.group(1) is not None:
            uit.append(f'#folio("{m.group(1).strip()}")')
        elif m.group(3) is not None:
            if m.group(3).strip() != 'комм.':
                uit.append('#footnote[' + inline(m.group(3).strip('꙾ ')) + ']')
        elif m.group(0) == '[зрѝ]':
            uit.append('#zri')
        elif m.group(4) is not None:
            uit.append('#r[' + inline(m.group(4)) + ']')
        elif m.group(5) is not None:
            uit.append('#raz[' + inline(m.group(5)) + ']')
        elif m.group(6) is not None:
            uit.append('#r[' + esc(m.group(6)) + ']')
    uit.append(esc(t[i:]))
    s = ''.join(uit)
    # '(', '[' of '.' direct na een functieaanroep zou als argument of veldtoegang gelezen worden
    s = re.sub(r'(?<!\\)\](?=[(\[.])', r']\\', s)
    s = re.sub(r'(#zri|#folio\("[^"]*"\))(?=[(\[.\w])', r'\1 ', s)
    return re.sub(r'\s+', ' ', s).strip()

def kaal(t):
    """Tekst zonder opmaak, accenten en tekens, voor vergelijkingen."""
    t = re.sub(r'<<[^>]*>>|\[\[[^\]]*\]\]|\[зрѝ\]|[=+~]', '', t)
    t = ''.join(c for c in unicodedata.normalize('NFD', t) if not unicodedata.combining(c))
    return re.sub(r'[^\w]+', ' ', t.lower()).strip()

def initiaal(markup):
    """Eerste letter van een gewone alinea groot en rood, zoals in de druk."""
    m = re.match(r'((?:#folio\("[^"]*"\)\s*|#zri\s*)*)(\w[̀-ͯ҃-҉ⷠ-ⷿ꙯-ꙿ]*)', markup)
    if m and m.group(2)[0].isupper():
        return m.group(1) + '#ini[' + m.group(2) + ']' + markup[m.end():]
    return markup

# ------------------------------------------------------------------ per hoofdstuk

def alineas(tekst):
    tekst = tekst.replace('==', '')          # lege rode spanne (tikfout in de bron, hfdst. «о храмех»)
    return [re.sub(r'\s*\n\s*', ' ', a).strip() for a in re.split(r'\n\s*\n', tekst) if a.strip()]

GL = re.compile(r'^(=?)\[глⷡ҇а ([^\]]+)\]\s*(.*)$', re.S)

def zet_hoofdstuk(naam, titel_manifest, inhoud):
    tekst = open(os.path.join(HIER, 'bron', naam + '.md'), encoding='utf-8').read()
    uit = []
    tempel = naam == 'temple'
    eerste = True
    rood_open = False            # rood dat over een alinea-einde doorloopt
    na_kop = False               # de eerste alinea na een kop springt in, zoals in de druk; de andere niet
    for a in alineas(tekst):
        if rood_open:
            a = '=' + a
        n_is = len(re.findall(r'(?<!<)=(?!>)', a))
        rood_open = n_is % 2 == 1
        if rood_open:
            a = a + '='
        kop3 = a.startswith('###')
        if kop3:
            a = a.lstrip('#').strip()
        m = GL.match(a)
        if m:
            kop_rood, num, rest = m.groups()
            num = num.strip()
            label = f'gl-{"t" if tempel else ""}{naam}' if eerste else ''
            if kop_rood and '=' in rest:
                # rood kopje («=[глⷡ҇а N] titel=») gevolgd door gewone tekst in dezelfde alinea
                titel, body = rest.split('=', 1)
                body = body.strip()
            else:
                # Is de rest een titel (begin van de manifesttitel) of al lopende tekst?
                titel, body = rest, ''
                if len(kaal(rest)) > 260 and not kaal(rest).startswith(kaal(titel_manifest)[:25]):
                    titel, body = '', rest
            uit.append(f'#hoofdstuk("{num}", [{inline(titel)}], label: "{label}", tempel: {str(tempel).lower()})\n')
            if eerste and not tempel:
                inhoud.append((naam, num, titel_manifest, label))
            if eerste and tempel:
                inhoud.append(('temple', '', 'Ѡ҆ хра́мѣхъ', label))
            eerste = False
            if body:
                uit.append(initiaal(inline(body)) + '\n')
            else:
                na_kop = True
            continue
        if naam == '01' and eerste:
            # titel van het boek boven hoofdstuk 1
            uit.append(f'#boektitel[{inline(a)}]\n')
            continue
        if kop3:
            uit.append(f'#tussenkop[{inline(a)}]\n')
            na_kop = True
            continue
        kaa = kaal(a)
        if naam.startswith('48_') and kaa.startswith('мѣсѧцъ'):
            maand = re.sub(r'^\W*Мѣ́сѧцъ\s*', '', re.sub(r'<<[^>]*>>', '', a)).strip(' ,.:')
            uit.append(f'#maand("{maand}")[{inline(a)}]\n')
            inhoud.append((naam, '', re.split(r'[,.]|\s+и҆мѣ́ѧй', re.sub(r'<<[^>]*>>', '', a).strip())[0], f'mc-{naam}'))
            uit[-1] = uit[-1].replace('#maand(', f'#maand(label: "mc-{naam}", ', 1)
            na_kop = True
            continue
        if re.fullmatch(r'(<<[^>]*>>\s*)+', a):
            uit.append(''.join(f'#folio("{x.strip()}")' for x in re.findall(r'<<([^:>]+)', a)) + '\n')
            continue
        if re.fullmatch(r'=.*=', a) and a.count('=') == 2:
            uit.append(f'#rubriek[{inline(a[1:-1])}]\n')
            continue
        uit.append(initiaal(inline(a)) + '\n')
        na_kop = False
    # titel die met een komma eindigt en in een korte volgende alinea doorloopt (bv. hfdst. 2:
    # «Чи́нъ вели́кїѧ вече́рни, / сі́есть бдѣ́нїѧ…»): de voortzetting hoort bij de titel, zoals in de druk
    for i in range(len(uit) - 1):
        m = re.match(r'(#hoofdstuk\("[^"]*", \[.*),\](, label: .*)$', uit[i].rstrip('\n'), re.S)
        if m and not uit[i + 1].startswith('#') and len(uit[i + 1]) < 200:
            uit[i] = m.group(1) + ', #linebreak() #text(size: 0.85em)[' + uit[i + 1].strip() + ']]' + m.group(2) + '\n'
            uit[i + 1] = ''
    return '\n'.join(x for x in uit if x)

def ophalen():
    def haal(u):
        return urllib.request.urlopen(urllib.request.Request(u, headers={'User-Agent': 'Mozilla/5.0'})).read()
    os.makedirs(os.path.join(HIER, 'bron'), exist_ok=True)
    open(os.path.join(HIER, 'bron', 'manifest.xml'), 'wb').write(haal(BRON + 'manifest.xml'))
    for n in VOLGORDE:
        open(os.path.join(HIER, 'bron', n + '.md'), 'wb').write(haal(BRON + 'chapters/' + n + '.md'))

if __name__ == '__main__':
    if '--ophalen' in sys.argv: ophalen()
    manifest = lees_manifest()
    os.makedirs(os.path.join(HIER, 'tekst'), exist_ok=True)
    inhoud = []
    for n in VOLGORDE:
        titel = manifest.get(n, '')
        if n == '48_09':   # het Menaion (hfdst. 48) begint in september; titel uit het manifest van 48_01
            titel = manifest.get('48_01', '').split(' - ')[0].strip()
        typ = zet_hoofdstuk(n, titel, inhoud)
        open(os.path.join(HIER, 'tekst', n + '.typ'), 'w', encoding='utf-8').write(
            f'// Gegenereerd door bouw.py uit bron/{n}.md -- niet met de hand bewerken.\n'
            '#import "../stijl.typ": *\n\n' + typ)
    with open(os.path.join(HIER, 'tekst', 'alles.typ'), 'w', encoding='utf-8') as f:
        f.write('// Gegenereerd door bouw.py.\n' + ''.join(f'#include "{n}.typ"\n' for n in VOLGORDE))
    with open(os.path.join(HIER, 'tekst', 'inhoud.typ'), 'w', encoding='utf-8') as f:
        f.write('// Gegenereerd door bouw.py.\n#import "../stijl.typ": *\n\n')
        for naam, num, titel, label in inhoud:
            if naam.startswith('48_') and not num:
                f.write(f'#inhoudsregel("", [{inline(titel)}], "{label}", sub: true)\n')
            else:
                f.write(f'#inhoudsregel("{num}", [{inline(titel)}], "{label}")\n')
    print(len(inhoud), 'regels in de inhoud')
