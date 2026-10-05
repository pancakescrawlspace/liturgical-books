"""Aanvullingen op de tekst van Azboeka very uit de kerkslavische tekst (../tipikon/bron), omgezet in
burgerlijk schrift. Azboeka very laat op een aantal plaatsen de kleine vespers weg («В субботу вечера,
на малей вечерни … и отпуст»), die in de druk van 2002 wel staan; zie bronnenlog en tipikon-civiel.typ.

Elke aanvulling: (pagina, na_kop, voor, ksl_van, ksl_tot, ksl_na)
  pagina   – pagina van Azboeka very (bron/N.html)
  na_kop   – tekst waarna gezocht wordt (kop of zinsdeel); de aanvulling komt in de eerste tekst daarna
  voor     – de aanvulling komt vóór deze woorden (hoofdletterongevoelig)
  ksl_van, ksl_tot – begin en einde (exclusief) van het kerkslavische stuk in bron/*.md
  ksl_na   – het kerkslavische stuk wordt gezocht na deze tekst (kop van de week e.d.)
"""
import os, re, json, difflib, unicodedata, collections

AANVULLINGEN = [
    ('49', 'притчи мытаря и фарисеа', 'на велицей вечерни', 'Въ сꙋббѡ́тꙋ ве́чера, на ма́лѣй вече́рни, стїхи̑ры воскрⷭ҇ны, и҆ бцⷣы по ѻ҆бы́чаю.', 'На вели́цѣй вече́рни, по предначина́тельномъ', 'при́тчи мытарѧ̀ и҆ фарїсе́а'),
    ('3',  'прилучится в неделю', 'на велицей вечерни предначинательный', 'на ма́лѣй вече́рни, на Гдⷭ҇и воззва́хъ', 'На вели́цѣй вече́рни предначина́тельный', ''),
    ('4',  'прилучится в неделю', 'на велицей вечерни, по кафисме', 'Въ сꙋббѡ́тꙋ ве́чера на ма́лѣй вече́рни пое́мъ', 'На вели́цѣй вече́рни, по каѳі́смѣ', ''),
    ('15', 'и восхощет настоятель', 'на велицей вечерни, по предначинательном', 'Пое́мъ на ма́лѣй вече́рни стїхи̑ры ст҃а́гѡ на д҃', 'На вели́цѣй вече́рни, по предначина́тельномъ ѱалмѣ̀, пое́мъ Бл҃же́нъ мꙋ́жъ, а҃', ''),
    ('24', 'и прочия дни', 'на велицей же вечерни', 'На ма́лѣй вече́рни, по бл҃гослове́нїи', 'На вели́цѣй же вече́рни, пре́жде', ''),
    ('49', 'притчи блуднаго сына', 'на велицей вечерни', 'Въ сꙋббѡ́тꙋ ве́чера, на ма́лѣй вече́рни, стїхи̑ры воскрⷭ҇ны, и҆ бцⷣы по ѻ҆бы́чаю.', 'На вели́цѣй вече́рни, по ѻ҆бы́чномъ стїхосло́вїи', 'при́тчи блꙋ́днагѡ сы́на'),
    ('49', 'Неделя Мясопустная', 'на велицей вечерни', 'Въ сꙋббѡ́тꙋ ве́чера, на ма́лѣй вече́рни, стїхи̑ры воскрⷭ҇ны, и҆ бцⷣы, по ѻ҆бы́чаю.', 'На вели́цѣй вече́рни, по ѻ҆бы́чномъ ѱалмѣ̀: Бл҃же́нъ', 'Недѣ́лѧ мѧсопꙋ́стнаѧ'),
    ('49', 'изгнание Адамово', 'на велицей вечерни', 'Въ сꙋббѡ́тꙋ ве́чера на ма́лѣй вече́рни, стїхи̑ры воскрⷭ҇ны, и҆ бцⷣы, по ѻ҆бы́чаю.', 'На вели́цѣй вече́рни, по ѻ҆бы́чномъ ѱалмѣ̀, пое́мъ Бл҃же́нъ мꙋ́жъ, каѳі́смꙋ', 'и҆згна́нїе а҆да́мово'),
    ('49', 'Неделя первая святых постов', 'на велицей вечерни', 'Въ сꙋббѡ́тꙋ ве́чера, на ма́лѣй вече́рни, ста́вимъ стїхѝ д҃', 'На вели́цѣй вече́рни, по предначина́тельномъ ѱалмѣ̀, пое́мъ: Бл҃же́нъ', 'правосла́вїе воспомина́етсѧ'),
    ('49', 'Неделя третия святых постов', 'на велицей вечерни', 'Въ сꙋббѡ́тꙋ ве́чера, на ма́лѣй вече́рни, стїхи̑ры на д҃, гла́съ ѕ҃.', 'На вели́цѣй вече́рни, по ѻ҆б', 'пра́зднꙋемъ чⷭ҇тна́гѡ'),
    ('50', 'Иосифа Праведнаго', 'на велицей вечерни', 'Въ сꙋббѡ́тꙋ ве́чера, на ма́лѣй вече́рни, стїхи̑ры воскрⷭ҇ны г҃, гла́съ в҃', 'На вели́цѣй вече́рни: Хрⷭ҇то́съ', 'і҆ѡ́сифа првⷣнагѡ'),
    ('50', 'по Пасце разслабленнаго', 'на велицей вечерни', 'Въ сꙋббѡ́тꙋ ве́чера, на ма́лѣй вече́рни, на Гдⷭ҇и воззва́хъ, стїхи̑ры воскрⷭ҇ны д҃. Сла́ва, гла́съ є҃', 'На вели́цѣй вече́рни, по ѻ҆бы́чномъ нача́лѣ', 'разсла́бленнагѡ'),
    ('50', 'по Пасце самаряныни', 'на велицей вечерни', 'Въ сꙋббѡ́тꙋ ве́чера, на ма́лѣй вече́рни, стїхи̑ры воскрⷭ҇ны д҃, гла́съ д҃', 'На вели́цѣй вече́рни, на Гдⷭ҇и воззва́хъ, ста́вимъ стїхѡ́въ і҃: И҆', 'самарѧны́ни'),
    ('50', 'иже в Никеи', 'на велицей вечерни', 'Въ сꙋббѡ́тꙋ ве́чера, на ма́лѣй вече́рни, на Гдⷭ҇и воззва́хъ стїхи̑ры воскрⷭ҇ны на д҃, гла́съ ѕ҃', 'На вели́цѣй вече́рни, Бл҃же́нъ мꙋ́жъ', 'въ нїке́и'),
    ('50', 'Неделя святыя пентикостии', 'на велицей вечерни', 'Въ сꙋббѡ́тꙋ ве́чера, на ма́лѣй вече́рни, на Гдⷭ҇и воззва́хъ, стїхи̑ры пра́здника, на д҃', 'На вели́цѣй вече́рни, ѻ҆бы́чное стїхосло́вїе', 'Недѣ́лѧ ст҃ы́ѧ пентїко́стїи'),
    ('61', 'с припевы их. Слава, храма: И ныне, Индикта.', 'ектении и отпуст, и час 1-й', 'Славосло́вїе вели́кое. По трист҃о́мъ тропа́рь і҆нді́кта', 'є҆ктєнїѝ и҆ ѿпꙋ́стъ, и҆ ча́съ а҃-й.', ''),
]


