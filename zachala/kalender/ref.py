"""Leest de opgeslagen pagina's van haal.sh: lezingen per dag uit oca.org en holytrinityorthodox.com."""
import html, os, re

HIER = os.path.dirname(os.path.abspath(__file__))
BOEK = {'Matthew': 'Mt', 'Mark': 'Mc', 'Luke': 'Lc', 'John': 'Joh', 'Acts': 'Hand', 'Romans': 'Rom',
        '1 Corinthians': '1 Kor', '2 Corinthians': '2 Kor', 'Galatians': 'Gal', 'Gal': 'Gal', 'Ephesians': 'Ef',
        'Philippians': 'Fil', 'Colossians': 'Kol', '1 Thessalonians': '1 Tess', '2 Thessalonians': '2 Tess',
        '1 Timothy': '1 Tim', '2 Timothy': '2 Tim', 'Titus': 'Tit', 'Philemon': 'Filem', 'Hebrews': 'Hebr',
        'James': 'Jak', '1 Peter': '1 Petr', '2 Peter': '2 Petr', '1 John': '1 Joh', '2 John': '2 Joh',
        '3 John': '3 Joh', 'Jude': 'Jud'}
EVANGELIE = {'Mt', 'Mc', 'Lc', 'Joh'}

def verwijzing(t):
    """'1 Timothy 2:1-7' -> ('1 Tim', '2:1-7'), of None (Oude Testament, samengestelde lezing)."""
    m = re.match(r'((?:[1-3] )?[A-Z][a-z]+) (\d.*)$', t.strip())
    if not m or m.group(1) not in BOEK: return None
    return BOEK[m.group(1)], m.group(2).strip()

def begin(v):
    """Eerste hoofdstuk en vers van een verwijzing, om uitgaven te kunnen vergelijken."""
    m = re.match(r'(\d+)[:.](\d+)', v)
    return (int(m.group(1)), int(m.group(2))) if m else (1, int(re.match(r'\d+', v).group()))

def oca(datum):
    f = os.path.join(HIER, 'cache/oca', f'{datum}.html')
    if not os.path.exists(f): return None
    t = open(f, encoding='utf-8', errors='replace').read()
    return [(html.unescape(x), '') for x in re.findall(r'<a href="/readings/daily/\d+/\d+/\d+/\d+">(.*?)</a>', t)]

def hto(datum):
    f = os.path.join(HIER, 'cache/hto', f'{datum}.html')
    if not os.path.exists(f): return None
    t = open(f, encoding='cp1252', errors='replace').read()
    return [(re.sub(r'\s+', ' ', html.unescape(re.sub('<[^>]+>', '', a))).strip(),
             re.sub(r'\s+', ' ', html.unescape(re.sub('<[^>]+>', '', b))).strip())
            for a, b in re.findall(r'href="[^"]*/reading2?/[^"]*">(.*?)</a>(.*?)<br>', t, re.S)]
