#!/usr/bin/env python3
"""Bouwt de gegevens voor skazanie.typ uit de twee «Сказание»-bijlagen.

Invoer:
  skazanie/evangelie.txt, skazanie/apostel.txt  -- de bijlagen bij het liturgische
      Evangelie en de liturgische Apostel (Azboeka very), als platte tekst;
  zachala.csv, apostol.csv                       -- de zatsjala met verzen en het
      gebruik volgens de lijsten van Azboeka very;
  PONOMAR (optioneel)                            -- pad naar een checkout van
      typiconman/ponomar, voor een onafhankelijke controle.

Uitvoer (in skazanie/):
  lezingen.csv  -- één rij per lezing (dag, dienst, rol, Apostel/Evangelie, zatsjalo, verzen, controles);
  dagen.csv     -- één rij per dag met de kop uit de Сказание, toon en opmerkingen;
  metten.csv    -- de 11 zondagse metten-evangeliën;
  sprong.csv    -- de Lucaanse sprong per paasdatum;
  winter.csv    -- de winterse herhaling per combinatie van paasdata;
  controle.txt  -- verslag van de controles.

Dagnummer b: 0 = Pasen, 49 = Pinksteren, 280 = zondag van de tollenaar en de
farizeeër (= Неделя 33), 301 = Vergevingszondag, 302 = Schone Maandag,
349 = Grote Zaterdag. Dit is de 'ideale' indeling van de boeken, waarin de
volgende Pasen op dag 350 valt; voor b >= 280 is b - 350 de afstand tot die Pasen.
"""
import csv, os, re, sys, glob, collections
import xml.etree.ElementTree as ET

HIER = os.path.dirname(os.path.abspath(__file__))
TOP = os.path.dirname(HIER)
PONOMAR = sys.argv[1] if len(sys.argv) > 1 else None

DOW = {'понедельник': 1, 'вторник': 2, 'среду': 3, 'среда': 3, 'четверток': 4, 'четверг': 4,
       'пяток': 5, 'пятница': 5, 'субботу': 6, 'суббота': 6}

def lees(pad):
    regels = open(pad, encoding='utf-8').read().split('\n')
    i = regels.index('')  # kop van het bestand overslaan
    return [r.strip() for r in regels[i + 1:] if r.strip()]

# ---------------------------------------------------------------- Evangelie

EV_BOEK = {'Матфеа': 'Mt', 'Марка': 'Mc', 'Луки': 'Lc', 'Иоанна': 'Joh'}
EV_RE = re.compile(r'(?:Евангелие\s+)?(Матфеа|Марка|Луки|Иоанна)\s*,?\s*(?:зачало\s*)?(\d+)(\s*от полу)?')

def ev_lezingen(tekst):
    """Splits 'Евангелие X, зачало N. И за упокой Y, зачало M.' in (rol, boek, nr, от полу)."""
    uit = []
    delen = re.split(r'\.\s+И\s+', tekst)
    for k, deel in enumerate(delen):
        m = EV_RE.search(deel)
        if not m:
            continue
        rol = '' if k == 0 else deel[:m.start()].strip(' :,').replace('Евангелие', '').strip(' :,')
        uit.append((rol, EV_BOEK[m.group(1)], int(m.group(2)), bool(m.group(3))))
    return uit

