"""Saját tartások és cselekvések a mellékszereplőknek (Virág, 2026-12-29: „jöjjön le, hogy mit csinál a karakter, legyen egy-két akciója, egyértelműsítően”).
Minden figura a meglévő lapjáról kapja a fejét és a ruhája színeit, így ugyanaz az ember marad; a test itt új tartásba áll.
Váz: csípő, váll, két kéz és két láb célpontja; a könyök és a térd ebből adódik, így a végtag sosem válhat le.
Futtatás a game/ mappából: python3 tools/tartasok.py → art/tartas/<nev>.png (vízszintes szalag) és scripts/tartas_adat.gd"""
import glob, math, re, sys
from collections import Counter
from PIL import Image, ImageDraw
SS = 4
W, H, OX, OY = 112, 128, 48, 123      # a képkocka, benne a talp helye
def lum(c): return c[0] * .3 + c[1] * .59 + c[2] * .11
def hx(s): return tuple(int(s[i:i + 2], 16) for i in (0, 2, 4)) + (255,)
def mix(a, b, t): return tuple(round(a[i] + (b[i] - a[i]) * t) for i in range(3)) + (255,)

class Alak:
    """a meglévő lap álló kockája: fej és színek"""
    def __init__(s, nev, alj=-22, haj=0):
        t = open(f'art/fejezet1/{nev}.tres').read()
        subs = dict(re.findall(r'id="([^"]+)"\]\natlas = [^\n]+\nregion = Rect2\(([^)]+)\)', t))
        m = [a for a in re.finditer(r'"frames": \[(.*?)\],.*?"name": &"(\w+)"', t, re.S) if a[2] == 'idle'][0]
        r = [int(float(v)) for v in subs[re.findall(r'SubResource\("([^"]+)"\)', m[1])[0]].split(',')]
        im = Image.open(re.search(r'path="res://([^"]+png)"', t)[1]).convert('RGBA').crop((r[0], r[1], r[0] + r[2], r[1] + r[3]))
        bb = im.getbbox(); s.mag = bb[3] - bb[1]; s.gy = r[2] == 48; cx = r[2] // 2; talp = bb[3] - 1
        s.k = s.mag / 56.0
        f = s.fejh = 10 if s.gy else 12      # a fej magassága a nyakkal
        s.fej = Image.new('RGBA', im.size); s.fej.paste(im.crop((0, 0, r[2], bb[1] + f)), (0, 0))
        if haj:      # a vállra omló haj is a fejhez tartozik
            sz = Counter(im.getpixel((x, y)) for y in range(bb[1], bb[1] + f) for x in range(bb[0], cx) if im.getpixel((x, y))[3])
            hajsz = {c for c, _ in sz.most_common(4) if c[0] - c[2] < 200}
            for y in range(bb[1] + f, bb[1] + f + haj):
                for x in range(bb[0], cx + 1):
                    if im.getpixel((x, y)) in hajsz: s.fej.putpixel((x, y), im.getpixel((x, y)))
        s.fejo = (cx, bb[1] + f)      # a nyak töve a lapon
        s.vall = -(talp - (bb[1] + f)) - 0.0
        def negy(y0, y1, x0=bb[0], x1=bb[2]):
            c = Counter(im.getpixel((x, y)) for y in range(y0, y1) for x in range(x0, x1) if im.getpixel((x, y))[3])
            l = sorted([a for a, _ in c.most_common(4)], key=lum)
            if len(l) < 4: l = l + [l[-1]] * (4 - len(l))
            return l
        v = bb[1] + f
        g = 0.72 if s.gy else 1
        s.felso = negy(v + 2, v + round(12 * g), cx - 4, cx + 6)
        s.nadrag = negy(talp - round(12 * s.k), talp - round(4 * s.k))
        s.cipo = negy(talp - 1, talp + 1)
        b = Counter(im.getpixel((x, y)) for y in range(bb[1] + 4, bb[1] + f - 1) for x in range(cx + 2, bb[2]) if im.getpixel((x, y))[3] and im.getpixel((x, y))[0] > im.getpixel((x, y))[2] + 40)
        l = sorted([a for a, _ in b.most_common(3)], key=lum); s.bor = (l + [l[-1]] * 3)[:3] if l else [hx('b07a60'), hx('d09a78'), hx('e4b894')]
        s.alj = alj

def ik(a, b, l1, l2, irany):
    dx, dy = b[0] - a[0], b[1] - a[1]; d = math.hypot(dx, dy); m = l1 + l2 - .01
    if d > m: b = (a[0] + dx * m / d, a[1] + dy * m / d); d = m
    d = max(d, abs(l1 - l2) + .01, .01)
    c = (l1 * l1 + d * d - l2 * l2) / (2 * l1 * d); al = math.acos(max(-1, min(1, c))) * irany
    t = math.atan2(b[1] - a[1], b[0] - a[0]) + al
    return (a[0] + l1 * math.cos(t), a[1] + l1 * math.sin(t)), b

