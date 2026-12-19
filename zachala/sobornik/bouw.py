#!/usr/bin/env python3
"""Bouwt de gegevens voor sobornik.typ uit de twee «Соборник»-bijlagen.

Invoer:
  sobornik/evangelie.txt, sobornik/apostel.txt  -- de bijlage «Соборник двунадесятим месяцем» bij het
      liturgische Evangelie en de liturgische Apostel (Azboeka very), als platte tekst (zie haal.py);
  zachala.csv, apostol.csv  -- de zatsjala met verzen en het gebruik volgens de lijsten van Azboeka very;
  sobornik/namen.csv        -- de Nederlandse vertaling van de koppen (met de hand gemaakt);
  PONOMAR (optioneel)       -- pad naar een checkout van typiconman/ponomar, voor een onafhankelijke controle.

Uitvoer (in sobornik/):
  dagen.csv     -- één rij per gedachtenis: id, maand, dag, soort, kop uit het Evangelie en uit de Apostel;
  lezingen.csv  -- één rij per lezing (gedachtenis, dienst, rol, voorwaarde, Apostel/Evangelie, zatsjalo,
                   verzen, controles);
  controle.txt  -- verslag van de controles.

Een gedachtenis heeft als id maand-dag (09-14), met -2, -3 voor een tweede of derde gedachtenis op
dezelfde dag; de dagen die aan een weekdag gebonden zijn ([зри] in de bron) heten maand-z1, -z2, ...;
de algemene lezingen alg-01, alg-02, ...; de lezingen voor de overledenen upokoj.
"""
import csv, os, re, sys, collections
import xml.etree.ElementTree as ET

HIER = os.path.dirname(os.path.abspath(__file__))
TOP = os.path.dirname(HIER)
PONOMAR = sys.argv[1] if len(sys.argv) > 1 else None

MAANDEN = {'септемврий': 9, 'октоврий': 10, 'ноемврий': 11, 'декемврий': 12, 'ианнуарий': 1,
           'февруарий': 2, 'март': 3, 'априллий': 4, 'маий': 5, 'иуний': 6, 'иулий': 7, 'август': 8}
GEN = {9: 'сентября', 10: 'октября', 11: 'ноября', 12: 'декабря', 1: 'января', 2: 'февраля',
       3: 'марта', 4: 'апреля', 5: 'мая', 6: 'июня', 7: 'июля', 8: 'августа'}
WEEKDAG = {'понедельник': 'пн', 'вторник': 'вт', 'среду': 'ср', 'четверток': 'чт', 'пяток': 'пт', 'субботу': 'сб'}


def lees(pad):
    regels = open(pad, encoding='utf-8').read().split('\n')
    i = regels.index('')  # kop van het bestand overslaan
    return [r.strip() for r in regels[i + 1:] if r.strip()]


# ---------------------------------------------------------------- lezingen in één regel

EV_BOEK = {'Матфеа': 'Mt', 'Марка': 'Mc', 'Луки': 'Lc', 'Иоанна': 'Joh'}
AP_BOEK = [('Деяни', ['Hand']), ('римлян', ['Rom']), ('коринфян', ['1 Kor', '2 Kor']), ('галат', ['Gal']),
           ('ефесе', ['Ef']), ('филиппис', ['Fil']), ('колосса', ['Kol']), ('солунян', ['1 Tess', '2 Tess']),
           ('Тимофе', ['1 Tim', '2 Tim']), ('Титу', ['Tit']), ('евре', ['Hebr']), ('Филимон', ['Filem']),
           ('Иаковл', ['Jak']), ('Петров', ['1 Petr', '2 Petr']), ('Иоаннов', ['1 Joh', '2 Joh', '3 Joh']),
           ('Иудин', ['Jud'])]
DIENST_RE = re.compile(r'На утрени и (?:на )?литургии|На утрени|В навечерии на литургии|На литургии|'
                       r'На (\d)(?:-м)? часе|На освящени[еяи] воды', re.I)
ANKER = {
    'E': re.compile(r'зачало\s*(\d+)(?:\s*[–-]\s*(\d+))?(,?\s*от полу)?|(?<=или )(\d+)(?!\s*зачал)', re.I),
    'A': re.compile(r'Зачало\s*(\d+)()(,?\s*от полу)?|последи (302)-го зачала'),
}