def parse_evangelie():
    L = lees(os.path.join(HIER, 'evangelie.txt'))
    lez, kop, toon, geen = [], {}, {}, set()
    metten = []
    sectie, zondag, dag, pasen = 'weken', None, None, True
    i = 0
    while i < len(L):
        l = L[i]; i += 1
        if l.startswith('Сказание еже како'):
            continue
        if l.startswith('Сказание Евангелий Святыя Четыредесятницы'):
            sectie = 'vasten'; continue
        if l.startswith('Евангелие 12, святых страстей'):
            sectie = 'lijden'; continue
        if l.startswith('Последование часов'):
            sectie = 'uren'; continue
        if l.startswith('Евангелиа утренния воскресныя'):
            sectie = 'eothina'; continue
        if sectie == 'eothina':
            m = re.match(r'(\d+)\. Евангелие (\S+), зачало (\d+)', l)
            metten.append((int(m.group(1)), EV_BOEK[m.group(2)], int(m.group(3))))
            continue
        if sectie in ('lijden', 'uren'):
            if sectie == 'lijden':
                m = re.match(r'Евангелие (\d+), (\S+), зачало (\d+)( от полу)?:', l)
            else:
                m = re.match(r'Час (\d+), Евангелие (\S+), зачало (\d+)( от полу)?:', l)
            if not m:  # Во Святый и Великий Пяток, вечер: ...
                sectie = 'vasten'; i -= 1; continue
            dienst = f'{"lijden" if sectie == "lijden" else "uur"} {m.group(1)}'
            incipit = L[i]; i += 1
            lez.append(dict(b=348, dienst=dienst, rol='', soort='E', boek=EV_BOEK[m.group(2)],
                            nr=int(m.group(3)), polu=bool(m.group(4)), incipit=incipit))
            continue
        # koppen
        if sectie == 'weken':
            if l.startswith('Во святую и великую неделю Пасхи'):
                zondag = dag = 0; kop[0] = l.rstrip(':'); continue
            m = re.match(r'Неделя (\d+)(.*?):\s*(?:\[гла[сС] (\d)\])?$', l)
            if m:
                n, rest = int(m.group(1)), m.group(2)
                if pasen:
                    zondag = 7 * (n - 1)
                    if n == 8: pasen = False
                elif n == 33: zondag = 280
                elif n == 34: zondag = 287
                else:
                    zondag = 49 + 7 * n
                dag = zondag
                kop[dag] = l.split(':')[0]
                if m.group(3): toon[dag] = int(m.group(3))
                continue
            if l.startswith('Неделя мясопустная'):
                zondag = dag = 294; kop[dag] = l.rstrip(':'); continue
            if l.startswith('Неделя сыропустная'):
                zondag = dag = 301; kop[dag] = l.rstrip(':'); continue
            if l.startswith('В четверток 6 Недели'):
                dag = 39; kop[dag] = l.rstrip(':'); continue
        else:
            m = re.match(r'(Суббота|Неделя) (\d)-я Поста:', l)
            if m:
                k = int(m.group(2)); dag = 300 + 7 * k + (0 if m.group(1) == 'Суббота' else 1)
                kop[dag] = l.rstrip(':'); continue
            vaste = {'Суббота 6-я Лазарева:': 342, 'В Неделю цветоносную:': 343,
                     'Во Святый и Великий понедельник:': 344, 'Во Святый и Великий вторник:': 345,
                     'Во Святую и Великую среду:': 346, 'Во Святый и Великий четверток:': 347,
                     'Во Святую и Великую Субботу:': 349}
            if l in vaste:
                dag = vaste[l]; kop[dag] = l.rstrip(':'); continue
            if l.startswith('Во Святый и Великий Пяток, вечер:'):
                dag = 348
                rest = L[i]; i += 1
                for rol, bk, nr, polu in ev_lezingen(rest):
                    lez.append(dict(b=348, dienst='vespers', rol=rol, soort='E', boek=bk, nr=nr, polu=polu,
                                    opm=re.search(r'\[(.*)\]', rest).group(1) if '[' in rest else ''))
                continue
        # weekdagen
        m = re.match(r'Во? (понедельник|вторник|среду|четверток|пяток|субботу)\b[ .]*(.*)$', l)
        if m and sectie == 'weken':
            rest = m.group(2)
            if rest.startswith('же и пяток не бывает литургиа'):
                geen.update({zondag + 3, zondag + 5}); continue
            dag = zondag + DOW[m.group(1)]
            label = rest.split('Евангелие')[0].strip(' :.')
            if label and not label.isdigit():
                kop[dag] = (m.group(0).split('Евангелие')[0]).strip(' :.')
            for rol, bk, nr, polu in ev_lezingen(rest):
                lez.append(dict(b=dag, dienst='liturgie', rol=rol, soort='E', boek=bk, nr=nr, polu=polu))
            continue
        # diensten binnen een dag
        dienst = 'liturgie'
        tekst = l
        for pre, d in (('На утрени по славословии', 'metten'), ('На утрени', 'metten'), ('На литургии', 'liturgie'),
                       ('В ту же неделю вечера:', 'vespers'), ('На умовении ног', 'voetwassing'),
                       ('По умовении ног', 'na voetwassing')):
            if l.startswith(pre):
                dienst, tekst = d, l[len(pre):]; break
        if re.match(r'(На утрени )?Евангелие (утреннее,? )?воскресное', l):
            lez.append(dict(b=dag, dienst='metten', rol='zondag', soort='E', boek='', nr=0, polu=False))
            continue
        gevonden = ev_lezingen(tekst)
        if not gevonden:
            print('NIET HERKEND (Evangelie):', l, file=sys.stderr); continue
        for rol, bk, nr, polu in gevonden:
            lez.append(dict(b=dag, dienst=dienst, rol=rol, soort='E', boek=bk, nr=nr, polu=polu))
    return lez, kop, toon, geen, metten

# ---------------------------------------------------------------- Apostel

