"""Terrence anyukájának családi fotói (scripts/csaladi.gd) -> art/fejezet3/csaladi.png. Futtatás a game mappából.
3 fotó egymás alatt, soronként öt állapot: az első a valódi kép, ezt látja Terrence is: Bluem átlagos arcú, ránctalan, Terrence-szel egykorúnak látszik, az anyukánál fiatalabbnak
(Virág, 2026-12-28). Az arcok a poszterfiú szabályai szerint (Virág, 2026-12-30): kis, tömör foltok, egy alap, egy árnyékforma, a szem a fej felénél, pár képpontnyi vonások. A többiben Bluem figyelme az orrát, a szemöldökét, az árnyékokat nagyítja föl; ott sem öregszik meg."""
import math, random
from PIL import Image, ImageDraw
W, H = 264, 172
def h(c): return tuple(int(c[i:i + 2], 16) for i in (0, 2, 4))
def sima(p, zart=True, n=7):      # sima görbe a pontokon át
    o = []; m = len(p)
    for i in range(m if zart else m - 1):
        a, b, c, d = [p[(i + k) % m] if zart else p[max(0, min(m - 1, i + k))] for k in (-1, 0, 1, 2)]
        for j in range(n):
            t = j / n; o.append(tuple(.5 * (2 * b[k] + (c[k] - a[k]) * t + (2 * a[k] - 5 * b[k] + 4 * c[k] - d[k]) * t * t + (3 * b[k] - a[k] - 3 * c[k] + d[k]) * t ** 3) for k in (0, 1)))
    return o + ([] if zart else [p[-1]])
class Kep:
    def __init__(s, c): s.im = Image.new('RGB', (W, H), h(c)); s.d = ImageDraw.Draw(s.im)
    def f(s, p, c): s.d.polygon([(round(x), round(y)) for x, y in sima(p)], h(c))
    def e(s, p, c): s.d.polygon([(round(x), round(y)) for x, y in p], h(c))
    def v(s, p, c, w=1): s.d.line([(round(x), round(y)) for x, y in sima(p, False)], h(c), w)
    def r(s, x, y, w, g, c): s.d.rectangle((round(x), round(y), round(x + w) - 1, round(y + g) - 1), h(c))