def dienst_van(tekst, vorige):
    m = None
    for m in DIENST_RE.finditer(tekst):
        pass
    if not m:
        return vorige
    t = m.group(0).lower()
    if 'утрени и' in t:
        return 'metten+liturgie'
    if 'утрени' in t:
        return 'metten'
    if 'литургии' in t:
        return 'liturgie'
    if 'воды' in t:
        return 'waterwijding'
    return f'uur {m.group(1)}'


def rol_van(prefix, soort):
    t = DIENST_RE.sub(' ', prefix)
    t = re.sub(r'Аще[^:]*:', ' ', t)
    t = re.sub(r'Прокимен[^,]*,', ' ', t)
    if soort == 'E':
        t = re.sub(r'\b(Евангелие|от|или|Или)\b|\b(Матфеа|Марка|Луки|Иоанна)\b', ' ', t)
    else:
        t = re.sub(r'\b[Аа]постол\b|\bили\b|\b(в|к|ко|от)\s+\w+|\bсоборнаго\b|\bпослания\b|Иаковля|Иудина', ' ', t)
    t = re.sub(r'[.,:;]', ' ', t)
    t = re.sub(r'\s+', ' ', t).strip()
    t = re.sub(r'^[Ии] ', '', t).strip()
    for w, kort in WEEKDAG.items():
        if re.fullmatch(r'[Вв]о? ' + w, t):
            return kort
    return t[:1].lower() + t[1:] if t else ''


def lezingen_in(regel, soort, dienst, voorwaarde):
    """Zet een regel om in lezingen: dicts met dienst, rol, voorwaarde, alt, boek(en), nr, tot, polu, opm."""
    uit = []
    pos, boek = 0, None
    for m in ANKER[soort].finditer(regel):
        prefix = regel[pos:m.start()]
        pos = m.end()
        vw = voorwaarde
        c = re.search(r'Аще[^:,]*(?:,? или [^:,]*)?', prefix)
        if c:
            vw = c.group(0).strip()
            prefix = prefix[:c.start()] + prefix[c.end():]
        alt = 'или' if re.search(r'\b[Ии]ли\b', prefix) else ''
        dienst = dienst_van(prefix, dienst)
        if soort == 'E':
            b = re.findall(r'\b(Матфеа|Марка|Луки|Иоанна)\b', prefix)
            if b:
                boek = EV_BOEK[b[-1]]
            nr = int(m.group(1) or m.group(4))
            tot = int(m.group(2)) if m.group(2) else ''
            boeken = [boek]
            fr = ''
        else:
            boeken = None
            for stam, bs in AP_BOEK:
                if stam in prefix:
                    boeken = bs
            if m.group(4):  # «к Филимону, последи 302-го зачала»
                nr, fr, boeken = 302, 'В', ['Filem']
            else:
                nr, fr = int(m.group(1)), ''
            tot = ''
        uit.append(dict(dienst=dienst, rol=rol_van(prefix, soort), voorwaarde=vw, alt=alt, boeken=boeken,
                        nr=nr, tot=tot, fr=fr, polu='ja' if m.group(3) else '', opm=''))
    rest = regel[pos:]
    if uit and re.match(r'\s*,?\s*и дне\.?$', rest):
        uit[-1]['opm'] = 'и дне'
    elif uit and 'Аще ли несть пост, начинаем его от полу' in rest.replace('́', ''):
        uit.append(dict(uit[-1], voorwaarde='Аще ли несть пост', polu='ja', opm='начинаем его от полу'))
    elif not uit and re.search(r'(Евангелие|Апостол) дне', regel):
        uit.append(dict(dienst=dienst_van(regel, dienst), rol='', voorwaarde=voorwaarde, alt='', boeken=None,
                        nr='', tot='', fr='', polu='', opm='дне'))
    elif rest.strip(' .'):
        print(f'  rest niet verwerkt: «{rest.strip()}» in «{regel}»', file=sys.stderr)
    # «дне» als rol op zichzelf betekent: ook de lezing van de dag
    for x in uit:
        if x['rol'] in ('дне', 'дне и'):
            x['rol'], x['opm'] = '', 'и дне'
    return uit