AP_BOEK = {'в Деяниих': ['Hand'], 'к римляном': ['Rom'], 'к коринфяном': ['1 Kor', '2 Kor'],
           'к галатом': ['Gal'], 'ефесеем': ['Ef'], 'к филипписием': ['Fil'], 'к колоссаем': ['Kol'],
           'к солуняном': ['1 Tess', '2 Tess'], 'к Тимофею': ['1 Tim', '2 Tim'], 'к Титу': ['Tit'],
           'евреем': ['Hebr'], 'от Иаковля': ['Jak'], 'от Петрова': ['1 Petr', '2 Petr'],
           'от Иоаннова': ['1 Joh', '2 Joh', '3 Joh'], 'от Иудина': ['Jud']}
AP_RE = re.compile(r'(в Деяниих|к римляном|к коринфяном|к галатом|ко? ефесеем|к филипписием|к колоссаем|'
                   r'к солуняном|к Тимофею|к Титу|ко? евреем|от Иаковля|от Петрова|от Иоаннова|от Иудина)?'
                   r',?\s*Зачало (\d+)([АБВГ])?(,? от полу)?')

def ap_lezingen(tekst):
    uit = []
    delen = re.split(r'(?:\.\s+|,\s+|:\s+)(?=[Ии] (?:за упокой|святаго|святых|святому|Богородиц|преподобн|мертвым))|\.\s+(?=За упокой)', tekst)
    for k, deel in enumerate(delen):
        for m in AP_RE.finditer(deel):
            boek = m.group(1)
            if boek:
                boek = boek.replace('ко ', 'к ') if 'ефесеем' not in boek and 'евреем' not in boek else boek.split()[-1]
            rol = '' if k == 0 else re.sub(r'\b(апостол|к \w+|ко \w+)\b.*', '', deel[:m.start()]).strip(' ,:.').lstrip('Ии ').strip()
            uit.append((rol, boek, int(m.group(2)), m.group(3) or '', bool(m.group(4))))
            break
    return uit

def parse_apostel():
    L = lees(os.path.join(HIER, 'apostel.txt'))
    lez, kop = [], {}
    zondag = dag = None
    pasen, dienst_vast = True, None
    negeer = ('Прокимен', 'Аллилуиа', 'Стих', 'И святых, глас', 'И Богородицы, прокимен', 'И святаго, прокимен',
              'И абие', 'И лик', 'Аллилуиа гласа')
    for l in L:
        if l.startswith('Сказание о прокименах') or l.startswith('Последование Святыя Четыредесятницы'):
            continue
        if l.startswith('Прокимени и аллилуиаре воскреснии'):
            break
        if l.startswith(negeer) or l.startswith('Аллилуиа не поется'):
            continue
        hoofd = None
        m = re.match(r'(В )?Недел[яю] (\d+)?[- я]*(.*?)(?:\. Глас (\d)(?:, (.*))?)?$', l)
        if l == 'В Неделю Пасхи':
            zondag = dag = 0; kop[0] = l; continue
        if re.match(r'Седмица \d+$', l):
            continue
        m = re.match(r'Неделя (\d+)(?:-я)?(.*?)(?:\.\s*Глас (\d)(?:, (апостол.*))?)?$', l)
        if m and 'поста' not in l:
            n = int(m.group(1))
            if pasen:
                zondag = 7 * (n - 1)
                if n == 8: pasen = False
            elif n == 33: zondag = 280
            elif n == 34: zondag = 287
            elif n == 35: zondag = 294
            else:
                zondag = 49 + 7 * n
            dag = zondag; dienst_vast = None
            kop[dag] = re.split(r'\.\s*Глас', l)[0]
            if m.group(4):
                for rol, bk, nr, fr, polu in ap_lezingen(m.group(4)):
                    lez.append(dict(b=dag, dienst='liturgie', rol=rol, soort='A', apboek=bk, nr=nr, fr=fr, polu=polu))
            continue
        m = re.match(r'(Суббота|Неделя) (\d) поста$', l)
        if m:
            k = int(m.group(2)); dag = 300 + 7 * k + (0 if m.group(1) == 'Суббота' else 1)
            kop[dag] = l; dienst_vast = None; continue
        vast = {'В Неделю сырную': 301, 'Суббота 6, Лазарева': 342, 'В Неделю цветоносную': 343,
                'Во святый и великий четверток на литургии': 347, 'Во святый великий пяток': 348,
                'Во святую и великую субботу': 349, 'В субботу 35, мясопустную': 293,
                'В субботу 36, сырную': 300}
        if l in vast:
            dag = vast[l]; kop[dag] = l; dienst_vast = None
            if dag == 301: zondag = 301
            continue
        if l == 'В тойже пяток вечера':
            dag = 348; dienst_vast = 'vespers'; continue
        if l == 'На утрени, по великом славословии':
            dienst_vast = 'metten'; continue
        if l == 'На литургии':
            dienst_vast = 'liturgie'; continue
        if l == 'На молебном пении':
            dienst_vast = 'moleben'; continue
        m = re.match(r'На (\d)-м часе, (апостол.*)$', l)
        if m:
            for rol, bk, nr, fr, polu in ap_lezingen(m.group(2)):
                lez.append(dict(b=348, dienst=f'uur {m.group(1)}', rol=rol, soort='A', apboek=bk, nr=nr, fr=fr, polu=polu))
            continue
        # dagkoppen en weekdagen
        m = re.match(r'Во? (понедельник|вторник|среду|четверток|пяток|субботу)(.*)$', l)
        if m:
            rest = m.group(2)
            dag = zondag + DOW[m.group(1)]; dienst_vast = None
            if ':' in rest:
                label, rest = rest.split(':', 1)
                for rol, bk, nr, fr, polu in ap_lezingen(rest):
                    lez.append(dict(b=dag, dienst='liturgie', rol=rol, soort='A', apboek=bk, nr=nr, fr=fr, polu=polu))
            else:
                kop[dag] = l
            continue
        if l.startswith('Апостол'):
            for rol, bk, nr, fr, polu in ap_lezingen(l):
                extra = ''
                if 'конец в 206-м зачале' in l: extra = 'конец в 206-м зачале'
                lez.append(dict(b=dag, dienst=dienst_vast or 'liturgie', rol=rol, soort='A', apboek=bk, nr=nr,
                                fr=fr, polu=polu, opm=extra))
            continue
        print('NIET HERKEND (Apostel):', l, file=sys.stderr)
    return lez, kop

