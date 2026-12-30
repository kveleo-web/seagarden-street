"""A mesetapéta (Virág, 2026-12-30: német mesetapéta a gyerekszobából, „teljes képernyős akárhová, pixelesen szépen átdolgozva, szimbolizálva a fantáziám triggerelődését”).
Saját alakok, egy ismétlődő mintadarab (360x270): art/tapeta/minta.png a mozgó alakok nélkül, és külön az alakok (agy, dunyha, ludak, torpe, varkocs, macska, sun), amiket a scripts/mesetapeta.gd tesz rá.
Virág, 2026-12-30: az arcok és az épületek a poszterfiú szabályai szerint (kis rács, soronként megadott képpontok, egy alap és egy árnyékforma, körvonal és arcvonás-halmozás nélkül), vetületes árnyék, a növények mint az életben.
A nap jobbról süt, mint a játékban (vetulet.py). Ami a földön áll, azt az `all` rajzolja: a saját körvonala fekszik el előtte.
Futtatás a game/ mappából: python3 tools/mesetapeta.py"""
import math, random, sys
import numpy as np
from PIL import Image, ImageDraw
sys.path.insert(0, 'tools'); import portre; from vetulet import FERDE, LAPOS
W, H = 360, 270
h = lambda s: tuple(int(s[i:i + 2], 16) for i in (0, 2, 4)) + (255,)
def kever(a, b, t): return tuple(round(a[i] + (b[i] - a[i]) * t) for i in range(3)) + (255,)
SOT, FENY = h('2c3444'), h('fff2cc')
class Lap:
    def __init__(s, w, hh, korbe=False): s.w, s.h, s.k, s.o, s.f = w, hh, korbe, 0, 1; s.a = np.zeros((hh, w, 4), 'uint8')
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
    def fest(s, m, c, ar=2, vonal=True, fe=0):      # lapos folt: jobbról fény, balra-lent egy árnyékforma; körvonal nincs (f = -1: tükrözött laphoz)
        c = h(c) if isinstance(c, str) else c; s.a[m] = c; tol = lambda dx, dy: np.roll(np.roll(m, dy, 0), dx, 1)
        if ar: s.a[m & ~tol(ar * s.f, -ar)] = kever(c, SOT, .24)
        if fe: s.a[m & ~tol(-fe * s.f, fe)] = kever(c, FENY, .4)
    def alak(s, p, c, ar=2, vonal=True, sima=True, fe=0): m = s.maszk(p, sima); s.fest(m, c, ar, vonal, fe); return m
    def kor(s, x, y, r, c, q=1, **k): return s.alak([(x + math.cos(i * .7854) * r, y + math.sin(i * .7854) * r * q) for i in range(8)], c, **k)
    def p(s, x, y, w, hh, c):
        x += s.o
        for i in range(w):
            X = int(x + i) % s.w if s.k else int(x + i)
            if 0 <= X < s.w: s.a[max(0, int(y)):max(0, int(y + hh)), X] = h(c)
    def sor(s, x, y, c, sorok):      # a poszterfiú módján: soronként „bal-jobb”, „*n” n soron át, „.” üres
        for t in sorok.split():
            t, _, n = t.partition('*')
            for _ in range(int(n or 1)):
                for d in t.split(',') if t != '.' else (): a, _, b = d.partition('-'); s.p(x + int(a), y, int(b or a) - int(a) + 1, 1, c)
                y += 1
    def all(s, y0, fn):      # ami y0-n áll: először a vetülete a földre, aztán maga
        hatter = s.a.copy(); s.a[:] = 0; fn(); t = s.a.copy(); s.a[:] = hatter; m = t[..., 3] > 0; y0 = int(y0); vet(s, m, y0); s.a[m] = t[m]
    def ment(s, n): Image.fromarray(s.a).save(f'art/tapeta/{n}.png', optimize=True)
def vet(L, m, y0):      # a h magas pont árnyéka FERDE * h-val balra, LAPOS * h-val lejjebb (vetulet.py), a minta szélén körbefordulva
    ki = np.zeros((L.h, L.w), bool)
    for y in range(y0, L.h):
        a, b = (y - y0) / LAPOS, (y - y0 + 1) / LAPOS; ya, yb = max(0, round(y0 - b)), max(0, round(y0 - a), round(y0 - b) + 1)
        if y0 - a <= 0 or yb <= ya: break
        q = m[ya:yb].mean(0) >= .5; d = -round(FERDE * (a + b) / 2); ki[y] = np.roll(q, d) if L.k else np.concatenate([q[-d:], np.zeros(-d, bool)])[:L.w]
    n = sum(np.roll(np.roll(ki.astype(int), i, 0), j, 1) for i in (-1, 0, 1) for j in (-1, 0, 1)); ki2 = n >= 5; ki2[:y0] = False; van = L.a[..., 3] > 0
    L.a[ki2 & van, :3] = np.round(L.a[ki2 & van, :3] * .72 + np.array([44, 60, 84]) * .28).astype('uint8'); L.a[ki2 & ~van] = (38, 54, 70, 84)
