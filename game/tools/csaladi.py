"""Terrence anyukájának családi fotói (scripts/csaladi.gd) -> art/fejezet3/csaladi.png. Futtatás a game mappából.
3 fotó egymás alatt, soronként öt állapot: az első a valódi kép (átlagos arc, kicsit nagyobb orr, halvány ráncok), ezt látja Terrence is;
a többiben Bluem figyelme ugyanezeket a vonásokat nagyítja föl, és körülötte minden elhalványul."""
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
def alak(k, x, y, m, bor, haj, ruha, faj='', dol=0, t=None, szakall=None, szem='3a2c2c', reteg=2, felulrol=False):
    """x, y: az áll alja; m: a fej magassága / 50. t: 0–1, mennyire csúnyának látja magát."""
    P = lambda q: [(x + (a - b * dol) * m, y + b * m) for a, b in q]
    R = random.Random(int(x * 7 + y))
    if reteg == 0 or reteg == 2:
        if faj == 'hosszu': k.f(P([(0, -55), (-15, -51), (-23, -36), (-24, -14), (-28, 14), (-25, 40), (-10, 34), (10, 34), (24, 42), (27, 12), (23, -14), (22, -36), (14, -51)]), haj[0]); k.f(P([(-13, -50), (-21, -36), (-22, -12), (-26, 14), (-22, 34), (-15, 10), (-14, -20)]), haj[1])
        if faj == 'raszta':
            for i, a in enumerate((-25, -21, -17, 17, 21, 25)): k.f(P([(a * .62, -46), (a * .95 - 2, -28), (a - 2.4, 6), (a - 1, 33 - i % 3 * 4), (a + 2.4, 32 - i % 3 * 4), (a + 2.6, 4), (a * .95 + 3, -28)]), haj[i % 2])
        if faj == 'rovid': k.f(P([(0, -56), (-14, -53), (-22, -40), (-23, -20), (-18, -8), (18, -8), (23, -20), (22, -40), (14, -53)]), haj[0])
        if faj == 'hullam': k.f(P([(3, -61), (-10, -58), (-20, -50), (-23.5, -40), (-21.5, -33), (-24.5, -25), (-21.5, -18), (-22.5, -10), (-15, -6), (15, -7), (21, -12), (20, -20), (23.5, -27), (20.5, -34), (22.5, -43), (15, -55)]), haj[0])
        if faj == 'konty': k.f(P([(-7, -58), (-8, -66), (0, -70), (8, -66), (7, -58)]), haj[1])
        # nyak, váll, ruha egyben
        k.f(P([(-9, -10), (-9, 8), (-13, 14), (13, 14), (9, 8), (9, -10)]), bor[1]); k.f(P([(-9, -6), (-8, 3), (0, 6), (9, 0), (9, -8)]), bor[0])
        k.f(P([(-9, 9), (-24, 14), (-36, 22), (-41, 44), (-44, 90), (44, 90), (41, 44), (36, 22), (24, 14), (9, 9), (0, 14)]), ruha[1])
        k.f(P([(10, 9), (24, 14), (36, 22), (41, 44), (44, 90), (20, 90), (24, 40), (16, 20)]), ruha[0]); k.f(P([(-24, 14), (-36, 22), (-40, 40), (-33, 30), (-20, 18)]), ruha[2])
        k.v(P([(-10, 9), (0, 15), (10, 9)]), ruha[0], 2); k.v(P([(-26, 44), (-28, 62), (-27, 90)]), ruha[0])
        if faj == 'hosszu': k.f(P([(-17, -8), (-23, 14), (-24, 38), (-16, 46), (-12, 26), (-13, 6)]), haj[1]); k.f(P([(16, -8), (22, 14), (24, 40), (15, 44), (12, 24), (13, 6)]), haj[0]); k.v(P([(-19, 6), (-20, 24), (-18, 40)]), haj[2])
    # fej: egy tömör folt, jobb felén egy árnyékforma
    k.f(P([(0, -51), (-12, -48), (-17.5, -36), (-17.5, -22), (-14.5, -9), (-7, -1), (0, 1), (7, -1), (14.5, -9), (17.5, -22), (17.5, -36), (12, -48)]), bor[2])
    k.f(P([(9, -46), (17, -36), (17.4, -22), (14, -9), (7, -1), (1, 1), (6, -6), (10, -16), (11, -30)]), bor[1])
    k.f(P([(-15, -34), (-16, -24), (-13, -14), (-10, -18), (-11, -30)]), bor[3])
    q = t or 0
    if q:      # az ő fejük szabályos; a sajátját félrecsúszottnak látja
        k.f(P([(6, -12), (15.5, -14), (17 + q, -8), (13 + q * 2, -1), (5 + q, 3.4 * q), (-3, 1 + q)]), bor[1]); k.f(P([(-17.4, -22), (-15, -9), (-11, -4), (-9, -14)]), bor[1])
    if q > .5 and felulrol:      # a lámpa épp fölötte van: a homloka világít, a szeme gödörben ül, minden ránc alatt árnyék
        k.f(P([(-13, -46), (0, -49), (12, -46), (13, -38), (6, -35.5), (0, -36.5), (-6, -35.5), (-14, -38)]), 'fce4c4' if q == 1 else bor[3])
        for o in (-1, 1):
            k.f(P([(o * 13.6, -30), (o * 8, -32), (o * 2.6, -29), (o * 3, -22), (o * 8, -18.6), (o * 13, -22)]), bor[0 if q == 1 else 1]); k.f(P([(o * 15, -19), (o * 10, -16.6), (o * 7.4, -14), (o * 11.5, -13.4), (o * 15.4, -15.4)]), bor[3])
            k.f(P([(o * 15, -12), (o * 11.6, -11.6), (o * 9.6, -4), (o * 12, -3)]), bor[0 if q == 1 else 1])
        k.f(P([(-7, -2.6), (0, -3.6), (7, -2.6), (5, .6), (-5, .6)]), bor[0])
    # szem, szemöldök
    le = q * 2.2
    for o in (-1, 1):
        k.f(P([(o * 11.5, -26), (o * 7.5, -28.4), (o * 3.6, -25.6), (o * 7.4, -23.4)]), 'f0e4d8' if o < 0 else 'dcc8b8'); k.r(x + (o * 7.4 - (-26 * dol) - 1.4) * m, y - 28 * m, 3 * m, 4 * m, szem)
        k.v(P([(o * 12, -26 + q), (o * 7.5, -28.6 + q * .8), (o * 3.4, -26)]), '4a2c2a'); k.v(P([(o * 12.6, -31 + q * 1.4), (o * 8, -33.6 + le * .6), (o * 3.2 - o * q * .7, -31.4 + le)]), haj[0], 2 if m > .8 else 1)
        if q: k.v(P([(o * 11, -21), (o * 7.4, -20 + q), (o * 4, -21.4)]), bor[0 if q == 1 else 1])
    # orr: egy árnyékos oldal és az alja
    n = 1 + q * 1.35; ny = -13.5 + q * 3.4
    k.f(P([(1.2, -26), (2.6 * n, -19), (4.4 * n, ny - 1), (3.2 * n, ny + 1.6), (0, ny + 2 + q), (.6, -20)]), bor[1] if q < .5 else bor[0])
    if q: k.f(P([(-1.6 * n, -24 + q), (-1.4 * n, -19), (-4.4 * n, ny - 2), (-4 * n, ny + 1), (0, ny + 2.4), (2.6 * n, ny), (1.4 * n, -20), (1, -27)]), bor[2]); k.f(P([(-1.1 * n, -23), (-1.4 * n, ny - 5), (-.2 * n, ny - 3), (.4 * n, -22)]), bor[3])
    k.v(P([(-3.8 * n, ny + .6), (-1.4 * n, ny + 1.8), (0, ny + 2.4 + q), (1.6 * n, ny + 1.8), (3.8 * n, ny + .6)]), bor[0])
    if q: [k.r(x + (o * 2.1 * n - ny * dol) * m - 1, y + (ny + .4) * m, 2 + q, 1 + q, '6a3a34' if q > .5 else bor[0]) for o in (-1, 1)]; k.v(P([(4.3 * n, ny - 3), (4.9 * n, ny - .6), (3.8 * n, ny + 1)]), '8a4a3c' if q > .5 else bor[0])
    # a száj melletti két árok és a szigorúránc
    if q:
        for o in (-1, 1): k.v(P([(o * 4.9 * n * .9, ny - 2.4), (o * 11.6, -9.4), (o * 11.4, -3.4 + (1 - q) * -4)]), '8a4a3c' if q > .7 else bor[0] if q > .3 else bor[1], 2 if q == 1 else 1)
        for a in (-1.7, 1.5): k.v(P([(a, -36.5 + (1 - q) * 3), (a * .8, -32.5), (a * 1.3, -29.5)]), '8a4a3c' if q > .7 else bor[0] if q > .3 else bor[1])
    # száj
    sy = -7.4 + q * 2; c = 1.4 - q * 2.6
    k.v(P([(-6.4, sy - c), (-2.6, sy + .5), (2.6, sy + .5), (6.4, sy - c)]), '7a3436', 2 if m > .8 and q < .3 else 1); k.v(P([(-3, sy + 2.6), (0, sy + 3.2), (3, sy + 2.6)]), 'c0645a' if bor is BOR else bor[1])
    if szakall: k.f(P([(-17, -22), (-16.6, -10), (-9, 3), (0, 8), (9, 3), (16.6, -10), (17, -22), (12, -14), (7.6, -11.4), (0, -12.4), (-7.6, -11.4), (-12, -14)]), szakall[0]); k.f(P([(-15.6, -16), (-14, -7), (-7, 3), (-3, 4), (-7, -4), (-11, -11)]), szakall[1]); k.v(P([(-5, -7.6), (0, -6.4), (5, -7.6)]), 'b86458', 2)
    # haj elöl
    if faj == 'hosszu': k.f(P([(1, -54), (-13, -51), (-20, -38), (-19, -20), (-16, -30), (-10, -41), (1, -47)]), haj[1]); k.f(P([(0, -54), (13, -51), (20, -38), (19.6, -18), (16.4, -30), (11, -41), (1, -47)]), haj[0]); k.v(P([(-3, -52), (-12, -47), (-17.6, -34)]), haj[2], 2)
    if faj == 'raszta': k.f(P([(0, -56), (-13, -52), (-19, -38), (-17, -30), (-9, -43), (0, -45), (9, -43), (17, -30), (19, -38), (13, -52)]), haj[1]); [k.v(P([(a * .3, -54), (a * .8, -48), (a, -39)]), haj[0]) for a in (-16, -9, 9, 16)]; k.v(P([(-4, -53), (-11, -48), (-15, -40)]), haj[2])
    if faj in ('rovid', 'konty'): k.f(P([(2, -57), (-13, -53), (-21, -40), (-19, -24), (-15, -34), (-5, -43), (8, -44), (16, -33), (19, -24), (21, -40), (14, -53)]), haj[1]); k.v(P([(-2, -54), (-12, -49), (-17, -38)]), haj[2], 2); k.v(P([(6, -53), (13, -47), (17, -36)]), haj[0])
    if faj == 'hullam':      # féloldalt elválasztva, a homlokon átfésült, hullámos frufru; hátul magasabb
        k.f(P([(8, -60), (-6, -60), (-17, -53), (-22, -43), (-20, -36), (-23, -28), (-20, -21), (-22, -13), (-16, -9), (-14, -16), (-16.4, -24), (-13, -31), (-6, -35), (0, -41), (7, -45), (10, -52)]), haj[1])
        k.f(P([(8, -60), (16, -54), (21, -44), (19.6, -35), (22, -27), (19, -20), (20, -13), (15, -10), (14, -18), (16.6, -26), (15, -34), (12, -41), (8, -47)]), haj[0])
        k.f(P([(5, -58), (-7, -56), (-16, -48), (-19, -41), (-12, -46), (-3, -51), (5, -54)]), haj[2])
        k.v(P([(6, -53), (-2, -47), (-10, -41), (-16, -34)]), haj[0]); k.v(P([(4, -50), (-2, -43), (-9, -37)]), haj[2]); k.v(P([(-18, -33), (-20, -27), (-17.6, -21), (-18.6, -14)]), haj[2]); k.v(P([(12, -52), (18, -43), (17, -36), (19.6, -27), (17, -19)]), haj[1])
    if faj == 'gyerek': k.f(P([(0, -58), (-16, -53), (-21, -36), (-16, -32), (-8, -42), (6, -40), (14, -44), (18, -32), (21, -38), (15, -53)]), haj[1]); k.f(P([(6, -56), (16, -52), (21, -38), (18, -32), (14, -44)]), haj[0])