class Kep:
    def __init__(s): s.im = Image.new('RGBA', (W, H)); s.p = s.im.load()
    def maszk(s, polik=(), rud=()):
        m = Image.new('L', (W * SS, H * SS)); d = ImageDraw.Draw(m); q = lambda p: ((p[0] + OX + .5) * SS, (p[1] + OY + .5) * SS)
        for a in polik: d.polygon([q(p) for p in a], fill=255)
        for (a, b, r1, r2) in rud:      # elkeskenyedő tag két lekerekített véggel
            A, B = q(a), q(b); t = math.atan2(B[1] - A[1], B[0] - A[0]) + math.pi / 2; r1 *= SS; r2 *= SS
            d.polygon([(A[0] + r1 * math.cos(t), A[1] + r1 * math.sin(t)), (B[0] + r2 * math.cos(t), B[1] + r2 * math.sin(t)), (B[0] - r2 * math.cos(t), B[1] - r2 * math.sin(t)), (A[0] - r1 * math.cos(t), A[1] - r1 * math.sin(t))], fill=255)
            for P, r in ((A, r1), (B, r2)): d.ellipse((P[0] - r, P[1] - r, P[0] + r, P[1] + r), fill=255)
        k = m.resize((W, H), Image.BOX).load(); return {(x, y) for y in range(H) for x in range(W) if k[x, y] >= 122}
    def fest(s, m, sz, elso=True):
        """soronként: hátul sötét, elöl egy világos szél (a meglévő figurák módján). elso=False: a túlsó oldali tag, egy árnyalattal sötétebb"""
        sor = {}
        for x, y in m: sor.setdefault(y, []).append(x)
        for y, xs in sor.items():
            xs.sort(); n = len(xs)
            for i, x in enumerate(xs):
                j = 0 if i < n * .3 else (2 if i < n - 1 or n < 4 else 3)
                if j == 2: j = 1 if i < n * .5 else 2
                if not elso: j = max(0, j - 2)
                s.p[x, y] = sz[j]
    def r(s, x, y, w, h, c):
        for i in range(w):
            for j in range(h):
                X, Y = round(x) + OX + i, round(y) + OY + j
                if 0 <= X < W and 0 <= Y < H: s.p[X, Y] = hx(c) if isinstance(c, str) else c

def ember(a, csipo=(0, -25), dol=0.0, labe=(4, 0), labh=(-3, 0), keze=None, kezh=None, fejd=(0, 0), fejf=False, konyok=(1, 1), terd=(-1, -1), targy=None, targyh=None, kez_elol=True, ul=False, szoknya=False, tuk=False):
    """labe/labh: a közelebbi és a túlsó talp; keze/kezh: a két kéz helye (None: lelóg); dol: előredőlés képpontban a vállnál"""
    k = Kep(); g = a.k; S = lambda p: (p[0] * g, p[1] * g)
    c = S(csipo); torzs = (-a.vall) / g - 25      # a váll magassága a csípő fölött
    v = (c[0] + dol * g, c[1] - (torzs - 1.5 - abs(dol) * .12) * g)
    if keze is None: keze = (csipo[0] + dol * .4 - 1, csipo[1] + 2)
    if kezh is None: kezh = (csipo[0] + dol * .4 + 3, csipo[1] + 2)
    fl, al = 12.0 * g, 12.0 * g; fk = 9.5 * g
    vh, ve = (v[0] + 1.6 * g, v[1] + 2 * g), (v[0] - 1.0 * g, v[1] + 2 * g)
    def lab(t, kozel, h):
        b = (S(t)[0], S(t)[1] - 1.6); ko, b = ik(h, b, fl, al, terd[0 if kozel else 1])
        m = k.maszk(rud=[(h, ko, 3.3 * g, 2.6 * g), (ko, b, 2.6 * g, 1.9 * g)]); k.fest(m, a.nadrag, kozel)
        x, y = b
        m = k.maszk(polik=[[(x - 2.6 * g, y - .4), (x + 1.6 * g, y - .4), (x + 5.0 * g, y + 1.0), (x + 5.0 * g, y + 2.1), (x - 2.6 * g, y + 2.1)]]); k.fest(m, a.cipo, kozel)
    def kar(t, kozel, h):
        ko, b = ik(h, S(t), fk, fk, konyok[0 if kozel else 1])
        rov = getattr(a, 'rov', False)      # rövid ujj: a könyöktől csupasz kar
        if rov: k.fest(k.maszk(rud=[(ko, b, 1.7 * g, 1.3 * g)]), [a.bor[0], a.bor[0], a.bor[1], a.bor[2]], kozel)
        m = k.maszk(rud=[(h, ko, 2.5 * g, 2.1 * g)] if rov else [(h, ko, 2.5 * g, 2.1 * g), (ko, b, 2.1 * g, 1.5 * g)])
        if kozel:      # a kar a testtől egy sötét vonallal válik el
            for x, y in m:
                for d in ((-1, 0), (0, 1), (1, 0)):
                    if (x + d[0], y + d[1]) not in m and (x + d[0], y + d[1]) in test: k.p[x + d[0], y + d[1]] = a.felso[0]
        k.fest(m, a.felso, kozel)
        t = math.atan2(b[1] - ko[1], b[0] - ko[0]); q = (b[0] + 1.6 * g * math.cos(t), b[1] + 1.6 * g * math.sin(t))
        for x, y in k.maszk(rud=[(b, q, 1.45 * g + .15, 1.45 * g + .15)]): k.p[x, y] = a.bor[1 if kozel else 0]
        return q
    lab(labh, False, (c[0] + .8 * g, c[1])); test = set()
    if kezh != 'hat': kh = kar(kezh, False, vh); targyh and targyh(k, kh)
    lab(labe, True, (c[0] - .8 * g, c[1]))
    al_ = a.alj * g      # meddig ér a kabát
    P = [(v[0] - 4.2 * g, v[1] + 1.2 * g), (v[0] - 1.6 * g, v[1] - 1.6 * g), (v[0] + 2.2 * g, v[1] - 1.6 * g), (v[0] + 4.6 * g, v[1] + 2.2 * g), (v[0] * .45 + c[0] * .55 + 5.2 * g, (v[1] + c[1]) / 2), (c[0] + 4.6 * g, c[1] + 1.5 * g)]
    if ul: P += [(c[0] + 1, c[1] + 4 * g), (c[0] - 4.6 * g, c[1] + 3 * g)]
    else: P += [(c[0] + 5.2 * g, c[1] + 25 * g + al_), (c[0] - 5.0 * g, c[1] + 25 * g + al_)]
    if szoknya:      # derék, alatta bővülő szoknya
        P = P[:4] + [(v[0] * .4 + c[0] * .6 + 3.4 * g, c[1] - 5 * g), (c[0] + 4.6 * g, c[1]), (c[0] + 8.0 * g, c[1] + 25 * g + al_), (c[0] - 8.4 * g, c[1] + 25 * g + al_)]
    P += [(c[0] - 4.8 * g, c[1]), ((v[0] * .4 + c[0] * .6 - 3.0 * g, c[1] - 5 * g) if szoknya else (v[0] * .5 + c[0] * .5 - 3.8 * g, (v[1] + c[1]) / 2))]
    test = k.maszk(polik=[P]); k.fest(test, a.felso)
    alja = max(y for _, y in test)
    for x, y in test:
        if y == alja: k.p[x, y] = a.felso[0]
    # fej
    f = a.fej.transpose(Image.FLIP_LEFT_RIGHT) if fejf else a.fej
    fx = round(v[0] + fejd[0]) + OX - a.fejo[0] + (1 if fejf else 0); fy = round(v[1] - 1.0 * g + fejd[1]) + OY - a.fejo[1]
    for x, y in k.maszk(rud=[((v[0], v[1] - .5), (v[0] + fejd[0] + (-.5 if fejf else .5), v[1] - 3 * g + min(0, fejd[1])), 1.9 * g, 1.9 * g)]): k.p[x, y] = a.bor[0]
    k.im.alpha_composite(f, (fx, fy)) if fx >= 0 and fy >= 0 else None
    k.p = k.im.load()
    k.fejh = (v[0] + fejd[0], v[1] - 1 + fejd[1])
    if not kez_elol and targy: targy(k, None)
    kk = kar(keze, True, ve)
    if kez_elol and targy: targy(k, kk)
    if tuk: k.im = k.im.transpose(Image.FLIP_LEFT_RIGHT)
    return k.im