# ---------------------------------------------------------------- de twee bijlagen

def is_lezing(l, soort):
    if soort == 'E':
        return bool(re.search(r'зачало', l, re.I)) or 'Евангелие дне' in l
    return 'Зачало' in l or 'зачала' in l or l.startswith('Апостол дне')


def is_prokimen(l):
    if 'Зачало' in l:
        return False
    return (l.startswith(('Прокимен', 'Аллилуиа', 'Другий прокимен', 'Святым, прокимен'))
            or (re.search(r'глас \d', l) and 'Зачало' not in l))


def parse(bestand, soort):
    L = lees(os.path.join(HIER, bestand))
    items, cur = [], None
    maand, sectie, dienst, voorwaarde, na_lezing = None, 'maand', None, '', False
    teller = collections.Counter()
    vorige_dag = 0

    def nieuw(id_, dag, kop, sct):
        nonlocal cur, dienst, voorwaarde, na_lezing, vorige_dag
        if sct == 'maand':
            vorige_dag = dag
        pos = (vorige_dag, 0 if sct == 'maand' else 1, len(items))
        cur = dict(id=id_, maand=maand if sct in ('maand', 'zri') else '', dag=dag, soort=sct, kop=[kop], lez=[],
                   pos=pos)
        items.append(cur)
        dienst, voorwaarde, na_lezing = None, '', False

    for l in L:
        if l.startswith('Соборник двунадесятим'):
            continue
        m = re.match(r'месяц (\S+)$', l, re.I)
        if m:
            maand = MAANDEN[m.group(1).lower()]; vorige_dag = 0; continue
        if l.startswith(('Евангелиа обща', 'Прокимени, апостоли и аллилуиаре общи')):
            sectie = 'algemeen'; continue
        if l.startswith('Евангелиа за упокой') or l == 'Служба за мертвыя':
            sectie = 'upokoj'; nieuw('upokoj', '', l, 'upokoj'); continue
        if soort == 'A' and (is_prokimen(l) or l.startswith('Прокимен и стих тойжде')):
            continue
        if is_lezing(l, soort):
            for x in lezingen_in(l, soort, dienst, voorwaarde):
                if l.startswith('Или') and x is not None:
                    x['alt'] = 'или'
                cur['lez'].append(x)
            na_lezing = True
            continue
        if l.startswith('Аще'):
            voorwaarde = l.rstrip(':').strip(); continue
        if l.rstrip(':') == 'На литургии':
            dienst = 'liturgie'; continue
        if l == 'На освящение воды':
            dienst = 'waterwijding'; continue
        m = re.match(r'(\d+)\.\s+(.*)', l)
        if m and sectie == 'maand':
            dag = int(m.group(1))
            teller[(maand, dag)] += 1
            nieuw(f'{maand:02d}-{dag:02d}', dag, m.group(2), 'maand'); continue
        if l.startswith('[зри]') or (na_lezing and sectie == 'maand' and re.match(r'(Неделя|В Неделю) ', l)):
            teller[(maand, 'z')] += 1
            nieuw(f'{maand:02d}-z{teller[(maand, "z")]}', '', re.sub(r'^\[зри\]\s*', '', l), 'zri'); continue
        if sectie == 'algemeen' and l.startswith('Служба'):
            teller['alg'] += 1
            nieuw(f'alg-{teller["alg"]:02d}', '', l, 'algemeen'); continue
        if cur and not na_lezing:
            cur['kop'].append(l); continue
        # na de lezingen: een volgende gedachtenis op dezelfde dag
        teller[(cur['maand'], cur['dag'])] += 1
        n = teller[(cur['maand'], cur['dag'])]
        d = cur['dag']
        nieuw(f'{cur["maand"]:02d}-{d:02d}-{n}', d, l, 'maand')
    for it in items:
        it['kop'] = re.sub(r'\s+', ' ', ' '.join(it['kop'])).strip(' .:,')
    return items


# ---------------------------------------------------------------- verzen en gebruik volgens de lijsten