# ---------------------------------------------------------------- gebruik volgens de CSV-bestanden

def ordinaal(s):
    return int(re.match(r'\d+', s).group(0))

def gebruik_naar_dagen(s):
    """Zet één gebruiksaanduiding uit de lijsten om in (dagnummers, dienst)."""
    t = s.strip().lower().replace('–', '-')
    dienst = 'metten' if ('утрен' in t) else 'vespers' if 'вечерн' in t or 'вечера' in t else 'liturgie'
    m = re.search(r'на (\d)-м часе|на (третьем) часе|(\d)-й час', t)
    if m: dienst = f'uur {m.group(1) or m.group(3) or 3}'
    m = re.search(r'(\d+)-е евангелие святых страстей', t)
    if m: return [348], f'lijden {m.group(1)}'
    m = re.search(r'(\d+)-е евангелие на умовение ног', t)
    if m: return [347], 'voetwassing' if m.group(1) == '1' else 'na voetwassing'
    if re.search(r'(\d+)-е воскресное утреннее', t): return [-1], 'eothinon'
    vast = [('антипасха', 7), ('пятидесятница на', 49), ('понедельник святого духа', 50),
            ('неделя всем святым', 56), ('суббота троицкая', 48), ('суббота сыропустная', 300),
            ('суббота после недели о мытаре', 286), ('суббота пред неделей о блудном', 286),
            ('в субботу 1-ю великого поста', 307), ('воскрешение праведного лазаря', 342),
            ('пасха', 0), ('преполовение', 24), ('отдание пасхи', 38), ('вознесение', 39),
            ('неделя пятидесятницы', 49), ('день святого духа', 50), ('неделя всех святых', 56),
            ('о фоме', 7), ('неделя о мытаре', 280), ('о блудном', 287), ('суббота мясопустная', 293),
            ('неделя мясопустная', 294), ('суббота сырная', 300), ('неделя сыропустная', 301),
            ('лазарев', 342), ('неделя ваий', 343), ('великий понедельник', 344), ('великий вторник', 345),
            ('великая среда', 346), ('великий четверг', 347), ('великая пятница', 348),
            ('великой пятницы', 348), ('великая суббота', 349), ('великой субботы', 349)]
    for k, b in vast:
        if k in t and not re.search(r'седмиц', t):
            return [b], dienst
    m = re.match(r'(понедельник|вторник|среда|четверг|пятница|суббота) светлой седмицы', t)
    if m: return [DOW[m.group(1)]], dienst
    m = re.match(r'светл(?:ый|ая) (понедельник|вторник|среда|четверг|пятница|суббота)', t)
    if m: return [DOW[m.group(1)]], dienst
    m = re.match(r'(понедельник|вторник|среда|четверг|пятница|суббота) (\d+)-й седмицы по пасхе', t)
    if m: return [7 * (ordinaal(m.group(2)) - 1) + DOW[m.group(1)]], dienst
    m = re.match(r'неделя (\d+)-я по пасхе', t)
    if m: return [7 * (ordinaal(m.group(1)) - 1)], dienst
    m = re.match(r'(понедельник|вторник|среда|четверг|пятница|суббота) (\d+)-й(?: и (\d+)-й)? (?:седмиц[ыи]?|недели) по пятидесятнице', t)
    if m:
        ws = [int(m.group(2))] + ([int(m.group(3))] if m.group(3) else [])
        return [boekdag(49 + 7 * (w - 1) + DOW[m.group(1)]) for w in ws], dienst
    m = re.match(r'неделя (\d+)\s*-я (?:седмицы )?по пятидесятнице', t)
    if m: return [boekdag(49 + 7 * int(m.group(1)))], dienst
    m = re.match(r'суббота (\d+)-я по пятидесятнице', t)
    if m: return [boekdag(48 + 7 * int(m.group(1)))], dienst
    m = re.match(r'(понедельник|вторник|среда|четверг|пятница|суббота) седмицы после недели о мытаре', t)
    if m: return [280 + DOW[m.group(1)]], dienst
    m = re.match(r'(понедельник|вторник|среда|четверг|пятница|суббота) мясопустной седмицы', t)
    if m: return [287 + DOW[m.group(1)]], dienst
    m = re.match(r'(понедельник|вторник|среда|четверг|пятница|суббота) сырной седмицы', t)
    if m: return [294 + DOW[m.group(1)]], dienst
    m = re.match(r'(суббота|неделя) (\d)-(?:я|й седмицы) великого поста', t)
    if m: return [300 + 7 * int(m.group(2)) + (0 if m.group(1) == 'суббота' else 1)], dienst
    return None, dienst