# --- tárgyak
def telefon(vil, dx=0, dy=-4):
    def f(k, p): k.r(p[0] + dx, p[1] + dy, 3, 5, '14161f'); k.r(p[0] + dx + (0 if dx < 0 else 1), p[1] + dy + 1, 2, 3, 'bfe4ff' if vil else '88b4d8')
    return f
def bogre(k, p): k.r(p[0], p[1] - 3, 4, 4, 'ece6d8'); k.r(p[0], p[1] - 3, 1, 4, 'b8b0a4'); k.r(p[0], p[1] - 3, 4, 1, '6a4636')
def kaspo(x, y, w, h, *c): return lambda k, p: [k.r(p[0] + x, p[1] + y, w, h, c[0])] + [k.r(p[0] + a, p[1] + b, e, f, g) for a, b, e, f, g in c[1:]]

A = {}
def ad(nev, alak, kockak, ido):      # ido: [[kocka, másodperc], …], a végén elölről
    A[nev] = (alak, kockak, ido)
def E(a, **k): return (a, k)
OR, EL = Alak('or', -24), Alak('elado', -22)
# 1. az őr: könyökkel a pultnak dőlve, keresztbe tett lábbal, tartja és görgeti a telefont, amit az eladó felé fordít
P = dict(csipo=(0, -25), dol=6, labe=(-7, 0), labh=(-1, 0), terd=(-1, -1), kezh=(22, -44), konyok=(1, -1))
ad('or_duma', OR, [
    E(OR, **P, keze=(20, -47), targy=telefon(1, 1)), E(OR, **P, keze=(20, -46), fejd=(0, 1), targy=telefon(0, 1)),
    E(OR, **(P | dict(dol=5)), keze=(18, -47), fejd=(-1, -1), targy=telefon(1, 1)), E(OR, **(P | dict(dol=7)), keze=(23, -48), fejd=(1, 0), targy=telefon(1, 1)),
    E(OR, **P, keze=(13, -40), fejd=(1, 2), targy=telefon(1, 1))],
   [[0, 1.6], [3, 1.5], [1, .18], [3, .5], [2, .16], [0, .16], [2, .16], [0, .16], [2, .3], [4, 1.1], [1, .16], [4, .5], [1, .16], [4, .7]])
# 2. az eladó: két könyökkel a pulton, odahajol a telefonhoz, kacag, legyint
P = dict(csipo=(-4, -24), dol=8, labe=(-3, 0), labh=(-6, 0), kezh=(16, -31), konyok=(1, 1))
ad('elado_duma', EL, [E(EL, **P, keze=(13, -45), fejd=(1, 1)), E(EL, **(P | dict(dol=10)), keze=(15, -45), fejd=(2, 2)), E(EL, **(P | dict(dol=5)), keze=(11, -47), fejd=(-1, -1)), E(EL, **P, keze=(17, -40), fejd=(-1, 0)), E(EL, **P, keze=(17, -44), fejd=(-1, 0))],
   [[0, 1.4], [1, 1.8], [0, .3], [2, .16], [0, .16], [2, .16], [0, .16], [2, .5], [3, .2], [4, .2], [3, .2], [4, .3], [0, 1.0], [1, 1.2]])
# 3. kalapos úr újságot olvas, lapoz, fölnéz a táblára
UR = Alak('vevo_a', -17)
def ujsag(l):
    def f(k, p):
        x, y = p[0], p[1]
        if l < 2:
            k.r(x - 1, y - 10, 10, 13, 'd8d2c4'); k.r(x + 3, y - 10, 1, 13, 'a8a296'); k.r(x, y - 9, 3, 2, '4a4856'); k.r(x + 5, y - 9, 3, 1, '4a4856'); [k.r(x + 5, y - 7 + i * 2, 3, 1, '8c8896') for i in range(4)]; [k.r(x, y - 5 + i * 2, 2, 1, '8c8896') for i in range(3)]
            if l: k.r(x + 5, y - 12, 3, 13, 'ece6d8')
        else: k.r(x - 1, y - 2, 11, 5, 'd8d2c4'); k.r(x, y - 1, 8, 1, '8c8896'); k.r(x + 1, y + 1, 7, 1, '8c8896')
    return f
P = dict(labe=(3, 0), labh=(-3, 0), konyok=(1, 1), dol=1)
ad('vevo_a_ujsag', UR, [E(UR, **P, keze=(11, -36), kezh=(14, -36), fejd=(0, 1), targy=ujsag(0)), E(UR, **P, keze=(14, -39), kezh=(14, -36), fejd=(0, 1), targy=ujsag(1)), E(UR, **P, keze=(10, -30), kezh=(13, -30), fejd=(-1, -1), targy=ujsag(2))],
   [[0, 3.2], [1, .25], [0, 2.6], [2, 1.8], [0, 1.6], [1, .25]])