def laad(naam):
    return list(csv.DictReader(open(os.path.join(TOP, naam), encoding='utf-8')))


def zri_sleutel(t):
    t = t.lower()
    for k, pat in (('собор7', r'седьм|седмаго|vii всел'), ('собор6', r'шести|vi собор'), ('новомуч', r'новомученик'),
                   ('праотец', r'праотец')):
        if re.search(pat, t):
            return k
    d = 'сб' if 'суббот' in t else 'нд' if re.search(r'недел|воскресен', t) else None
    r = 'voor' if re.search(r'\bпред\b|\bперед\b', t) else 'na' if re.search(r'\bпо\b|\bпосле\b', t) else None
    f = ('kruis' if 'воздвиж' in t else 'kerst' if 'рождеств' in t and 'богородиц' not in t
         else 'theofanie' if re.search(r'просвещ|богоявл|крещени', t) else None)
    return (d, r, f) if d and r and f else None


FEEST = {(9, 1): r'индикт|новолет', (9, 8): r'рождество (пресвятой )?богородиц', (9, 14): r'воздвижени', (11, 21): r'введени',
         (12, 24): r'навечери[ея] рождества', (12, 25): r'рождество христово', (12, 26): r'собор (пресвятой )?богородиц',
         (1, 1): r'обрезани', (1, 5): r'навечери[ея] (богоявлени|крещени)', (1, 6): r'богоявлени|крещение господне|освящение воды',
         (1, 7): r'иоанна предтечи|иоанна крестителя', (2, 2): r'сретени', (3, 25): r'благовещени',
         (6, 24): r'рождество (св\. )?иоанна', (8, 6): r'преображени', (8, 15): r'успени', (8, 29): r'усекновени',
         (8, 1): r'происхождени|креста', (5, 7): r'креста'}


def gebruik(r):
    return ' ; '.join(x for x in (r['menaion'], r['bijzondere_diensten']) if x).lower()


ALGEMEEN = [(r'безмездник', r'врач|безмездник'), (r'безплотн', r'бесплотн|архистратиг'),
            (r'апостол', r'апостол'), (r'пророк', r'пророк'), (r'священномученик', r'священномученик|святител'),
            (r'преподобномученик', r'преподобномученик'), (r'мучениц', r'мучениц|женам'),
            (r'преподобных жен', r'преподобным женам'), (r'святител', r'святител'), (r'преподобн', r'преподобн'),
            (r'мученик', r'мученик'), (r'исповедник', r'исповедн')]
GEEN_NAAM = {'Память', 'Общее', 'Господне', 'Господня', 'Богородицы', 'Христова', 'Креста', 'Предтечи', 'Иоанна',
             'Святого', 'Духа', 'Пасхи', 'Великого', 'Неделя', 'Суббота', 'Собор', 'Праздники', 'Таинство'}


def naam_past(deel, kop):
    """Noemt een gebruiksaanduiding zonder datum een heilige uit de kop? (bijv. «Память пророка Илии»)"""
    if re.search(r'\d', deel):
        return False
    namen = [w for w in re.findall(r'\b[А-ЯЁ][а-яё]{3,}\b', deel) if w not in GEEN_NAAM]
    return any(w[:-1].lower() in kop.lower() for w in namen)


def past(r, it, dienst):
    """Hoe goed past het gebruik van rij r bij gedachtenis it: (score, soort match)."""
    g = gebruik(r)
    if not g:
        return 0, ''
    s, wat = 0, ''
    if dienst == 'waterwijding' and 'освящени' in g and 'воды' in g:
        s, wat = 3, 'naam'
    elif it['soort'] == 'algemeen':
        for kop_pat, g_pat in ALGEMEEN:
            if re.search(kop_pat, it['kop'].lower()):
                if re.search(g_pat, g):
                    s, wat = 3, 'algemeen'
                break
    elif it['soort'] == 'maand' and any(naam_past(x, it['kop']) for x in re.split(r';\s*', r['menaion'])):
        s, wat = 3, 'naam'
    if s:
        pass
    elif it['soort'] == 'maand':
        if re.search(rf'(?<!\d){it["dag"]} {GEN[it["maand"]]}', g):
            s, wat = 3, 'datum'
        elif (it['maand'], it['dag']) in FEEST and re.search(FEEST[(it['maand'], it['dag'])], g):
            s, wat = 3, 'naam'
        elif 'богородиц' in it['kop'].lower() and re.search(r'богородич|праздники богородиц', g):
            s, wat = 2, 'naam'
    elif it['soort'] == 'zri':
        k = zri_sleutel(it['kop'])
        if k and any(zri_sleutel(x) == k for x in re.split(r';|,(?= ?[А-Я])', r['menaion'])):
            s, wat = 3, 'naam'
    elif it['soort'] == 'upokoj' and re.search(r'упокой|усопш|мертв', g):
        s, wat = 2, 'naam'
    if not wat and re.search(r'общ', g):
        s, wat = 1, 'algemeen'
    if s and dienst in ('metten', 'liturgie'):
        if (dienst == 'metten') == ('утрен' in g):
            s += 1
    return s, wat