def boekdag(v):
    return v  # 49 + 7·N valt voor N >= 33 vanzelf op 280, 294, ... (zie de docstring)

def laad_csv(naam):
    rijen = list(csv.DictReader(open(os.path.join(TOP, naam), encoding='utf-8')))
    onbekend = []
    for r in rijen:
        r['dagen'] = []
        delen = []
        for g in re.split(r';\s*|,\s*(?=[А-ЯA-Z0-9]|(?:понедельник|вторник|среда|четверг|пятница|суббота|неделя|утреня)\b)', r['beweeglijke_cyclus']):
            g = g.strip()
            if not g: continue
            if delen and re.match(r'(\d-й час|на \d-м часе)', g):
                delen[-1] += ', ' + g; continue
            delen.append(g)
        for g in delen:
            ds, dienst = gebruik_naar_dagen(g)
            if ds is None:
                onbekend.append(g.strip()); continue
            for d in ds: r['dagen'].append((d, dienst))
    return rijen, onbekend

def kies_fragment(kand, b, dienst, polu, rol=''):
    """Kies uit de fragmenten van één zatsjalo het fragment voor dag b."""
    if not kand:
        return None, 'ontbreekt'
    if rol or dienst == 'moleben':  # aanvullende lezing (святому, за упокой, ...): hoort bij de Menaion-kant
        r = [x for x in kand if not x['beweeglijke_cyclus']] or kand
        return (r[0] if len(kand) > 1 else kand[0]), 'aanvullend'
    if dienst == 'metten' and any(d == 'eothinon' for x in kand for _, d in x['dagen']) and b < 280 and b % 7 == 0:
        r = [x for x in kand if any(d == 'eothinon' for _, d in x['dagen'])]
        return r[0], 'eothinon'
    raak = [r for r in kand if (b, dienst) in r['dagen']] or [r for r in kand if any(d == b for d, _ in r['dagen'])]
    if len(raak) == 1:
        return raak[0], 'dag'
    if len(raak) > 1:
        return raak[0], 'dag (meerdere)'
    soort = 'alleen Menaion-kolom' if all(x['menaion'] and not x['dagen'] for x in kand) else None
    if len(kand) == 1:
        return kand[0], soort or 'enig fragment'
    return kand[0], soort or 'eerste fragment'

# ---------------------------------------------------------------- Ponomar

PON_BOEK = {'Mt': 'Mt', 'Mk': 'Mc', 'Lk': 'Lc', 'Jn': 'Joh', 'Acts': 'Hand', 'Rom': 'Rom', 'I Cor': '1 Kor',
            'II Cor': '2 Kor', 'Gal': 'Gal', 'Eph': 'Ef', 'Phil': 'Fil', 'Col': 'Kol', 'I Thess': '1 Tess',
            'II Thess': '2 Tess', 'I Tim': '1 Tim', 'II Tim': '2 Tim', 'Tit': 'Tit', 'Heb': 'Hebr', 'Jas': 'Jak',
            'I Pet': '1 Petr', 'II Pet': '2 Petr', 'I Jn': '1 Joh', 'II Jn': '2 Joh', 'III Jn': '3 Joh', 'Jude': 'Jud',
            'Phlm': 'Filem', 'Philip': 'Fil'}