FEK = ('1c1b24', '2a2934', '43414f'); RASZ = ('33251c', '4c382a', '6e543e'); REZ = ('7c2c1c', 'a8431f', 'd06c34'); SZO = ('a8783c', 'd8ac5c', 'f4d68c'); BAR = ('4a3022', '6e4a32', '94694a')
ZOLD = ('46513a', '65704e', '8a946a'); BORD = ('6a2434', '923848', 'b85a62'); KEKR = ('2f5a7a', '4a7c9c', '78a6ba'); SAR = ('b07a34', 'd8a04c', 'f0c67c')
def anyuka(k, x, y, m, ruha, dol=0): alak(k, x, y, m, BOR, SZO, ruha, 'hullam', dol); [k.v([(x + (o * 11 + 23 * dol) * m, y - 15 * m), (x + (o * 12 + 23 * dol) * m, y - 9 * m)], BOR[1]) for o in (-1, 1)]
def terr(k, x, y, m, dol=0, ruha=FEK): alak(k, x, y, m, TBOR, RASZ, ruha, 'raszta', dol, szakall=RASZ)
def kep(n, t):
    r = random.Random(n + 3)
    if n == 0:      # karácsony
        k = Kep('8a6248'); [k.r(x, 0, 9, H, '966c50') for x in range(0, W, 18)]; k.r(0, 118, W, 54, '6a4634')
        k.e([(212, 4), (170, 128), (254, 128)], '2c4a38'); [k.f([(212 + o * (8 + j * 9), 24 + j * 25), (212 + o * (16 + j * 9), 38 + j * 25), (212, 42 + j * 25), (212, 14 + j * 25)], '3e6448' if o < 0 else '2c4a38') for j in range(4) for o in (-1, 1)]
        for i in range(17): j = r.random(); x = 212 + r.uniform(-1, 1) * (6 + j * 32); k.r(x, 18 + j * 100, 4, 4, r.choice(['d8a04c', 'b83c46', 'd8ccbe'])); k.r(x, 18 + j * 100, 2, 1, 'fbeecb')
        k.r(26, 22, 40, 50, '5a3a28'); k.r(29, 25, 34, 44, '7c98a0'); k.f([(29, 60), (40, 48), (52, 56), (62, 50), (62, 68), (29, 68)], '56705a')
        terr(k, 88, 74, 1.06, .02); alak(k, 188, 92, 1.0, BOR, REZ, ZOLD, 'hosszu', -.03, t, szem='4a5a3a'); anyuka(k, 138, 104, 1.0, BORD); alak(k, 40, 126, .8, BOR, BAR, SAR, 'gyerek', .03)
        k.f([(0, 158), (70, 152), (180, 154), (264, 150), (270, 180), (-6, 180)], 'e8dcc8'); k.v([(0, 158), (70, 152), (180, 154), (264, 150)], 'fbf4e4', 2)
    elif n == 1:      # kert, nyár
        k = Kep('9cc4cc'); k.f([(-10, 96), (20, 40), (60, 24), (110, 44), (160, 30), (220, 18), (275, 50), (275, 130), (-10, 130)], '56784a'); k.f([(-10, 100), (30, 66), (90, 58), (150, 76), (220, 60), (275, 84), (275, 140), (-10, 140)], '6e925a'); k.r(0, 116, W, 56, '8aa85e')
        for _ in range(60): x, y = r.randrange(W), r.randrange(30, 110); k.r(x, y, r.randrange(4, 9), 3, r.choice(['7ea266', '4a6a42', '64865a']))
        for x in range(0, W, 15): k.r(x, 88, 11, 40, 'e4dcc8'); k.r(x + 8, 88, 3, 40, 'bcb4a0')
        k.r(0, 97, W, 4, 'cfc6b0')
        alak(k, 74, 92, 1.04, BOR, REZ, KEKR, 'hosszu', .03, t, szem='4a5a3a'); terr(k, 192, 78, 1.1, -.03); anyuka(k, 134, 108, .98, SAR, .02)
        k.f([(-8, 156), (60, 151), (150, 153), (272, 150), (272, 182), (-8, 182)], 'e8dcc8'); k.v([(-8, 156), (60, 151), (150, 153), (272, 150)], 'fbf4e4', 2)
        for x in range(4, W, 22): k.r(x, 154, 7, 18, 'c8606a')
        k.f([(106, 162), (112, 154), (134, 151), (158, 154), (164, 162), (134, 168)], 'fbf4e4'); k.f([(114, 158), (118, 148), (134, 144), (152, 148), (156, 158), (134, 162)], 'b8743c'); k.v([(118, 150), (134, 146), (151, 150)], 'e0a45c', 2)
    else:      # kanapé, születésnap
        k = Kep('b49a78'); [k.r(x, y, 3, 3, 'a88c6a') for x in range(6, W, 20) for y in range(8 + x // 20 % 2 * 9, 96, 18)]
        k.f([(-10, 98), (30, 88), (132, 86), (234, 88), (275, 98), (275, 180), (-10, 180)], '7a4a52'); k.v([(-8, 99), (30, 89), (132, 87), (234, 89), (272, 99)], '9c666a', 2)
        k.r(96, 14, 72, 38, '5a3e2c'); k.r(99, 17, 66, 32, 'c8b48c'); k.f([(99, 48), (118, 30), (136, 40), (152, 26), (164, 48)], '8a9a78')
        anyuka(k, 54, 96, 1.04, KEKR, -.02); alak(k, 134, 98, 1.06, BOR, REZ, BORD, 'hosszu', 0, t, szem='4a5a3a', felulrol=True); terr(k, 212, 84, 1.12, .03)
        k.f([(86, 160), (90, 146), (134, 141), (178, 146), (182, 160), (134, 168)], 'ece2d0'); k.f([(94, 158), (96, 140), (134, 135), (172, 140), (174, 158), (134, 163)], '8a5238'); k.f([(96, 140), (134, 134), (172, 140), (134, 146)], 'f0e0c8')
        # viaszszámok a tortán: 4 és 0
        for sz, e in (('7c1c2c', 1), ('d83c4c', 0)):
            k.e([(119 + e, 137 + e), (119 + e, 133 + e), (111 + e, 133 + e), (111 + e, 130 + e), (119 + e, 117 + e), (123 + e, 117 + e), (123 + e, 130 + e), (126 + e, 130 + e), (126 + e, 133 + e), (123 + e, 133 + e), (123 + e, 137 + e)], sz)
            k.f([(139 + e, 117 + e), (145 + e, 119 + e), (147 + e, 127 + e), (145 + e, 135 + e), (139 + e, 137 + e), (133 + e, 135 + e), (131 + e, 127 + e), (133 + e, 119 + e)], sz)
        k.e([(119, 122), (119, 130), (114, 130)], BORD[1]); k.f([(139, 121), (142, 123), (143, 127), (142, 131), (139, 133), (136, 131), (135, 127), (136, 123)], BORD[1])
        k.v([(120, 118), (112, 131)], 'f49aa0'); k.v([(137, 118), (133, 121), (132, 127)], 'f49aa0')
        for x, y in ((121, 116), (139, 116)): k.r(x, y - 2, 1, 2, '3a2c2c'); k.f([(x - 1, y - 3), (x - 2, y - 5), (x, y - 10), (x + 2, y - 5), (x + 1, y - 3)], 'fbb84a'); k.r(x, y - 6, 1, 3, 'fff4d0')
    return k.im
ALLAPOT = (.12, .35, .6, .82, 1); FEJ = ((188, 66), (74, 66), (134, 71))      # Bluem feje a három képen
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
ki = ki.quantize(220, dither=0).convert('RGB'); ki.save('art/fejezet3/csaladi.png')
# aki nézi, annak a tükörképe az üvegen: Bluem, Terrence
W, H = 264, 172; tu = Image.new('RGBA', (W * 2, H))
for i in (0, 1):
    k = Kep('ff00ff'); alak(k, 150, 150, 2.6, BOR, REZ, ZOLD, 'hosszu') if i == 0 else alak(k, 118, 146, 2.7, TBOR, RASZ, FEK, 'raszta', szakall=RASZ)
    px = k.im.load(); fej = lambda x, y: px[x, y] in [h(c) for c in (BOR[1:] if i == 0 else TBOR[1:])]
    for x in range(W):
        for y in range(H):
            if px[x, y] != (255, 0, 255): tu.putpixel((i * W + x, y), (255, 255, 255, 150 if fej(x, y) else 255))
tu.save('art/fejezet3/csaladi_tukor.png')
