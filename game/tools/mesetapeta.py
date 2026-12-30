"""A mesetapéta (Virág, 2026-12-30: német mesetapéta a gyerekszobából, „teljes képernyős akárhová, pixelesen szépen átdolgozva, szimbolizálva a fantáziám triggerelődését”).
Saját alakok, egy ismétlődő mintadarab (360x270): art/tapeta/minta.png a mozgó alakok nélkül, és külön az alakok (agy, ludak, torpe, varkocs, macska, sun), amiket a scripts/mesetapeta.gd tesz rá.
Futtatás a game/ mappából: python3 tools/mesetapeta.py"""
import math, random
import numpy as np
from PIL import Image, ImageDraw
W, H = 360, 270
h = lambda s: tuple(int(s[i:i + 2], 16) for i in (0, 2, 4)) + (255,)
def kever(a, b, t): return tuple(round(a[i] + (b[i] - a[i]) * t) for i in range(3)) + (255,)
SOT, FENY = h('2c3444'), h('fff2cc')
class Lap:
    def __init__(s, w, hh, korbe=False): s.w, s.h, s.k, s.o = w, hh, korbe, 0; s.a = np.zeros((hh, w, 4), 'uint8')
    def maszk(s, p, sima=True):      # zárt alak a megadott pontokon át; körbeér a minta szélén
        p = [(x + s.o, y) for x, y in p]
        if sima:
            n = len(p); q = []
            for i in range(n):
                a, b, c, d = p[i - 1], p[i], p[(i + 1) % n], p[(i + 2) % n]
                for j in range(8):
                    t = j / 8; q.append(tuple(.5 * (2 * b[k] + (c[k] - a[k]) * t + (2 * a[k] - 5 * b[k] + 4 * c[k] - d[k]) * t * t + (3 * b[k] - a[k] - 3 * c[k] + d[k]) * t ** 3) for k in (0, 1)))
            p = q
        im = Image.new('1', (s.w * 3, s.h)); ImageDraw.Draw(im).polygon([(x + s.w, y) for x, y in p], fill=1); m = np.array(im)
        return m[:, :s.w] | m[:, s.w:2 * s.w] | m[:, 2 * s.w:] if s.k else m[:, s.w:2 * s.w]
    def fest(s, m, c, ar=2, vonal=True, fe=0):      # lapos folt, balról-föntről fény, jobbra-lent árnyék, saját sötétebb körvonal
        c = h(c) if isinstance(c, str) else c; s.a[m] = c; tol = lambda dx, dy: np.roll(np.roll(m, dy, 0), dx, 1)
        if ar: s.a[m & ~tol(-ar, -ar)] = kever(c, SOT, .2)
        if fe: s.a[m & ~tol(fe, fe)] = kever(c, FENY, .4)
        if vonal: s.a[m & ~(tol(1, 0) & tol(-1, 0) & tol(0, 1) & tol(0, -1))] = kever(c, SOT, .5)
    def alak(s, p, c, ar=2, vonal=True, sima=True, fe=0): m = s.maszk(p, sima); s.fest(m, c, ar, vonal, fe); return m
    def kor(s, x, y, r, c, q=1, **k): return s.alak([(x + math.cos(i * .7854) * r, y + math.sin(i * .7854) * r * q) for i in range(8)], c, **k)
    def p(s, x, y, w, hh, c):
        x += s.o
        for i in range(w):
            X = int(x + i) % s.w if s.k else int(x + i)
            if 0 <= X < s.w: s.a[max(0, int(y)):max(0, int(y + hh)), X] = h(c)
    def ment(s, n): Image.fromarray(s.a).save(f'art/tapeta/{n}.png', optimize=True)