def begin(v):
    m = re.match(r'\s*(\d+:\d+)', v)
    return m.group(1) if m else ''


def kies(kand, it, x, pon_verzen=()):
    if not kand:
        return None, 'ontbreekt'
    if x['fr']:
        kand = [r for r in kand if r['fragment'] == x['fr']] or kand
    if len(kand) > 1 and max(past(r, it, x['dienst'])[0] for r in kand) < 3:
        norm = lambda v: re.sub(r'\s|[a-z]', '', v.replace('–', '-'))
        p = [r for r in kand if any(norm(r['verzen']) == norm(v) for v in pon_verzen)]
        if len(p) != 1:
            p = [r for r in kand if any(begin(r['verzen']) == begin(v) for v in pon_verzen)]
        if len(p) == 1:
            return p[0], past(p[0], it, x['dienst'])[1] or 'fragment volgens Ponomar'
    best = max(kand, key=lambda r: (past(r, it, x['dienst'])[0], (r['fragment'] not in ('', 'А')) == bool(x['polu'])))
    wat = past(best, it, x['dienst'])[1]
    if not wat:
        wat = 'enig fragment' if len(kand) == 1 else 'geen gebruik'
    return best, wat


# ---------------------------------------------------------------- Ponomar

PON_BOEK = {'Mt': 'Mt', 'Mk': 'Mc', 'Lk': 'Lc', 'Jn': 'Joh', 'Acts': 'Hand', 'Rom': 'Rom', 'I Cor': '1 Kor',
            'II Cor': '2 Kor', 'Gal': 'Gal', 'Eph': 'Ef', 'Phil': 'Fil', 'Col': 'Kol', 'I Thess': '1 Tess',
            'II Thess': '2 Tess', 'I Tim': '1 Tim', 'II Tim': '2 Tim', 'Tit': 'Tit', 'Heb': 'Hebr', 'Jas': 'Jak',
            'I Pet': '1 Petr', 'II Pet': '2 Petr', 'I Jn': '1 Joh', 'II Jn': '2 Joh', 'III Jn': '3 Joh', 'Jude': 'Jud',
            'Phlm': 'Filem', 'Philem': 'Filem', 'Philemon': 'Filem', 'Philip': 'Fil'}
PON_ZRI = {('сб', 'voor', 'kruis'): '9912', ('нд', 'voor', 'kruis'): '9911', ('сб', 'na', 'kruis'): '9910',
           ('нд', 'na', 'kruis'): '9909', 'праотец': '9908', ('сб', 'voor', 'kerst'): '9907',
           ('нд', 'voor', 'kerst'): '9906', ('сб', 'na', 'kerst'): '9905', ('нд', 'na', 'kerst'): '9904',
           ('сб', 'voor', 'theofanie'): '9903', ('нд', 'voor', 'theofanie'): '9902', ('сб', 'na', 'theofanie'): '9901',
           ('нд', 'na', 'theofanie'): '9900', 'собор7': '9914', 'собор6': '9969', 'новомуч': '6613'}