# Koppen waarvan Azboeka very de titel weglaat en de eerste zin van de tekst als titel neemt:
# (pagina, begin van de kop, begin van de eerste zin, ksl_van, ksl_tot). De titel komt uit de kerkslavische
# tekst; de eerste zin wordt weer gewone tekst.
KOPPEN = [
    ('61', 'Глава 14.', 'Поем службу храма святых триех', 'А҆́ще ли хра́мъ ст҃ы́хъ трїе́хъ ѻ҆́трѡкъ', '= ~Пое́мъ слꙋ́жбꙋ хра́ма ст҃ы́хъ трїе́хъ'),
]

# ------------------------------------------------------------------ omzetting naar burgerlijk schrift

TITLO = '\u0483'
GETAL = {'а':1,'в':2,'г':3,'д':4,'є':5,'ѕ':6,'з':7,'и':8,'ѳ':9,'і':10,'к':20,'л':30,'м':40,'н':50,'ѯ':60,
         'ѻ':70,'п':80,'ч':90,'р':100,'с':200,'т':300,'у':400,'ф':500,'х':600,'ѱ':700,'ѿ':800,'ц':900}
LETTERS = (('ᲂу','у'),('ѿ','от'),('Ѿ','От'),('ѣ','е'),('і','и'),('ї','и'),('ѡ','о'),('ѻ','о'),('ꙋ','у'),('ѧ','я'),
           ('ꙗ','я'),('ѯ','кс'),('ѱ','пс'),('ѳ','ф'),('ѵ','и'),('ѕ','з'),('є','е'),('Ѣ','Е'),('І','И'),('Ѡ','О'),
           ('Ѻ','О'),('Ꙋ','У'),('Ѧ','Я'),('Ꙗ','Я'),('Є','Е'),('Ѳ','Ф'),('Ѵ','И'),('Ѽ','О'),('ѽ','о'))