def fenyo(L, x, y, m, c, r):      # csipkés szélű emeletek, a fény balról
    x += L.o; o, L.o = L.o, 0; c = h(c); L.p(x - 1, y - 5, 3, 6, '6a5046'); n = max(4, m // 9)
    for e in range(n - 1, -1, -1):
        w = m * .34 * (e + 1) / n + 1; t = y - m + m * .9 * e / n; b = t + m * .3; bal, jobb = [], []; k = max(2, int(w / 3.2))
        for i in range(k + 1): u = i / k; bal += [(x - w * u, t + (b - t) * u ** .8), (x - w * u + 1.5, t + (b - t) * u ** .8 - 1.5)]; jobb += [(x + w * u, t + (b - t) * u ** .8), (x + w * u - 1.5, t + (b - t) * u ** .8 - 1.5)]
        alja = [(x + w * (1 - 2 * i / (2 * k)), b - (3 if i % 2 else 0) + r.randrange(2)) for i in range(2 * k + 1)]; ma = L.maszk(jobb + alja + bal[::-1], False); L.a[ma] = c; X = np.arange(L.w)[None, :].repeat(L.h, 0)
        d = (X - x + L.w // 2) % L.w - L.w // 2 if L.k else X - x; L.a[ma & (d > w * .12)] = kever(c, SOT, .26); al = ma & ~np.roll(ma, -2, 0); L.a[al] = kever(c, SOT, .42); L.a[ma & (d < -w * .3) & ~np.roll(ma, 1, 0)] = kever(c, FENY, .35)
        for q in range(int(w)): X_, Y_ = int(x - w * .8 + r.random() * w * 1.5) % L.w, int(t + (b - t) * r.uniform(.45, .85)); (0 <= Y_ < L.h and ma[Y_, X_]) and L.p(X_, Y_, 2, 1, '%02x%02x%02x' % (kever(c, FENY, .2) if (X_ - x) % L.w > L.w / 2 else kever(c, SOT, .36))[:3])
    L.o = o
def lomb(L, x, y, w, hh, c, r, virag=None):
    c = h(c)
    for i in range(int(w * hh / 34)):
        a, q = r.random() * 6.28, math.sqrt(r.random()); X, Y = x + math.cos(a) * w * q / 2, y + math.sin(a) * hh * q / 2; t = (Y - y) / hh + (X - x) / w * .5; s = 2 + r.random() * 2.4
        L.kor(X, Y, s, kever(c, SOT, .3) if t > .22 else c if t > -.12 else kever(c, FENY, .28), q=.75, ar=0, vonal=False)
    for i in range(int(w * hh / 60) if virag else 0):
        a, q = r.random() * 6.28, math.sqrt(r.random()); X, Y = int(x + math.cos(a) * w * q / 2.2), int(y + math.sin(a) * hh * q / 2.2); v = h(virag); L.p(X, Y, 2, 2, virag); L.a[Y, (X + L.o) % L.w] = kever(v, FENY, .5); L.a[Y + 1, (X + L.o + 1) % L.w] = kever(v, SOT, .3)
def fonat(L, x, y, n, m, c, w=4.0, hull=lambda i: 0):      # hajfonat: egymásba csúszó, ferde tincsek
    for i in range(n):
        X, Y, o = x + hull(i), y + i * m, 1 if i % 2 else -1; L.alak([(X - o * w * .5, Y - m * .2), (X + o * w * .8, Y - m * .7), (X + o * w, Y + m * .3), (X + o * w * .2, Y + m * 1.1), (X - o * w * .8, Y + m * .9)], c, ar=1, fe=1)
def teteje(L, p, c, r):      # cserepes tető
    m = L.alak(p, c, ar=0, sima=False); ys, xs = np.where(m); c = h(c)
    for Y, X in zip(ys, xs):
        s = (Y - ys.min()); q = L.a[Y, X]
        if s % 4 == 3 and tuple(q) == c: L.a[Y, X] = kever(c, SOT, .3)
        elif s % 4 == 2 and (X + (s // 4 % 2) * 2) % 5 == 0 and tuple(q) == c: L.a[Y, X] = kever(c, SOT, .24)
        elif s % 4 == 0 and tuple(q) == c and (X * 7 + s) % 11 < 4: L.a[Y, X] = kever(c, FENY, .3)
def szovet(L, m, c, fajta, k=6):      # szövetminta a ruhára
    Y, X = np.where(m); c = h(c) if isinstance(c, str) else c
    v = {'potty': (X + (Y // k % 2) * k // 2) % k + Y % k == 0, 'csik': X % k == 0, 'kocka': (X % k == 0) | (Y % k == 0)}[fajta]; L.a[Y[v], X[v]] = c
def viraghegy(L, x0, x1, y0, y1, n, r):      # sűrű rét: fűcsomók, margaréta, harangvirág, szamóca
    for y in sorted(r.randrange(y0, y1) for _ in range(n)):
        x, f = r.randrange(x0, x1), r.random()
        if f < .45: c = r.choice(('8a9c5c', '9cac68', '748c58')); L.p(x, y - 3, 1, 4, c); L.p(x + 2, y - 2, 1, 3, c); L.p(x - 1, y - 1, 1, 2, c)
        elif f < .7: L.p(x, y, 1, 3, '748c58'); L.p(x - 1, y - 1, 3, 1, 'faf4e2'); L.p(x, y - 2, 1, 3, 'faf4e2'); L.p(x, y - 1, 1, 1, 'e0b040')
        elif f < .85: L.p(x, y - 3, 1, 6, '748c58'); L.p(x + 1, y - 3, 2, 2, r.choice(('7088b4', '9c78a8'))); L.p(x - 2, y - 1, 2, 2, '7c94bc')
        else: L.p(x - 1, y - 1, 5, 2, '6c8c50'); L.p(x, y + 1, 2, 2, 'c84c40'); L.p(x + 3, y + 1, 1, 1, 'faf4e2')
def felho(L, x, y, w, r):      # csigás szélű felhő
    for i in range(int(w / 7)): u = (i + .5) / (w / 7); L.kor(x - w / 2 + u * w, y - math.sin(u * 3.14) * w * .1 - r.random() * 2, 4 + math.sin(u * 3.14) * w * .09, 'f6f0de', ar=1, vonal=False)
    L.alak([(x - w * .55, y + 3), (x, y), (x + w * .55, y + 3), (x, y + 6)], 'e2e2d2', ar=0, vonal=False); L.alak([(x - w * .5, y + 1), (x, y - 5), (x + w * .5, y + 1), (x, y + 3)], 'f6f0de', ar=0, vonal=False)
def gombahaz(L, x, y, m, c='c84c40'):
    L.alak([(x - m * .35, y - m * .6), (x + m * .35, y - m * .6), (x + m * .45, y), (x - m * .45, y)], 'f2e6cc', ar=2); L.alak([(x - m * .7, y - m * .5), (x - m * .45, y - m * .95), (x, y - m * 1.2), (x + m * .5, y - m * .95), (x + m * .75, y - m * .5), (x, y - m * .42)], c, ar=3, fe=1)
    for a, b in ((-.35, -.72), (.02, -1.0), (.35, -.72), (-.05, -.66)): L.p(x + m * a, y - m * b * -1, 2, 2, 'faf4e2')
    L.alak([(x - 2, y), (x - 2, y - m * .28), (x + 1, y - m * .36), (x + 3, y - m * .28), (x + 3, y)], '7a4c3c', ar=0); L.p(x + m * .22, y - m * .36, 3, 3, 'f8dc88')
def kastely(L, x, y, r):
    K = 'cdb898'
    for dx, w, m, t in ((-26, 9, 26, 15), (22, 9, 24, 14), (-12, 10, 36, 18), (9, 10, 32, 17), (-2, 12, 44, 22)):
        L.alak([(x + dx, y - m), (x + dx + w, y - m), (x + dx + w, y), (x + dx, y)], K, ar=2, sima=False); L.alak([(x + dx - 2, y - m), (x + dx + w / 2, y - m - t), (x + dx + w + 2, y - m)], '5c8088', ar=2, sima=False, fe=1); L.p(x + dx + w / 2, y - m - t - 4, 1, 4, '6a5046'); L.p(x + dx + w / 2 + 1, y - m - t - 4, 3, 2, 'c84c50')
        for q in range(int(m // 11)): L.p(x + dx + w / 2 - 1, y - m + 4 + q * 10, 2, 4, '5a4c58')
    L.alak([(x - 32, y - 13), (x + 36, y - 13), (x + 36, y), (x - 32, y)], 'd9c4a0', ar=2, sima=False)
    for q in range(-32, 36, 5): L.p(x + q, y - 16, 3, 3, 'd9c4a0')
    L.alak([(x, y), (x, y - 7), (x + 4, y - 10), (x + 8, y - 7), (x + 8, y)], '5a4c58', ar=0)
def malom(L, x, y):
    L.alak([(x - 6, y - 26), (x + 6, y - 26), (x + 9, y), (x - 9, y)], 'e4d4b4', ar=3, sima=False); L.alak([(x - 8, y - 25), (x, y - 36), (x + 8, y - 25)], 'a85c48', ar=2, sima=False); L.p(x - 1, y - 7, 4, 7, '7a4c3c'); L.p(x, y - 19, 2, 3, '5a4c58')
    for i in range(4):
        a = .5 + i * 1.5708; c, d = math.cos(a), math.sin(a); X, Y = x, y - 27; L.alak([(X, Y), (X + c * 17 - d * 1, Y + d * 17 + c * 1), (X + c * 17 - d * 5, Y + d * 17 + c * 5), (X + c * 5 - d * 5, Y + d * 5 + c * 5)], 'f0e6d0', ar=0, sima=False)
def oregfa(L, x, y, r):      # odvas tölgy: ajtó a tövében, bagoly az odúban, lámpások az ágán
    T = '7c5c4a'; L.alak([(x - 9, y - 70), (x + 7, y - 72), (x + 10, y - 40), (x + 11, y - 14), (x + 20, y), (x + 8, y - 2), (x, y + 2), (x - 9, y - 2), (x - 20, y + 1), (x - 12, y - 14), (x - 11, y - 42)], T, ar=5, fe=2)
    for dx, y0, m in ((-6, 60, 22), (-1, 34, 14), (5, 52, 20), (-4, 18, 9)): L.p(x + dx, y - y0, 1, m, '5e4438')
    for q in ((-9, -56, -34, -70), (7, -58, 32, -72)): L.alak([(x + q[0], y + q[1] - 4), (x + q[2], y + q[3] - 1), (x + q[2], y + q[3] + 2), (x + q[0], y + q[1] + 5)], T, ar=1)
    L.kor(x, y - 44, 7, '3c3034', ar=0, q=1.1); L.alak([(x - 4, y - 38), (x - 5, y - 46), (x - 4, y - 50), (x, y - 48), (x + 4, y - 50), (x + 5, y - 46), (x + 4, y - 38)], 'b08c64', ar=1, fe=1); L.p(x - 3, y - 47, 3, 3, 'faf4e2'); L.p(x + 1, y - 47, 3, 3, 'faf4e2'); L.p(x - 2, y - 46, 1, 1, '34343e'); L.p(x + 2, y - 46, 1, 1, '34343e'); L.p(x, y - 44, 1, 2, 'e0b040')
    L.alak([(x - 5, y), (x - 5, y - 12), (x, y - 17), (x + 5, y - 12), (x + 5, y)], 'a85c48', ar=1); L.p(x + 3, y - 6, 1, 2, 'e8c86c'); L.p(x - 1, y - 12, 2, 3, 'f8dc88')
    for dx, dy, w, m in ((-26, -76, 40, 24), (24, -80, 42, 26), (0, -86, 46, 28), (-6, -72, 24, 12)): lomb(L, x + dx, y + dy, w, m, '7c9458', r)
    for dx, dy in ((-30, -62), (-18, -58), (20, -60), (32, -64)): L.p(x + dx, y + dy, 1, 5, '5e4438'); L.p(x + dx - 1, y + dy + 5, 3, 4, 'f8dc88'); L.p(x + dx - 1, y + dy + 4, 3, 1, 'c84c50')
def muzsikusok(L, x, y):      # szamár, kutya, macska, kakas egymás hátán
    G = '8c8a90'; [L.p(x + d, y - 9, 3, 9, c) for d, c in ((2, '6c6a74'), (7, G), (20, '6c6a74'), (25, G))]; [L.p(x + d, y - 1, 3, 1, '44424c') for d in (2, 7, 20, 25)]
    L.alak([(x, y - 18), (x + 14, y - 20), (x + 29, y - 18), (x + 29, y - 8), (x + 14, y - 6), (x + 1, y - 8)], G, ar=3, fe=1); L.alak([(x + 24, y - 18), (x + 31, y - 28), (x + 37, y - 29), (x + 43, y - 22), (x + 41, y - 19), (x + 35, y - 21), (x + 30, y - 12)], G, ar=2, fe=1); L.alak([(x + 32, y - 28), (x + 29, y - 38), (x + 33, y - 36), (x + 35, y - 28)], G, ar=1); L.p(x + 40, y - 22, 3, 3, 'd8d0c8'); L.p(x + 36, y - 26, 1, 1, '34343e'); L.p(x - 2, y - 17, 2, 9, '6c6a74')
    L.alak([(x + 4, y - 20), (x + 22, y - 19), (x + 22, y - 15), (x + 4, y - 15)], 'a84c58', ar=1)
    D = 'c49468'; L.alak([(x + 6, y - 28), (x + 19, y - 29), (x + 20, y - 21), (x + 5, y - 21)], D, ar=2, fe=1); L.alak([(x + 17, y - 27), (x + 19, y - 34), (x + 25, y - 34), (x + 28, y - 30), (x + 22, y - 28)], D, ar=1); L.p(x + 18, y - 33, 2, 5, '94684c'); L.p(x + 27, y - 31, 2, 1, '34343e'); L.p(x + 23, y - 32, 1, 1, '34343e'); L.p(x + 6, y - 21, 2, 3, D); L.p(x + 17, y - 21, 2, 3, D)
    M = 'e0a050'; L.alak([(x + 7, y - 35), (x + 15, y - 36), (x + 16, y - 29), (x + 6, y - 29)], M, ar=1, fe=1); L.alak([(x + 13, y - 34), (x + 13, y - 41), (x + 15, y - 39), (x + 18, y - 41), (x + 19, y - 36), (x + 16, y - 33)], M, ar=0, sima=False); L.p(x + 17, y - 37, 1, 1, '34343e'); L.p(x + 5, y - 38, 1, 6, M); L.p(x + 9, y - 35, 1, 5, 'b87838')
    L.alak([(x + 8, y - 40), (x + 13, y - 40), (x + 15, y - 47), (x + 12, y - 48), (x + 10, y - 44), (x + 5, y - 46)], 'f4ead0', ar=1); L.p(x + 12, y - 50, 3, 2, 'c84c40'); L.p(x + 15, y - 47, 2, 1, 'e0a040'); L.p(x + 3, y - 47, 3, 4, '4c7f7c')
def tokhinto(L, x, y):
    T = 'dc8c44'; L.alak([(x, y - 14), (x + 6, y - 25), (x + 16, y - 28), (x + 27, y - 25), (x + 33, y - 14), (x + 26, y - 5), (x + 8, y - 5)], T, ar=4, fe=2)
    for q in (7, 12, 22, 27): L.alak([(x + q, y - 24), (x + q + (1 if q < 16 else -1) * -2, y - 14), (x + q, y - 6), (x + q + 1, y - 6), (x + q + (1 if q < 16 else -1) * -1, y - 14)], 'b86c34', ar=0, vonal=False)
    L.alak([(x + 11, y - 9), (x + 11, y - 19), (x + 16, y - 22), (x + 22, y - 19), (x + 22, y - 9)], '6c4a50', ar=0); L.p(x + 13, y - 18, 7, 6, 'f8dc88'); L.p(x + 14, y - 17, 3, 5, 'c84c50'); L.p(x + 14, y - 18, 2, 2, 'e2b490'); L.alak([(x + 15, y - 27), (x + 16, y - 33), (x + 20, y - 34), (x + 18, y - 28)], '6c8c50', ar=0)
    for q in (5, 27): L.kor(x + q, y - 3, 5, 'e8c86c', ar=1); L.kor(x + q, y - 3, 3, 'dcd0a0', ar=0, vonal=False); L.p(x + q, y - 6, 1, 7, 'b8883c'); L.p(x + q - 3, y - 3, 7, 1, 'b8883c')
    for q in (40, 51): L.alak([(x + q, y - 2), (x + q + 2, y - 7), (x + q + 8, y - 6), (x + q + 11, y - 3), (x + q + 8, y)], 'b4a8a8', ar=1, fe=1); L.kor(x + q + 6, y - 8, 2, 'd8b4a8', ar=0); L.p(x + q + 9, y - 4, 1, 1, '34343e'); L.p(x + q - 3, y - 1, 4, 1, 'd8b4a8')
    L.p(x + 32, y - 5, 20, 1, 'a84c58')
def medve(L, x, y):      # medve hálóingben, gyertyával
    B = '8c6448'; L.p(x + 3, y - 4, 5, 4, B); L.p(x + 11, y - 4, 5, 4, B); m = L.alak([(x + 3, y - 26), (x + 15, y - 26), (x + 19, y - 4), (x, y - 4)], 'e8e4d4', ar=3, fe=1); szovet(L, m & (L.a[..., 0] > 220), 'a8bccc', 'csik', 4); L.kor(x + 5, y - 38, 3, B, ar=1); L.kor(x + 14, y - 38, 3, B, ar=1); L.kor(x + 9.5, y - 32, 7, B, ar=2, fe=1); L.kor(x + 13, y - 30, 3, 'c49c78', ar=0); L.p(x + 14, y - 32, 2, 2, '34343e'); L.p(x + 10, y - 34, 1, 1, '34343e')
    L.alak([(x + 13, y - 24), (x + 22, y - 22), (x + 22, y - 18), (x + 13, y - 18)], 'e8e4d4', ar=1); L.kor(x + 23, y - 20, 2.4, B, ar=0); L.p(x + 22, y - 28, 2, 7, 'faf4e2'); L.p(x + 22, y - 31, 2, 3, 'f8c85c'); L.alak([(x + 4, y - 37), (x + 9, y - 41), (x + 15, y - 38), (x + 7, y - 43), (x - 2, y - 36)], '5c7f94', ar=0)
def juh(L, x, y):
    L.p(x + 2, y - 2, 1, 3, '5a4c58'); L.p(x + 7, y - 2, 1, 3, '5a4c58'); L.alak([(x, y - 5), (x + 3, y - 8), (x + 8, y - 8), (x + 11, y - 5), (x + 8, y - 1), (x + 2, y - 1)], 'f4efe0', ar=2); L.p(x - 2, y - 7, 3, 4, '5a4c58'); L.p(x - 3, y - 6, 1, 2, '5a4c58')
def lovas(L, x, y):      # herceg fehér lovon, piros köpenyben
    F = 'efe8dc'
    for d in (3, 7, 18, 22): L.p(x + d, y - 8, 2, 8, 'cfc4bc' if d in (3, 18) else F); L.p(x + d, y - 1, 2, 1, '5a4c58')
    L.alak([(x, y - 15), (x + 12, y - 16), (x + 24, y - 15), (x + 25, y - 8), (x + 12, y - 6), (x + 1, y - 8)], F, ar=2); L.alak([(x + 20, y - 14), (x + 26, y - 24), (x + 32, y - 23), (x + 35, y - 18), (x + 31, y - 18), (x + 26, y - 9)], F, ar=1); L.p(x + 22, y - 22, 3, 8, 'c8a878'); L.p(x - 2, y - 14, 2, 9, 'c8a878'); L.p(x + 30, y - 21, 1, 1, '34343e'); L.p(x + 26, y - 17, 7, 1, 'a84c58')
    L.alak([(x + 9, y - 26), (x + 14, y - 26), (x + 16, y - 15), (x + 8, y - 15)], '5c7f94', ar=1); L.alak([(x + 10, y - 27), (x + 3, y - 18), (x, y - 11), (x + 9, y - 14)], 'c84c50', ar=2); L.alak([(x + 11, y - 16), (x + 16, y - 15), (x + 17, y - 7), (x + 14, y - 7)], '5a4c58', ar=0); L.kor(x + 12, y - 29, 3, 'e2b490', ar=0); L.alak([(x + 8, y - 31), (x + 12, y - 35), (x + 17, y - 31)], '5c7f94', ar=0); L.p(x + 8, y - 36, 2, 4, 'e8c86c'); L.p(x + 15, y - 21, 7, 2, '5c7f94')
def ketgyerek(L, x, y):
    for dx, c, H_, sz in ((0, 'c84c50', 'e0b050', 1), (13, '5c7f94', '94583c', 0)):
        L.p(x + dx + 2, y - 5, 2, 5, 'efe2c4'); L.p(x + dx + 5, y - 5, 2, 5, 'efe2c4'); L.p(x + dx + 2, y - 1, 3, 1, '5a4c58'); L.p(x + dx + 5, y - 1, 3, 1, '5a4c58')
        L.alak([(x + dx + 2, y - 14), (x + dx + 7, y - 14), (x + dx + (10 if sz else 8), y - 4), (x + dx - (1 if sz else -1), y - 4)], c, ar=1); L.kor(x + dx + 4.5, y - 17, 3.5, 'e2b490', ar=0); L.alak([(x + dx, y - 15), (x + dx + 1, y - 21), (x + dx + 5, y - 22), (x + dx + 8, y - 19), (x + dx + 4, y - 19)], H_, ar=0)
    L.p(x + 8, y - 11, 6, 2, 'efe2c4'); L.p(x + 21, y - 10, 5, 4, 'a87c4c')
def kut(L, x, y):
    L.p(x + 2, y - 26, 2, 20, '7c5c4a'); L.p(x + 18, y - 26, 2, 20, '7c5c4a'); teteje(L, [(x - 3, y - 24), (x + 11, y - 35), (x + 25, y - 24)], 'b8604c', None); L.p(x + 4, y - 20, 14, 2, '94684c'); L.p(x + 10, y - 18, 1, 7, '5e4438'); L.p(x + 8, y - 12, 5, 4, 'a87c4c'); L.alak([(x, y - 9), (x + 22, y - 9), (x + 21, y), (x + 1, y)], 'b0a890', ar=2, sima=False)
    for i in range(6): L.p(x + 2 + i * 4 - (i % 2), y - 7 + (i % 2) * 3, 3, 1, '88806c')
def haziko(L, x, y, r):      # ház a felhőn: almafa, létra lefelé, ablakban néni
    felho(L, x + 22, y + 6, 74, r); L.alak([(x, y - 18), (x + 30, y - 18), (x + 30, y + 4), (x, y + 4)], 'f0dca4', ar=3, sima=False); teteje(L, [(x - 6, y - 16), (x + 8, y - 34), (x + 24, y - 34), (x + 36, y - 16)], 'b8604c', r); L.p(x + 24, y - 40, 5, 10, 'a86850'); L.p(x + 23, y - 41, 7, 2, '7c4c40')
    L.p(x + 5, y - 12, 12, 10, '7c5848'); L.p(x + 6, y - 11, 10, 8, '4a4658'); L.kor(x + 11, y - 7, 3, 'e2b490', ar=0); L.alak([(x + 7, y - 7), (x + 11, y - 12), (x + 15, y - 7), (x + 11, y - 9)], 'f4ead0', ar=0); L.p(x + 4, y - 2, 14, 2, 'c84c50'); L.p(x + 21, y - 11, 6, 15, '7a4c3c')
    L.p(x + 44, y - 10, 3, 14, '7c5c4a'); lomb(L, x + 45, y - 18, 26, 20, '8aa060', r, 'c84c40')
    for i in range(18): L.p(x + 25, y + 10 + i * 4, 6, 1, 'c4a070')
    L.p(x + 24, y + 6, 1, 78, 'a07c54'); L.p(x + 31, y + 6, 1, 78, 'a07c54'); L.alak([(x + 25, y + 40), (x + 30, y + 40), (x + 31, y + 50), (x + 25, y + 50)], '5c7f94', ar=1); L.kor(x + 28, y + 37, 3, 'e2b490', ar=0); L.alak([(x + 24, y + 37), (x + 28, y + 32), (x + 32, y + 36), (x + 28, y + 36)], '94583c', ar=0); L.p(x + 25, y + 50, 2, 6, '5a4c58'); L.p(x + 29, y + 50, 2, 4, '5a4c58')
def hattyu(L, x, y):
    L.alak([(x, y - 2), (x + 3, y - 9), (x + 12, y - 8), (x + 18, y - 5), (x + 16, y), (x + 3, y + 1)], 'faf6ea', ar=2); L.alak([(x + 14, y - 4), (x + 18, y - 9), (x + 16, y - 16), (x + 20, y - 18), (x + 22, y - 15), (x + 20, y - 8), (x + 18, y - 2)], 'faf6ea', ar=1); L.p(x + 22, y - 16, 3, 1, 'e0903c'); L.p(x + 18, y - 21, 4, 2, 'e8c04c'); L.p(x + 20, y - 16, 1, 1, '34343e')
def minta():
    L = Lap(W, H, True); r = random.Random(7); L.a[:] = h('b4ccd0')
    for y, c in ((22, 'c8d6cc'), (46, 'dadfca'), (72, 'ece4c8')): L.alak([(-1, y + 5), (50, y - 4), (110, y + 6), (180, y - 3), (270, y + 5), (361, y + 5), (361, 130), (-1, 130)], c, ar=0, vonal=False)
    for x, y, w in ((88, 14, 60), (200, 26, 52), (128, 52, 44), (350, 10, 40), (250, 62, 40)): felho(L, x, y, w, r)
    # távoli hegyek, havas falu, dombsorok szántással
    L.alak([(-1, 86), (24, 70), (44, 82), (70, 64), (96, 84), (130, 74), (170, 88), (220, 72), (262, 86), (300, 74), (361, 86), (361, 150), (-1, 150)], 'b4c4bc', ar=4, vonal=False)
    for x, y in ((24, 71), (70, 65), (220, 73), (300, 75)): L.alak([(x - 8, y + 6), (x, y - 1), (x + 8, y + 6), (x + 3, y + 5), (x, y + 8), (x - 3, y + 5)], 'f4f0e2', ar=0, vonal=False, sima=False)
    L.alak([(-1, 96), (50, 86), (110, 94), (170, 84), (240, 94), (300, 84), (361, 96), (361, 150), (-1, 150)], 'cdd4b4', ar=0, vonal=False)
    for x, y, m in ((76, 92, 0), (84, 91, 9), (92, 93, 0), (101, 92, 0), (112, 93, 0)):
        L.p(x, y - 6, 7, 7, 'c4b8a4'); L.alak([(x - 1, y - 5), (x + 3.5, y - 10 - m), (x + 8, y - 5)], 'f4f0e2', ar=0, sima=False); L.p(x + 3, y - 3, 1, 2, 'e0a850')
    L.alak([(-1, 108), (60, 98), (130, 108), (190, 100), (260, 106), (320, 98), (361, 108), (361, 220), (-1, 220)], 'c2c890', ar=0, vonal=False)
    for i in range(9): L.alak([(300 + i * 7, 100), (303 + i * 7, 100), (292 + i * 9, 126), (288 + i * 9, 126)], 'aeb87c', ar=0, vonal=False)
    kastely(L, 172, 108, r); malom(L, 302, 106)
    L.alak([(120, 124), (180, 114), (240, 120), (300, 116), (361, 126), (380, 220), (110, 220)], 'a8b87c', ar=0, vonal=False); viraghegy(L, 0, 360, 112, 176, 150, r)
    # patak: az óriás lábától a hattyús tóig
    VIZ = '88b4bc'; L.alak([(222, 122), (232, 120), (240, 140), (262, 158), (240, 172), (262, 186), (276, 206), (250, 220), (196, 218), (180, 204), (204, 190), (214, 172), (208, 154), (222, 140)], VIZ, ar=0, vonal=False, fe=2)
    for _ in range(46): x, y = r.randrange(196, 262), r.randrange(140, 216); (abs(int(L.a[y, x, 2]) - 188) < 3) and L.p(x, y, r.randrange(4, 9), 1, r.choice(('b4d4d4', '6c9ca8')))
    # a vártól lejövő út: lovas, két gyerek kézen fogva, juhok
    L.alak([(176, 108), (180, 108), (186, 118), (172, 128), (160, 140), (170, 152), (162, 156), (150, 142), (162, 126), (176, 117)], 'dccca0', ar=1, vonal=False)
    lovas(L, 176, 134); ketgyerek(L, 152, 172)
    for x, y in ((252, 176), (286, 128), (300, 134), (314, 126), (342, 130), (352, 138)): juh(L, x, y)
    # az óriás szikláján ül
    L.o = 62; L.alak([(172, 122), (180, 112), (206, 108), (222, 112), (236, 130), (244, 150), (236, 172), (190, 172), (176, 152)], '94a874', ar=5, vonal=False, fe=2); L.alak([(172, 126), (180, 118), (190, 122), (188, 150), (176, 152)], 'a49c8c', ar=3)
    BOR, KEK, SZAK = 'e2b490', '5c7f94', 'b0683c'
    L.alak([(176, 112), (188, 116), (180, 134), (178, 150), (168, 151), (170, 134)], BOR); L.alak([(162, 112), (174, 110), (170, 130), (166, 146), (155, 147), (159, 130)], BOR, fe=1)      # lábszárak
    L.alak([(190, 92), (212, 96), (214, 116), (196, 122), (172, 122), (156, 118), (158, 107), (174, 103)], KEK, ar=3, fe=1); L.alak([(172, 112), (196, 112), (194, 113), (174, 114)], '48667a', ar=0, vonal=False); L.alak([(156, 116), (168, 120), (167, 125), (155, 121)], KEK, ar=1); L.alak([(172, 121), (185, 121), (183, 127), (172, 126)], KEK, ar=1)      # nadrág
    L.alak([(188, 64), (202, 60), (214, 70), (218, 92), (212, 106), (194, 106), (186, 92)], 'efe2c4', ar=3)      # ing: hajlott hát
    L.alak([(189, 72), (197, 74), (194, 92), (180, 106), (168, 110), (165, 104), (180, 96)], 'efe2c4', ar=2, fe=1); L.alak([(172, 101), (170, 111), (161, 112), (160, 105)], BOR)
    L.alak([(186, 44), (196, 42), (202, 50), (200, 64), (190, 68), (182, 62), (177, 58), (181, 52)], BOR); L.alak([(180, 60), (188, 58), (196, 62), (194, 76), (184, 84), (176, 74)], SZAK, ar=2, fe=1)
    L.alak([(181, 50), (184, 40), (196, 36), (206, 44), (206, 60), (199, 66), (198, 54), (190, 48)], SZAK, ar=2, fe=1); L.p(182, 55, 4, 1, '7c5848')
    L.p(161, 97, 5, 4, '8c6c58'); L.p(162, 95, 5, 3, '8c6c58'); L.p(164, 97, 3, 4, 'd05c48'); L.p(166, 96, 1, 1, '34343e'); L.p(167, 97, 1, 1, 'e0b040'); L.p(158, 97, 3, 1, '6c5448')      # vörösbegy a kézfején
    szovet(L, L.maszk([(188, 66), (202, 62), (212, 72), (216, 92), (210, 104), (196, 104), (188, 92)]) & (L.a[..., :3] == h('efe2c4')[:3]).all(2), 'dccca4', 'csik', 4)
    for y in (50, 54, 58): L.p(199, y, 4, 1, '8c5030')
    for x, y in ((180, 66), (186, 70), (180, 74), (185, 64), (190, 66)): L.p(x, y, 1, 4, '8c5030')
    L.o = 0
    L.alak([(10, 48), (44, 48), (46, 190), (6, 190)], 'd9c4a0', ar=6, sima=False)
    for i in range(60):
        x, y = r.randrange(10, 40), r.randrange(52, 180); L.p(x, y, r.randrange(4, 8), 1, r.choice(('b89c7c', 'c8b08c', 'ecdcb8')))
    L.alak([(4, 24), (50, 24), (48, 52), (6, 52)], 'e8d6b0', ar=4, sima=False); teteje(L, [(0, 26), (27, -2), (54, 26)], 'b8604c', r); L.p(26, -2, 2, 6, 'd8a848')
    for x in range(6, 48, 7): L.p(x, 50, 4, 5, 'c4a884')
    L.alak([(18, 48), (18, 35), (27, 29), (36, 35), (36, 48)], '4a4658', ar=0); L.p(16, 47, 22, 2, 'a87c58')
    lomb(L, 12, 120, 12, 70, '7c9468', r, 'c8566c'); lomb(L, 42, 150, 14, 60, '7c9468', r, 'd8748a')
    L.kor(27, 41, 5, 'e2b490', ar=1); L.alak([(21, 44), (22, 36), (28, 33), (33, 37), (33, 46), (30, 40), (24, 40)], 'e0b050', ar=1); L.p(24, 41, 2, 1, '8c5c4c'); L.p(29, 41, 2, 1, '8c5c4c'); L.p(18, 45, 18, 3, 'a87c58')
    # rózsás udvar: a szakács elaludt, a tortája a falon
    L.alak([(54, 118), (76, 110), (118, 112), (146, 120), (148, 160), (50, 160)], 'c8a888', ar=3, sima=False); teteje(L, [(56, 117), (76, 104), (118, 106), (146, 118), (146, 122), (118, 113), (76, 112), (56, 124)], 'b8604c', r)
    for i in range(50): x, y = r.randrange(58, 142), r.randrange(122, 152); L.p(x, y, r.randrange(3, 7), 1, r.choice(('b08c70', 'd8bc9c')))
    for x in (66, 82, 98, 114, 130): L.alak([(x, 148), (x, 132), (x + 5, 126), (x + 10, 132), (x + 10, 148)], '6c5c60', ar=0)
    L.p(68, 134, 6, 12, 'f0cc80'); L.p(100, 134, 6, 12, 'f0cc80'); L.p(70, 138, 2, 8, '8c5060'); L.p(84, 140, 5, 8, '4a4658')
    lomb(L, 56, 140, 30, 44, '7c9468', r, 'c8566c'); lomb(L, 146, 138, 26, 38, '7c9468', r, 'c8566c'); lomb(L, 100, 158, 100, 14, '87a070', r, 'd8748a')
    L.alak([(94, 146), (106, 144), (113, 152), (114, 163), (92, 163), (90, 153)], 'f4efe0', ar=3, fe=1); L.kor(104, 141, 5, 'e2b490', ar=1); L.alak([(97, 138), (95, 130), (101, 127), (108, 127), (112, 132), (109, 138)], 'faf6ea', ar=2); L.p(105, 142, 3, 1, '8c5c4c'); L.p(107, 144, 2, 1, 'dc9080'); L.p(112, 160, 9, 3, '5a4c58'); L.p(97, 153, 10, 1, 'd8d0bc')
    L.alak([(118, 152), (134, 152), (133, 162), (119, 162)], 'e8b4a8', ar=2, sima=False); L.p(118, 152, 16, 3, 'faf4e2'); L.alak([(121, 146), (131, 146), (131, 152), (121, 152)], 'c87c68', ar=1, sima=False); L.p(121, 146, 10, 2, 'faf4e2'); L.p(125, 142, 3, 4, 'c84c40')
    haziko(L, 296, 34, r)
    # hátsó fenyők, köztük fénylő ablakok
    for x, y, m in ((62, 200, 44), (352, 178, 50), (282, 174, 44), (160, 184, 50), (8, 216, 60), (338, 170, 36), (148, 196, 40), (296, 168, 38), (46, 212, 48), (186, 178, 34), (268, 178, 34)): fenyo(L, x, y, m, r.choice(('7ea49c', '8cb0a4', '74988c')), r)
    gombahaz(L, 150, 206, 16, 'c07c48'); viraghegy(L, 0, 360, 176, 214, 90, r)
    hattyu(L, 236, 212); L.o = -20; L.alak([(248, 188), (268, 188), (264, 195), (252, 195)], 'a87850', ar=1, sima=False); L.p(257, 172, 1, 16, '7c5c4a'); L.alak([(258, 172), (268, 183), (258, 184)], 'faf4e2', ar=0, sima=False); L.p(251, 183, 4, 5, 'c84c50'); L.kor(253, 181, 2, 'e2b490', ar=0); L.o = 0
    L.o = 144
    L.alak([(148, 178), (200, 178), (202, 214), (146, 214)], 'e8bc78', ar=5, sima=False); L.alak([(140, 182), (143, 166), (152, 152), (168, 146), (182, 146), (197, 152), (204, 166), (207, 182), (175, 186)], '9c5c40', ar=5, fe=2)
    for i in range(6): x = 148 + i * 9; L.alak([(x, 180), (x + 1, 160 - 9 * math.sin(i / 6 * 3.14)), (x + 4, 154 - 9 * math.sin(i / 6 * 3.14)), (x + 5, 180)], '7e4836' if i % 2 else 'b47450', ar=0, vonal=False)
    L.alak([(150, 158), (160, 150), (176, 145), (192, 150), (200, 160), (194, 163), (188, 157), (182, 164), (174, 156), (166, 163), (160, 157)], 'f6ead0', ar=1); L.kor(175, 144, 4, 'c84c50', ar=1, fe=1)
    L.p(188, 132, 8, 18, 'a86850'); L.p(188, 132, 3, 18, 'c08468'); L.p(186, 131, 12, 2, '7c4c40')
    L.alak([(180, 214), (180, 198), (186, 191), (192, 198), (192, 214)], '7a4c3c', ar=2); L.p(189, 206, 1, 1, 'e8c86c'); L.p(153, 192, 16, 13, '6a4a3c'); L.p(154, 193, 14, 11, 'f8dc88'); L.p(160, 193, 1, 11, '6a4a3c'); L.p(154, 198, 14, 1, '6a4a3c')
    for x, c in ((150, 'c84c50'), (157, 'f6ead0'), (164, '6c9c8c'), (171, 'd8a848')): L.kor(x, 185, 2, c, ar=0)
    for x, y in ((156, 170), (165, 172), (178, 174), (190, 170), (199, 174)): L.p(x, y, 2, 2, 'f6ead0')
    L.o = 0
    # rőzserakás, kemence
    L.alak([(274, 214), (274, 196), (281, 186), (291, 184), (298, 192), (299, 214)], 'b88c74', ar=3, fe=1); L.alak([(279, 214), (279, 202), (285, 197), (291, 202), (291, 214)], '4a3034', ar=0); L.alak([(281, 214), (283, 206), (285, 209), (288, 203), (290, 214)], 'f09040', ar=0, vonal=False); L.p(284, 210, 3, 4, 'f8dc88')
    for i in range(7): L.p(277 + (i * 5) % 18, 189 + (i * 7) % 20, 4, 1, '94685c')
    # elöl: tisztás és sötét fenyők
    L.alak([(-1, 216), (60, 208), (130, 218), (200, 214), (270, 218), (361, 212), (361, 271), (-1, 271)], 'b8bc80', ar=0, vonal=False); L.alak([(-1, 240), (90, 232), (180, 242), (280, 234), (361, 240), (361, 271), (-1, 271)], 'ccc890', ar=0, vonal=False)
    for i in range(24): x = 128 + i * 9 + r.randrange(4); L.alak([(x, 252 + i % 3 * 5), (x + 5, 251 + i % 3 * 5), (x + 7, 254 + i % 3 * 5), (x + 2, 256 + i % 3 * 5)], 'e0d8b4', ar=1, vonal=False)
    viraghegy(L, 0, 360, 214, 236, 110, r)
    for x, y, m in ((40, 228, 58), (354, 226, 66), (112, 222, 46), (134, 222, 50), (240, 226, 30)): fenyo(L, x, y, m, r.choice(('4c7f7c', '457470')), r)
    oregfa(L, 184, 240, r); medve(L, 212, 246); muzsikusok(L, 306, 242)
    L.o = 118
    L.alak([(160, 210), (170, 208), (178, 214), (181, 232), (156, 232), (157, 218)], 'a85868', ar=3, fe=1); L.alak([(156, 204), (164, 197), (174, 199), (178, 210), (170, 216), (160, 214)], '5a6c80', ar=2, fe=1)
    L.alak([(162, 202), (156, 211), (149, 217), (147, 213), (154, 206)], '5a6c80', ar=1); L.p(146, 213, 3, 3, BOR); L.alak([(147, 199), (151, 194), (156, 191), (161, 195), (160, 203), (153, 204)], BOR, ar=1); L.alak([(151, 194), (155, 188), (163, 189), (166, 197), (161, 204), (158, 197)], 'efe2c4', ar=1); L.alak([(140, 217), (154, 217), (152, 226), (142, 226)], 'b88450', ar=2, sima=False); L.p(143, 215, 3, 3, 'c84c50'); L.p(148, 215, 3, 3, 'c84c50'); L.p(168, 212, 2, 3, 'f0dc98')
    szovet(L, L.maszk([(162, 214), (176, 214), (180, 230), (158, 230)]), 'c88490', 'potty', 5); L.o = 0
    kut(L, 14, 246); viraghegy(L, 0, 360, 238, 262, 130, r)
    # nagy lány ül a füvön, az ölében a sün
    SZ, HAJ = '7c9cb0', 'c89a58'
    L.alak([(62, 238), (82, 232), (106, 240), (114, 256), (106, 266), (76, 268), (52, 262)], SZ, ar=4, fe=1)      # szoknya
    for i in range(9): L.p(60 + i * 6, 246 + (i * 5) % 14, 2, 2, 'e8e4cc')
    L.alak([(106, 256), (120, 258), (132, 262), (131, 267), (116, 266), (104, 266)], 'efe2c4', ar=1); L.alak([(128, 257), (136, 260), (135, 268), (127, 267)], '9c4c44', ar=1)      # láb, cipő
    L.alak([(70, 208), (84, 207), (91, 218), (91, 236), (80, 242), (66, 240), (64, 222)], 'efe2c4', ar=3, fe=1)      # ingváll
    L.alak([(66, 214), (90, 212), (91, 220), (90, 238), (70, 240), (65, 228)], '9c4c5c', ar=3); L.alak([(82, 213), (90, 217), (97, 230), (106, 238), (103, 243), (92, 238), (83, 226)], 'efe2c4', ar=2, fe=1); L.alak([(103, 236), (110, 239), (109, 244), (102, 243)], BOR, ar=0)      # kar
    L.alak([(77, 200), (86, 200), (86, 210), (76, 211)], BOR, ar=1); L.alak([(78, 178), (92, 177), (96, 186), (98.6, 193), (96, 195), (95, 203), (86, 206), (78, 200)], BOR, ar=1); L.p(91, 190, 3, 1, '8c5c4c'); L.p(89, 197, 3, 2, 'dc9080')
    L.alak([(92, 176), (84, 170), (71, 173), (65, 186), (68, 202), (78, 207), (86, 200), (86, 190), (93, 184), (97, 184)], HAJ, ar=3, fe=2)
    fonat(L, 65, 203, 8, 4.6, HAJ, 4.5, lambda i: -i * .5)
    L.alak([(58, 239), (66, 239), (65, 247), (59, 247)], HAJ, ar=1); L.p(59, 238, 7, 2, 'c84c50')
    szovet(L, L.maszk([(68, 217), (88, 216), (88, 237), (70, 238)]), 'b87080', 'potty', 5)
    for i in range(9): L.p(68 + i * 2.6, 180 + abs(4 - i) * 2.2, 1, 7, 'a87840')
    for x, y in ((70, 176), (76, 172), (83, 170), (89, 172)): L.kor(x, y, 2, r.choice(('faf4e2', 'c8566c', '7088b4')), ar=0); L.p(x, y, 1, 1, 'e0b040')
    L.o = 14
    R = 'c8743c'; L.alak([(114, 222), (124, 218), (130, 226), (130, 236), (118, 236)], R, ar=2, fe=1); L.alak([(128, 233), (134, 226), (134, 217), (139, 218), (141, 228), (133, 237)], R, ar=2, fe=1); L.alak([(134, 218), (136, 213), (139, 218), (137, 221)], 'faf4e2', ar=0)
    L.alak([(108, 213), (109, 206), (113, 210), (117, 210), (121, 206), (122, 214), (117, 220), (111, 220), (104, 218)], R, ar=1, sima=False, fe=1); L.alak([(105, 217), (112, 216), (114, 220), (109, 221)], 'faf4e2', ar=0, vonal=False); L.p(103, 217, 2, 2, '34343e'); L.p(110, 214, 3, 1, '34343e'); L.p(116, 220, 9, 2, '5c7f94'); L.p(122, 222, 3, 7, '5c7f94'); L.p(116, 234, 3, 3, '34343e'); L.p(124, 234, 3, 3, '34343e')
    L.o = 0; tokhinto(L, 218, 266); gombahaz(L, 342, 262, 18); gombahaz(L, 328, 266, 11, 'd88c4c'); L.o = 6
    L.alak([(26, 262), (30, 256), (36, 256), (40, 262), (38, 266), (28, 266)], '7c9c5c', ar=1, fe=1); L.p(29, 254, 3, 3, '7c9c5c'); L.p(34, 254, 3, 3, '7c9c5c'); L.p(30, 255, 1, 1, '34343e'); L.p(35, 255, 1, 1, '34343e'); L.p(30, 252, 6, 2, 'e8c04c'); L.p(30, 251, 1, 1, 'e8c04c'); L.p(32, 250, 2, 2, 'e8c04c'); L.p(35, 251, 1, 1, 'e8c04c')
    L.o = 0; viraghegy(L, 0, 52, 260, 271, 16, r); viraghegy(L, 284, 360, 264, 271, 12, r); L.ment('minta'); return L
def alakok():
    L = Lap(60, 34)      # repülő ágy: aki benne fekszik, a paplan alól kilógó lábbal alszik
    L.p(4, 12, 3, 18, '7c4c3c'); L.p(53, 16, 3, 14, '7c4c3c'); L.kor(5, 11, 3, 'd8a848', ar=1); L.kor(54, 15, 2.5, 'd8a848', ar=1); L.alak([(5, 22), (55, 22), (55, 28), (5, 28)], '9c6448', ar=2, sima=False)
    L.alak([(7, 16), (13, 12), (19, 15), (18, 22), (8, 22)], 'faf4e2', ar=1); L.kor(15, 13, 4.5, 'e2b490', ar=1); L.alak([(11, 11), (14, 6), (19, 8), (26, 4), (23, 10), (19, 12)], 'c84c50', ar=1); L.kor(26, 5, 2, 'faf4e2', ar=0)
    L.alak([(16, 18), (26, 12), (38, 14), (49, 16), (51, 25), (40, 30), (28, 27), (17, 25)], '6c94a0', ar=3, fe=1)
    for x, y in ((24, 17), (32, 22), (40, 18), (45, 23), (28, 23)): L.p(x, y, 2, 2, 'e8c86c')
    L.alak([(48, 17), (52, 13), (55, 12), (55, 17), (51, 20)], 'e2b490', ar=0); L.ment('agy')
    L = Lap(48, 14)      # vadlúd, három szárnyállás
    for k in range(3):
        o = k * 16; L.alak([(o + 1, 7), (o + 5, 5.5), (o + 10, 6), (o + 15, 5), (o + 10, 8.5), (o + 5, 9)], '4c5668', ar=0, vonal=False); L.p(o + 13, 5, 2, 1, 'd8a848'); y = (1, 6, 12)[k]; L.alak([(o + 5, 7), (o + 6, y), (o + 9, 7)], '343c4c', ar=0, vonal=False, sima=False)
    L.ment('ludak')
    L = Lap(4 * 30, 40)      # törpe lámpással, négy lépés; a lámpa a kezében lóg
    for k in range(4):
        o = k * 30; e = (0, 1, 0, 1)[k]; a, b = ((-4, 4), (0, 1), (4, -4), (1, 0))[k]
        for d, c in ((a, '4a3c3c'), (b, '5c4a44')): L.alak([(o + 12 + d - 2, 31), (o + 12 + d + 2, 31), (o + 12 + d + 5, 38), (o + 12 + d - 2, 38)], c, ar=0, sima=False)
        L.alak([(o + 7, 15 + e), (o + 17, 15 + e), (o + 20, 33), (o + 13, 35), (o + 4, 33)], '9c4c44', ar=3, fe=1); L.p(o + 6, 26 + e, 13, 2, '5c3c34')
        L.alak([(o + 11, 10 + e), (o + 18, 11 + e), (o + 19, 18 + e), (o + 15, 25 + e), (o + 10, 17 + e)], 'efe6d6', ar=1); L.p(o + 14, 10 + e, 5, 4, 'e2b490'); L.p(o + 18, 11 + e, 2, 2, 'd89880')
        L.alak([(o + 6, 12 + e), (o + 9, 5 + e), (o + 4, 1 + e), (o + 13, 3 + e), (o + 18, 10 + e), (o + 13, 10 + e), (o + 10, 14 + e)], '7a3640', ar=1, fe=1)
        L.alak([(o + 10, 18 + e), (o + 14, 18 + e), (o + 22, 20 + e), (o + 22, 23 + e), (o + 13, 23 + e)], 'b05c50', ar=1); L.p(o + 22, 20 + e, 2, 3, 'e2b490'); L.p(o + 23, 23 + e, 1, 2, '4a3c3c'); L.p(o + 21, 25 + e, 5, 7, '4a3c3c'); L.p(o + 22, 26 + e, 3, 5, 'fce48c')
    L.ment('torpe')
    L = Lap(12, 134)      # aranyvarkocs a toronyból: a játék csak annyit mutat belőle, amennyi leért
    fonat(L, 6, 3, 22, 5.2, 'e0b050', 4.0)
    L.p(3, 117, 7, 2, 'c84c50'); L.alak([(3, 119), (9, 119), (10, 127), (6, 132), (3, 126)], 'e0b050', ar=1); L.ment('varkocs')
    L = Lap(2 * 22, 18)      # fekete macska: ül, farkat csóvál
    for k in range(2):
        o = k * 22; L.alak([(o + 6, 8), (o + 12, 8), (o + 14, 17), (o + 4, 17)], '34343e', ar=1); L.alak([(o + 3, 4), (o + 4, 1), (o + 6, 3), (o + 8, 1), (o + 10, 4), (o + 9, 9), (o + 4, 9)], '34343e', ar=0, sima=False); L.p(o + 4, 5, 1, 1, 'e8c86c'); L.p(o + 7, 5, 1, 1, 'e8c86c')
        L.alak([(o + 12, 15), (o + 17, 14), (o + (20 if k else 17), 8), (o + (21 if k else 19), 9), (o + 19, 16), (o + 13, 17)], '34343e', ar=0)
    L.ment('macska')
    L = Lap(2 * 22, 16)      # sün: összegömbölyödve, aztán kidugja az orrát
    for k in range(2):
        o = k * 22; L.alak([(o + 2, 14), (o + 3, 7), (o + 9, 3), (o + 15, 6), (o + 17, 14)], '7c5c4c', ar=3)
        for i in range(9): x = o + 3 + i * 1.6; L.p(x, 5 + abs(i - 4) * .8, 1, 2, 'c8a888'); L.p(x, 9 + i % 2, 1, 2, 'a88468')
        if k: L.alak([(o + 14, 9), (o + 20, 12), (o + 15, 14)], 'dcb490', ar=0); L.p(o + 20, 11, 1, 1, '34343e'); L.p(o + 16, 10, 1, 1, '34343e')
    L.ment('sun')
if __name__ == '__main__':
    minta(); alakok(); m = Image.open('art/tapeta/minta.png'); o = Image.new('RGBA', (480, 270))      # próbakép
    import re, json, sys
    ny = json.loads(re.search(r'const NYOMAT := (\[.*?\]\])', open('scripts/mesetapeta.gd').read(), re.S)[1].replace('\n', ' ').replace('\t', ' ')); sz = {'agy': 60, 'ludak': 16, 'torpe': 30, 'varkocs': 12, 'macska': 22, 'sun': 22}
    for x in (0, 360):
        o.paste(m, (x, 0))
        for n, k, px, py in ny:
            q = Image.open(f'art/tapeta/{n}.png'); q = q.crop((k * sz[n], 0, k * sz[n] + sz[n], q.height)); o.paste(q, (x + px, py), q)
    if len(sys.argv) > 1: o.resize((1920, 1080), 0).convert('RGB').save(sys.argv[1])