BOR = ('a8644c', 'cc8a68', 'e4ac86', 'f4caa4'); TBOR = ('9c5c44', 'be7e5c', 'd89e78', 'ecbc94')
FELSZ = [9, 11, 12] + [13] * 16 + [13, 13, 12, 12, 12, 11, 11, 10, 9, 8, 7, 5, 3]      # az arc félszélessége soronként, a homloktól az állig
ARNY = [10, 9, 9] + [8] * 6 + [9, 9, 8, 7, 7, 7, 7, 7, 6, 6] + [5, 5, 4, 4, 3, 2, 1, 0, -1, -2, -3, -3, -3]      # innen jobbra árnyék: egyetlen forma, a nyakba fut
def arc(k, x, y, f, bor, szemold, szem, q, kor, felulrol, atlag, szak):      # y: az áll alja; f: nagyítás; q: mennyire látja magát csúnyának
    n = round(31 * f); x, y = round(x), round(y); t0 = y - n + 1; S = lambda v: round(v * f)
    def p(a, b, w, g, c): k.r(x + S(a), t0 + S(b), max(1, S(w)), max(1, S(g)), c)
    for j in range(-S(8), 0): a = S(13 - max(0, -j / f - 4)); k.r(x - a, t0 + j, 2 * a + 1, 1, bor[2]); k.r(x + S(8), t0 + j, max(0, a - S(8) + 1), 1, bor[1])      # a homlok a haj alá fut
    for j in range(n): i = min(30, int(j / f)); a = S(max(FELSZ[i], 13 if i < 3 else 0)); b = S(ARNY[i] - q * 1.6); k.r(x - a, t0 + j, 2 * a + 1, 1, bor[2]); b < a and k.r(x + b, t0 + j, a - b + 1, 1, bor[1])
    if q > .5 and felulrol:      # a lámpa épp fölötte van: a homloka világít, a szeme gödörben ül
        p(-9, 3, 16, 5, 'f0c29c')
        for a in (-10, 3): p(a, 13, 7, 7, bor[1]); p(a + 1, 13, 5, 6, bor[0])
    le = round(q * 2.4)
    for o in (-1, 1):      # szemöldök, szemhéj, szem
        a = -9 if o < 0 else 4; p(a, 11 + (0 if o < 0 else 0), 6, 1.6, szemold); le and p(a + (3 if o < 0 else 0), 11 + le * .7, 3, 1.6, szemold)
        p(a, 15, 6, 1, '4a302e'); p(a + 1, 16, 4, 1.4, 'e4d4c6' if o < 0 else 'c4aca0'); p(a + 2, 16, 2, 1.8, szem)
        if q > .3: p(a + 1, 18.6, 4, 1, bor[1] if q < .6 else bor[0])
        if kor: p(a + 1, 19, 4, 1, bor[1])
        if q > .5: p(-11 if o < 0 else 9, 22, 2, 5, bor[1 if o < 0 else 0])
    w = 1 + (.12 if atlag else 0) + q * .95; h_ = q * 2.6      # orr: egy árnyékos oldal és az alja
    p(1, 15 - q * 2, 1 + q * 1.6, 5 + h_ + q * 2, bor[1] if q < .5 else bor[0]); p(-2.4 * w, 20 + h_, 5.4 * w, 1.5 + q, bor[1]); q > .3 and p(-1.4 * w, 15, 2, 4 + h_, 'eab690'); p(-1.4 * w, 21 + h_, 1.4, 1, bor[0]); p(1.4 * w, 21 + h_, 1.4, 1, bor[0])
    if q > .5: p(-1, 10, 1, 3, bor[1])
    if kor or q > .6: p(-7, 21.5, 1, 3, bor[1]); p(6, 21.5, 1, 3, bor[0])
    if not szak:
        m = 25 + q * 1.6; p(-4, m, 9, 1.2, '94504a'); p(-2, m + 2, 5, 1, bor[1])
        if q < .3: p(-5, m - 1, 1, 1, '94504a'); p(5, m - 1, 1, 1, '94504a')
        elif q > .5: p(-5, m + 1, 1, 1.4, '7c4442'); p(5, m + 1, 1, 1.4, '7c4442')
def kobak(p):      # a fejtető kerek boltozat: ami fölötte vagy kívüle lenne, visszaül rá
    a, b = p
    if b > -36: return p
    b = max(-50, -36 + (b + 36) * .7); w = 22.5 * math.sqrt(max(0, 1 - ((-32 - b) / 20) ** 2)); return max(-w, min(w, a * (1 + (-36 - b) * .035))), b