def zonder_tekens(t):
    """Combinerende tekens weg (accenten, ademtekens, titla), maar de breve van й behouden."""
    t = ''.join(c for c in unicodedata.normalize('NFD', t) if not unicodedata.combining(c) or c == '̆')
    return unicodedata.normalize('NFC', t)

def kaal(tok):
    """Kerkslavisch woord zonder accenten, ademtekens en titla (sleutel voor het woordenboek)."""
    return zonder_tekens(tok).lower()

def getal(tok):
    """Kerkslavisch cijfer (bv. «д҃», «а҃і», «а҃-й», «҂аѯ҃є») naar Arabisch; anders None.
    Strikt: de titla staat boven de voorlaatste letter, dus erna hoogstens één letter."""
    letters = ''.join(GETAL)
    m = re.fullmatch(r'(҂?)([' + letters + r']{1,2})' + TITLO + r'([' + letters + r']?)(-\w+)?', tok)
    if not m:
        return None
    reeks = m.group(2) + m.group(3)
    if m.group(1):
        n = 1000 * GETAL[reeks[0]] + sum(GETAL[c] for c in reeks[1:])
    else:
        n = sum(GETAL[c] for c in reeks)
    return str(n) + (m.group(4) or '')

def regels(tok):
    t = tok
    for a, b in LETTERS:
        t = t.replace(a, b)
    return re.sub(r'ъ$', '', zonder_tekens(t))

TEKENS = r'\ẁ-ͯ҃-҉ⷠ-ⷿ꙯-ꙿ'