# Lezingen die Ponomar niet heeft omdat het de gedachtenis of de dienst niet kent, terwijl het voor
# dezelfde datum wel lezingen van andere heiligen geeft (met de hand nagegaan in de lives-bestanden).
PON_AFWEZIG = {
    ('10-01', 'E', 'liturgie', 51): 'gedachtenis ontbreekt',  # Ponomar 1638: alleen Pokrov, niet de apostel Ananias
    ('10-01', 'A', 'liturgie', 21): 'gedachtenis ontbreekt',
    ('11-19', 'A', 'liturgie', 233): 'gedachtenis ontbreekt',  # Ponomar 2561: Barlaam en Ioasaf, niet Filaret
    ('05-21', 'E', 'metten', 36): 'geen metten',  # Ponomar 1270 geeft geen metten-evangelie; Lc 4 is van 2812
    ('06-18', 'E', 'metten', 4): 'gedachtenis ontbreekt',  # Ponomar 6630, 1335: niet de Bogoljoebskaja-ikoon
    ('06-18', 'E', 'liturgie', 54): 'gedachtenis ontbreekt',
    ('06-18', 'A', 'liturgie', 240): 'gedachtenis ontbreekt',
    ('06-19', 'E', 'metten', 67): 'geen metten',  # Ponomar 1346 geeft geen metten-evangelie
    ('07-11', 'A', 'liturgie', 181): 'gedachtenis ontbreekt',  # Ponomar 2634: Olga; Euphemia zonder lezingen
    ('08-01', 'E', 'waterwijding', 14): 'geen waterwijding',  # Ponomar 4360: alleen de liturgie
}


def ponomar_lezingen(cids):
    """{soort: {(boek, nr): [verzen]}} uit de lives-bestanden van Ponomar voor de gegeven gedachtenissen."""
    uit = collections.defaultdict(lambda: collections.defaultdict(list))
    uit['diensten'] = collections.defaultdict(set)
    x = os.path.join(PONOMAR, 'Ponomar/languages/xml/lives')
    for cid in cids:
        f = os.path.join(x, f'{cid}.xml')
        if not os.path.exists(f):
            continue
        try:
            root = ET.parse(f).getroot()
        except ET.ParseError:
            continue
        for el in root.iter():
          for s in el.findall('SCRIPTURE'):
            if not s.get('Pericope') or not s.get('Reading'):
                continue
            bk, vz = s.get('Reading').split('_', 1)
            soort = 'E' if bk in ('Mt', 'Mk', 'Lk', 'Jn') else 'A'
            uit['diensten'][soort].add(el.tag)
            for p in re.findall(r'\d+', s.get('Pericope').split('(')[0]):
                uit[soort][(PON_BOEK.get(bk, bk), int(p))].append(vz)
    return uit


def ponomar_cids(it):
    if not PONOMAR:
        return []
    if it['soort'] == 'maand':
        f = os.path.join(PONOMAR, f'Ponomar/languages/cu/xml/{it["maand"]:02d}/{it["dag"]:02d}.xml')
        return re.findall(r'CId="([^"]+)"', open(f).read()) if os.path.exists(f) else []
    if it['soort'] == 'zri':
        c = PON_ZRI.get(zri_sleutel(it['kop']))
        return [c] if c else []
    return []


# ---------------------------------------------------------------- hoofdprogramma