def alak(k, x, y, m, bor, haj, ruha, faj='', dol=0, t=None, szakall=None, szem='3a2c2c', reteg=2, felulrol=False, fru=0, kor=0):
    """x, y: az áll alja; m: a fej magassága / 50. t: 0–1, mennyire csúnyának látja magát."""
    P = lambda q: [(x + (a - b * dol) * m, y + b * m) for a, b in q]; TEST = lambda q: [(x + a * m * .9, y + b * m) for a, b in q]; P = lambda q: [(x + a * m * .8, y + b * m * .8) for a, b in map(kobak, q)]      # senki nem csúcsfejű (Virág, 2026-12-30)
    R = random.Random(int(x * 7 + y))
    if reteg == 0 or reteg == 2:
        if faj == 'hosszu': k.f(P([(0, -55), (-15, -51), (-23, -36), (-24, -14), (-28, 14), (-25, 40), (-10, 34), (10, 34), (24, 42), (27, 12), (23, -14), (22, -36), (14, -51)]), haj[0]); k.f(P([(-13, -50), (-21, -36), (-22, -12), (-26, 14), (-22, 34), (-15, 10), (-14, -20)]), haj[1])
        if faj == 'raszta':
            for i, a in enumerate((-25, -21, -17, 17, 21, 25)): k.f(P([(a * .62, -46), (a * .95 - 2, -28), (a - 2.4, 6), (a - 1, 33 - i % 3 * 4), (a + 2.4, 32 - i % 3 * 4), (a + 2.6, 4), (a * .95 + 3, -28)]), haj[i % 2])
        if faj == 'rovid': k.f(P([(0, -56), (-14, -53), (-22, -40), (-23, -20), (-18, -8), (18, -8), (23, -20), (22, -40), (14, -53)]), haj[0])
        if faj == 'hullam': k.f(P([(3, -61), (-10, -58), (-20, -50), (-23.5, -40), (-21.5, -33), (-24.5, -25), (-21.5, -18), (-22.5, -10), (-15, -6), (15, -7), (21, -12), (20, -20), (23.5, -27), (20.5, -34), (22.5, -43), (15, -55)]), haj[0])
        if faj == 'konty': k.f(P([(-7, -58), (-8, -66), (0, -70), (8, -66), (7, -58)]), haj[1])
        # nyak, váll, ruha egyben
        k.f(TEST([(-9, -10), (-9, 8), (-13, 14), (13, 14), (9, 8), (9, -10)]), bor[1]); k.f(TEST([(-9, -6), (-8, 3), (0, 6), (9, 0), (9, -8)]), bor[0])
        k.f(TEST([(-9, 9), (-24, 14), (-36, 22), (-41, 44), (-44, 90), (44, 90), (41, 44), (36, 22), (24, 14), (9, 9), (0, 14)]), ruha[1])
        k.f(TEST([(10, 9), (24, 14), (36, 22), (41, 44), (44, 90), (20, 90), (24, 40), (16, 20)]), ruha[0]); k.f(TEST([(-24, 14), (-36, 22), (-40, 40), (-33, 30), (-20, 18)]), ruha[2])
        k.v(TEST([(-10, 9), (0, 15), (10, 9)]), ruha[0], 2)
        if faj == 'hosszu': k.f(P([(-17, -8), (-23, 14), (-24, 38), (-16, 46), (-12, 26), (-13, 6)]), haj[1]); k.f(P([(16, -8), (22, 14), (24, 40), (15, 44), (12, 24), (13, 6)]), haj[0]); k.v(P([(-19, 6), (-20, 24), (-18, 40)]), haj[2])
    q = t or 0; arc(k, x, y, m * .95, bor, haj[0] if haj is not SZO else 'a07c44', szem, q, kor, felulrol, t is not None, bool(szakall))
    if szakall: k.f(P([(-17, -22), (-16.6, -10), (-9, 3), (0, 8), (9, 3), (16.6, -10), (17, -22), (12, -14), (7.6, -11.4), (0, -12.4), (-7.6, -11.4), (-12, -14)]), szakall[0]); k.f(P([(-15.6, -16), (-14, -7), (-7, 3), (-3, 4), (-7, -4), (-11, -11)]), szakall[1]); k.r(x - 4 * m, y - 6 * m, 8 * m, max(1, round(1.4 * m)), '94504a')
    # haj elöl
    if faj == 'hosszu': k.f(P([(1, -54), (-13, -51), (-20, -38), (-19, -20), (-16, -30), (-10, -41), (1, -47)]), haj[1]); k.f(P([(0, -54), (13, -51), (20, -38), (19.6, -18), (16.4, -30), (11, -41), (1, -47)]), haj[0]); k.v(P([(-3, -52), (-12, -47), (-17.6, -34)]), haj[2], 2)
    if fru == 1:      # túl rövid, ferdén
        k.f(P([(-15, -45), (-8, -50), (4, -51), (14, -46), (16, -40), (10, -41.4), (8, -39.6), (3, -41), (0, -38), (-5, -39), (-8, -36.4), (-13, -37), (-16.4, -34)]), haj[1]); k.f(P([(4, -51), (14, -46), (16, -40), (10, -41.4), (8, -39.6), (4, -42)]), haj[0]); k.v(P([(-11, -46), (-11, -39)]), haj[2]); k.v(P([(-4, -49), (-4, -41)]), haj[2])
    elif fru == 2:      # középen kettévált, az egyik tincs elszabadult
        k.f(P([(0, -52), (-11, -48), (-17, -38), (-17.6, -29), (-13, -30), (-8, -35), (-2, -43)]), haj[1]); k.f(P([(1, -52), (12, -48), (17.4, -38), (18, -30), (14, -32), (11, -37), (5, -44)]), haj[0]); k.v(P([(-3, -49), (-11, -42), (-14, -33)]), haj[2], 2); k.v(P([(2, -48), (4, -41), (2.4, -35)]), haj[1], 2)
    elif fru == 3:      # letapadt, tincsekben, a közepe fölcsapódva
        k.f(P([(-16, -43), (-9, -50), (3, -52), (13, -47), (17, -39), (16, -31), (12.6, -36), (10, -32), (7, -38), (3, -42), (-1, -39), (-4, -33.6), (-7, -37), (-10, -31.6), (-13, -36), (-17, -29)]), haj[1]); k.f(P([(5, -51), (13, -47), (17, -39), (16, -31), (12.6, -36), (10, -32), (8, -40)]), haj[0]);  k.v(P([(-9, -47), (-10, -34)]), haj[2]); k.v(P([(-4, -48), (-4.4, -36)]), haj[2])
    if faj == 'raszta': k.f(P([(0, -56), (-13, -52), (-19, -38), (-17, -28), (-11, -36), (0, -38), (11, -36), (17, -28), (19, -38), (13, -52)]), haj[1]); [k.v(P([(a * .3, -54), (a * .8, -48), (a, -39)]), haj[0]) for a in (-16, -9, 9, 16)]; k.v(P([(-4, -53), (-11, -48), (-15, -40)]), haj[2])
    if faj in ('rovid', 'konty'): k.f(P([(2, -57), (-13, -53), (-21, -40), (-19, -24), (-15, -34), (-5, -43), (8, -44), (16, -33), (19, -24), (21, -40), (14, -53)]), haj[1]); k.v(P([(-2, -54), (-12, -49), (-17, -38)]), haj[2], 2); k.v(P([(6, -53), (13, -47), (17, -36)]), haj[0])
    if faj == 'hullam':      # féloldalt elválasztva, a homlokon átfésült, hullámos frufru; hátul magasabb
        k.f(P([(8, -60), (-6, -60), (-17, -53), (-22, -43), (-20, -36), (-23, -28), (-20, -21), (-22, -13), (-16, -9), (-14, -16), (-16.4, -24), (-13, -31), (-6, -35), (0, -41), (7, -45), (10, -52)]), haj[1])
        k.f(P([(8, -60), (16, -54), (21, -44), (19.6, -35), (22, -27), (19, -20), (20, -13), (15, -10), (14, -18), (16.6, -26), (15, -34), (12, -41), (8, -47)]), haj[0])
        k.f(P([(5, -58), (-7, -56), (-16, -48), (-19, -41), (-12, -46), (-3, -51), (5, -54)]), haj[2])
        k.v(P([(6, -53), (-2, -47), (-10, -41), (-16, -34)]), haj[0]); k.v(P([(4, -50), (-2, -43), (-9, -37)]), haj[2]); k.v(P([(-18, -33), (-20, -27), (-17.6, -21), (-18.6, -14)]), haj[2]); k.v(P([(12, -52), (18, -43), (17, -36), (19.6, -27), (17, -19)]), haj[1])
    if faj == 'gyerek': k.f(P([(0, -58), (-16, -53), (-21, -36), (-16, -32), (-8, -42), (6, -40), (14, -44), (18, -32), (21, -38), (15, -53)]), haj[1]); k.f(P([(6, -56), (16, -52), (21, -38), (18, -32), (14, -44)]), haj[0])