def woordenboek(paginas, bouw):
    """Kerkslavische woordvorm -> (burgerlijke vorm van Azboeka very, aandeel met hoofdletter),
    uit de uitlijning van beide teksten (gelijke woorden en vervangingen van gelijke lengte, zodat ook
    afkortingen onder titla zoals «ст҃а́гѡ» → «святаго» erin komen)."""
    pad = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'woordenboek.json')
    if os.path.exists(pad):
        return json.load(open(pad, encoding='utf-8'))
    tel = collections.defaultdict(collections.Counter)
    for n in paginas:
        if not bouw.ksl_bestanden(n): continue
        ruw = ' '.join(open(os.path.join(bouw.KSL, f), encoding='utf-8').read() for f in bouw.ksl_bestanden(n))
        ruw = re.sub(r'<<[^>]*>>|\[\[[^\]]*\]\]|\[зрѝ\]|[=+~#]', ' ', ruw)
        kt = ruw.split(); W, ko = [], []
        for i, t in enumerate(kt):
            for w in bouw.woorden(bouw.norm_cu(t)): W.append(w); ko.append(i)
        ct = bouw.knoop_tekst(bouw.boek(os.path.join(bouw.HIER, 'bron', n + '.html'))).split(); C, co = [], []
        for i, t in enumerate(ct):
            for w in bouw.woorden(t): C.append(w); co.append(i)
        sm = difflib.SequenceMatcher(None, W, C, autojunk=False)
        paren = []
        for op, i1, i2, j1, j2 in sm.get_opcodes():
            if op == 'equal' or (op == 'replace' and i2 - i1 == j2 - j1 and i2 - i1 <= 3):
                paren += [(i1 + k, j1 + k) for k in range(i2 - i1)]
        for i, j in paren:
            ks = kaal(re.sub(r'[^' + TEKENS + ']', '', kt[ko[i]]))
            cs = re.sub(r'[^\w-]', '', ct[co[j]])
            if ks and cs: tel[ks][cs] += 1
    wb = {}
    for k, v in tel.items():
        laag = collections.Counter()
        for f, c in v.items(): laag[f.lower()] += c
        vorm, n = laag.most_common(1)[0]
        totaal = sum(v.values())
        if n >= 2 or totaal == 1:
            hoofd = sum(c for f, c in v.items() if f[:1].isupper()) / totaal
            wb[k] = [vorm, round(hoofd, 2)]
    json.dump(wb, open(pad, 'w', encoding='utf-8'), ensure_ascii=False, indent=0, sort_keys=True)
    return wb

# Afkortingen die het woordenboek niet kent (niet in de uitgelijnde tekst gevonden).
HANDMATIG = {'праоческую': 'праотеческую'}

def burgerlijk(ksl, wb, onbekend=None):
    """Kerkslavisch fragment (cu-md) naar Typst-markup in burgerlijk schrift."""
    ksl = re.sub(r'<<[^>]*>>|\[\[[^\]]*\]\]', ' ', ksl).replace('+', '')
    uit = []
    for deel in re.split(r'(=[^=]+=)', ksl):
        rood = deel.startswith('=') and deel.endswith('=') and len(deel) > 1
        if rood: deel = deel[1:-1]
        stukken = []
        for tok in re.findall(r'\[зрѝ\]|~?[' + TEKENS + r'ᲈ҂-]+|[^\w\s]+|\s+', deel):
            if tok == '[зрѝ]': stukken.append('#zri '); continue
            if not tok.strip() or not re.search(r'\w', tok):
                stukken.append(re.sub(r'([\\#\[\]*_$<>@`/~=])', r'\\\1', tok)); continue
            rode_letter = tok.startswith('~'); tok = tok.lstrip('~')
            k = kaal(tok)
            if regels(tok).lower() in HANDMATIG:
                w = HANDMATIG[regels(tok).lower()]
                stukken.append('#r[' + w[0] + ']' + w[1:] if rode_letter else w); continue
            g = None if k in wb else getal(tok)
            if g is not None:
                w = g
            elif k in wb:
                w, hoofd = wb[k]
                # hoofdletter: als in de bron, of als Azboeka very het woord vrijwel altijd zo schrijft
                if tok[:1].isupper() or hoofd >= 0.9: w = w[:1].upper() + w[1:]
            else:
                w = regels(tok)
                if onbekend is not None and (TITLO in tok or re.search('[ⷠ-ⷿ]', tok)):
                    onbekend.append(tok)
                if tok[:1].isupper(): w = w[:1].upper() + w[1:]
            if rode_letter and w: w = '#r[' + w[0] + ']' + w[1:]
            stukken.append(w)
        tekst = ''.join(stukken)
        uit.append('#r[' + tekst + ']' if rood and tekst.strip() else tekst)
    return re.sub(r'\s+', ' ', ''.join(uit)).strip()