# 4. a néni pogácsát eszik a szatyrából: belenyúl, harap, letörli a morzsát
NE = Alak('neni', -13)
def szatyor(k, p): k.r(p[0] - 4, p[1] + 5, 9, 10, '3a6a5c'); k.r(p[0] - 4, p[1] + 5, 2, 10, '28483f'); k.r(p[0] - 4, p[1] + 5, 9, 1, '6a9a84'); k.r(p[0] - 2, p[1] + 1, 1, 5, '28483f'); k.r(p[0] + 2, p[1] + 1, 1, 5, '28483f'); k.r(p[0], p[1] + 8, 3, 3, 'e0c064')
pogi = kaspo(0, -2, 3, 3, 'd8a050', (0, -2, 3, 1, 'f0c878'))
P = dict(labe=(3, 0), labh=(-3, 0), dol=2, kezh=(11, -26), targyh=szatyor, konyok=(1, 1))
ad('neni_eszik', NE, [E(NE, **P, keze=(9, -33), targy=pogi), E(NE, **P, keze=(8, -43), fejd=(0, 1), targy=pogi), E(NE, **P, keze=(11, -22), fejd=(1, 2)), E(NE, **P, keze=(9, -30), fejd=(0, 0))],
   [[0, 1.0], [1, .5], [0, 1.4], [1, .5], [0, 1.6], [1, .6], [3, .16], [0, .16], [3, .8], [2, .9], [0, .8]])
# 5. telefonáló kolléga: fülén a készülék, a másik kezével magyaráz
for n, al in (('kollega', -22), ('vevo_b', -22), ('kollega_de', -22)):
    a = Alak(n, al); P = dict(labe=(4, 0), labh=(-3, 0), keze=(1, -45), konyok=(1, 1), targy=lambda k, p: (k.r(p[0] - 1, p[1] - 3, 2, 5, '14161f'), k.r(p[0] - 1, p[1] - 3, 1, 5, '3a3e50')))
    ad(n + '_telefon', a, [E(a, **P, kezh=(12, -32)), E(a, **P, kezh=(15, -38), fejd=(0, -1)), E(a, **P, kezh=(15, -30), fejd=(1, 1)), E(a, **(P | dict(dol=-1)), kezh=(4, -24), fejd=(-1, 0))],
       [[0, .5], [1, .3], [2, .3], [1, .3], [0, .6], [3, 1.6], [0, .3], [1, .5], [0, .3], [3, 2.2]])
# 6. kávézó kolléga: kavar, fúj, kortyol
KD = Alak('kollega_de', -22); P = dict(labe=(4, 0), labh=(-3, 0), konyok=(1, 1))
ad('kollega_de_kave', KD, [E(KD, **P, kezh=(10, -33), targyh=bogre, keze=(11, -37)), E(KD, **P, kezh=(10, -33), targyh=bogre, keze=(13, -37)), E(KD, **(P | dict(dol=-1)), keze=(8, -43), kezh=(1, -24), fejd=(0, -1), targy=bogre), E(KD, **P, keze=(10, -33), kezh=(1, -24), targy=bogre)],
   [[0, .2], [1, .2], [0, .2], [1, .2], [0, .2], [1, .2], [3, 1.4], [2, .9], [3, 2.0], [2, .7], [3, 1.6]])
# 7. a gang két szomszédja: a néni a szája elé tett kézzel súg, aztán legyint; a bácsi rágyújt, hümmög
SA, SB = Alak('szomszed_a', -12), Alak('szomszed_b', -21)
P = dict(labe=(3, 0), labh=(-3, 0), konyok=(1, 1))
ad('szomszed_a_sug', SA, [E(SA, **(P | dict(dol=4)), keze=(12, -42), kezh=(8, -29), fejd=(1, 1)), E(SA, **(P | dict(dol=4)), keze=(13, -43), kezh=(8, -29), fejd=(2, 1)), E(SA, **P, keze=(14, -36), kezh=(6, -30)), E(SA, **P, keze=(15, -30), kezh=(6, -30), fejd=(0, -1)), E(SA, **P, keze=(6, -31), kezh=(8, -30))],
   [[0, .5], [1, .4], [0, .4], [1, .7], [0, .5], [2, .2], [3, .25], [2, .2], [3, .5], [4, 2.0]])
cigi = kaspo(1, -1, 3, 1, 'ece6d8', (4, -1, 1, 1, 'f08048'))
ad('szomszed_b_cigi', SB, [E(SB, **P, keze=(9, -27), kezh=(-3, -26), targy=cigi), E(SB, **(P | dict(dol=-1)), keze=(8, -44), kezh=(-3, -26), targy=cigi), E(SB, **P, keze=(9, -28), kezh=(-3, -26), fejd=(1, 1), targy=cigi)],
   [[0, 1.5], [1, .9], [0, .7], [2, .2], [0, .25], [2, .2], [0, 2.4]])