FEK = ('1c1b24', '2a2934', '43414f'); RASZ = ('33251c', '4c382a', '6e543e'); REZ = ('7c2c1c', 'a8431f', 'd06c34'); SZO = ('a8783c', 'd8ac5c', 'f4d68c'); BAR = ('4a3022', '6e4a32', '94694a')
ZOLD = ('46513a', '65704e', '8a946a'); BORD = ('6a2434', '923848', 'b85a62'); KEKR = ('2f5a7a', '4a7c9c', '78a6ba'); SAR = ('b07a34', 'd8a04c', 'f0c67c')
def anyuka(k, x, y, m, ruha, dol=0): alak(k, x, y, m, BOR, SZO, ruha, 'hullam', dol, kor=1)
def terr(k, x, y, m, dol=0, ruha=FEK): alak(k, x, y, m, TBOR, RASZ, ruha, 'raszta', dol, szakall=RASZ)
def kep(n, t):
    r = random.Random(n + 3)
    if n == 0:      # karácsony
        k = Kep('8a6248'); [k.r(x, 0, 9, H, '966c50') for x in range(0, W, 18)]; k.r(0, 118, W, 54, '6a4634')
        k.e([(212, 4), (170, 128), (254, 128)], '2c4a38'); [k.f([(212 + o * (8 + j * 9), 24 + j * 25), (212 + o * (16 + j * 9), 38 + j * 25), (212, 42 + j * 25), (212, 14 + j * 25)], '3e6448' if o < 0 else '2c4a38') for j in range(4) for o in (-1, 1)]
        for i in range(17): j = r.random(); x = 212 + r.uniform(-1, 1) * (6 + j * 32); k.r(x, 18 + j * 100, 4, 4, r.choice(['d8a04c', 'b83c46', 'd8ccbe'])); k.r(x, 18 + j * 100, 2, 1, 'fbeecb')
        k.r(26, 22, 40, 50, '5a3a28'); k.r(29, 25, 34, 44, '7c98a0'); k.f([(29, 60), (40, 48), (52, 56), (62, 50), (62, 68), (29, 68)], '56705a')
        terr(k, 88, 74, 1.06, .02); alak(k, 188, 92, 1.0, BOR, REZ, ZOLD, 'hosszu', -.03, t, szem='4a5a3a', fru=2); anyuka(k, 138, 104, 1.0, BORD); alak(k, 40, 126, .8, BOR, BAR, SAR, 'gyerek', .03)
        k.f([(0, 158), (70, 152), (180, 154), (264, 150), (270, 180), (-6, 180)], 'e8dcc8'); k.v([(0, 158), (70, 152), (180, 154), (264, 150)], 'fbf4e4', 2)
    elif n == 1:      # kert, nyár
        k = Kep('9cc4cc'); k.f([(-10, 96), (20, 40), (60, 24), (110, 44), (160, 30), (220, 18), (275, 50), (275, 130), (-10, 130)], '56784a'); k.f([(-10, 100), (30, 66), (90, 58), (150, 76), (220, 60), (275, 84), (275, 140), (-10, 140)], '6e925a'); k.r(0, 116, W, 56, '8aa85e')
        for _ in range(60): x, y = r.randrange(W), r.randrange(30, 110); k.r(x, y, r.randrange(4, 9), 3, r.choice(['7ea266', '4a6a42', '64865a']))
        for x in range(0, W, 15): k.r(x, 88, 11, 40, 'e4dcc8'); k.r(x + 8, 88, 3, 40, 'bcb4a0')
        k.r(0, 97, W, 4, 'cfc6b0')
        alak(k, 74, 92, 1.04, BOR, REZ, KEKR, 'hosszu', .03, t, szem='4a5a3a', fru=1); terr(k, 192, 78, 1.1, -.03); anyuka(k, 134, 108, .98, SAR, .02)
        k.f([(-8, 156), (60, 151), (150, 153), (272, 150), (272, 182), (-8, 182)], 'e8dcc8'); k.v([(-8, 156), (60, 151), (150, 153), (272, 150)], 'fbf4e4', 2)
        for x in range(4, W, 22): k.r(x, 154, 7, 18, 'c8606a')
        k.f([(106, 162), (112, 154), (134, 151), (158, 154), (164, 162), (134, 168)], 'fbf4e4'); k.f([(114, 158), (118, 148), (134, 144), (152, 148), (156, 158), (134, 162)], 'b8743c'); k.v([(118, 150), (134, 146), (151, 150)], 'e0a45c', 2)
    else:      # kanapé, születésnap
        k = Kep('b49a78'); [k.r(x, y, 3, 3, 'a88c6a') for x in range(6, W, 20) for y in range(8 + x // 20 % 2 * 9, 96, 18)]
        k.f([(-10, 98), (30, 88), (132, 86), (234, 88), (275, 98), (275, 180), (-10, 180)], '7a4a52'); k.v([(-8, 99), (30, 89), (132, 87), (234, 89), (272, 99)], '9c666a', 2)
        k.r(96, 14, 72, 38, '5a3e2c'); k.r(99, 17, 66, 32, 'c8b48c'); k.f([(99, 48), (118, 30), (136, 40), (152, 26), (164, 48)], '8a9a78')
        anyuka(k, 54, 96, 1.04, KEKR, -.02); alak(k, 134, 98, 1.06, BOR, REZ, BORD, 'hosszu', 0, t, szem='4a5a3a', felulrol=True, fru=3); terr(k, 212, 84, 1.12, .03)
        k.f([(86, 160), (90, 146), (134, 141), (178, 146), (182, 160), (134, 168)], 'ece2d0'); k.f([(94, 158), (96, 140), (134, 135), (172, 140), (174, 158), (134, 163)], '8a5238'); k.f([(96, 140), (134, 134), (172, 140), (134, 146)], 'f0e0c8')
        # viaszszámok a tortán: 4 és 0
        for sz, e in (('7c1c2c', 1), ('d83c4c', 0)):
            k.e([(119 + e, 137 + e), (119 + e, 133 + e), (111 + e, 133 + e), (111 + e, 130 + e), (119 + e, 117 + e), (123 + e, 117 + e), (123 + e, 130 + e), (126 + e, 130 + e), (126 + e, 133 + e), (123 + e, 133 + e), (123 + e, 137 + e)], sz)
            k.f([(139 + e, 117 + e), (145 + e, 119 + e), (147 + e, 127 + e), (145 + e, 135 + e), (139 + e, 137 + e), (133 + e, 135 + e), (131 + e, 127 + e), (133 + e, 119 + e)], sz)
        k.e([(119, 122), (119, 130), (114, 130)], BORD[1]); k.f([(139, 121), (142, 123), (143, 127), (142, 131), (139, 133), (136, 131), (135, 127), (136, 123)], BORD[1])
        k.v([(120, 118), (112, 131)], 'f49aa0'); k.v([(137, 118), (133, 121), (132, 127)], 'f49aa0')
        for x, y in ((121, 116), (139, 116)): k.r(x, y - 2, 1, 2, '3a2c2c'); k.f([(x - 1, y - 3), (x - 2, y - 5), (x, y - 10), (x + 2, y - 5), (x + 1, y - 3)], 'fbb84a'); k.r(x, y - 6, 1, 3, 'fff4d0')
    return k.im
ALLAPOT = (0, .22, .45, .68, .9); FEJ = ((188, 66), (74, 66), (134, 71))      # Bluem feje a három képen
BAY = ((0, 8, 2, 10), (12, 4, 14, 6), (3, 11, 1, 9), (15, 7, 13, 5))
ki = Image.new('RGB', (W * 5, H * 3))
for n in range(3):
    for i, t in enumerate(ALLAPOT):
        a = kep(n, t); p = a.load(); fx, fy = FEJ[n]
        if i:      # beszűkül a figyelme: a feje körül sorra elhalványul a többi
            for y in range(H):
                for x in range(W):
                    r = (math.hypot(x - fx, (y - fy) / 1.25) - 78 + i * 10) / 46 + (BAY[y // 2 % 4][x // 2 % 4] / 16 - .5) * .5
                    sz = min(i, int(max(0, r) * 2 + .5))
                    if sz: f = 1 - .13 * sz; p[x, y] = (int(p[x, y][0] * f), int(p[x, y][1] * f), int(p[x, y][2] * (f + .03 * sz)))
        ki.paste(a, (i * W, n * H))
ki = ki.quantize(256, method=2, dither=0).convert('RGB'); ki.save('art/fejezet3/csaladi.png')
# aki nézi, annak a tükörképe az üvegen: Bluem, Terrence
W, H = 264, 172; tu = Image.new('RGBA', (W * 2, H))
for i in (0, 1):
    k = Kep('ff00ff'); alak(k, 150, 150, 2.6, BOR, REZ, ZOLD, 'hosszu', fru=3) if i == 0 else alak(k, 118, 146, 2.7, TBOR, RASZ, FEK, 'raszta', szakall=RASZ)
    px = k.im.load(); fej = lambda x, y: px[x, y] in [h(c) for c in (BOR[1:] if i == 0 else TBOR[1:])]
    for x in range(W):
        for y in range(H):
            if px[x, y] != (255, 0, 255): tu.putpixel((i * W + x, y), (255, 255, 255, 150 if fej(x, y) else 255))
tu.save('art/fejezet3/csaladi_tukor.png')