def main():
    ev, ap = parse('evangelie.txt', 'E'), parse('apostel.txt', 'A')
    zach, apos = laad('zachala.csv'), laad('apostol.csv')
    rapport = []
    dagen = collections.OrderedDict()
    for it in ev:
        dagen[it['id']] = dict(it, kop_ev=it['kop'], kop_ap='', lez=[dict(x, soort='E') for x in it['lez']])
    for it in ap:
        if it['soort'] == 'zri':
            k = zri_sleutel(it['kop'])
            ev_id = [d['id'] for d in ev if d['soort'] == 'zri' and d['maand'] == it['maand'] and zri_sleutel(d['kop']) == k]
            if len(ev_id) != 1 or k is None:
                rapport.append(f'Geen overeenkomende dag in het Evangelie: {it["id"]} «{it["kop"]}»')
            else:
                it['id'] = ev_id[0]
        if it['id'] not in dagen:
            rapport.append(f'Alleen in de Apostel: {it["id"]} «{it["kop"]}»')
            dagen[it['id']] = dict(it, kop_ev='', kop_ap=it['kop'], lez=[])
        d = dagen[it['id']]
        d['kop_ap'] = it['kop']
        d['lez'] = [x for x in d['lez'] if x['soort'] == 'E'] + [dict(x, soort='A') for x in it['lez']]
    for d in dagen.values():
        if not d['kop_ap'] and d['soort'] != 'upokoj':
            rapport.append(f'Alleen in het Evangelie: {d["id"]} «{d["kop_ev"]}»')
    # volgorde: maanden september t/m augustus, binnen de maand in de volgorde van het Evangelie
    sleutel = lambda d: (({9: 0, 10: 1, 11: 2, 12: 3}.get(d['maand'], (d['maand'] or 13) + 3)), d['pos'])
    rijen = sorted(dagen.values(), key=sleutel)

    correcties = list(csv.DictReader(open(os.path.join(HIER, 'correcties.csv'), encoding='utf-8')))
    for c in correcties:
        x = [x for x in dagen[c['id']]['lez'] if x['soort'] == c['soort'] and str(x['nr']) == c['bron_nr']]
        assert len(x) == 1, c
        x[0].update(nr=int(c['nr']), boeken=[c['boek']], gecorrigeerd=c['bron'])
        rapport.append(f'Correctie {c["id"]}: {c["bron"]} -> {c["boek"]} {c["nr"]}: {c["toelichting"]}')
    opmerkingen = list(csv.DictReader(open(os.path.join(HIER, 'opmerkingen.csv'), encoding='utf-8')))
    namen = {}
    p = os.path.join(HIER, 'namen.csv')
    if os.path.exists(p):
        namen = {r['id']: r for r in csv.DictReader(open(p, encoding='utf-8'))}

    lezingen, telling = [], collections.Counter()
    for d in rijen:
        if d['id'] not in namen:
            rapport.append(f'Geen Nederlandse naam: {d["id"]} «{d["kop_ev"] or d["kop_ap"]}»')
        cids = ponomar_cids(d)
        pon = ponomar_lezingen(cids) if cids else None
        d['ponomar'] = ' '.join(cids)
        for i, x in enumerate(d['lez']):
            diensten = ['metten', 'liturgie'] if x['dienst'] == 'metten+liturgie' else [x['dienst'] or 'liturgie']
            for dienst in diensten:
                y = dict(x, dienst=dienst)
                rij = dict(id=d['id'], soort=y['soort'], dienst=dienst, rol=y['rol'], voorwaarde=y['voorwaarde'],
                           alt=y['alt'], boek='', nr=y['nr'], tot=y['tot'], fragment='', verzen='', polu=y['polu'],
                           opm=y['opm'], gecorrigeerd=y.get('gecorrigeerd', ''), csv='', ponomar='')
                if y['nr'] != '':
                    if y['soort'] == 'E':
                        kand = [r for r in zach if r['boek'] == y['boeken'][0] and int(r['nr']) == y['nr']]
                    else:
                        kand = [r for r in apos if int(r['nr']) == y['nr']]
                        if y['boeken']:
                            k2 = [r for r in kand if r['boek'] in y['boeken']]
                            if not k2 and not y.get('gecorrigeerd'):
                                rapport.append(f'{d["id"]}: boek klopt niet bij Apostel {y["nr"]} ({y["boeken"]})')
                            kand = k2 or kand
                    pv = pon[y['soort']].get((kand[0]['boek'], y['nr']), []) if pon and kand else []
                    r, wat = kies(kand, d, y, pv)
                    if r:
                        rij.update(boek=r['boek'], fragment=r['fragment'], verzen=r['verzen'])
                        if y['tot']:
                            r2 = [q for q in zach if q['boek'] == r['boek'] and int(q['nr']) == y['tot']]
                            if r2:
                                # «зачало 105–106»: doorlopend van het begin van het eerste tot het eind van het laatste
                                b1 = re.match(r'(\d+):(\d+)', rij['verzen'])
                                b2 = re.search(r'(?:(\d+):)?(\d+)$', r2[0]['verzen'])
                                hfd2 = b2.group(1) or re.match(r'(\d+):', r2[0]['verzen']).group(1)
                                if hfd2 == b1.group(1):
                                    rij['verzen'] = f'{b1.group(1)}:{b1.group(2)}–{b2.group(2)}'
                                else:
                                    rij['verzen'] = f'{b1.group(1)}:{b1.group(2)}–{hfd2}:{b2.group(2)}'
                    rij['csv'] = wat
                    if pon is not None and rij['boek']:
                        if (rij['boek'], int(y['nr'])) in pon[y['soort']]:
                            rij['ponomar'] = 'ja'
                        elif (d['id'], y['soort'], dienst, int(y['nr'])) in PON_AFWEZIG:
                            rij['ponomar'] = '– ' + PON_AFWEZIG[(d['id'], y['soort'], dienst, int(y['nr']))]
                        elif dienst == 'metten' and 'MATINS' not in pon['diensten'][y['soort']]:
                            rij['ponomar'] = '– geen metten'
                        elif pon[y['soort']]:
                            alle = sorted(f'{b} {n}' for b, n in pon[y['soort']])
                            rij['ponomar'] = 'nee: ' + ', '.join(alle)
                        else:
                            rij['ponomar'] = '–'
                    elif d['soort'] in ('maand', 'zri'):
                        rij['ponomar'] = '–'
                lezingen.append(rij)
        # komt geen enkele lezing van deze gedachtenis bij Ponomar voor, dan heeft Ponomar haar niet
        eigen = [r for r in lezingen if r['id'] == d['id']]
        if pon is not None and not any(r['ponomar'] == 'ja' for r in eigen):
            for r in eigen:
                if r['ponomar'].startswith('nee'):
                    r['ponomar'] = '– gedachtenis ontbreekt'

    for o in opmerkingen:
        x = [r for r in lezingen if r['id'] == o['id'] and r['soort'] == o['soort'] and r['dienst'] == o['dienst']
             and str(r['nr']) == o['nr']]
        assert len(x) == 1, o
        x[0]['opmerking'] = 'ja'
    with open(os.path.join(HIER, 'dagen.csv'), 'w', encoding='utf-8', newline='') as f:
        w = csv.writer(f)
        w.writerow(['id', 'maand', 'dag', 'soort', 'kop_ev', 'kop_ap', 'ponomar'])
        for d in rijen:
            w.writerow([d['id'], d['maand'], d['dag'], d['soort'], d['kop_ev'], d['kop_ap'], d['ponomar']])
    velden = ['id', 'soort', 'dienst', 'rol', 'voorwaarde', 'alt', 'boek', 'nr', 'tot', 'fragment', 'verzen',
              'polu', 'opm', 'gecorrigeerd', 'opmerking', 'csv', 'ponomar']
    with open(os.path.join(HIER, 'lezingen.csv'), 'w', encoding='utf-8', newline='') as f:
        w = csv.DictWriter(f, fieldnames=velden, restval='')
        w.writeheader()
        w.writerows(lezingen)

    for r in lezingen:
        if r['nr'] != '':
            telling['lijst: ' + r['csv']] += 1
            if r['ponomar']:
                telling['Ponomar: ' + r['ponomar'].split(':')[0]] += 1
    rapport.append('')
    rapport.append(f'Gedachtenissen: {len(rijen)}; lezingen: {len(lezingen)}')
    rapport.append('Telling: ' + ', '.join(f'{k}: {v}' for k, v in sorted(telling.items())))
    rapport.append('')
    rapport.append('Lezingen waar Ponomar voor dezelfde gedachtenis iets anders geeft:')
    for r in lezingen:
        if r['nr'] == '':
            continue
        if r['ponomar'].startswith('nee'):
            rapport.append(f'  {r["id"]} {r["dienst"]} {r["soort"]} {r["boek"]} {r["nr"]}{r["fragment"]}'
                           f'{" от полу" if r["polu"] else ""} [{r["rol"]}] — lijst: {r["csv"]}; Ponomar: {r["ponomar"]}')
    open(os.path.join(HIER, 'controle.txt'), 'w', encoding='utf-8').write('\n'.join(rapport) + '\n')
    print('\n'.join(rapport[:40]))


if __name__ == '__main__':
    main()