def ponomar_dag(b):
    """Onvoorwaardelijke lezingen van Ponomar voor dag b: {(dienst, soort): [(boek, nr, verzen)]}."""
    if not PONOMAR: return None
    x = os.path.join(PONOMAR, 'Ponomar/languages/xml')
    f = f'{x}/pentecostarion/{b + 1:02d}.xml' if b < 280 else f'{x}/triodion/{350 - b:02d}.xml'
    if not os.path.exists(f): return None
    uit = collections.defaultdict(list)
    for cid, cmd in re.findall(r'CId="([^"]+)"(?:[^/]*?Cmd="([^"]*)")?', open(f).read()):
        if cmd: continue
        lf = f'{x}/lives/{cid}.xml'
        if not os.path.exists(lf): continue
        try:
            root = ET.parse(lf).getroot()
        except ET.ParseError:
            continue
        for dienst_el in root.iter():
            for s in dienst_el.findall('SCRIPTURE'):
                if s.get('Cmd') or not s.get('Pericope'): continue
                bk, vz = s.get('Reading').split('_', 1)
                soort = 'A' if s.get('Type') == 'apostol' else 'E' if s.get('Type') == 'gospel' else ('E' if bk in ('Mt', 'Mk', 'Lk', 'Jn') else 'A')
                uit[(dienst_el.tag, soort)].append((PON_BOEK.get(bk, bk), int(re.match(r'\d+', s.get('Pericope')).group(0)), vz))
    return uit

# ---------------------------------------------------------------- paasrekening (juliaans)

def pasen(j):
    a, b, c = j % 4, j % 7, j % 19
    d = (19 * c + 15) % 30
    e = (2 * a + 4 * b - d + 34) % 7
    maand = (d + e + 114) // 31
    dag = (d + e + 114) % 31 + 1
    return maand, dag

def jdn(j, m, d):  # juliaanse kalender
    a = (14 - m) // 12; y = j + 4800 - a; mm = m + 12 * a - 3
    return d + (153 * mm + 2) // 5 + 365 * y + y // 4 - 32083

LETTERS = 'А Б В Г Д Є Ж Ѕ З И І К Л М Н О П Р С Т Ꙋ Ф Х Ѿ Ц Ч Ш Щ Ъ Ы Ь Ѣ Ю Ѫ Ѧ'.split()

def paasdag(m, d):  # 0 = 22 maart
    return d - 22 if m == 3 else d + 9

def datum(n):
    return (f'{n + 22} maart' if n <= 9 else f'{n - 9} april')

# ---------------------------------------------------------------- correcties op de Сказание

CORRECTIES = [
    (335, 'E', ('Mc', 11), ('Mc', 35),
     'De Сказание geeft «Евангелие Марка, зачало 11»; de tekst van het liturgische Evangelie zet bij Mc 8:27–31 '
     '(zatsjalo 35) «Суббота 5-я поста», het Typikon (hfdst. 49) geeft «Марка, зачало 35», en zo ook de lijst '
     'van Azboeka very en Ponomar.'),
]

# ---------------------------------------------------------------- hoofdprogramma