FENYO = (('2f5558', '457470', '5c8c80', '86a88c'), ('335c56', '4c7c6c', '66927a', '90ac84')); FENYO_H = (('5c8484', '7aa098', '94b4a6', 'b4caae'), ('648a80', '84a898', '9cb8a2', 'bccca8'))
def fenyo(L, x, y, m, c, r):      # a határ fenyőinek rajza (hazaut.py): csipkés emeletek, lelógó ágvégek, a törzs a földig ér
    t = L.p; t(x - 1, y - 8, 3, 8, '5a4638'); n = max(4, m // 9); w0 = m * .25
    for e in range(n):
        a = int(y - m + e * (m - 6) / n); hh = int((m - 6) / n * 1.7) + 1; w = w0 * (.24 + .76 * (e + 1) / n) * r.uniform(.88, 1.1)
        for j in range(int(hh)):
            u = j / hh; k = w * u ** .8; b = k + r.choice((-1, 0, 0, 1)); f = k + r.choice((-1, 0, 0, 1)); q = round(a + j)
            if q >= y - 3: break
            t(round(x - b), q, round(b + f + 1), 1, c[1]); t(round(x - b), q, round((b + f) * (.42 + .1 * math.sin(j))), 1, c[0])
            if j % 4 in (1, 2) and k > 3: t(round(x + k * .25), q, max(1, round(k * .5)), 1, c[2])
            if j % 5 == 3 and k > 5: t(round(x + k * .62), q, max(1, round(k * .3)), 1, c[3])
        for k in range(0, int(w), 3):
            if a + hh < y - 3: t(round(x - w + 2 * k) + r.randrange(2), round(a + hh) - 1, 2, r.randrange(1, 4), c[0])
    t(x, y - m - 3, 1, 5, c[1])
KEREK, OLAJ, NYIRL, BOKOR = ('4c6844', '688450', '8a9e5c', 'b4bc78'), ('5a7050', '788c60', '98a878', 'bcc498'), ('6a8448', '88a054', 'aabc68', 'd0d48c'), ('4e7050', '6a8c5c', '88a468', 'b0bc80')
def lomb(L, cx, cy, rx, ry, c, torzs=None, agak=True, virag=None):      # a séta fáinak lombja (robogo.py): ágvégeken ülő, különböző levélcsomók, hátul sötétek, elöl világosak; lyukak, szabálytalan szél
    R = random.Random(int(cx * 7 + cy * 13 + rx * 3)); f1, f2, f3 = (R.uniform(0, 6.28) for _ in range(3)); nagy = agak and rx > 9; t = L.p; T = '6a5242'
    kont = lambda a: 1 + .11 * math.sin(2 * a + f1) + .1 * math.sin(3 * a + f2) + .08 * math.sin(5 * a + f3)
    lyuk = [(cx + R.uniform(-.6, .6) * rx, cy + R.uniform(-.5, .5) * ry, R.uniform(.07, .12) * rx) for _ in range(3 if nagy and rx > 16 else 0)]; cs = []; db = int(max(7, min(130, rx * ry / 7.5))); probal = 0
    while len(cs) < db and probal < 4000:
        probal += 1; a = R.uniform(0, 6.283); q = R.random() ** .55; x = cx + math.cos(a) * rx * q * kont(a) * .84; y = cy + math.sin(a) * ry * q * kont(a) * .84; m = R.uniform(.55, 1.25) * (2.6 + min(rx, ry * 1.6) * .1) * (1.15 - .35 * q)
        if any((x - u) ** 2 + (y - v) ** 2 < (z + m * .7) ** 2 for u, v, z in lyuk): continue
        cs.append((R.random() + .35 * (y - cy) / ry, x, y, m))
    cs.sort(); el = len(cs) // 2; tx, ty = torzs or (cx, cy + ry)
    def ag(x, y, v):
        for k in range(24): u = k / 23; w = max(1, round(v * (1 - u))); t(round(tx + (x - tx) * u ** 1.5 - w / 2), round(ty + (y - ty) * u ** .8), w, 2, T)
    if nagy: [ag(cx + (x - cx) * .75, cy + (y - cy) * .75, 3) for _, x, y, _ in cs[::6]]
    for k, (z, x, y, m) in enumerate(cs):
        if nagy and k == el: [ag(cx + (x - cx) * .55, cy + (y - cy) * .55, 2) for _, x, y, _ in cs[el::12]]
        alap = 0 if k < len(cs) * .42 else 1; fel = (x - cx) / rx * .45 - (y - cy) / ry * .8 + R.uniform(-.25, .25)
        for b in range(int(-m * .62), int(m * .66) + 1): w = m * .92 * math.sqrt(max(0, 1 - (b / (m * .7)) ** 2)); t(round(x - w + R.uniform(-1, 1)), round(y + b), max(1, round(2 * w + R.uniform(-1, 1))), 1, c[max(0, alap - (b > m * .12))])
        for _ in range(int(m * m * .8)):
            a = R.uniform(0, 6.283); q = R.random() ** .5 * 1.12; dx, dy = math.cos(a) * q, math.sin(a) * q * .76; l = dx * .5 - dy * 1.1 + R.uniform(-.3, .3); i = alap + (l > .22) + (l > .62 and fel > .05) + (l > .8 and fel > .45) - (l < -.35)
            t(round(x + dx * m), round(y + dy * m), R.choice((1, 2, 2, 3)), 1, c[max(0, min(3, i))])
    if virag:      # rózsa, alma: fürtökben, a napos oldalon sűrűbben
        for _, x, y, m in cs[el::2]:
            for _ in range(R.randrange(1, 4)): X, Y = round(x + R.uniform(-m, m) * .7), round(y + R.uniform(-m, m) * .5); t(X, Y, 2, 2, virag[1]); t(X + 1, Y, 1, 1, virag[0])
ROZSA, ROZSA2, ALMA = ('eea0ac', 'c0506a'), ('f8dcd4', 'd88c98'), ('e8806c', 'b83c3c')
def fa(L, x, y, m, rx, ry, c, r, torzs='6a5242', w=3, virag=None):      # törzs, tőterpesz, elágazás; a korona az ágakon ül
    lomb(L, x + r.uniform(-2, 2), y - m + ry, rx, ry, c, (x + w / 2, y - (m - 2 * ry) - 2), True, virag); k = int(m - 2 * ry) + 5
    for i in range(k): d = max(0, 2 - i // 2) if w > 2 else 0; L.p(x - d, y - i, w + 2 * d, 1, torzs); L.p(x - d, y - i, max(1, w // 3) + d, 1, '4c3a34' if torzs != 'd8d4c8' else 'a8a49c')
    if torzs == 'd8d4c8': [L.p(x + q % 2, y - 3 - q * 4, 2, 1, '4c4848') for q in range(k // 4)]
def kuszo(L, pontok, c, virag, seed):      # futórózsa a falon: egy szár, belőle levelek, a virág fürtben
    R = random.Random(seed)
    for (x0, y0), (x1, y1) in zip(pontok, pontok[1:]):
        n = int(max(abs(x1 - x0), abs(y1 - y0)))
        for i in range(n): u = i / n; L.p(round(x0 + (x1 - x0) * u), round(y0 + (y1 - y0) * u), 1, 2, '5c5040')
        for i in range(0, n, 2):
            u = i / n; x, y = x0 + (x1 - x0) * u, y0 + (y1 - y0) * u
            for _ in range(4): dx, dy = R.gauss(0, 3.2), R.gauss(0, 2); L.p(round(x + dx), round(y + dy), R.choice((2, 2, 3)), R.choice((1, 2)), c[min(3, max(0, int(1.5 + dx * .25 - dy * .4)))])
            if R.random() < .42:
                for _ in range(R.randrange(1, 4)): X, Y = round(x + R.gauss(0, 3)), round(y + R.gauss(0, 2)); L.p(X, Y, 2, 2, virag[1]); L.p(X + 1, Y, 1, 1, virag[0])
def fonat(L, x, y, n, m, c, w=4.0, hull=lambda i: 0):      # hajfonat: egymásba csúszó, ferde tincsek
    for i in range(n):
        X, Y, o = x + hull(i), y + i * m, 1 if i % 2 else -1; L.alak([(X - o * w * .5, Y - m * .2), (X + o * w * .8, Y - m * .7), (X + o * w, Y + m * .3), (X + o * w * .2, Y + m * 1.1), (X - o * w * .8, Y + m * .9)], c, ar=1, fe=1)
def teto(L, y0, y1, a0, b0, a1, b1, c):      # tető: y0-ban a0-b0, y1-ben a1-b1 széles; bal harmada árnyékban, a cserépsorok egyenletesek, alatta az eresz
    n = y1 - y0
    for i in range(n + 1):
        u = i / n; a, b = round(a0 + (a1 - a0) * u), round(b0 + (b1 - b0) * u); k = round((b - a) * .34); L.p(a, y0 + i, b - a, 1, c[1]); L.p(a, y0 + i, k, 1, c[0])
        if i % 4 == 3:
            for x in range(a + (i // 4 % 2) * 3, b - 2, 6): L.p(x, y0 + i, 3, 1, c[0] if x >= a + k else c[3])
    L.p(a1, y1 + 1, b1 - a1, 1, c[3])
def fal(L, x, y, w, m, c, k=None):      # sík fal: alap, balra egy árnyéksáv, jobb szélen egy fénycsík
    L.p(x, y, w, m, c[1]); L.p(x, y, k if k is not None else max(2, w // 4), m, c[0]); L.p(x + w - 1, y, 1, m, c[2])
def iv(L, x, y, w, m, c, belul=None):      # félköríves nyílás; y a talpa
    r = w / 2
    for j in range(m):
        d = 0 if j < m - r else r - math.sqrt(max(0, r * r - (j - (m - r) + .5) ** 2)); d = round(d); L.p(x + d, y - 1 - j, w - 2 * d, 1, c); belul and L.p(x + d, y - 1 - j, 1, 1, belul)
CSEREP, KEKCS, KO, HOMOK = ('8c4440', 'b45c4c', 'cc7c60', '6c3438'), ('3e5e6c', '5c8088', '7c9ca0', '2f4856'), ('b09a84', 'd4c0a0', 'ecdcbc', '8c7a70'), ('b88c70', 'd0a888', 'e4c4a0', '94705c')
EBEN, HOBOR = ('16151f', '24232f', '4a4c62'), ('f0d4c2', 'd0a898', 'b48878')
BO = ('d8a684', 'b88466', 'a87258')      # bőr: alap, árnyék, nyak (portre.py)
def kisfej(L, x, y, haj, tuk=False, fazon='rovid'):      # 8x10-es fej profilból: haj, arc, egy árnyék; arcvonása nincs
    q = Lap(12, 14); q.sor(1, 8, BO[2], '2-4*3'); q.sor(1, 2, BO[0], '4-6 3-6*2 3-7 3-6*2 3-5'); q.sor(1, 6, BO[1], '3-4 3-4 3-4'); q.sor(1, 0, haj[1], '2-5 1-6 0-5 0-3 0-2*2 0-1'); q.sor(1, 1, haj[0], '1-2 0-2 0-1*3')
    if fazon == 'hosszu': q.sor(0, 5, haj[1], '0-2*2 0-1*4 0'); q.sor(0, 6, haj[0], '0*5')
    if fazon == 'konty': q.sor(0, 1, haj[1], '0-1*3'); q.sor(0, 1, haj[0], '. 0*2')
    ratesz(L, q.a[:, ::-1] if tuk else q.a, x, y)
def ratesz(L, a, x, y):
    for j, i in zip(*np.where(a[..., 3] > 0)):
        if 0 <= y + j < L.h: L.a[y + j, (x + i + L.o) % L.w] = a[j, i]
SZOKE, VOROS, BARNA, OSZ = ('a87c44', 'c89a58', 'e4c484'), ('7c3c28', 'a85836', 'c87c50'), ('5c4034', '7c5844', '9c7858'), ('a8a8a8', 'd4d0c4', 'f0ece0')
def nagyfej(haj, szakall=False, bor=None, szaj='a85a54'):      # a kamasz Bluem profiljának szerkezete (portre.py _profil), jobbra nézve, a fénynek; kis rács, egy árnyékforma
    l = portre.Lap(); a, b, n = bor or BO; h3, h1, h2 = haj[2], haj[1], haj[0]
    l.sor(44, n, '44-56*12'); l.sor(27, a, '35-62*2 34-62*5 34-62 35-62*2 35-61 34-61 33-61 32-61 32-60 34-60 35-60 34-60 35-60 35-60 35-60 34-59 34-58 34-56 35-53 37-49 39-45'); l.sor(41, b, '52-60*3 51-60*3 50-60 48-59 47-58 45-56 43-53 42-49 41-45')
    if szakall:
        l.sor(16, h1, '45-55 42-59 40-61 38-63 37-64 36-65 35-66*2 35-66 36-66*2 38-66 42-66 46-66 48-66*2 49-66*4 50-65*3 51,55-65*3 51,56-64*2 56-63*2 56-62*2 55-60*2')
        l.sor(17, h2, '57-58 59-60 60-62 61-63 61-64 62-65*2 62-65 62-65*2 62-65*3 61-65*6 60-64*4 60-63*3 60-62*2 59-61*2')
        l.sor(19, h3, '43-49 41-45 40-43 38-41'); l.sor(33, b, '53-54*5 53*2')      # fül
        l.sor(38, h1, '51-54 50-55*2 49-55*2 47-56 44-56 37-56 34-56 33-56 33-56 34-56 32-56 32-56 32-56*3 33-55*3 34-54*2 35-53*2 36-52 37-50 39-48 41-45')
        l.sor(43, h2, '53-56 52-56*2 50-56*2 49-56*2 48-56 47-56*4 46-55*3 46-54*2 45-53*2 45-52 44-50 43-48 43-45'); l.sor(48, 'a06050', '33-38'); l.sor(53, h3, '36-37 36-37 37 . 39-40 39-40 40')
        l.sor(33, haj[0], '37-42'); l.sor(37, '4e3a38', '37-41')      # szemöldök, lesütött szem
    else:
        l.sor(16, h1, '45-56 42-60 40-62 38-64 37-65 36-66 35-67*2 34-67*2 34-68*3 35-68 38-68 41-67 44-67*2 46-67 47-66*3 48-65*2 49-64*2 50-63*2 51-62*3 52-62*3 53-61*2 54-60*3 55-62*4'); l.sor(17, h2, '58-60 60-62 61-64 62-65 62-66 63-67*3 63-67 63-68*4 62-68 61-67*4 60-66*3 59-65*2 59-64*2 58-63*2 58-62*6 57-61*2 57-60*3 58-62*4')
        l.sor(19, h3, '43-50 41-46 40-44 38-42 38-40'); l.sor(37, '4e3a38', '37-40'); l.sor(46, szaj, '35-38 35-37')
    return np.array(l.im)[:, ::-1]
def szovet(L, m, c, fajta, k=6):      # szövetminta a ruhára
    Y, X = np.where(m); c = h(c) if isinstance(c, str) else c
    v = {'potty': (X + (Y // k % 2) * k // 2) % k + Y % k == 0, 'csik': X % k == 0, 'kocka': (X % k == 0) | (Y % k == 0)}[fajta]; L.a[Y[v], X[v]] = c
def viraghegy(L, x0, x1, y0, y1, n, r):      # rét, ahogy nő: foltokban, egy foltban egyféle; közte ferde fűszálak csomóban
    for _ in range(n // 7):
        cx, cy, f = r.randrange(x0, x1), r.randrange(y0, y1), r.random()
        for _ in range(r.randrange(4, 9)):
            x, y = round(cx + r.gauss(0, 7)), round(cy + r.gauss(0, 2.4))
            if not y0 - 4 <= y < y1 + 4: continue
            if f < .5:
                c = r.choice(('74905c', '86a066', '98ae70'))
                for d, m in ((-1, 2), (0, 4), (1, 3)): L.p(x + d, y - m, 1, m, c); m > 2 and L.p(x + d * 2, y - m - 1, 1, 1, c)
            elif f < .72: L.p(x, y - 1, 1, 3, '748c58'); L.p(x - 1, y - 2, 3, 1, 'f8f2e0'); L.p(x, y - 3, 1, 3, 'f8f2e0'); L.p(x, y - 2, 1, 1, 'e0b040')
            elif f < .86: L.p(x, y - 4, 1, 5, '748c58'); L.p(x, y - 5, 2, 2, '7c84b8'); L.p(x - 1, y - 3, 1, 2, '9c94c4')
            else: L.p(x - 1, y - 1, 4, 2, '688850'); L.p(x, y - 2, 2, 1, '8ca468'); L.p(x + 1, y + 1, 1, 1, 'b84440')
def nad(L, x, y, r):      # sás és gyékény a tóparton
    for i in range(7): m = r.randrange(6, 13); X = x + i * 2 + r.randrange(2); d = r.choice((-1, 0, 1)); L.p(X, y - m // 2, 1, m // 2, '5c7c54'); L.p(X + d, y - m, 1, m // 2 + 1, '80985c'); i % 3 == 1 and L.p(X + d, y - m - 4, 2, 4, '7c5440')
def felho(L, x, y, w, r):      # gomolyfelhő: egymásba nőtt gömbök, lapos aljuk, balra-lent egyetlen árnyékforma
    g = [(x - w / 2 + (i + .5) * 7, 4 + math.sin((i + .5) / (w / 7) * 3.14) * w * .11 + r.random() * 2) for i in range(int(w / 7))]
    for c, dx, dy, k in (('dcdcd0', 0, 0, 1), ('f6f0de', 2, -2, .92)):
        for X, R in g:
            for j in range(int(R * 1.7)): b = R * k * math.sqrt(max(0, 1 - ((j - R * .7) / R) ** 2)); L.p(round(X - b + dx), round(y + 3 - j + dy), round(2 * b), 1, c)
def gombahaz(L, x, y, m, c=('8c3438', 'b84c44', 'd87860')):      # tönk, félgömb kalap szabályos pöttyökkel, ajtó, ablak
    w = round(m * .36); fal(L, x - w, y - round(m * .6), 2 * w + 1, round(m * .6), ('c0ac98', 'ecdcc0', 'faf0dc')); R = round(m * .78); yk = y - round(m * .5); hh = round(m * .72); iv(L, x - 2, y, 5, round(m * .4), '6c443c'); L.p(x + w - 3, y - round(m * .32), 2, 3, 'f8dc88')
    for j in range(hh):
        k = round(R * math.sqrt(1 - (j / hh) ** 2)); L.p(x - k, yk - j, 2 * k + 1, 1, c[1]); L.p(x - k, yk - j, round(k * .6), 1, c[0]); j > hh * .3 and L.p(x + round(k * .55), yk - j, max(1, round(k * .22)), 1, c[2])
    L.p(x - R + 2, yk + 1, 2 * R - 3, 1, 'c8b4a0')
    for a, b in ((-.5, .22), (.08, .3), (.55, .18), (-.2, .62), (.28, .66)): L.p(x + round(a * R), yk - round(b * hh) - 1, 2, 2, 'faf0dc')
def kastely(L, x, y, r):      # öt torony szabályos ablaksorral, előttük a fal pártázattal, középen a kapu
    for dx, w, m, t in ((-26, 9, 28, 14), (22, 9, 28, 14), (-13, 9, 40, 18), (9, 9, 40, 18), (-4, 13, 50, 24)):
        X = x + dx + 2; fal(L, X, y - m, w, m, KO); L.p(X, y - m, w, 2, KO[3]); teto(L, y - m - t, y - m - 1, X + w // 2, X + w // 2 + 1, X - 2, X + w + 2, KEKCS); L.p(X + w // 2, y - m - t - 5, 1, 5, '6a5046'); L.p(X + w // 2 + 1, y - m - t - 5, 4, 2, 'b84c50')
        for q in range((m - 18) // 9): L.p(X + w // 2 - (w > 9), y - m + 5 + q * 9, 1 + 2 * (w > 9), 4, '5a4c58')
    fal(L, x - 32, y - 14, 69, 14, KO, 10); L.p(x - 32, y - 11, 69, 1, KO[3])
    for q in range(12): L.p(x - 32 + q * 6, y - 17, 3, 3, KO[1] if q > 1 else KO[0])
    iv(L, x - 3, y, 11, 10, '5a4c58', KO[2])
    for q in (0, 1): L.p(x - 22 + q * 44, y - 8, 2, 4, '5a4c58')
def malom(L, x, y):      # csonkakúp, kúptető, négy egyforma, rácsos vitorla
    for j in range(27): k = 6 + j // 9; L.p(x - k, y - 27 + j, 2 * k + 1, 1, 'ecdcbc'); L.p(x - k, y - 27 + j, k - 1, 1, 'c4b098')
    L.p(x - 6, y - 27, 13, 1, '94806c'); teto(L, y - 37, y - 28, x, x + 1, x - 8, x + 9, CSEREP); iv(L, x - 2, y, 5, 8, '6c443c'); L.p(x - 1, y - 18, 3, 4, '5a4c58')
    for sx, sy in ((1, 1), (-1, 1), (1, -1), (-1, -1)):
        for i in range(1, 15):
            X, Y = x + i * sx, y - 28 + i * sy; i > 3 and L.p(min(X, X - 5 * sy), Y, 6, 1, 'f4ead4' if i % 3 else 'ccb89c'); L.p(X, Y, 1, 1, '7c5c4a')
    L.p(x - 1, y - 29, 3, 3, '7c5c4a')
def oregfa(L, x, y, r):      # odvas tölgy: gyökérterpesz, két főág, széles, lyukacsos korona; bagoly az odúban, ajtó a tövében
    T, T2, T3 = '7c604c', '54403a', '9c7c60'
    lomb(L, x - 2, y - 82, 47, 22, KEREK, (x, y - 62)); lomb(L, x + 30, y - 70, 17, 9, KEREK, (x + 6, y - 58), False); lomb(L, x - 33, y - 68, 16, 8, KEREK, (x - 6, y - 58), False)
    for sg, hossz in ((-1, 22), (1, 20)):      # főágak a törzsből
        for i in range(hossz): L.p(x + sg * (4 + i) - (3 if sg > 0 else 1), y - 52 - round(i * .85), 5 - i // 7, 5 - i // 6, T if sg > 0 else T2)
    for j in range(66):
        g = max(0, 9 - j) ** 1.35 * .62 + max(0, j - 50) * .12; w = 9 + round(1.2 * math.sin(j / 9)); a, b = x - w - round(g), x + w + round(g * .9); L.p(a, y - j, b - a, 1, T); L.p(a, y - j, round((b - a) * .36 + 1.5 * math.sin(j / 5)), 1, T2); L.p(b - 2, y - j, 1 + (j % 11 < 7), 1, T3)
    for dx, y0, m in ((1, 62, 9), (5, 34, 15), (3, 24, 8), (6, 60, 14)): L.p(x + dx, y - y0, 1, m, T2)
    L.sor(x - 6, y - 52, '2c2428', '4-8 2-10 1-11 0-12*10 1-11 2-10 4-8'); L.sor(x - 6, y - 49, '8c6c50', '2,10 2-3,9-10 2-10*3 2-10*4 3-9*2'); L.sor(x - 6, y - 44, 'b8987c', '5-7 4-8*4 5-7'); L.sor(x - 6, y - 47, 'f0e4c8', '3-5,7-9*2'); L.sor(x - 6, y - 46, '34303a', '4,8'); L.p(x, y - 45, 1, 2, 'd8a048')
    iv(L, x - 4, y, 9, 14, '94504a', 'b46c5c'); L.p(x + 2, y - 6, 1, 2, 'e8c86c'); L.p(x - 1, y - 11, 3, 3, 'f8dc88')
    for dx, dy in ((-34, -60), (-22, -56), (24, -58), (36, -62)): L.p(x + dx, y + dy, 1, 6, '4c3a34'); L.p(x + dx - 1, y + dy + 6, 3, 4, 'f8dc88'); L.p(x + dx - 1, y + dy + 5, 3, 1, 'a84c44')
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
    L.alak([(x + 11, y - 9), (x + 11, y - 19), (x + 16, y - 22), (x + 22, y - 19), (x + 22, y - 9)], '6c4a50', ar=0); L.p(x + 13, y - 18, 7, 6, 'f8dc88'); L.p(x + 14, y - 14, 5, 2, 'c84c50'); L.sor(x + 14, y - 18, BO[0], '1-3*3 1-2'); L.sor(x + 14, y - 18, SZOKE[1], '0-3 0-1 0 0'); L.alak([(x + 15, y - 27), (x + 16, y - 33), (x + 20, y - 34), (x + 18, y - 28)], '6c8c50', ar=0)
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
    L.alak([(x + 9, y - 26), (x + 14, y - 26), (x + 16, y - 15), (x + 8, y - 15)], '5c7f94', ar=1); L.alak([(x + 10, y - 27), (x + 3, y - 18), (x, y - 11), (x + 9, y - 14)], 'c84c50', ar=2); L.alak([(x + 11, y - 16), (x + 16, y - 15), (x + 17, y - 7), (x + 14, y - 7)], '5a4c58', ar=0); kisfej(L, x + 8, y - 35, BARNA); L.sor(x + 8, y - 37, '4a6a80', '2-6 1-7 1-7 -1-9'.replace('-1-9', '0-9')); L.p(x + 7, y - 40, 2, 5, 'e8c86c'); L.p(x + 15, y - 21, 7, 2, '5c7f94')
def ketgyerek(L, x, y):
    for dx, c, H_, sz in ((0, 'c84c50', 'e0b050', 1), (13, '5c7f94', '94583c', 0)):
        L.p(x + dx + 2, y - 5, 2, 5, 'efe2c4'); L.p(x + dx + 5, y - 5, 2, 5, 'efe2c4'); L.p(x + dx + 2, y - 1, 3, 1, '5a4c58'); L.p(x + dx + 5, y - 1, 3, 1, '5a4c58')
        L.alak([(x + dx + 2, y - 14), (x + dx + 7, y - 14), (x + dx + (10 if sz else 8), y - 4), (x + dx - (1 if sz else -1), y - 4)], c, ar=1); kisfej(L, x + dx, y - 23, SZOKE if sz else BARNA, fazon='hosszu' if sz else 'rovid')
    L.p(x + 8, y - 11, 6, 2, 'efe2c4'); L.p(x + 21, y - 10, 5, 4, 'a87c4c')
def kut(L, x, y):
    L.p(x + 2, y - 26, 2, 20, '7c5c4a'); L.p(x + 18, y - 26, 2, 20, '7c5c4a'); teto(L, y - 35, y - 24, x + 10, x + 12, x - 3, x + 25, CSEREP); L.p(x + 4, y - 20, 14, 2, '94684c'); L.p(x + 10, y - 18, 1, 7, '5e4438'); L.p(x + 8, y - 12, 5, 4, 'a87c4c'); L.alak([(x, y - 9), (x + 22, y - 9), (x + 21, y), (x + 1, y)], 'b0a890', ar=2, sima=False)
    for i in range(6): L.p(x + 2 + i * 4 - (i % 2), y - 7 + (i % 2) * 3, 3, 1, '88806c')
def haziko(L, x, y, r):      # Holle anyó háza a felhőn (Virág, 2026-12-30): almafa, létra lefelé; ő és a lány a felhő szélén rázzák a dunyhát (dunyha.png)
    felho(L, x + 8, y + 6, 98, r); L.p(x + 24, y - 40, 5, 12, 'a86850'); L.p(x + 24, y - 40, 2, 12, '84504a'); L.p(x + 23, y - 41, 7, 2, '6c3c38'); fal(L, x, y - 15, 31, 19, ('ccb088', 'f0dca4', 'fcf0c8'), 6); teto(L, y - 33, y - 16, x + 8, x + 23, x - 5, x + 36, CSEREP)
    L.p(x + 6, y - 11, 13, 12, 'a87c58'); L.p(x + 7, y - 10, 11, 10, 'f0cc80'); L.p(x + 7, y - 10, 3, 10, 'b84c50'); L.p(x + 15, y - 10, 3, 10, 'b84c50'); L.p(x + 12, y - 10, 1, 10, 'a87c58'); L.p(x + 5, y, 15, 2, 'b84c50'); L.p(x + 22, y - 9, 6, 13, '6c443c'); L.p(x + 27, y - 9, 1, 13, '94604c')
    fa(L, x + 45, y + 5, 34, 13, 11, KEREK, r, virag=ALMA)
    for i in range(18): L.p(x + 25, y + 10 + i * 4, 6, 1, 'c4a070')
    L.p(x + 24, y + 6, 1, 78, '94704c'); L.p(x + 31, y + 6, 1, 78, 'b48c60'); L.sor(x + 24, y + 42, '5c7f94', '2-5 1-6*4 1-6*4'); L.sor(x + 24, y + 42, '44607a', '2 1-2*8'); L.p(x + 29, y + 39, 2, 6, '5c7f94'); L.p(x + 29, y + 37, 2, 2, BO[0]); L.p(x + 25, y + 51, 2, 6, '4c4454'); L.p(x + 28, y + 51, 2, 4, '5a5060'); kisfej(L, x + 24, y + 32, BARNA)
def hattyu(L, x, y):
    L.alak([(x, y - 2), (x + 3, y - 9), (x + 12, y - 8), (x + 18, y - 5), (x + 16, y), (x + 3, y + 1)], 'faf6ea', ar=2); L.alak([(x + 14, y - 4), (x + 18, y - 9), (x + 16, y - 16), (x + 20, y - 18), (x + 22, y - 15), (x + 20, y - 8), (x + 18, y - 2)], 'faf6ea', ar=1); L.p(x + 22, y - 16, 3, 1, 'e0903c'); L.p(x + 18, y - 21, 4, 2, 'e8c04c'); L.p(x + 20, y - 16, 1, 1, '34343e')
def hegyek(L):      # szögletes gerinc; a jobb lejtő napos, a bal árnyékos, a hó a gerinc része, alsó széle a magassághoz igazodva csipkés (Virág, 2026-12-30)
    CS = [(8, 82), (20, 76), (27, 78), (52, 60), (58, 63), (70, 72), (78, 70), (96, 82), (112, 74), (120, 76), (134, 66), (150, 80), (166, 84), (196, 74), (214, 62), (219, 64), (238, 78), (252, 82), (276, 70), (283, 72), (304, 58), (311, 62), (328, 76), (340, 73), (354, 84)]
    P = [(CS[-1][0] - 360, CS[-1][1])] + CS + [(CS[0][0] + 360, CS[0][1])]; csucs = [P[k][0] for k in range(1, len(P) - 1) if P[k][1] <= P[k - 1][1] and P[k][1] <= P[k + 1][1]]
    for x in range(360):
        k = next(k for k in range(len(P) - 1) if P[k][0] <= x < P[k + 1][0]); (a, b), (c, d) = P[k], P[k + 1]; t = round(b + (d - b) * (x - a) / (c - a))
        cs = min(csucs, key=lambda q: abs(q - x)); ho = 72 + abs((x * 3) % 14 - 7) * .9 - (3 if x % 9 < 4 else 0)
        for y in range(t, 128):
            napos = x > cs + round(3 * math.sin((y - t) * .5) + (y - 60) * .16); havas = y < ho
            L.p(x, y, 1, 1, ('f8f5ea' if napos else 'c4d2d4') if havas else ('b8c8c0' if napos else '9cb2b0'))
def nenifej():      # kendő nélkül, kontyban; lefelé néz a kosárra
    q = Lap(24, 24); q.sor(4, 14, BO[2], '8-12*4'); q.sor(4, 4, BO[0], '2-9*3 1-9*2 0-9 1-9 2-9*3 2-8 3-8'); q.sor(4, 10, BO[1], '7-9 6-9*3 5-8 5-8'); q.sor(4, 0, OSZ[1], '5-11 3-13 2-14 2-15 3-15 6-15 8-15*2 9-15*3 9-14*2 10-13'); q.sor(4, 1, OSZ[0], '11-13 12-14 13-15*3 12-15*4 12-14*3 12-13'); q.sor(17, 3, OSZ[1], '1-3 0-4*4 1-3'); q.sor(17, 3, OSZ[0], '3 3-4*4 2-3'); q.sor(4, 1, OSZ[2], '5-8 4-6'); return q.a
def minta():
    L = Lap(W, H, True); all_ = L.all; r = random.Random(7); L.a[:] = h('b4ccd0')
    for y, c in ((22, 'c8d6cc'), (46, 'dadfca'), (72, 'ece4c8')): L.alak([(-1, y + 5), (50, y - 4), (110, y + 6), (180, y - 3), (270, y + 5), (361, y + 5), (361, 130), (-1, 130)], c, ar=0, vonal=False)
    for x, y, w in ((88, 14, 60), (200, 26, 52), (128, 52, 44), (350, 10, 40), (250, 62, 40)): felho(L, x, y, w, r)
    # távoli hegyek, havas falu, dombsorok szántással
    hegyek(L)
    L.alak([(-1, 96), (50, 86), (110, 94), (170, 84), (240, 94), (300, 84), (361, 96), (361, 150), (-1, 150)], 'cdd4b4', ar=0, vonal=False)
    for x, y, m in ((76, 92, 0), (84, 91, 9), (92, 93, 0), (101, 92, 0), (112, 93, 0)):
        L.p(x, y - 6, 7, 7, 'c4b8a4'); L.p(x, y - 6, 2, 7, 'a89c90'); teto(L, y - 9 - m, y - 5, x + 3, x + 4, x - 1, x + 8, ('d0ccc4', 'f4f0e2', 'fff', 'a89c94')); L.p(x + 3, y - 3, 1, 2, 'e0a850')
    L.alak([(-1, 108), (60, 98), (130, 108), (190, 100), (260, 106), (320, 98), (361, 108), (361, 220), (-1, 220)], 'c2c890', ar=0, vonal=False)
    for i in range(9): L.alak([(300 + i * 7, 100), (303 + i * 7, 100), (292 + i * 9, 126), (288 + i * 9, 126)], 'aeb87c', ar=0, vonal=False)
    L.alak([(120, 124), (180, 114), (240, 120), (300, 116), (361, 126), (380, 220), (110, 220)], 'a8b87c', ar=0, vonal=False); viraghegy(L, 60, 360, 118, 176, 90, r); all_(108, lambda: kastely(L, 172, 108, r)); all_(106, lambda: malom(L, 302, 106)); [all_(y, lambda: fa(L, x, y, 24, 4, 11, KEREK, r, w=2)) for x, y in ((206, 110), (213, 112), (320, 110), (327, 112))]
    # patak: az óriás lábától a hattyús tóig
    VIZ = '88b4bc'; L.alak([(260, 140), (266, 142), (262, 152), (246, 160), (240, 172), (262, 186), (276, 206), (250, 220), (196, 218), (180, 204), (204, 190), (226, 176), (232, 160), (250, 150)], '6c98a4', ar=0); L.alak([(261, 141), (265, 143), (260, 151), (245, 159), (238, 172), (260, 188), (273, 206), (249, 217), (198, 215), (184, 204), (206, 192), (228, 177), (234, 161), (251, 151)], VIZ, ar=0)
    for y in range(144, 216, 5):
        for q in range(2): x = 196 + (y * 37 + q * 41) % 70; w = 5 + (y + q) % 4; (L.a[y, x:x + w, :3] == np.array(h(VIZ)[:3])).all() and L.p(x, y, w, 1, 'b4d4d4' if (y + q) % 2 else '78a4b0')
    # a vártól lejövő út: lovas, két gyerek kézen fogva, juhok
    L.alak([(173, 108), (181, 108), (186, 118), (172, 128), (160, 140), (170, 152), (162, 156), (150, 142), (162, 126), (174, 117)], 'd8c89c', ar=1)
    all_(134, lambda: lovas(L, 176, 134)); all_(172, lambda: ketgyerek(L, 152, 172)); all_(134, lambda: fa(L, 140, 134, 30, 9, 10, NYIRL, r, 'd8d4c8', 2)); all_(130, lambda: fa(L, 151, 130, 26, 8, 9, NYIRL, r, 'd8d4c8', 2))
    for x, y in ((286, 134), (300, 140), (314, 130), (342, 134), (352, 142)): all_(y, lambda: juh(L, x, y))
    # az óriás szikláján ül: tükrözött lapon készül, mert a fény felé néz
    q = Lap(W, H); q.f = -1; L2 = q
    q.alak([(184, 126), (190, 115), (204, 111), (216, 113), (224, 124), (229, 142), (231, 160), (226, 168), (206, 170), (188, 168), (180, 158), (181, 140)], '9c9084', ar=0); q.alak([(214, 114), (222, 122), (229, 142), (231, 160), (226, 168), (214, 169), (217, 150), (211, 132)], '7c7472', ar=0); q.alak([(188, 120), (196, 115), (194, 128), (189, 142), (185, 146), (185, 130)], 'b4a898', ar=0)
    for x, y, w in ((186, 160, 12), (194, 164, 16), (182, 154, 6), (208, 167, 14)): q.p(x, y, w, 2, '7c9458'); q.p(x + 2, y - 1, w - 5, 1, '98ac68')
    BOR, KEK = BO[0], '5c7f94'
    q.alak([(176, 112), (188, 116), (180, 134), (178, 150), (168, 151), (170, 134)], BOR); q.alak([(162, 112), (174, 110), (170, 130), (166, 146), (155, 147), (159, 130)], BOR, fe=1)      # lábszárak
    q.alak([(190, 92), (212, 96), (214, 116), (196, 122), (172, 122), (156, 118), (158, 107), (174, 103)], KEK, ar=3, fe=1); q.alak([(172, 112), (196, 112), (194, 113), (174, 114)], '48667a', ar=0, vonal=False); q.alak([(156, 116), (168, 120), (167, 125), (155, 121)], KEK, ar=1); q.alak([(172, 121), (185, 121), (183, 127), (172, 126)], KEK, ar=1)      # nadrág
    q.alak([(188, 64), (202, 60), (214, 70), (218, 92), (212, 106), (194, 106), (186, 92)], 'efe2c4', ar=3)      # ing: hajlott hát
    q.alak([(189, 72), (197, 74), (194, 92), (180, 106), (168, 110), (165, 104), (180, 96)], 'efe2c4', ar=2, fe=1); q.alak([(172, 101), (170, 111), (161, 112), (160, 105)], BOR)
    q.p(161, 97, 5, 4, '8c6c58'); q.p(162, 95, 5, 3, '8c6c58'); q.p(164, 97, 3, 4, 'd05c48'); q.p(166, 96, 1, 1, '34343e'); q.p(167, 97, 1, 1, 'e0b040'); q.p(158, 97, 3, 1, '6c5448')      # vörösbegy a kézfején
    szovet(q, q.maszk([(188, 66), (202, 62), (212, 72), (216, 92), (210, 104), (196, 104), (188, 92)]) & (q.a[..., :3] == h('efe2c4')[:3]).all(2), 'dccca4', 'csik', 4)
    fej = nagyfej(VOROS, True)[:, ::-1]; ratesz(q, fej, 145, 21)
    q.a = np.roll(q.a[:, ::-1], 494 - W + 1 - 62, 1); m = q.a[..., 3] > 0
    def ul(): L.a[m] = q.a[m]
    all_(168, ul)
    # torony: hengeres test, egyenletes kváderek, íves ablak
    def torony():
        fal(L, 9, 54, 37, 136, KO, 11); L.p(40, 54, 3, 136, KO[2]); L.p(5, 186, 45, 4, KO[0]); L.p(16, 186, 34, 4, KO[1])
        for y in range(62, 184, 12):
            for q, x in enumerate((13, 24, 35)): (y // 12 + q) % 2 and L.p(x, y, 7, 1, KO[3] if x < 20 else KO[0]); (y // 12 + q) % 2 == 0 and x > 20 and y % 24 == 2 and L.p(x, y + 5, 6, 1, KO[2])
        L.p(9, 54, 37, 3, KO[3]); fal(L, 4, 27, 47, 24, KO, 13)
        for x in range(4, 51, 8): L.p(x, 51, 5, 4, KO[1] if x > 14 else KO[0])
        teto(L, -4, 26, 26, 29, -1, 56, CSEREP); iv(L, 15, 50, 25, 21, KO[3]); iv(L, 17, 50, 21, 19, '3c3848')
        # aki az ablakban áll: szemből, a poszterfiú arányaival
        L.sor(20, 33, SZOKE[1], '5-9 3-11 2-12 1-13*2 1-13*12'); L.sor(20, 34, SZOKE[0], '3-4 2-3 1-3*2 1-2*11'); L.sor(20, 35, SZOKE[2], '8-10 9-11 10-11'); L.sor(20, 44, BO[2], '6-8*4'); L.sor(20, 37, BO[0], '6-8 5-9 4-10*5 5-9 5-9 6-8'); L.sor(20, 39, BO[1], '4*3 4-5*2 5 5 6'); L.sor(20, 40, '4e3a38', '5,9'); L.sor(20, 42, BO[1], '7'); L.sor(20, 44, 'a85a54', '6-8'); L.sor(20, 46, '94504a', '3-11 2-12 1-13')
        L.p(13, 49, 29, 2, KO[2]); L.p(13, 51, 29, 1, KO[3])
        kuszo(L, [(12, 190), (14, 160), (11, 134), (15, 104), (12, 84)], BOKOR, ROZSA, 3); kuszo(L, [(41, 190), (39, 168), (43, 148)], BOKOR, ROZSA2, 5)
    all_(190, torony)
    # rózsás udvar: öt egyforma ív; a szakács elaludt a tortája mellett
    def udvar():
        fal(L, 58, 116, 88, 44, HOMOK, 14); L.p(58, 119, 88, 2, HOMOK[0]); L.p(58, 156, 88, 4, HOMOK[0]); L.p(58, 156, 88, 1, HOMOK[2]); teto(L, 104, 116, 70, 134, 53, 151, CSEREP)
        for i in range(5):
            x = 65 + i * 16; iv(L, x - 1, 156, 13, 27, HOMOK[2]); iv(L, x, 156, 11, 25, '5c4c54', '84706c')
            if i in (0, 3): L.p(x + 2, 138, 7, 8, 'f0cc80'); L.p(x + 5, 138, 1, 8, '8c5c50'); L.p(x + 2, 141, 7, 1, '8c5c50')
            i < 4 and L.p(x + 12, 128, 2, 1, HOMOK[0])
        kuszo(L, [(60, 160), (62, 146), (59, 132), (64, 122), (76, 119)], BOKOR, ROZSA, 8); kuszo(L, [(143, 160), (141, 142), (144, 126), (136, 119)], BOKOR, ROZSA, 9)
    all_(160, udvar)
    for x, rx in ((66, 13), (88, 9), (138, 12)): all_(167, lambda: lomb(L, x, 161, rx, 7, BOKOR, None, False, ROZSA2 if x == 88 else ROZSA))
    def szakacs():      # ül, a feje előrebukott
        L.sor(94, 150, 'c4beb4', '4-12 2-14 1-15 0-16*2 0-17*9 1-17'); L.sor(94, 150, 'f4efe0', '8-12 7-14 7-15 7-16*2 8-17*9 8-17'); L.sor(94, 160, '4c4454', '12-24 12-26 12-26 13-27 25-27'); L.sor(94, 154, 'dcd4c4', '10-19 10-20 11-20 13-19'); L.sor(94, 155, BO[0], '20-22 21-22')
        kisfej(L, 101, 141, OSZ); L.sor(98, 130, 'f4efe0', '3-9 1-11 0-12*3 1-12 2-11 3-10*5'); L.sor(98, 131, 'c4beb4', '1-3 0-3*3 1-3 2-4 3-4*5')
    all_(166, szakacs)
    def torta():
        for x, y, w, c in ((118, 158, 17, ('b87c7c', 'e4aca0', 'f4ccbc')), (121, 150, 11, ('94504c', 'c07864', 'dc9c84'))): fal(L, x, y, w, 8, c, w // 3); L.p(x, y, w, 2, 'f8f0dc'); [L.p(x + 1 + k * 4, y + 2, 2, 1 + k % 2, 'f8f0dc') for k in range(w // 4)]
        L.p(125, 147, 3, 3, 'b83c3c')
    all_(166, torta)
    L.p(297, 68, 9, 2, 'f4f2ea'); L.p(300, 66, 4, 2, 'f4f2ea'); haziko(L, 300, 34, r)
    viraghegy(L, 0, 180, 178, 214, 60, r); viraghegy(L, 280, 360, 178, 214, 30, r)
    # hátsó fenyők, nyírek, köztük fénylő ablak
    for x, y, m in ((338, 172, 36), (282, 174, 44), (268, 178, 34), (296, 170, 38), (352, 180, 50), (186, 180, 34), (160, 186, 50), (148, 198, 40), (62, 202, 44), (46, 214, 48), (8, 218, 60)): c = r.choice(FENYO_H); all_(y, lambda: fenyo(L, x, y, m, c, r))
    all_(206, lambda: gombahaz(L, 150, 206, 16, ('8c5440', 'b87850', 'd8a070')))
    hattyu(L, 236, 212); L.sor(228, 188, 'a87850', '0-20 0-20 1-19 2-18 3-17 4-16'); L.sor(228, 188, '7c5440', '0-6*2 1-6 2-7 3-7 4-8'); L.p(238, 168, 1, 20, '7c5c4a')
    for j in range(16): L.p(239, 169 + j, 1 + j * 10 // 16, 1, 'f8f0dc'); L.p(238 - j // 3, 170 + j, j // 3, 1, 'ccc4b8')
    L.p(230, 183, 6, 5, 'b84c50'); L.p(230, 183, 2, 5, '8c3c44'); kisfej(L, 229, 174, BARNA); nad(L, 184, 210, r); nad(L, 262, 214, r); nad(L, 206, 190, r)
    # kuglófház: a kupola barázdái a gömb szerint sűrűsödnek
    def haz():
        fal(L, 292, 178, 54, 36, ('b88858', 'e4b874', 'f4d498'), 12); L.p(292, 187, 54, 2, 'a87848'); L.p(332, 128, 9, 22, 'a86850'); L.p(332, 128, 3, 22, '84504a'); L.p(330, 127, 13, 3, '6c3c38')
        for j in range(42):
            u = (41 - j) / 41; w = round(10 + 25 * math.sqrt(1 - u ** 2.3)); y = 145 + j
            for x in range(-w, w + 1): f = (math.asin(x / (w + .5)) / math.pi + .5) * 7 % 1; L.p(319 + x, y, 1, 1, '6c3c30' if f < .26 else 'bc7c54' if .74 < f < .9 and x > 0 else '8c503c' if x < -w * .45 else '9c5c40')
        for j in range(20):      # a máz a kupolán ül, a barázdák mentén csurog
            w = round(10 + 25 * math.sqrt(1 - ((41 - j) / 41) ** 2.3))
            for x in range(-w, w + 1): f = (math.asin(x / (w + .5)) / math.pi + .5) * 7 % 1; j < 12 + 6 * math.sin(f * math.pi) - 3 * (abs(x) > 24) and L.p(319 + x, 145 + j, 1, 1, 'd4c4b4' if x < -w * .45 else 'f6ead0')
        L.sor(315, 138, 'b83c3c', '2-6 1-7*2 0-8*3 1-7 2-6'); L.sor(315, 139, '842c38', '1-2 1-2 0-2*3 1-2'); L.p(320, 140, 2, 1, 'f0a090'); L.p(292, 187, 54, 1, '7c4c38')
        iv(L, 324, 214, 13, 23, 'f4d498'); iv(L, 325, 214, 11, 21, '7a4c3c', '9c6850'); L.p(333, 204, 1, 2, 'e8c86c'); L.p(299, 193, 17, 14, '8c5c40'); L.p(300, 194, 15, 12, 'f8dc88'); L.p(307, 194, 1, 12, '8c5c40'); L.p(300, 199, 15, 1, '8c5c40'); L.p(298, 207, 19, 2, 'f4d498')
        for i, c in enumerate(('b84c50', 'f6ead0', '6c9c8c', 'd8a848', 'b84c50', 'f6ead0', '6c9c8c')): L.p(294 + i * 8, 189, 3, 3, c)
    all_(214, haz)
    def kemence(): L.sor(272, 184, 'b88c74', '10-17 8-20 6-22 5-23 4-24*2 3-25*3 2-26*21'); L.sor(272, 184, '8c6458', '10-12 8-11 6-10 5-10 4-10*2 3-10*3 2-9*21'); iv(L, 279, 214, 13, 16, '3c2a30', '6c4c48'); L.sor(281, 206, 'e08840', '5 5-6 2,4-7 2-7 1-8 1-8 1-8 2-8'); L.sor(281, 209, 'f8dc88', '5 4-6 3-6 3-6 3-6')
    all_(214, kemence)
    # elöl: tisztás és sötét fenyők
    L.alak([(-1, 216), (60, 208), (130, 218), (200, 214), (270, 218), (361, 212), (361, 271), (-1, 271)], 'b8bc80', ar=0, vonal=False); L.alak([(-1, 240), (90, 232), (180, 242), (280, 234), (361, 240), (361, 271), (-1, 271)], 'ccc890', ar=0, vonal=False)
    for i in range(24): x = 128 + i * 9 + r.randrange(4); L.alak([(x, 252 + i % 3 * 5), (x + 5, 251 + i % 3 * 5), (x + 7, 254 + i % 3 * 5), (x + 2, 256 + i % 3 * 5)], 'e0d8b4', ar=1, vonal=False)
    viraghegy(L, 0, 360, 216, 236, 80, r)
    for x, y, m in ((134, 222, 50), (112, 224, 46), (354, 226, 66), (40, 228, 58)): c = r.choice(FENYO); all_(y, lambda: fenyo(L, x, y, m, c, r))
    viraghegy(L, 0, 360, 240, 262, 90, r)
    all_(240, lambda: oregfa(L, 184, 240, r)); all_(246, lambda: medve(L, 212, 246)); all_(242, lambda: muzsikusok(L, 306, 242))
    def neni():
        L.o = 118
        L.alak([(160, 210), (170, 208), (178, 214), (181, 232), (156, 232), (157, 218)], 'a85868', ar=3, fe=1); L.alak([(156, 204), (164, 197), (174, 199), (178, 210), (170, 216), (160, 214)], '5a6c80', ar=2, fe=1)
        L.alak([(162, 202), (156, 211), (149, 217), (147, 213), (154, 206)], '5a6c80', ar=1); L.p(146, 213, 3, 3, BO[0]); L.alak([(140, 217), (154, 217), (152, 226), (142, 226)], 'b88450', ar=2, sima=False); L.p(143, 215, 3, 3, 'c84c50'); L.p(148, 215, 3, 3, 'c84c50'); L.p(168, 212, 2, 3, 'f0dc98')
        szovet(L, L.maszk([(162, 214), (176, 214), (180, 230), (158, 230)]), 'c88490', 'potty', 5)
        ratesz(L, nenifej(), 145, 187); L.o = 0
    all_(232, neni); all_(246, lambda: kut(L, 14, 246))
    # Hófehérke ül a füvön, az ölében a sün; mellette hét törpe
    def lany():
        SZ, HAJ = '7c9cb0', 'c89a58'
        L.alak([(62, 238), (82, 232), (106, 240), (114, 256), (106, 266), (76, 268), (52, 262)], SZ, ar=4, fe=1)      # szoknya
        for i in range(9): L.p(60 + i * 6, 246 + (i * 5) % 14, 2, 2, 'e8e4cc')
        L.alak([(106, 256), (120, 258), (132, 262), (131, 267), (116, 266), (104, 266)], 'efe2c4', ar=1); L.alak([(128, 257), (136, 260), (135, 268), (127, 267)], '9c4c44', ar=1)      # láb, cipő
        L.alak([(70, 208), (84, 207), (91, 218), (91, 236), (80, 242), (66, 240), (64, 222)], 'efe2c4', ar=3, fe=1)      # ingváll
        L.alak([(66, 214), (90, 212), (91, 220), (90, 238), (70, 240), (65, 228)], '9c4c5c', ar=3); L.alak([(82, 213), (90, 217), (97, 230), (106, 238), (103, 243), (92, 238), (83, 226)], 'efe2c4', ar=2, fe=1); L.alak([(103, 236), (110, 239), (109, 244), (102, 243)], HOBOR[0], ar=0)      # kar
        fonat(L, 65, 203, 8, 4.6, HAJ, 4.5, lambda i: -i * .5)
        L.alak([(58, 239), (66, 239), (65, 247), (59, 247)], HAJ, ar=1); L.p(59, 238, 7, 2, 'c84c50')
        szovet(L, L.maszk([(68, 217), (88, 216), (88, 237), (70, 238)]), 'b87080', 'potty', 5)
        fej = nagyfej(EBEN, bor=HOBOR, szaj='b8283c'); fonat(L, 65, 203, 8, 4.6, EBEN[1], 4.5, lambda i: -i * .5); L.alak([(58, 239), (66, 239), (65, 247), (59, 247)], EBEN[1], ar=1); L.p(59, 238, 7, 2, 'b84c50'); ratesz(L, fej[:52], 32, 156); L.sor(66, 206, 'efe2c4', '6-20 5-21 6-20')
        for x, y in ((70, 176), (74, 173), (79, 171), (85, 171), (90, 173)): L.p(x, y, 3, 3, ('f4ead8', 'c8566c', '7088b4')[x % 3]); L.p(x + 1, y + 1, 1, 1, 'e0b040'); L.p(x - 1, y + 2, 2, 1, '688850')
    all_(266, lany)
    def roka():
        L.o = 14
        R = 'c8743c'; L.alak([(114, 222), (124, 218), (130, 226), (130, 236), (118, 236)], R, ar=2, fe=1); L.alak([(128, 233), (134, 226), (134, 217), (139, 218), (141, 228), (133, 237)], R, ar=2, fe=1); L.alak([(134, 218), (136, 213), (139, 218), (137, 221)], 'faf4e2', ar=0)
        L.alak([(108, 213), (109, 206), (113, 210), (117, 210), (121, 206), (122, 214), (117, 220), (111, 220), (104, 218)], R, ar=1, sima=False, fe=1); L.alak([(105, 217), (112, 216), (114, 220), (109, 221)], 'faf4e2', ar=0, vonal=False); L.p(103, 217, 2, 2, '34343e'); L.p(110, 214, 3, 1, '34343e'); L.p(116, 220, 9, 2, '5c7f94'); L.p(122, 222, 3, 7, '5c7f94'); L.p(116, 234, 3, 3, '34343e'); L.p(124, 234, 3, 3, '34343e')
        L.o = 0
    all_(236, roka); all_(266, lambda: tokhinto(L, 244, 266)); all_(262, lambda: gombahaz(L, 342, 262, 18)); all_(266, lambda: gombahaz(L, 328, 266, 11, ('a06038', 'd08c4c', 'e8b478'))); L.o = 6
    L.alak([(26, 262), (30, 256), (36, 256), (40, 262), (38, 266), (28, 266)], '7c9c5c', ar=1, fe=1); L.p(29, 254, 3, 3, '7c9c5c'); L.p(34, 254, 3, 3, '7c9c5c'); L.p(30, 255, 1, 1, '34343e'); L.p(35, 255, 1, 1, '34343e'); L.p(30, 252, 6, 2, 'e8c04c'); L.p(30, 251, 1, 1, 'e8c04c'); L.p(32, 250, 2, 2, 'e8c04c'); L.p(35, 251, 1, 1, 'e8c04c')
    L.o = 0; L.ment('minta'); return L
def kockas(L, w, y0):      # kockánként vetett árnyék, hogy ne lógjon át a szomszéd kockába
    for k in range(L.w // w): q = Lap(w, L.h); q.a = L.a[:, k * w:k * w + w].copy(); m = q.a[..., 3] > 0; t = q.a.copy(); vet(q, m, y0); q.a[m] = t[m]; L.a[:, k * w:k * w + w] = q.a
def alakok():
    L = Lap(60, 34)      # repülő ágy: aki benne fekszik, a paplan alól kilógó lábbal alszik
    L.p(4, 12, 3, 18, '7c4c3c'); L.p(53, 16, 3, 14, '7c4c3c'); L.kor(5, 11, 3, 'd8a848', ar=1); L.kor(54, 15, 2.5, 'd8a848', ar=1); L.alak([(5, 22), (55, 22), (55, 28), (5, 28)], '9c6448', ar=2, sima=False)
    L.alak([(7, 16), (13, 12), (19, 15), (18, 22), (8, 22)], 'faf4e2', ar=1); L.sor(11, 9, BO[0], '1-6 0-7*2 0-8 0-7*2 1-6'); L.sor(11, 14, BO[1], '0-4 1-5'); L.alak([(11, 11), (14, 6), (19, 8), (26, 4), (23, 10), (19, 12)], 'c84c50', ar=1); L.kor(26, 5, 2, 'faf4e2', ar=0)
    L.alak([(16, 18), (26, 12), (38, 14), (49, 16), (51, 25), (40, 30), (28, 27), (17, 25)], '6c94a0', ar=3, fe=1)
    for x, y in ((24, 17), (32, 22), (40, 18), (45, 23), (28, 23)): L.p(x, y, 2, 2, 'e8c86c')
    L.alak([(48, 17), (52, 13), (55, 12), (55, 17), (51, 20)], BO[0], ar=0); L.ment('agy')
    L = Lap(4 * 34, 26)      # vadlúd: nyújtott nyak, telt test, nagy, könyökben hajló szárny, rövid farok, narancs csőr; négy szárnyállás
    for k in range(4):
        o = k * 34; T, T2, SZ_, SZ2 = '8c8684', '6a6670', '5c5a68', '46465a'
        tavoli = ([(16, 12), (14, 5), (17, 0), (21, 5), (21, 12)], [(16, 12), (13, 8), (14, 3), (20, 7), (21, 12)], [(16, 13), (13, 15), (12, 19), (18, 17), (21, 13)], [(16, 12), (12, 11), (9, 9), (17, 9), (21, 12)])[k]
        kozeli = ([(10, 13), (8, 7), (5, 1), (12, 3), (16, 8), (19, 13)], [(10, 13), (7, 9), (2, 5), (11, 6), (16, 9), (19, 13)], [(10, 13), (8, 18), (4, 24), (12, 21), (17, 17), (19, 13)], [(10, 13), (6, 13), (0, 13), (8, 10), (16, 10), (19, 13)])[k]
        L.alak([(o + a, b) for a, b in tavoli], SZ2, ar=0, sima=False)
        L.sor(o + 1, 11, T, '5-18 3-20 1-21 2-20 5-18 8-15'); L.sor(o + 1, 14, 'e4dccc', '3-17 5-17 8-15'); L.sor(o + 1, 12, 'f0e8d8', '1-3 0-3 0-2'); L.sor(o + 1, 12, T2, '4-7 3-6')      # test, világos has, fehér farcsík
        L.sor(o + 17, 10, T, '4-9 2-10 1-9 1-4'); L.sor(o + 17, 12, T2, '4-8'); L.sor(o + 26, 9, T2, '0-3 0-4 0-4 1-3'); L.p(o + 28, 10, 1, 1, '24242c'); L.sor(o + 30, 10, 'e08c3c', '0-2 0-1')
        L.alak([(o + a, b) for a, b in kozeli], SZ_, ar=0, sima=False); (a, b), (c, d) = kozeli[2], kozeli[4]; L.p(o + min(a, 12), b, 3, 1, '34344a')
        for q in range(3): L.p(o + 11 + q * 2, 11 if k != 2 else 15, 1, 2, '7c7a88')
    L.ment('ludak')
    L = Lap(4 * 46, 50)      # törpe lámpással, négy lépés; a lámpa a kezében lóg, az árnyéka vele jön
    for k in range(4):
        o = k * 46 + 16; e = (0, 1, 0, 1)[k]; a, b = ((-4, 4), (0, 1), (4, -4), (1, 0))[k]
        for d, c in ((a, '4a3c3c'), (b, '5c4a44')): L.alak([(o + 12 + d - 2, 31), (o + 12 + d + 2, 31), (o + 12 + d + 5, 38), (o + 12 + d - 2, 38)], c, ar=0, sima=False)
        L.alak([(o + 7, 15 + e), (o + 17, 15 + e), (o + 20, 33), (o + 13, 35), (o + 4, 33)], '9c4c44', ar=3, fe=1); L.p(o + 6, 26 + e, 13, 2, '5c3c34')
        L.sor(o + 11, 9 + e, BO[0], '2-6 2-6 2-7 2-8 2-7 2-6'); L.sor(o + 9, 12 + e, 'c4bcb0', '2-4 2-5 2-9 2-10 2-10 2-10 2-9 3-9 3-8 4-8 4-7 5-6'); L.sor(o + 9, 14 + e, 'efe6d6', '5-9 5-10 5-10 5-10 5-9 5-9 6-8 6-8 6-7')
        #, (o + 18, 11 + e), (o + 19, 18 + e), (o + 15, 25 + e), (o + 10, 17 + e)], 'efe6d6', ar=1); L.p(o + 14, 10 + e, 5, 4, BO[0]); L.p(o + 18, 11 + e, 2, 2, 'd89880')
        L.alak([(o + 6, 12 + e), (o + 9, 5 + e), (o + 4, 1 + e), (o + 13, 3 + e), (o + 18, 10 + e), (o + 13, 10 + e), (o + 10, 14 + e)], '7a3640', ar=1, fe=1)
        L.alak([(o + 10, 18 + e), (o + 14, 18 + e), (o + 22, 20 + e), (o + 22, 23 + e), (o + 13, 23 + e)], 'b05c50', ar=1); L.p(o + 22, 20 + e, 2, 3, BO[0]); L.p(o + 23, 23 + e, 1, 2, '4a3c3c'); L.p(o + 21, 25 + e, 5, 7, '4a3c3c'); L.p(o + 22, 26 + e, 3, 5, 'fce48c')
    kockas(L, 46, 38); L.ment('torpe')
    L = Lap(4 * 44, 34)      # Holle anyó és a lány dunyhát ráz: a két végét fogják, a közepe leng; balra-lent árnyékos, a huzat kockás
    for k in range(4):
        o = k * 44; em = (3, 1, -2, 1)[k]; bel = (10, 4, -5, 3)[k]
        for x, ruha, sot, kot, t in ((o + 1, '5a6c80', '44546a', 'f0e8d8', False), (o + 34, 'b84c50', '8c3c44', 'f0e8d8', True)):
            L.sor(x, 12, ruha, '2-6 1-7*4 1-7*3 0-8*8'); L.sor(x, 12, sot, '2 1-2*7 0-2*8'); L.sor(x, 19, kot, ('2-5' if t else '4-7') + '*8'); L.p(x + 2, 28, 2, 3, '4c4454'); L.p(x + 5, 28, 2, 3, '4c4454')
            kisfej(L, x, 2, SZOKE if t else OSZ, t, 'hosszu' if t else 'konty')
            X = x - 3 if t else x + 6; L.p(X, 14 + em // 2, 6, 3, ruha); L.p(X - 1 if t else X + 5, 14 + em // 2, 2, 3, BO[0])
        for i in range(26):
            u = i / 25; y = 13 + em // 2 + round(bel * math.sin(u * math.pi)); m = 8 + round(3 * math.sin(u * math.pi) + 1.2 * math.sin(u * 15 + k)); X = o + 9 + i
            L.p(X, y, 1, m, 'a4c0d4'); L.p(X, y, 1, 1, 'd4e4ec'); L.p(X, y + m - 3, 1, 3, '7c9cb8'); i % 6 == 2 and L.p(X, y + 1, 1, m - 2, 'f0f0ec'); i % 6 != 2 and L.p(X, y + 4, 1, 1, 'f0f0ec')
    L.ment('dunyha')
    L = Lap(12, 134)      # aranyvarkocs a toronyból: a játék csak annyit mutat belőle, amennyi leért
    fonat(L, 6, 3, 22, 5.2, 'e0b050', 4.0)
    L.p(3, 117, 7, 2, 'c84c50'); L.alak([(3, 119), (9, 119), (10, 127), (6, 132), (3, 126)], 'e0b050', ar=1); L.ment('varkocs')
    L = Lap(2 * 30, 24)      # fekete macska: ül, farkat csóvál
    for k in range(2):
        o = k * 30 + 8; L.alak([(o + 6, 8), (o + 12, 8), (o + 14, 17), (o + 4, 17)], '34343e', ar=1); L.alak([(o + 3, 4), (o + 4, 1), (o + 6, 3), (o + 8, 1), (o + 10, 4), (o + 9, 9), (o + 4, 9)], '34343e', ar=0, sima=False); L.p(o + 4, 5, 1, 1, 'e8c86c'); L.p(o + 7, 5, 1, 1, 'e8c86c')
        L.alak([(o + 12, 15), (o + 17, 14), (o + (20 if k else 17), 8), (o + (21 if k else 19), 9), (o + 19, 16), (o + 13, 17)], '34343e', ar=0)
    kockas(L, 30, 17); L.ment('macska')
    L = Lap(2 * 22, 16)      # sün: összegömbölyödve, aztán kidugja az orrát
    for k in range(2):
        o = k * 22; L.alak([(o + 2, 14), (o + 3, 7), (o + 9, 3), (o + 15, 6), (o + 17, 14)], '7c5c4c', ar=3)
        for i in range(9): x = o + 3 + i * 1.6; L.p(x, 5 + abs(i - 4) * .8, 1, 2, 'c8a888'); L.p(x, 9 + i % 2, 1, 2, 'a88468')
        if k: L.alak([(o + 14, 9), (o + 20, 12), (o + 15, 14)], 'dcb490', ar=0); L.p(o + 20, 11, 1, 1, '34343e'); L.p(o + 16, 10, 1, 1, '34343e')
    L.ment('sun')
if __name__ == '__main__':
    minta(); alakok(); m = Image.open('art/tapeta/minta.png'); o = Image.new('RGBA', (480, 270))      # próbakép
    import re, json, sys
    ny = json.loads(re.search(r'const NYOMAT := (\[.*?\]\])', open('scripts/mesetapeta.gd').read(), re.S)[1].replace('\n', ' ').replace('\t', ' ')); sz = {'agy': 60, 'dunyha': 44, 'ludak': 34, 'torpe': 46, 'varkocs': 12, 'macska': 30, 'sun': 22}
    for x in (0, 360):
        o.paste(m, (x, 0))
        for n, k, px, py in ny:
            q = Image.open(f'art/tapeta/{n}.png'); q = q.crop((k * sz[n], 0, k * sz[n] + sz[n], q.height)); o.paste(q, (x + px, py), q)
    if len(sys.argv) > 1: o.resize((1920, 1080), 0).convert('RGB').save(sys.argv[1])