# 8. a kinti bolt vevői: összehasonlít két üveget; messzire tartva olvassa a feliratot; a csuklóját szagolgatja; a pénztáros húzza le az árut
def uveg(c, d): return kaspo(0, -5, 3, 6, c, (0, -5, 1, 6, d), (1, -7, 1, 2, 'd8ccb4'))
a = Alak('flida_nola', -20, 8); P = dict(labe=(3, 0), labh=(-3, 0), konyok=(1, 1))
ad('flida_nola_valogat', a, [E(a, **P, keze=(11, -37), kezh=(14, -30), targy=uveg('3a8a98', '2a6470'), targyh=uveg('b04a6a', '7a3048')), E(a, **P, keze=(11, -29), kezh=(14, -39), fejd=(0, 1), targy=uveg('3a8a98', '2a6470'), targyh=uveg('b04a6a', '7a3048')), E(a, **P, keze=(11, -33), kezh=(14, -34), fejd=(-1, -1), targy=uveg('3a8a98', '2a6470'), targyh=uveg('b04a6a', '7a3048'))], [[0, 1.2], [1, 1.3], [0, .8], [1, .7], [2, 1.6]])
a = Alak('flida_ur', -20)
ad('flida_ur_olvas', a, [E(a, **(P | dict(dol=-1)), keze=(17, -40), kezh=(0, -25), fejd=(-1, 0), targy=uveg('d8a050', 'a87434')), E(a, **(P | dict(dol=2)), keze=(12, -41), kezh=(0, -25), fejd=(1, 0), targy=uveg('d8a050', 'a87434')), E(a, **P, keze=(15, -40), kezh=(9, -46), targy=uveg('d8a050', 'a87434'))], [[1, 1.0], [0, 2.2], [2, .8], [0, 1.6]])
a = Alak('flida_voros', -20)
ad('flida_voros_szagol', a, [E(a, **P, keze=(9, -32), kezh=(12, -31)), E(a, **P, keze=(11, -34), kezh=(12, -31)), E(a, **(P | dict(dol=2)), keze=(8, -43), kezh=(4, -28), fejd=(0, 1)), E(a, **(P | dict(dol=-1)), keze=(8, -36), kezh=(4, -28), fejd=(-1, -1))], [[0, .25], [1, .25], [0, .25], [1, .3], [2, 1.3], [3, 1.3], [2, .9], [3, 1.6]])
a = Alak('flida_penz', -20)
ad('flida_penz_huz', a, [E(a, **P, keze=(8, -31), kezh=(16, -31), targyh=uveg('5a9a6a', '3c6c4a')), E(a, **P, keze=(12, -30), kezh=(12, -31), fejd=(0, 1)), E(a, **P, keze=(4, -30), kezh=(9, -30), fejd=(0, 1), targy=uveg('5a9a6a', '3c6c4a'))], [[0, .5], [1, .3], [2, .6], [1, .3]])
# 9. az óvoda: az óvónő tapsol, mutat; a gyerekek kockát raknak, autóznak, rajzolnak
a = Alak('ovono', -14); P = dict(labe=(3, 0), labh=(-3, 0), konyok=(1, 1))
ad('ovono_int', a, [E(a, **P, keze=(10, -37), kezh=(12, -37)), E(a, **P, keze=(7, -37), kezh=(15, -37)), E(a, **(P | dict(dol=2)), keze=(17, -40), kezh=(-1, -27)), E(a, **(P | dict(dol=2)), keze=(17, -44), kezh=(-1, -27), fejd=(0, -1)), E(a, **P, keze=(-3, -28), kezh=(6, -28))], [[1, .16], [0, .16], [1, .16], [0, .16], [1, .16], [0, .3], [4, 1.6], [2, .22], [3, .22], [2, .22], [3, .5], [4, 2.4]])
G = dict(csipo=(-3, -11), dol=6, labe=(-7, 0), labh=(3, 0), terd=(-1, -1), konyok=(1, 1))
def kocka(n):
    def f(k, p):
        for i, c in enumerate(('c84a4a', '4a7ab0', 'e0b040', '5a9a5a')[:n]): k.r(12 + (i % 2), -3 - i * 4 + 0, 4, 4, c); k.r(12 + (i % 2), -3 - i * 4, 1, 4, mix(hx(c), (20, 16, 40), .3))
    return f
a = Alak('ovis_a', -19)
ad('ovis_a_epit', a, [E(a, **G, keze=(13, -5), kezh=(8, -6), targy=kocka(2)), E(a, **G, keze=(13, -14), kezh=(8, -6), fejd=(1, 1), targy=kocka(3)), E(a, **G, keze=(4, -6), kezh=(8, -6), targy=kocka(3)), E(a, **G, keze=(13, -20), kezh=(8, -8), fejd=(1, 0), targy=kocka(4)), E(a, **(G | dict(dol=2)), keze=(3, -14), kezh=(8, -20), fejd=(0, -1), targy=kocka(4))],
   [[0, .8], [1, .6], [2, .9], [3, .7], [4, 1.8], [2, .5], [0, .5]])
