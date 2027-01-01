#!/usr/bin/env python3
"""Berekent de Apostel- en Evangelielezingen van de Liturgie voor iedere dag van een burgerlijk jaar,
voor twee tradities naast elkaar:

  OCA   -- vaste feesten volgens de nieuwe kalender (Orthodox Church in America);
  Hiob  -- vaste feesten volgens de oude kalender (klooster van de H. Hiob van Potsjajev, München).

Gebruik:  python3 kalender/bouw.py 2027        -> 2027.csv, 2027.md, 2027.typ en controle-2027.txt
          typst compile kalender/2027.typ      -> 2027.pdf, de compacte kalender (kalender.typ)

Invoer: ../skazanie/lezingen.csv (beweeglijke cyclus), ../sobornik/*.csv (vaste kalender) en, alleen voor
de controle, de pagina's die haal.sh in cache/ heeft gezet. De regels en hun herkomst staan in README.md;
de paragraafnummers in de commentaren hieronder verwijzen daarnaar.
"""
import collections, csv, datetime as dt, os, sys

HIER = os.path.dirname(os.path.abspath(__file__))
TOP = os.path.dirname(HIER)
sys.path.insert(0, HIER)
import ref

TRADITIES = ('OCA', 'Hiob')
DAG = dt.timedelta(1)
WEEKDAG = ['', 'ma', 'di', 'wo', 'do', 'vr', 'za', 'zo']
MND = ['', 'jan', 'feb', 'mrt', 'apr', 'mei', 'jun', 'jul', 'aug', 'sep', 'okt', 'nov', 'dec']
MAAND = ['', 'Januari', 'Februari', 'Maart', 'April', 'Mei', 'Juni', 'Juli', 'Augustus', 'September', 'Oktober',
         'November', 'December']

# ---------------------------------------------------------------- kalenders