def main():
    evl, evkop, toon, geen, metten = parse_evangelie()
    correcties = []
    for l in evl:
        for (b, soort, oud, nieuw, reden) in CORRECTIES:
            if l['b'] == b and l['soort'] == soort and not l['rol'] and (l['boek'], l['nr']) == oud:
                l['boek'], l['nr'] = nieuw
                l['opm'] = (l.get('opm', '') + ' ' if l.get('opm') else '') + f'gecorrigeerd uit {oud[0]} {oud[1]}'
                correcties.append((b, soort, oud, nieuw, reden))
    apl, apkop = parse_apostel()
    zach, onb1 = laad_csv('zachala.csv')
    apos, onb2 = laad_csv('apostol.csv')
    verslag = []
    if onb1 or onb2:
        verslag.append('Niet herkende gebruiksaanduidingen in de CSV-bestanden (genegeerd):')
        verslag += ['  ' + g for g in sorted(set(onb1 + onb2))]

    zidx = collections.defaultdict(list)
    for r in zach: zidx[(r['boek'], int(r['nr']))].append(r)
    aidx = collections.defaultdict(list)
    for r in apos: aidx[(r['boek'], int(r['nr']))].append(r)

    rijen = []
    for l in evl:
        if l['soort'] == 'E' and l['boek']:
            r, hoe = kies_fragment(zidx[(l['boek'], l['nr'])], l['b'], l['dienst'], l['polu'], l['rol'])
            l['fragment'] = r['fragment'] if r else ''
            l['verzen'] = r['verzen'] if r else ''
            l['csv'] = hoe
        rijen.append(l)
    for l in apl:
        boeken = AP_BOEK[l['apboek']] if l['apboek'] else sorted({k[0] for k in aidx if k[1] == l['nr']})
        kand = [r for bk in boeken for r in aidx[(bk, l['nr'])]]
        if l['fr']:
            kand = [r for r in kand if r['fragment'] == l['fr']] or kand
        bks = sorted({r['boek'] for r in kand})
        if len(bks) > 1:
            # zelfde nummer in twee boeken: kies het boek waarvan een fragment op deze dag valt
            raak = sorted({r['boek'] for r in kand if any(d == l['b'] for d, _ in r['dagen'])})
            if len(raak) == 1: kand = [r for r in kand if r['boek'] == raak[0]]
            else: verslag.append(f'Dubbelzinnig Apostelnummer {l["nr"]} op dag {l["b"]}: {bks}')
        r, hoe = kies_fragment(kand, l['b'], l['dienst'], l['polu'], l['rol'])
        l['boek'] = r['boek'] if r else '?'
        l['fragment'] = r['fragment'] if r else ''
        l['verzen'] = r['verzen'] if r else ''
        l['csv'] = hoe
        rijen.append(l)

    # Ponomar
    pon_tel = collections.Counter()
    for l in rijen:
        l['ponomar'] = ''
        if not l.get('boek') or l['b'] in (348,) and l['dienst'].startswith(('lijden', 'uur')):
            pass
        p = ponomar_dag(l['b'])
        if p is None or not l.get('boek'):
            continue
        tag = {'liturgie': 'LITURGY', 'metten': 'MATINS', 'vespers': 'VESPERS'}.get(l['dienst'])
        alle = [x for (d, s), xs in p.items() if s == l['soort'] for x in xs]
        dezelfde = [x for (d, s), xs in p.items() if s == l['soort'] and d == tag for x in xs]
        if any(bk == l['boek'] and nr == l['nr'] for bk, nr, _ in alle):
            l['ponomar'] = 'ja'; pon_tel['ja'] += 1
        elif l['rol'] or not dezelfde:
            l['ponomar'] = '–'; pon_tel['geen gegevens'] += 1
        else:
            alle = dezelfde
            l['ponomar'] = 'nee: ' + '; '.join(f'{bk} {nr}' for bk, nr, _ in alle)
            pon_tel['nee'] += 1

    # omgekeerde controle: elk gebruik in de CSV moet een lezing in de Сказание hebben
    aanwezig = {(l['soort'], l.get('boek'), l['nr'], l['b']) for l in rijen}
    for soort, data in (('E', zach), ('A', apos)):
        for r in data:
            for b, dienst in r['dagen']:
                if b < 0: continue
                if (soort, r['boek'], int(r['nr']), b) not in aanwezig:
                    verslag.append(f'CSV-gebruik zonder lezing in de Сказание: {r["boek"]} {r["nr"]}{r["fragment"]} '
                                   f'({r["verzen"]}) op dag {b} [{dienst}] — «{r["beweeglijke_cyclus"]}»')
    for l in rijen:
        if l.get('boek') and l['csv'] not in ('dag', 'dag (meerdere)', 'aanvullend', 'eothinon'):
            verslag.append(f'Lezing zonder overeenkomend gebruik in de CSV: dag {l["b"]} {l["dienst"]} '
                           f'{l["boek"]} {l["nr"]}{" от полу" if l["polu"] else ""} ({l["csv"]})')
        if l['ponomar'].startswith('nee'):
            verslag.append(f'Ponomar wijkt af: dag {l["b"]} {l["dienst"]} {l["boek"]} {l["nr"]} — Ponomar: {l["ponomar"][5:]}')

    velden = ['b', 'dienst', 'soort', 'rol', 'boek', 'nr', 'fragment', 'verzen', 'polu', 'opm', 'incipit', 'csv', 'ponomar']
    rijen.sort(key=lambda l: (l['b'], l['soort']))
    with open(os.path.join(HIER, 'lezingen.csv'), 'w', newline='', encoding='utf-8') as f:
        w = csv.DictWriter(f, velden, extrasaction='ignore'); w.writeheader()
        for l in rijen:
            w.writerow({**l, 'polu': 'ja' if l.get('polu') else ''})
    with open(os.path.join(HIER, 'dagen.csv'), 'w', newline='', encoding='utf-8') as f:
        w = csv.writer(f); w.writerow(['b', 'kop_evangelie', 'kop_apostel', 'toon', 'geen_liturgie'])
        for b in range(350):
            w.writerow([b, evkop.get(b, ''), apkop.get(b, ''), toon.get(b, ''), 'ja' if b in geen else ''])
    with open(os.path.join(HIER, 'metten.csv'), 'w', newline='', encoding='utf-8') as f:
        w = csv.writer(f); w.writerow(['nr', 'boek', 'zatsjalo', 'verzen'])
        for n, bk, nr in metten:
            r = [x for x in zidx[(bk, nr)] if any(d == 'eothinon' for _, d in x['dagen'])] or zidx[(bk, nr)]
            w.writerow([n, bk, nr, r[0]['verzen'] if r else ''])

    # Lucaanse sprong en winterse herhaling
    paren = collections.defaultdict(set)
    for j in range(1941, 2473):
        m1, d1 = pasen(j); m2, d2 = pasen(j + 1)
        paren[paasdag(m1, d1)].add((paasdag(m2, d2), (jdn(j + 1, m2, d2) - jdn(j, m1, d1)) // 7))
    with open(os.path.join(HIER, 'sprong.csv'), 'w', newline='', encoding='utf-8') as f:
        w = csv.writer(f); w.writerow(['letter', 'pasen', 'pinksteren', 'zondag_na_kruisverheffing', 'N', 'lucas_vanaf', 'sprong'])
        for n in range(35):
            j = next(y for y in range(1941, 2473) if paasdag(*pasen(y)) == n)
            p = jdn(j, *pasen(j))
            kv = next(jdn(j, 9, d) for d in range(15, 22) if (jdn(j, 9, d) + 1) % 7 == 0)  # zondag
            N = (kv - p) // 7 - 7
            ma = kv + 1
            def jd2(x):  # jdn -> (maand, dag) in jaar j (juliaans)
                for mm in range(1, 13):
                    for dd in range(1, 32):
                        if jdn(j, mm, dd) == x: return mm, dd
            pm, pd = jd2(p + 49); km, kd = jd2(kv); lm, ld = jd2(ma)
            mnd = ['', 'jan', 'feb', 'mrt', 'apr', 'mei', 'jun', 'jul', 'aug', 'sep', 'okt', 'nov', 'dec']
            w.writerow([LETTERS[n], datum(n), f'{pd} {mnd[pm]}', f'{kd} {mnd[km]}', N, f'{ld} {mnd[lm]}', 17 - N])
    with open(os.path.join(HIER, 'winter.csv'), 'w', newline='', encoding='utf-8') as f:
        w = csv.writer(f); w.writerow(['letter', 'pasen', 'volgende', 'weken', 'M', 'N', 'herhaling_evangelie', 'herhaling_apostel'])
        for n in range(35):
            j = next(y for y in range(1941, 2473) if paasdag(*pasen(y)) == n)
            p = jdn(j, *pasen(j))
            kv = next(jdn(j, 9, d) for d in range(15, 22) if (jdn(j, 9, d) + 1) % 7 == 0)
            N = (kv - p) // 7 - 7
            groep = collections.defaultdict(list)
            for n2, weken in sorted(paren[n]):
                groep[weken].append(f'{LETTERS[n2]} {datum(n2)}')
            for weken, volg in sorted(groep.items()):
                M = weken - 17  # zondag van de tollenaar = Pasen' - 70 dagen = zondag (weken-10) na Pasen
                w.writerow([LETTERS[n], datum(n), '; '.join(volg), weken, M, N, M - N - 16, M - 33])
    verslag.append(f'Ponomar-controle: {dict(pon_tel)}')
    for c in correcties:
        verslag.append(f'Correctie dag {c[0]}: {c[2]} -> {c[3]}: {c[4]}')
    with open(os.path.join(HIER, 'correcties.csv'), 'w', newline='', encoding='utf-8') as f:
        w = csv.writer(f); w.writerow(['b', 'soort', 'oud', 'nieuw', 'toelichting'])
        for b, so, oud, nieuw, reden in correcties:
            w.writerow([b, so, f'{oud[0]} {oud[1]}', f'{nieuw[0]} {nieuw[1]}', reden])
    verslag.append(f'Paasparen in 1941–2472: {sum(len(v) for v in paren.values())}')
    open(os.path.join(HIER, 'controle.txt'), 'w', encoding='utf-8').write('\n'.join(verslag) + '\n')
    print(f'{len(rijen)} lezingen; verslag: {len(verslag)} regels')

if __name__ == '__main__':
    main()