def auto(x): return lambda k, p: [k.r(x, -4, 9, 3, 'd84a3a'), k.r(x + 2, -6, 4, 2, 'e87a5a'), k.r(x + 3, -6, 2, 2, 'bfe4ff'), k.r(x + 1, -1, 2, 2, '1c1c2e'), k.r(x + 6, -1, 2, 2, '1c1c2e')]
a = Alak('ovis_b', -19)
ad('ovis_b_auto', a, [E(a, **(G | dict(dol=4 + i * 2)), keze=(8 + i * 4, -6), kezh=(5, -2), fejd=(i // 2, 0), targy=auto(5 + i * 4)) for i in range(4)], [[0, .14], [1, .14], [2, .14], [3, .5], [2, .14], [1, .14], [0, .5], [1, .1], [2, .1], [3, .1], [2, .1], [1, .1], [0, 1.0]])
a = Alak('ovis_c', -19)
def baba(y): return lambda k, p: [k.r(p[0] - 1, p[1] - 3 + y, 4, 5, 'd87aa0'), k.r(p[0], p[1] - 6 + y, 3, 3, 'e4b894'), k.r(p[0], p[1] - 7 + y, 3, 1, 'e8c04c')]
P = dict(labe=(3, 0), labh=(-3, 0), konyok=(1, 1))
ad('ovis_c_ringat', a, [E(a, **(P | dict(csipo=(0, -25))), keze=(7, -31), kezh=(9, -30), fejd=(0, 1), targy=baba(0)), E(a, **(P | dict(csipo=(1, -25), dol=1)), keze=(7, -32), kezh=(9, -31), fejd=(0, 1), targy=baba(0)), E(a, **P, keze=(7, -36), kezh=(9, -35), fejd=(0, 0), targy=baba(0))], [[0, .5], [1, .5], [0, .5], [1, .5], [2, 1.2]])

# --- a nyaraló: Ute iszik, Uwe nyújt, Ingrid labdát pattogtat, Heidi jégkrémet eszik
def pohar(k, p): k.r(p[0], p[1] - 7, 5, 8, 'bcd4dc'); k.r(p[0], p[1] - 5, 5, 6, 'e8a040'); k.r(p[0], p[1] - 7, 1, 8, 'eef6f8'); k.r(p[0] + 3, p[1] - 11, 1, 6, 'd84a4a')
def jeg(k, p): k.r(p[0] + 1, p[1] - 3, 2, 5, 'd8b088'); k.r(p[0], p[1] - 11, 4, 8, 'e0607a'); k.r(p[0], p[1] - 11, 1, 8, 'f49aa8'); k.r(p[0] + 1, p[1] - 12, 2, 1, 'e0607a')
def labda(x, y):
    def f(k, p):
        k.fest(k.maszk(rud=[((x, y), (x + .1, y), 4.6, 4.6)]), P4('8a2a34', 'c23c44', 'e0584e', 'f08a70')); k.r(x - 4, y, 9, 1, 'f4ecd8')
    return f
def P4(*c): return [hx(x) for x in c]
P = dict(csipo=(0, -25), labe=(4, 0), labh=(-3, 0))
R = P | dict(szoknya=True)
a = Alak('ute_nagy', -12, 10); a.rov = True; ad('ute_iszik', a, [E(a, **R, keze=(8, -32), targy=pohar), E(a, **R, keze=(8, -42), fejd=(0, 0), targy=pohar), E(a, **R, keze=(9, -30), kezh=(6, -40), targy=pohar), E(a, **R, keze=(8, -32), kezh=(9, -30), targy=pohar)],
   [[0, 1.6], [1, 1.2], [0, 1.8], [2, 1.4], [3, 1.2], [0, 1.0], [1, .9]])
a = Alak('uwe_nagy', -23); a.rov = True; a.felso = P4('a89078', 'd2bea2', 'eaddc4', 'faf2e0'); ad('uwe_nyujt', a, [E(a, **P), E(a, **(P | dict(dol=-1)), keze=(-3, -62), kezh=(4, -62), konyok=(1, -1)), E(a, **(P | dict(dol=-4)), keze=(-9, -60), kezh=(-3, -62), konyok=(1, -1)),
   E(a, **(P | dict(dol=5)), keze=(9, -60), kezh=(14, -58), konyok=(1, -1)), E(a, **P, keze=(-4, -28), konyok=(1, 1), kezh=(5, -27))], [[4, 1.8], [1, .7], [2, 1.0], [1, .3], [3, 1.0], [1, .3], [2, 1.0], [1, .3], [3, 1.0], [1, .5], [0, 1.0], [4, 1.4]])
a = Alak('ingrid_nagy', -12, 12); a.rov = True; a.felso = P4('b08a78', 'd8b49c', 'f0d8bc', 'fff0d8'); ad('ingrid_labda', a, [E(a, **R, keze=(12, -27), targyh=labda(16, y), kezh=(7, -28)) for y in (-31, -24, -14, -5)], [[0, .1], [1, .08], [2, .07], [3, .06], [2, .07], [1, .08]] * 4 + [[0, .9]])
a = Alak('heidi_nagy', -12); a.rov = True; a.felso = P4('b4847c', 'dcaea0', 'f2d0c0', 'fde8da'); ad('heidi_jegkrem', a, [E(a, **R, keze=(9, -33), targy=jeg), E(a, **R, keze=(8, -41), targy=jeg), E(a, **R, keze=(9, -34), kezh=(8, -44), targy=jeg)], [[0, 1.4], [1, .8], [0, .3], [1, .6], [0, 1.6], [2, 1.0]])
a = Alak('berlini_bacsi', -22); ad('berlini_bacsi_terkep', a, [E(a, **P, keze=(11, -36), kezh=(14, -36), fejd=(0, 1), targy=ujsag(0)), E(a, **(P | dict(dol=1)), keze=(12, -37), kezh=(14, -37), fejd=(1, 1), targy=ujsag(1)), E(a, **P, keze=(12, -30), kezh=(17, -44), targyh=lambda k, p: None)],
   [[0, 2.4], [1, .4], [0, 2.0], [2, 1.6], [0, 1.8]])

# --- állatok a tömegben (Virág, 2026-12-28 és 29): csöves krokodil, kéregető galamb, sznob zsiráf. Senki nem néz oda; saját rajzok.
def P4(*c): return [hx(x) for x in c]
KZ, KH = P4('26382c', '3e5a3c', '587a4c', '7ea064'), P4('8a8a5a', 'b0ac74', 'ccc890', 'e4e0b0')
TAK, SAP = P4('3a3450', '544a70', '71658e', '9084ac'), P4('5a2a30', '843a40', 'a85452', 'c87868')
def kroko(szem=1, lel=0, kez=0, orr=0):
    """a falnak dőlve ül egy kartonon, takaróban, sapkában; előtte papírpohár"""
    k = Kep(); F = k.fest
    k.r(-34, -2, 78, 2, 'a88458'); k.r(-34, -3, 74, 1, 'c8a470'); k.r(-10, -2, 1, 2, '7a5c3c'); k.r(18, -2, 1, 2, '7a5c3c'); k.r(40, -4, 8, 3, 'c8a470')
    F(k.maszk(polik=[[(-14, -9), (-26, -7), (-37, -3), (-40, -2), (-24, -2), (-12, -2)]]), KZ, False)      # farok
    for x in (-32, -27, -22, -17): k.r(x, -7 - (x + 32) // 5, 2, 2, KZ[1])
    F(k.maszk(polik=[[(-15, -2), (-17, -14), (-14, -25 - lel), (-6, -31 - lel), (2, -29 - lel), (8, -19), (14, -11), (26, -9), (29, -2)]]), TAK)
    for q in ([(-8, -26), (-4, -14), (-9, -4)], [(3, -20), (9, -9), (7, -3)], [(14, -9), (18, -5), (17, -3)]): ImageDraw.Draw(k.im).line([(x + OX, y + OY) for x, y in q], fill=TAK[0])
    for i in range(5): k.r(-13 + i * 9, -8 + (i % 2) * 2, 4, 1, SAP[1])
    k.p = k.im.load()
    F(k.maszk(rud=[((26, -5), (32, -3), 2.6, 2.2)]), KZ); [k.r(32 + i, -4 + i, 1, 1, 'e4e0b0') for i in (1, 2)]      # lábfej
    y = -33 - lel + orr
    F(k.maszk(polik=[[(-7, y + 7), (-8, y - 3), (-4, y - 8), (3, y - 8), (7, y - 4), (13, y - 3), (22, y - 2), (24, y + 1), (23, y + 3), (8, y + 4), (3, y + 8)]]), KZ)      # fej, hosszú orr
    F(k.maszk(polik=[[(4, y + 4), (23, y + 3), (22, y + 6), (9, y + 8), (2, y + 9)]]), KH)
    for i in range(6): k.r(8 + i * 3, y + 3 + (i % 2), 1, 1, 'f4f0dc')
    k.r(21, y - 3, 2, 1, KZ[0]); k.r(3, y - 4, 3, 3 if szem else 1, 'e8d070' if szem else KZ[0]); szem and k.r(4, y - 4, 1, 3, '14161f')
    F(k.maszk(polik=[[(-9, y - 3), (-9, y - 9), (-4, y - 14), (3, y - 13), (6, y - 7), (6, y - 5), (-6, y - 3)]]), SAP); k.r(-9, y - 5, 15, 2, SAP[0]); k.r(-2, y - 16, 4, 3, SAP[3])
    F(k.maszk(rud=[((4, -20), (15 + kez, -16 - kez), 2.8, 2.2)]), TAK); F(k.maszk(rud=[((15 + kez, -16 - kez), (18 + kez, -16 - kez), 1.8, 1.6)]), KZ)
    k.r(36, -8, 6, 6, 'd8ccb8'); k.r(36, -8, 1, 6, 'a89c88'); k.r(35, -9, 8, 1, 'f4ecd8'); k.r(37, -6, 4, 2, 'a83a44')
    return k.im
ad('krokodil', None, [kroko(), kroko(lel=1), kroko(szem=0), kroko(szem=0, lel=1, orr=1), kroko(kez=3), kroko(kez=2, orr=-1)],
   [[0, 1.4], [1, 1.4], [0, 1.2], [2, .14], [0, 1.2], [1, 1.4], [4, .5], [5, .4], [4, 1.2], [0, 1.0], [3, 1.6], [2, 1.6], [3, 1.6], [2, 1.2]])
GT, GN = P4('4c4e66', '6a6e88', '888ea6', 'a8b0c4'), P4('2e5a5c', '3e7a70', '6a5a8c', '8cb0a0')
def galamb(fej=0, le=0, poh=0):
    """kis sálas galamb, két szárnyával papírpoharat tart maga elé"""
    k = Kep(); F = k.fest
    k.r(-1, -3, 1, 3, 'c86a5a'); k.r(3, -3, 1, 3, 'c86a5a'); k.r(-1, -1, 3, 1, 'c86a5a'); k.r(3, -1, 3, 1, 'c86a5a')
    F(k.maszk(polik=[[(-12, -4), (-7, -9), (-3, -15 + le), (3, -17 + le), (7, -12 + le), (6, -5), (1, -2), (-5, -4)]]), GT); k.r(-10, -6, 6, 1, GT[0]); k.r(-6, -9, 6, 1, GT[0])
    h = -23 + le
    F(k.maszk(polik=[[(-1 + fej, h + 9), (0 + fej, h + 1), (3 + fej, h - 1), (6 + fej, h + 1), (7 + fej, h + 4), (7, h + 10)]]), GN)
    F(k.maszk(polik=[[(0 + fej, h + 3), (1 + fej, h), (4 + fej, h - 1), (7 + fej, h + 1), (7 + fej, h + 4), (1 + fej, h + 4)]]), GT)
    k.r(7 + fej, h + 2, 3, 1, 'd8b088'); k.r(7 + fej, h + 1, 1, 1, 'ece6d8'); k.r(5 + fej, h + 1, 1, 1, 'f08048')
    k.r(-1, h + 7, 9, 3, 'b8404a'); k.r(-1, h + 7, 9, 1, 'd86a64'); k.r(-3, h + 9, 3, 5, 'b8404a'); k.r(-3, h + 11, 3, 1, 'f0d8b0')
    k.r(9, -13 + poh, 5, 6, 'd8ccb8'); k.r(9, -13 + poh, 1, 6, 'a89c88'); k.r(8, -14 + poh, 7, 1, 'f4ecd8'); k.r(10, -11 + poh, 3, 2, '4a7ab0')
    F(k.maszk(polik=[[(0, -14), (5, -12), (11, -9 + poh), (9, -6 + poh), (3, -7), (-1, -9)]]), GT); k.r(2, -9, 6, 1, GT[0])
    return k.im
ad('galamb', None, [galamb(), galamb(2, 0), galamb(0, 0, -1), galamb(1, 1, 0), galamb(3, 0, -1)],
   [[0, 1.6], [1, .16], [0, .16], [1, .16], [0, 1.0], [2, .12], [0, .12], [2, .12], [0, .12], [2, .12], [0, .8], [3, 1.4], [4, .7], [0, 1.8]])
ZS, KB, SL = P4('9a6a34', 'cc9a4e', 'e4ba6a', 'f4d890'), P4('1e2030', '30344a', '474c66', '6a7090'), P4('6a2a4a', '9c3e62', 'c25e7e', 'e08a9c')
def zsiraf(orr=0, kez=0, fordul=0, sz=0):
    """hosszú sötét kabátban, sállal, napszemüvegben, felszegett fejjel; kis csészét tart a kisujját elemelve"""
    k = Kep(); F = k.fest
    for a, b in ((3, False), (-3, True)):      # vékony lábak, pata
        F(k.maszk(rud=[((a, -28), (a + 1, -14), 2.6, 1.8), ((a + 1, -14), (a, -2), 1.8, 1.7)]), ZS, b); k.r(a - 2, -3, 6, 3, '3a2a26')
    ny = [(2, -58), (6, -76), (9, -94)]
    F(k.maszk(rud=[(ny[0], ny[1], 4.6, 3.4), (ny[1], ny[2], 3.4, 2.7)]), ZS)
    for x, y, w, h in ((3, -72, 4, 4), (6, -79, 3, 4), (5, -86, 4, 4), (9, -91, 2, 4), (1, -66, 3, 3), (7, -72, 2, 3)): k.r(x, y, w, h, '8a4e2c')
    k.r(2, -84, 2, 3, '6a3a24'); k.r(4, -90, 2, 3, '6a3a24'); k.r(1, -78, 2, 3, '6a3a24')      # sörény
    x, y = 9, -97
    k.r(x - 2, y - 9, 1, 6, '9a6a34'); k.r(x - 3, y - 10, 3, 2, '3a2a26'); k.r(x + 2, y - 9, 1, 6, 'cc9a4e'); k.r(x + 1, y - 10, 3, 2, '3a2a26')
    F(k.maszk(polik=[[(x - 5, y + 3), (x - 5, y - 3), (x - 1, y - 5), (x + 4, y - 4), (x + 9, y - 3 - orr), (x + 15, y - 3 - orr * 2), (x + 16, y - orr * 2), (x + 13, y + 2 - orr), (x + 5, y + 4), (x, y + 6)]]), ZS)
    k.p[OX + x + 14, OY + y - 2 - orr * 2] = hx('6a3a24'); k.r(x - 8, y - 3 + sz, 4, 2, ZS[1]); k.r(x - 8, y - 2 + sz, 2, 1, ZS[0])
    k.r(x + 1, y - 3, 6, 3, '14161f'); k.r(x - 3, y - 3, 4, 1, '14161f'); k.r(x + 5, y - 3, 1, 1, '9aa2b2')
    F(k.maszk(polik=[[(-9, -22), (-8, -44), (-5, -58), (0, -62), (6, -60), (9, -50), (9, -36), (11, -21)]]), KB)
    ImageDraw.Draw(k.im).line([(3 + OX, -56 + OY), (4 + OX, -40 + OY), (4 + OX, -23 + OY)], fill=KB[0]); k.p = k.im.load()
    for i in range(3): k.r(6, -50 + i * 8, 1, 1, 'c8a470')
    F(k.maszk(polik=[[(-5, -58), (-3, -64), (3, -67), (8, -64), (8, -59), (2, -56)]]), SL); F(k.maszk(polik=[[(-5, -59), (-1, -58), (-4, -42), (-9, -43 - sz)]]), SL)
    F(k.maszk(rud=[((-1, -53), (3, -42), 3.2, 2.6), ((3, -42), (13, -46 - kez), 2.6, 1.9)]), KB); k.r(13, -48 - kez, 3, 3, ZS[2]); k.r(16, -49 - kez, 1, 2, ZS[2])
    k.r(13, -52 - kez, 5, 4, 'f4eee2'); k.r(13, -52 - kez, 1, 4, 'b8b0a4'); k.r(12, -48 - kez, 7, 1, 'd8ccb8')
    return k.im
ad('zsiraf', None, [zsiraf(1), zsiraf(2), zsiraf(1, 0, 0, 1), zsiraf(1, 6), zsiraf(0, 3)],
   [[0, 2.0], [2, .14], [0, 1.4], [1, 2.6], [0, .8], [3, .5], [4, 1.2], [0, 1.6], [2, .14], [0, .3], [2, .14], [1, 2.0]])

# a háztartási bolt előtt, a kirakott mosógép tetején: szotyizik, lógatja a lábát, a héját köpi (Virág képe, 2026-12-30)
MG = Alak('gondnok', -20)
def zacsko(k, p): k.r(p[0] - 1, p[1] - 1, 5, 6, 'd8c8a0'); k.r(p[0] - 1, p[1] - 1, 1, 6, 'a4906c'); k.r(p[0], p[1] - 2, 3, 1, 'ece0c0')
P = dict(csipo=(0, -29), ul=True, konyok=(1, 1), terd=(-1, -1), kezh=(9, -32), targyh=zacsko)
ad('mosogepes', MG, [E(MG, **P, labe=(11, -14), labh=(13, -15), keze=(8, -33), fejd=(0, 1)), E(MG, **P, labe=(12, -15), labh=(12, -14), keze=(6, -46), fejd=(1, 0)), E(MG, **P, labe=(13, -16), labh=(11, -14), keze=(8, -33), fejd=(1, 0)), E(MG, **P, labe=(11, -14), labh=(14, -16), keze=(5, -36), fejd=(0, 0), fejf=True)],
   [[0, .9], [1, .5], [0, .5], [2, .5], [0, .5], [2, .4], [1, .5], [0, 1.2], [1, .5], [2, .4], [0, 1.0], [3, 2.2]])

_n = [0]
def i2(i, al):
    _n[0] += 1; return (_n[0] - 1) * 105
def fut():
    ki = ['class_name TartasAdat', 'extends RefCounted', '# Gép írta: tools/tartasok.py. Név: [képkockák száma, [[kocka, másodperc], …]]', 'const T := {']
    minta = Image.new('RGB', (1680, 1500), (112, 112, 132)); i = 0
    for nev, (al, kk, ido) in A.items():
        lap = Image.new('RGBA', (W * len(kk), H))
        for j, q in enumerate(kk):
            im = ember(q[0], **q[1]) if isinstance(q, tuple) else q; lap.paste(im, (j * W, 0))
            q = im.crop((8 if al is None else 35, 38 if al else 0, 104 if al is None else 95, 126)).resize((192 if al is None else 120, 252 if al is None else 176), 0); minta.paste(q, (0 + i2(i, al), 1240) if al is None else ((i % 14) * 120, (i // 14) * 176), q); i += 1
        lap.save(f'art/tartas/{nev}.png'); ki.append(f'\t"{nev}": [{len(kk)}, {ido}],')
    ki.append('}'); open('scripts/tartas_adat.gd', 'w').write('\n'.join(ki) + '\n')
    if len(sys.argv) > 1: minta.save(sys.argv[1])
if __name__ == '__main__': fut()