def juliaans(j, m, d):
    """Burgerlijke (gregoriaanse) datum van een juliaanse datum."""
    a = (14 - m) // 12; y = j + 4800 - a; mm = m + 12 * a - 3
    return dt.date.fromordinal(d + (153 * mm + 2) // 5 + 365 * y + y // 4 - 32083 - 1721425)

def naar_juliaans(x):
    """(jaar, maand, dag) oude stijl van een burgerlijke datum."""
    c = x.toordinal() + 1721425 + 32082; d = (4 * c + 3) // 1461; e = c - 1461 * d // 4; m = (5 * e + 2) // 153
    return d - 4800 + m // 10, m + 3 - 12 * (m // 10), e - (153 * m + 2) // 5 + 1

def pasen(j):
    """Orthodox Pasen; in beide tradities dezelfde burgerlijke dag."""
    d = (19 * (j % 19) + 15) % 30; e = (2 * (j % 4) + 4 * (j % 7) - d + 34) % 7
    return juliaans(j, (d + e + 114) // 31, (d + e + 114) % 31 + 1)

def vast(trad, j, m, d):
    """Burgerlijke datum van een vaste kerkelijke datum."""
    return dt.date(j, m, d) if trad == 'OCA' else juliaans(j, m, d)

def kerkdatum(trad, x):
    return (x.year, x.month, x.day) if trad == 'OCA' else naar_juliaans(x)

def zondag_na(x):
    return x + DAG * (7 - x.isoweekday() % 7)

def zondag_voor(x):
    return x - DAG * (x.isoweekday() % 7 or 7)

# ---------------------------------------------------------------- invoer

def laad(pad):
    with open(os.path.join(TOP, pad), encoding='utf-8') as f: return list(csv.DictReader(f))

REEKS = collections.defaultdict(list)        # (soort, b) -> lezingen van de beweeglijke cyclus
for r in laad('skazanie/lezingen.csv'):
    if r['dienst'] == 'liturgie': REEKS[r['soort'], int(r['b'])].append(r)
NAAM_B = {int(r['b']): r['nl'] for r in laad('skazanie/namen.csv')}
VAST = collections.defaultdict(list)         # id -> lezingen van de Liturgie
OVERIGE_DIENSTEN = collections.defaultdict(list)  # id -> metten, uren, waterwijding (alleen voor de controle)
for r in laad('sobornik/lezingen.csv'):
    if r['nr']: (VAST if r['dienst'] == 'liturgie' else OVERIGE_DIENSTEN)[r['id']].append(r)
for rs in VAST.values(): rs.sort(key=lambda r: r['soort'])   # Apostel vóór Evangelie
NAAM_V = {r['id']: r['nl'] for r in laad('sobornik/namen.csv')}
VAST_OP_DAG = collections.defaultdict(list)  # (maand, dag) -> id's
for r in laad('sobornik/dagen.csv'):
    if r['soort'] == 'maand': VAST_OP_DAG[int(r['maand']), int(r['dag'])].append(r['id'])

def dagnr(week, weekdag):
    """Dagnummer b in skazanie/ (0 = Pasen) van een dag in de zoveelste week na Pinksteren."""
    return 49 + 7 * (week - 1) + weekdag

# ---------------------------------------------------------------- het jaar van één traditie

class Seizoen:
    """Van Pasen tot de volgende Pasen, in één traditie."""

    def __init__(self, trad, j):
        self.trad, self.j = trad, j
        self.pasen, self.volgende = pasen(j), pasen(j + 1)
        self.tollenaar = self.volgende - 70 * DAG
        self.M = self.week(self.tollenaar)                       # § 4
        self.kruis = vast(trad, j, 9, 14)
        self.zondag_kruis = zondag_na(self.kruis)
        self.N = self.week(self.zondag_kruis)                    # § 3
        self.sprong = 17 - self.N
        self.terug = self.M - 33
        kerst, theo = vast(trad, j, 12, 25), vast(trad, j + 1, 1, 6)
        self.theo, self.zondag_theo = theo, zondag_na(theo)
        self.bijzonder = self._bijzondere_dagen(kerst, theo)
        self.voorvaderen = next(x for x, ids in self.bijzonder.items() if '12-z1' in ids)
        self.winterzondagen = self._winterzondagen()

    def week(self, x):
        return ((x - self.pasen).days - 50) // 7 + 1

    def _bijzondere_dagen(self, kerst, theo):                    # § 5
        b = collections.defaultdict(list)
        def zet(x, i): b[x].append(i)
        zo = zondag_voor(self.kruis); zet(zo, '09-z2')
        za = self.kruis - DAG
        while za.isoweekday() != 6: za -= DAG
        zet(za, '09-z1')
        za = self.kruis + DAG
        while za.isoweekday() != 6: za += DAG
        zet(za, '09-z3'); zet(self.zondag_kruis, '09-z4')
        zet(zondag_na(vast(self.trad, self.j, 10, 10)), '10-z1')
        zet(zondag_na(vast(self.trad, self.j, 7, 12)), '07-z1')
        zo = zondag_voor(kerst); zet(zo, '12-z3'); zet(zo - 7 * DAG, '12-z1')
        za = kerst - DAG
        while za.isoweekday() != 6: za -= DAG
        zet(za, '12-z2')
        for x0, x1, z_za, z_zo in ((kerst, theo, '12-z4', '12-z5'),):
            x = x0 + DAG
            gezien = set()
            while x < x1:
                wd = x.isoweekday()
                if wd in (6, 7) and wd not in gezien: zet(x, z_za if wd == 6 else z_zo); gezien.add(wd)
                x += DAG
        x = theo - DAG; gezien = set()
        while x > kerst and len(gezien) < 2:
            wd = x.isoweekday()
            if wd in (6, 7) and wd not in gezien:
                if not b.get(x): zet(x, '01-z1' if wd == 6 else '01-z2')
                gezien.add(wd)
            x -= DAG
        za = theo + DAG
        while za.isoweekday() != 6: za += DAG
        zet(za, '01-z3'); zet(self.zondag_theo, '01-z4')
        return b

    def _winterzondagen(self):                                   # § 4.1
        """OCA: Evangelie op de zondagen na de zondag na Theofanie, tot die van de tollenaar: eerst de zondagen die
        in december en januari niet gelezen zijn, dan zo nodig de laatste van Matteüs, en als laatste Zacheüs (32)."""
        zo = []; x = self.zondag_theo + 7 * DAG
        while x < self.tollenaar: zo.append(x); x += 7 * DAG
        if not zo: return {}
        gelezen = set(); x = self.voorvaderen - 7 * DAG
        while x > self.zondag_kruis: gelezen.add(self.herfstzondag(x)); x -= 7 * DAG
        over = [k for k in (29, 30, 31) if k not in gelezen]
        n = len(zo) - 1 - len(over)
        vulling = over + list(range(18 - n, 18)) if n > 0 else over[len(over) - (len(zo) - 1):]
        return dict(zip(zo, vulling + [32]))

    def herfstzondag(self, x):                                   # § 3
        """Evangelie op de zondagen na die na de Kruisverheffing. 28 is voor de zondag van de voorvaderen; de zondag
        daarvóór is 29, en als er tussen 27 en de voorvaderen twee zondagen zijn, is de eerste 30."""
        k = self.week(x) + self.sprong
        if k < 28: return k
        if x < self.voorvaderen: return 29 if self.voorvaderen - x == 7 * DAG else 30
        return min(k, 32)                                        # tot en met Theofanie vervalt deze lezing

    def boekweek(self, soort, x):
        """Week van het boek waaruit op x gelezen wordt (na Pinksteren, vóór de tollenaar)."""
        w, zondag = self.week(x), x.isoweekday() == 7
        if soort == 'E' and x <= self.zondag_kruis:              # Matteüs en Marcus, § 3
            return w if w <= 17 else 11
        k = w if soort == 'A' else self.herfstzondag(x) if zondag else w + self.sprong
        if self.trad == 'OCA':                                   # § 4.1
            if soort == 'E' and zondag: return self.winterzondagen.get(x, k)
            if soort == 'A': terug = w > (31 if zondag else 32)
            else: terug = x >= self.theo - DAG * (self.theo.isoweekday() - 1)
            return w - self.terug if terug else k
        maandag = self.theo + DAG * (-(self.theo.isoweekday() - 1) % 7)   # eerste maandag vanaf Theofanie, § 4.2
        if x < maandag: return min(k, 33)
        n = self.M - self.week(maandag) + 1                      # nog te vullen weken
        return ([30, 31, 17, 32, 33] if n == 5 else list(range(34 - n, 34)))[w - self.week(maandag)]

    def dag(self, x):
        """(soort -> dagnummer b), bijzondere id's, vaste id's."""
        b = (x - self.pasen).days
        if x >= self.tollenaar: b = (x - self.volgende).days + 350; nrs = {'A': b, 'E': b}
        elif b <= 49: nrs = {'A': b, 'E': b}
        else: nrs = {s: dagnr(self.boekweek(s, x), x.isoweekday()) for s in 'AE'}
        _, m, d = kerkdatum(self.trad, x)
        return nrs, self.bijzonder.get(x, []), VAST_OP_DAG.get((m, d), [])

_sz = {}
def seizoen(trad, x):
    j = x.year if x >= pasen(x.year) else x.year - 1
    if (trad, j) not in _sz: _sz[trad, j] = Seizoen(trad, j)
    return _sz[trad, j]

# ---------------------------------------------------------------- lezingen van een dag

# Zondagen rond Kerstmis en Theofanie met een eigen lezing in plaats van de doorlopende (§ 5).
VERVANGT = {'12-z1', '12-z3', '12-z5', '01-z2', '01-z4'}
# Feesten waarop in beide gepubliceerde kalenders alleen de lezingen van het feest staan (§ 5).
ALLEEN_FEEST = {'12-25', '01-06'}

# Lezingen die het Соборник alleen onder een voorwaarde geeft.
WEEKEINDE = lambda x, sz: x.isoweekday() >= 6
VOORWAARDE = {
    'Аще навечерие в субботу, или в неделю': WEEKEINDE,          # 24 december
    'Аще прилучится суббота или неделя': WEEKEINDE,              # 24 december
    'Аще ли несть пост': WEEKEINDE,                              # 5 januari: geen vastendag
    'Аще ли прилучится внутрь 50-цы': lambda x, sz: (x - sz.pasen).days <= 49,  # 21 mei
}

Lezing = collections.namedtuple('Lezing', 'herkomst id naam soort rol boek nr verzen boekweek vervalt')

def lezingen(trad, x):
    sz = seizoen(trad, x); nrs, bijz, vast_ = sz.dag(x)
    vervalt = bool(VERVANGT & set(bijz) or ALLEEN_FEEST & set(vast_))
    uit = []
    for s in 'AE':
        for r in REEKS.get((s, nrs[s]), []):
            bw = (nrs[s] - 50) // 7 + 1 if nrs[s] > 49 and nrs[s] < 302 else ''
            uit.append(Lezing('doorlopend', str(nrs[s]), NAAM_B.get(nrs[s], ''), s, r['rol'], r['boek'], r['nr'],
                              r['verzen'], bw, vervalt))
    for herkomst, ids in (('bijzonder', bijz), ('vast', vast_)):
        for i in ids:
            for r in VAST[i]:
                if r['voorwaarde'] and not VOORWAARDE[r['voorwaarde']](x, sz): continue
                uit.append(Lezing(herkomst, i, NAAM_V[i], r['soort'], r['rol'], r['boek'], r['nr'],
                                  r['verzen'], '', False))
    return uit

# ---------------------------------------------------------------- uitvoer

def kop(x):
    _, m, d = naar_juliaans(x)
    return f'{WEEKDAG[x.isoweekday()]} {x.day} {MND[x.month]}', f'{d} {MND[m]}'

def dagnaam(x):
    """Plaats in de beweeglijke cyclus; in beide tradities gelijk."""
    sz = seizoen('OCA', x); b = (x - sz.pasen).days
    if x >= sz.tollenaar:
        b2 = (x - sz.volgende).days + 350
        if b2 in NAAM_B: return NAAM_B[b2]
        return f'voorvasten, week {(b2 - 281) // 7 + 1}' if b2 < 295 else 'kaasweek' if b2 < 302 else \
               f'Vasten, week {(b2 - 302) // 7 + 1}'
    if b <= 49: return NAAM_B.get(b, f'week {b // 7 + 1} van Pasen')
    w = sz.week(x)
    return f'zondag {w} na Pinksteren' if x.isoweekday() == 7 else f'week {w}'

ROL = {'за упокой': 'overledenen', 'мертвым': 'overledenen', 'отцев': 'vaders', 'преподобным': 'monastieke heiligen'}
def rol(r):
    """Opschrift bij een tweede lezing in de beweeglijke cyclus (Kerkslavisch) in het Nederlands."""
    r = r.lower()
    return ROL.get(r) or ('Moeder Gods' if r.startswith('богород') else 'heilige' if r.startswith(('свят', 'препод')) else r)

def tekst(l):
    return f'{l.boek} {l.verzen}' + (f' ({l.nr})' if l.nr else '')

def schrijf_csv(jaar, dagen):
    with open(os.path.join(HIER, f'{jaar}.csv'), 'w', newline='', encoding='utf-8') as f:
        w = csv.writer(f)
        w.writerow(['datum', 'oude_stijl', 'weekdag', 'traditie', 'dag', *Lezing._fields[:-1]])
        for x in dagen:
            _, m, d = naar_juliaans(x)
            for t in TRADITIES:
                for l in lezingen(t, x):
                    if not l.vervalt: w.writerow([x, f'{m:02}-{d:02}', WEEKDAG[x.isoweekday()], t, dagnaam(x), *l[:-1]])

def schrijf_md(jaar, dagen):
    def reeks(ls, s):
        ls = [l for l in ls if l.herkomst == 'doorlopend' and l.soort == s]
        if not ls: return '–'
        if ls[0].vervalt: return '→ feest'
        return '; '.join(tekst(l) + (f' ‹{rol(l.rol)}›' if l.rol else '') for l in ls)
    def feest(ls):
        per = collections.OrderedDict()
        for l in ls:
            if l.herkomst != 'doorlopend': per.setdefault((l.herkomst, l.naam), []).append(l)
        return '<br>'.join((f'**{n}**' if h == 'bijzonder' else n) + ': ' + '; '.join(tekst(l) for l in v)
                           for (h, n), v in per.items())
    uit = [f'# Lezingen {jaar}', '',
           'Gemaakt door `bouw.py`; niet met de hand wijzigen. Uitleg en regels: [README.md](README.md).', '',
           '- Datum: burgerlijk, met daaronder de oude stijl. Tussen haakjes het zatsjalonummer.',
           '- Eén lezing in de kolom Apostel of Evangelie: OCA en St. Hiob lezen hetzelfde. Anders staan beide er, met naam.',
           '- «→ feest»: er is geen doorlopende lezing; alleen die van het feest of de bijzondere zondag.',
           '- Vet in de laatste twee kolommen: bijzondere zaterdagen en zondagen; de rest is de vaste kalender.', '']
    maand = None
    for x in dagen:
        if x.month != maand:
            maand = x.month
            uit += ['', f'## {MAAND[maand]} {jaar}', '',
                    '| Datum | Dag | Apostel | Evangelie | Feesten OCA | Feesten St. Hiob |', '|---|---|---|---|---|---|']
        per = {t: lezingen(t, x) for t in TRADITIES}; cel = []
        for s in 'AE':
            a, b = (reeks(per[t], s) for t in TRADITIES)
            cel.append(a if a == b else f'OCA: {a}<br>Hiob: {b}')
        n, o = kop(x)
        uit.append(f'| {n}<br>{o} | {dagnaam(x)} | {cel[0]} | {cel[1]} | {feest(per["OCA"])} | {feest(per["Hiob"])} |')
    open(os.path.join(HIER, f'{jaar}.md'), 'w', encoding='utf-8').write('\n'.join(uit) + '\n')

def schrijf_typ(jaar):
    """Het document voor de PDF; opmaak in kalender.typ, korte namen in kort.csv (§ 10)."""
    with open(os.path.join(HIER, f'{jaar}.typ'), 'w', encoding='utf-8') as f:
        f.write(f'// Gemaakt door bouw.py.\n#import "kalender.typ": kalender\n#kalender({jaar})\n')

# ---------------------------------------------------------------- controle tegen gepubliceerde kalenders, § 7

def sleutel(v):
    return v[0], ref.begin(v[1])

def gepubliceerd(trad, x):
    ls = (ref.oca if trad == 'OCA' else ref.hto)(x)
    return None if ls is None else [sleutel(v) for v in (ref.verwijzing(t) for t, _ in ls) if v]

def staat_in(k, ks):
    """Zelfde boek en hoofdstuk, begin hoogstens twee verzen verschoven (uitgaven verschillen daarin)."""
    return any(k[0] == q[0] and k[1][0] == q[1][0] and abs(k[1][1] - q[1][1]) <= 2 for q in ks or ())

def controle(naam, dagen):
    """Vergelijkt de doorlopende lezingen. Een lezing die in de gepubliceerde kalender ontbreekt, is pas een
    afwijking als die kalender daar een ándere doorlopende lezing van dezelfde soort heeft."""
    omgekeerd = {(s, sleutel((r['boek'], r['verzen']))) for (s, b), rs in REEKS.items() for r in rs
                 if r['verzen'] and not r['rol'] and 49 < b < 302}
    tel = {t: collections.Counter() for t in TRADITIES}; regels = []
    for x in dagen:
        for t in TRADITIES:
            pub = gepubliceerd(t, x)
            if not pub: continue
            ls = lezingen(t, x); eigen = [sleutel((l.boek, l.verzen)) for l in ls if l.herkomst != 'doorlopend']
            _, bz, vs = seizoen(t, x).dag(x)
            eigen += [sleutel((r['boek'], r['verzen'])) for i in bz + vs for r in VAST[i] + OVERIGE_DIENSTEN[i]]
            for s in 'AE':
                d = [l for l in ls if l.herkomst == 'doorlopend' and l.soort == s and not l.rol]
                if not d: continue
                k = sleutel((d[0].boek, d[0].verzen))
                if staat_in(k, pub):
                    tel[t]['vervalt hier, maar staat er wel' if d[0].vervalt else 'gelijk'] += 1; continue
                if d[0].vervalt: tel[t]['vervalt, ook in de gepubliceerde kalender'] += 1; continue
                ander = [q for q in pub if (s, q) in omgekeerd and not staat_in(q, eigen)]
                buur = any(staat_in(k, gepubliceerd(t, x + i * DAG)) for i in (-2, -1, 1, 2))
                soort = 'verplaatst naar een dag ernaast' if buur else 'ANDERS' if ander else 'staat er niet (feest)'
                tel[t][soort] += 1
                feest = '; '.join(dict.fromkeys(l.naam[:60] for l in ls if l.herkomst != 'doorlopend'))
                regels.append(f'{x} {WEEKDAG[x.isoweekday()]} {t:4} {tekst(d[0])}: {soort}'
                              + (f' {ander}' if soort == 'ANDERS' else '') + (f' — {feest}' if feest else ''))
    kopr = [f'{t} tegen {"oca.org" if t == "OCA" else "holytrinityorthodox.com"}: '
            + (', '.join(f'{v}× {k}' for k, v in tel[t].most_common()) or 'geen pagina\'s in cache/') for t in TRADITIES]
    open(os.path.join(HIER, f'controle-{naam}.txt'), 'w', encoding='utf-8').write('\n'.join(kopr + [''] + regels) + '\n')
    print(*kopr, sep='\n')

def controle_hiob():
    """De lezingen die rechtstreeks uit de kalender van het klooster komen (hiob.csv); aan te vullen."""
    goed = fout = 0
    for r in laad('kalender/hiob.csv'):
        ls = [l for l in lezingen('Hiob', dt.date.fromisoformat(r['datum'])) if l.herkomst == 'doorlopend']
        for s in 'AE':
            if not r[f'{s}_boek']: continue
            k = sleutel((r[f'{s}_boek'], r[f'{s}_verzen']))
            if any(l.soort == s and staat_in(k, [sleutel((l.boek, l.verzen))]) for l in ls): goed += 1
            else: fout += 1; print(f"hiob.csv: {r['datum']} {r[f'{s}_boek']} {r[f'{s}_verzen']} ANDERS dan berekend")
    print(f'Hiob tegen de kalender van het klooster (hiob.csv): {goed}× gelijk, {fout}× anders')

def main():
    if len(sys.argv) != 2: sys.exit(__doc__)
    if sys.argv[1] == 'steekproef':                              # alle opgehaalde dagen, alle jaren
        ds = {f[:10] for m in ('oca', 'hto') for f in os.listdir(os.path.join(HIER, 'cache', m)) if f.endswith('.html')}
        return controle('steekproef', sorted(map(dt.date.fromisoformat, ds)))
    jaar = int(sys.argv[1]); x = dt.date(jaar, 1, 1); dagen = []
    while x.year == jaar: dagen.append(x); x += DAG
    schrijf_csv(jaar, dagen); schrijf_md(jaar, dagen); schrijf_typ(jaar); controle_hiob()
    if os.path.isdir(os.path.join(HIER, 'cache')): controle(str(jaar), dagen)

if __name__ == '__main__':
    main()
