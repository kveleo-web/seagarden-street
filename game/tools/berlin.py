"""Berlin (scripts/berlin.gd): a hotel üvegtetős átriuma és az utca a toronnyal -> art/berlin/. Futtatás a game/ mappából: python3 tools/berlin.py
A fény felülről, a havas üvegtetőn át jön; a meleg pont a lampionoké. A giccs a tárgyakban van."""
import math, os, random, unicodedata
from PIL import Image
os.makedirs('art/berlin', exist_ok=True)
H = lambda s: (tuple(int(s[i:i + 2], 16) for i in (0, 2, 4)) + (255,)) if isinstance(s, str) else s
B4 = [[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]
src = open('tools/aluljaro.py').read(); FONT = eval(src[src.index('FONT = ') + 7:src.index('\n', src.index('FONT = '))]); FONT.update({'Q': '75573', '%': '51245', '€': '36763', '8': '75757', '/': '11244', '3': '71317'})
SZELES = {'M': (5, (17, 27, 21, 17, 17)), 'N': (4, (9, 13, 11, 9, 9))}      # hárommal nem olvasható
r = random.Random(12)
class Lap:
    def __init__(s, w, h, bg=(0, 0, 0, 0)): s.w, s.h = w, h; s.im = Image.new('RGBA', (w, h), bg); s.p = s.im.load()
    def t(s, x, y, w, h, c):
        c = H(c)
        for j in range(max(0, round(y)), min(s.h, round(y + h))):
            for i in range(max(0, round(x)), min(s.w, round(x + w))): s.p[i, j] = c
    def d(s, x, y, w, h, a, b, f):      # pöttyös átmenet a és b közt; a None: marad, ami alatta van
        a, b = a and H(a), H(b)
        for j in range(max(0, y), min(s.h, y + h)):
            for i in range(max(0, x), min(s.w, x + w)):
                if f(i, j) * 16 > B4[j % 4][i % 4] + .5: s.p[i, j] = b
                elif a: s.p[i, j] = a
    def ell(s, cx, cy, rx, ry, c, f=None):
        c = H(c)
        for j in range(max(0, int(cy - ry)), min(s.h, int(cy + ry) + 1)):
            for i in range(max(0, int(cx - rx)), min(s.w, int(cx + rx) + 1)):
                if ((i - cx) / rx) ** 2 + ((j - cy) / ry) ** 2 <= 1 and (f is None or f(i, j)): s.p[i, j] = c
    def vonal(s, x0, y0, x1, y1, c, v=1):
        n = int(max(abs(x1 - x0), abs(y1 - y0))) + 1
        for k in range(n + 1): s.t(x0 + (x1 - x0) * k / n, y0 + (y1 - y0) * k / n, v, v, c)
    def poly(s, pts, c):
        c = H(c); ys = [q[1] for q in pts]
        for j in range(max(0, int(min(ys))), min(s.h, int(max(ys)) + 1)):
            xs = []
            for (xa, ya), (xb, yb) in zip(pts, pts[1:] + pts[:1]):
                if (ya <= j + .5) != (yb <= j + .5): xs.append(xa + (j + .5 - ya) * (xb - xa) / (yb - ya))
            xs.sort()
            for a, b in zip(xs[::2], xs[1::2]): s.t(a, j, b - a, 1, c)
    def ir(s, sz, x, y, c, m=1):
        for ch in unicodedata.normalize('NFD', sz):
            if ch == '\u0308': u = x - 4 * m; s.t(u, y - m - 1, m, m, c); s.t(u + 2 * m, y - m - 1, m, m, c); continue
            w, g = SZELES.get(ch) or (3, [int(b, 8) for b in FONT[ch]])
            for j, b in enumerate(g):
                for i in range(w):
                    if b >> (w - 1 - i) & 1: s.t(x + i * m, y + j * m, m, m, c)
            x += (w + 1) * m
    def folt(s, x, y, w, h, c, k=5):      # szabálytalan, vízszintesen elnyúló folt
        for j in range(h):
            u = abs(j - h / 2) / (h / 2 + .1); b = u * u * w * .35
            s.t(x + b + r.randrange(k), y + j, w - 2 * b - r.randrange(k), 1, c)
W = 1120; L = Lap(W, 270, H('1a1e32')); t, d, ell, ir = L.t, L.d, L.ell, L.ir
hossz = lambda s, m=1: (sum(SZELES.get(q, (3,))[0] + 1 for q in s) - 1) * m
# --- az üvegtető: hideg fény, hófoltok, acélbordák ---
d(0, 0, W, 46, 'a4b2d0', 'c4d0e4', lambda i, j: .75 - j / 60 + .16 * math.sin(i / 47) + .1 * math.sin(i / 19 + j / 5))
for _ in range(26): L.folt(r.randrange(-20, W), r.randrange(0, 36), r.randrange(40, 120), r.randrange(4, 9), r.choice(['e8eef6', 'dce4f0', 'dce4f0']), 7)
bx = lambda x, j: x + (x - W / 2) * .16 * (1 - j / 46)
for j in range(46):
    for k in range(-3, 30):
        x = bx(k * 40, j); t(x, j, 2, 1, '4a5678'); t(x + 2, j, 1, 1, '8292b4')
        if k % 4 == 0: t(x - 2, j, 6, 1, '2c3450'); t(x + 3, j, 1, 1, '6a7a9e')
for y in (15, 31): t(0, y, W, 1, '5c6a90')
t(0, 43, W, 5, '2a3350'); t(0, 43, W, 1, '6a7a9e'); t(0, 47, W, 1, '161a2c')
# --- felső szint: a hotel folyosója; ajtók és ablakok függönnyel ---
d(0, 48, W, 40, '2a3150', '3c4668', lambda i, j: .55 - (j - 48) / 60 + .1 * math.sin(i / 60))
for k in range(20):
    x = 16 + k * 56; e = r.random()
    if k % 3 == 2: t(x, 56, 16, 30, '1c2238'); t(x + 1, 57, 14, 29, '4c3e52'); t(x + 3, 60, 10, 10, '5c4c60'); t(x + 11, 72, 2, 2, 'c8a868'); ir(str(r.randrange(410, 460)), x + 2, 50, '8292b4')
    else:
        t(x - 2, 54, 30, 23, '1c2238'); f = 'e8b878' if e < .28 else '5a6a90' if e < .6 else '333c5c'; t(x, 56, 26, 19, f)
        if e < .28: t(x, 56, 6, 19, 'b87a58'); t(x + 20, 56, 6, 19, 'b87a58'); (t(x + 11, 61, 5, 5, '6a4a50'), t(x + 9, 66, 9, 9, '6a4a50')) if k % 2 else t(x + 12, 58, 4, 5, 'fff0c8')
        else: t(x, 56, 8 + k % 5, 19, '45507a' if e < .6 else '2a3150'); t(x + 13, 56, 1, 19, '1c2238')
        t(x - 3, 77, 32, 2, '55628a')
def erkely(y, lent):      # födém és üvegkorlát
    t(0, y, W, 7, '3a4466'); t(0, y, W, 1, '8a9abc'); t(0, y + 7, W, 2, '141828')
    for x in range(0, W, 28): t(x, y - 13, 2, 13, '6a7a9e')
    d(0, y - 12, W, 11, None, '7e90b6', lambda i, j: .17 + .12 * math.sin((i + j * 2) / 23)); t(0, y - 14, W, 2, '9cacc8')
erkely(86, 0)
# --- középső szint: az iroda; szürke alakok az ablakban ---
d(0, 95, W, 34, '242b46', '343e60', lambda i, j: .5 - (j - 95) / 60)
for k in range(9):
    x = 12 + k * 126; t(x - 2, 97, 84, 29, '161a2c'); d(x, 99, 80, 27, '8e9cba', 'c2cedc', lambda i, j: .7 - (j - 99) / 40); t(x, 99, 80, 2, 'e4ecf2')
    for q in (26, 53): t(x + q, 97, 2, 29, '1c2238')
    al = '5a6684'
    if k % 3 != 1:
        for (u, hj) in [(8, 0), (36, 3)][:1 + k % 2]: t(x + u + 3, 105 + hj, 6, 7, al); t(x + u + 4, 104 + hj, 4, 1, al); t(x + u, 112 + hj, 12, 14, al); t(x + u + 1, 111 + hj, 9, 1, al); t(x + u + 13, 113 + hj, 10, 8, '3e4866'); t(x + u + 17, 121 + hj, 3, 5, '3e4866')
    else: t(x + 58, 112, 4, 14, '4a5a58'); [L.ell(x + 60 + a, 111 + b, 4, 3, c) for a, b, c in ((-4, 0, '4e6e62'), (3, -3, '5a7e6c'), (1, 2, '446056'))]
    for q in range(5): t(x + q * 16 + 2, 101 + (q * 7) % 9, 9, 1, 'dce4ee')
erkely(126, 1)
# --- a földszint hátfala ---
d(0, 135, W, 63, '1e2238', '2c3352', lambda i, j: .5 + .2 * math.sin(i / 70) - (j - 135) / 130)
# lift
t(16, 138, 72, 60, '161a2c'); t(20, 142, 64, 56, '6c7894'); d(24, 146, 27, 52, '8c98b0', 'b0bccc', lambda i, j: (i - 24) / 32); d(53, 146, 27, 52, '7a86a0', '9ca8be', lambda i, j: 1 - (i - 53) / 27); t(51, 146, 2, 52, '222840')
t(38, 139, 28, 6, '161a2c'); ir('3', 50, 140, 'f0a03c'); t(86, 164, 5, 10, 'a0acc2'); t(87, 166, 3, 2, 'f0a03c'); t(87, 170, 3, 2, '3a4466')
t(94, 140, 40, 21, 'd8dce4'); t(94, 140, 40, 1, 'f2f4f8'); ir('4-9 HOTEL', 97, 143, '2c3450'); ir('3 BÜRO', 97, 152, '9c2438'); t(94, 161, 40, 1, '161a2c')
# internetes gépek a vendégeknek
t(98, 183, 74, 4, 'b08a5c'); t(98, 183, 74, 1, 'd4b07c'); t(98, 187, 74, 2, '5c4030'); t(101, 189, 4, 22, '6e4e38'); t(165, 189, 4, 22, '6e4e38'); t(105, 189, 60, 9, '2a2030')
for x in (108, 142): t(x, 165, 22, 17, '161a2c'); t(x + 1, 166, 20, 13, 'c4c8c4'); t(x + 3, 168, 16, 10, '2e5a9a' if x == 108 else '1c2440'); t(x + 7, 180, 8, 3, '8a8e90'); t(x - 2, 183, 24, 2, 'dcdcd4'); t(x - 1, 183, 22, 1, 'f0f0e8')
t(111, 170, 9, 2, 'dce8f4'); t(111, 174, 12, 1, 'a4c0e0'); t(111, 176, 7, 1, 'a4c0e0'); t(136, 172, 5, 11, 'c23446'); t(137, 174, 3, 1, '161a2c')
t(138, 141, 39, 19, 'e8b43c'); t(138, 141, 39, 1, 'f8dc84'); t(138, 160, 39, 1, '161a2c'); ir('INTERNET', 140, 144, '2c2030'); ir('10 MIN 1€', 139, 152, '9c2438')
def oszlop(x):
    t(x, 48, 14, 150, '4a5678'); t(x, 48, 3, 150, '7c8cb0'); t(x + 10, 48, 4, 150, '323a5a'); t(x - 2, 194, 18, 6, '39436a'); t(x - 2, 194, 18, 1, '8a9abc'); [t(x - 1, y, 16, 3, '5c6a90') for y in (84, 125)]
# recepció: kulcsok, három óra, pult
t(196, 138, 152, 60, '3a2838'); d(198, 140, 148, 40, '54384a', '704a54', lambda i, j: .6 - abs(i - 272) / 110)
ir('HOTEL KOSMOPOL', 272 - hossz('HOTEL KOSMOPOL', 2) // 2, 141, 'f4d69a', 2)
for k, n in enumerate(['NEW YORK', 'BERLIN', 'TOKIO']): x = 224 + k * 48; ell(x, 160, 5, 5, '2c2030'); ell(x, 160, 4, 4, 'f0ead8'); L.vonal(x, 160, x + [2, 0, -3][k], 160 + [1, -3, 0][k], '2c2030'); L.vonal(x, 160, x + [-1, 2, 1][k], 160 + [-2, 1, 2][k], '9c2438'); ir(n, x - hossz(n) // 2, 167, 'c89a80')
for q in range(13):
    x = 199 + q * 11
    if q not in (1, 5, 9): t(x + 3, 174, 1, 3, 'd8b04a'); t(x + 2, 177, 3, 2, 'c23446' if q % 4 == 2 else 'd8b04a')
t(204, 181, 136, 3, 'd4b07c'); t(204, 181, 136, 1, 'f0d4a0'); d(206, 184, 132, 14, '5c3c34', '7a5240', lambda i, j: .7 - (j - 184) / 20); [t(x, 184, 1, 14, '4a2e2c') for x in range(228, 338, 22)]
t(216, 172, 7, 9, 'b87a5a'); t(217, 169, 5, 5, 'e0b088'); t(216, 168, 7, 2, '4a2e28'); t(213, 176, 13, 5, '2c3a5a')      # portás a pult mögött
t(302, 176, 9, 5, 'e8e0d0'); t(304, 173, 5, 3, 'e8e0d0'); t(324, 174, 3, 7, '3e6a4c'); t(321, 171, 9, 4, '56805a'); t(323, 169, 3, 3, 'f0a8b4')
oszlop(178); oszlop(354)
# --- kínai étterem: zöld cserepes eresz, holdkapu, rácsos ablakok ---
t(372, 140, 270, 58, '5c1c2a'); d(374, 142, 266, 56, '7a2430', '9c3038', lambda i, j: .7 - abs(i - 507) / 190)
for x0, x1 in ((384, 458), (556, 630)):
    t(x0 - 2, 156, x1 - x0 + 4, 36, '3c141e'); d(x0, 158, x1 - x0, 32, 'e8984a', 'f8cc78', lambda i, j: .8 - (j - 158) / 40)
    for (u, c) in ((14, 'a85a3a'), (46, 'b8683e')): t(x0 + u + 1, 167, 5, 8, c); t(x0 + u + 2, 166, 4, 1, c); t(x0 + u + (6 if u < 30 else 0), 170, 1, 2, c); t(x0 + u + 2, 175, 3, 2, c); L.poly([(x0 + u + 1, 176), (x0 + u + 6, 176), (x0 + u + 11, 180), (x0 + u + 12, 190), (x0 + u - 5, 190), (x0 + u - 4, 180)], c)
    t(x0 + 6, 184, x1 - x0 - 12, 6, 'c86a40')
    for x in range(x0, x1, 12): t(x, 158, 2, 32, '7a2430')
    for y in (166, 182): t(x0, y, x1 - x0, 1, '7a2430')
ell(507, 173, 30, 30, '3c141e', lambda i, j: j < 198); ell(507, 173, 27, 27, 'd8a040', lambda i, j: j < 198); ell(507, 173, 25, 25, 'f6b85a', lambda i, j: j < 198); ell(507, 178, 17, 17, 'fae0a4', lambda i, j: j < 196)
t(488, 190, 38, 8, 'b8683e'); t(494, 176, 26, 2, 'a04a34'); t(504, 178, 6, 12, 'a04a34'); ell(507, 170, 6, 5, '4a8aa0'); t(505, 162, 4, 3, '3a7088'); [L.vonal(507, 164, 507 + a, 164 - b, '8a3a4a') for a, b in ((-7, 9), (0, 12), (6, 8))]; [t(507 + a - 1, 163 - b, 3, 3, 'f0a0b4') for a, b in ((-7, 9), (0, 12), (6, 8), (-3, 10))]      # váza virággal
for i in range(364, 650):      # eresz: fölfelé kunkorodó szélek
    u = abs(i - 507) / 143; k = int(12 * max(0, u - .72) / .28); y = 134 - k
    t(i, y, 1, 10, '2c6a5c' if i % 7 < 4 else '3e8470'); t(i, y, 1, 2, '6cb498' if i % 7 < 4 else '4a9880'); t(i, y + 8, 1, 2, '1c4a44' if i % 7 < 5 else 'd8a040')
t(445, 142, 124, 16, '2c1420'); t(446, 143, 122, 14, '9c2438'); t(446, 143, 122, 1, 'c84a50'); ir('LOTUSBRÜCKE', 507 - hossz('LOTUSBRÜCKE', 2) // 2, 147, 'f8d878', 2)
for x, s in ((470, 1), (533, -1)):      # aranyoroszlánok
    t(x, 188, 12, 10, '4a4660'); t(x, 188, 12, 1, '7c7894'); ell(x + 6, 180, 5, 7, 'c08a30'); ell(x + 6 + s * 2, 173, 4, 4, 'd8a040'); t(x + 5 + s * 4, 173, 2, 2, 'f4d078'); t(x + 3, 177, 3, 8, 'e8b850')
oszlop(652)
# --- mini szusi: függöny, pult, szalag, szakács ---
t(676, 138, 140, 60, '1c2a44'); d(678, 140, 136, 40, '2c4a6a', '3e6480', lambda i, j: .6 - abs(i - 746) / 120)
t(684, 160, 124, 14, 'e8d4a8'); [t(x, 160, 1, 14, 'c8a878') for x in range(690, 808, 13)]
for i, x in enumerate(range(682, 812, 26)): t(x, 140, 24, 14, '26486e'); t(x, 140, 24, 1, '4a7498'); t(x, 153, 24, 1, '183050')
ir('MINI SUSHI', 746 - hossz('MINI SUSHI', 2) // 2, 142, 'f4ecd8', 2)
t(684, 155, 124, 2, '8a5a3c'); t(684, 157, 124, 1, 'fae0a4')
t(716, 164, 9, 9, 'd8a07c'); t(717, 162, 7, 4, '2c2030'); t(716, 161, 9, 3, 'f0f0f0'); t(712, 172, 17, 10, 'e8ecf0'); t(712, 172, 5, 10, 'b4c0d0'); t(720, 172, 1, 10, 'b4c0d0')      # a szakács felsőteste a pult mögött
t(780, 161, 22, 13, '5c4030'); [t(782 + k * 7, 163, 5, 9, c) for k, c in enumerate(('6a9a5a', 'e8e0c8', 'c25a4a'))]
t(678, 180, 136, 3, 'b0bccc'); t(678, 180, 136, 1, 'e4ecf4'); t(678, 183, 136, 1, '161a2c'); d(680, 184, 132, 15, '6e3a2e', '8e5038', lambda i, j: .8 - (j - 184) / 18); [t(x, 184, 1, 15, '4c2828') for x in range(692, 812, 12)]
# --- divat, ötvenes nőknek: próbababák, flitter, kendők ---
t(832, 138, 172, 60, '2c2034'); t(836, 142, 164, 54, 'f0dcc4'); d(836, 142, 164, 54, 'dcbcb0', 'f6e6cc', lambda i, j: .9 - (j - 142) / 60)
t(832, 134, 172, 14, '6a3a5c'); t(832, 134, 172, 1, '9a5c84'); ir('MODE GISELA', 918 - hossz('MODE GISELA', 2) // 2, 136, 'f8dcc0', 2); t(832, 148, 172, 1, '3a2038')
def baba(x, felso, also, minta):
    t(x + 6, 153, 4, 4, 'd8b89c'); t(x + 7, 151, 2, 2, 'b8947c')      # fej nélküli próbababa
    L.poly([(x + 1, 158), (x + 5, 156), (x + 11, 156), (x + 15, 158), (x + 16, 176), (x, 176)], felso); t(x - 1, 159, 3, 14, felso); t(x + 14, 159, 3, 14, felso)
    for k in range(26): q, w = x + r.randrange(0, 15), 158 + r.randrange(17); t(q, w, 1 + k % 2, 1, minta)
    L.poly([(x + 2, 176), (x + 14, 176), (x + 17, 188), (x - 1, 188)], also); t(x + 7, 188, 2, 6, '8a7a84'); t(x + 3, 194, 10, 1, '8a7a84')
baba(848, 'c08a48', '4a3040', '4c2c24'); baba(878, '6a4a8a', '2c2c44', 'e8d0f4'); baba(908, 'c2506a', 'e0d0c0', 'f4d8a0')
t(936, 160, 58, 2, '9a7a74'); [(t(939 + k * 11, 154, 8, 6, c), t(941 + k * 11, 151, 4, 1, '6a4a50'), t(940 + k * 11, 152, 1, 2, '6a4a50'), t(945 + k * 11, 152, 1, 2, '6a4a50'), t(942 + k * 11, 156, 2, 1, 'f4d078')) for k, c in enumerate(('9c2438', '2c2c44', 'c08a48', '5a7a6a', '8a5c84'))]
t(938, 166, 22, 13, 'c23446'); ir('-30%', 942, 170, 'fff4e0'); t(966, 170, 26, 24, '7a4a5c'); t(966, 170, 26, 1, 'a8748a'); t(968, 173, 22, 1, '5c3048')
t(836, 194, 164, 2, 'b0948c'); t(832, 196, 172, 2, '2c2034')
oszlop(1006)
# --- kijárat: forgóajtó, mögötte a hó kékje ---
t(1030, 134, 86, 64, '161a2c'); d(1034, 146, 78, 52, '4a5c8c', '8ea4cc', lambda i, j: .3 + (j - 146) / 80 + .15 * math.sin(i / 9)); t(1034, 136, 78, 9, '3a4466'); t(1050, 136, 46, 9, '2a7a5a'); ir('AUSGANG', 1060, 138, 'e8fff0')
t(1034, 190, 78, 8, 'dce4f0'); [t(1034 + k * 11, 189 - k % 3, 9, 3, 'dce4f0') for k in range(7)]
for x in (1034, 1072, 1108): t(x, 146, 3, 52, 'a0acc2'); t(x + 2, 146, 1, 52, '4a5678')
# --- padló: csiszolt kő, fölülről jövő hideg fény, meleg tükröződések ---
for j in range(198, 270):
    for i in range(W):
        z = 1 + (j - 198) / 40; gx = (i - W / 2) / z; g = (math.floor(gx / 26) + math.floor(math.log(z) * 9)) % 2
        k = .34 + .3 * math.sin(i / 88 + 1) + .14 * math.sin(i / 31 + j / 9) - (j - 198) / 150
        a, b = (('343c5c', '4e5a80') if g else ('2e3554', '465274')); L.p[i, j] = H(b if k * 16 > B4[j % 4][i % 4] + .5 else a)
t(0, 198, W, 1, '141828'); t(0, 199, W, 1, '232a44')
for i in range(W):      # a falak fénye a kövön
    c = L.p[i, 172]
    if c[0] > 130 or c[2] > 170:
        for j in range(201, 246):
            if (j * 3 + i // 4 * 7) % 11 < 5 - (j - 200) // 11: q = L.p[i, j]; k = .4 - (j - 200) / 140; L.p[i, j] = tuple(int(q[z] + (c[z] - q[z]) * k) for z in range(3)) + (255,)
for x in (704, 738, 772): t(x, 198, 14, 4, 'c23446'); t(x, 198, 14, 1, 'e87068'); t(x + 6, 202, 2, 11, '8a96ae'); t(x + 2, 212, 10, 2, '5a6684')
t(101, 198, 4, 13, '6e4e38'); t(165, 198, 4, 13, '6e4e38'); t(101, 210, 4, 1, '3a2828'); t(165, 210, 4, 1, '3a2828')
t(126, 196, 18, 3, '3a4a78'); t(126, 196, 18, 1, '6a7cb0'); t(134, 199, 2, 13, '8a96ae'); t(129, 211, 12, 2, '5a6684')
t(226, 218, 82, 4, 'a87a50'); t(226, 218, 82, 1, 'd4b07c'); t(226, 222, 82, 1, '5c4030'); [t(x, 223, 3, 12, '3a4466') for x in (232, 299)]; d(224, 236, 86, 3, None, '161a2c', lambda i, j: .5)      # pad
# medence a híd alatt: kövek, sötét víz
def viz(i, j): return ((i - 498) / 92) ** 2 + ((j - 238) / 25) ** 2
for j in range(210, 266):
    for i in range(400, 596):
        v = viz(i, j) + .05 * math.sin(i / 5) + .04 * math.sin(i / 11 + j)
        if v < 1: L.p[i, j] = H('163c4c' if v < .5 else '1e4e5c' if (i + j) % 2 or v < .75 else '2a6470')
        elif v < 1.22: L.p[i, j] = H('8a92a8' if (i // 9 + j // 6) % 3 == 0 else '666e8a' if (i // 9 + j // 6) % 3 == 1 else '4c5472')
for _ in range(34): i, j = r.randrange(420, 576), r.randrange(220, 260); viz(i, j) < .8 and t(i, j, r.randrange(4, 12), 1, r.choice(['2a6470', '3c7e88', 'b8683e']))
for x, y in ((432, 246), (556, 248), (470, 257)): ell(x, y, 6, 2, '3e7a5a'); ell(x - 1, y - 1, 4, 1, '5a9a6c'); t(x + 1, y - 3, 3, 2, 'f0a8c0')
# híd: hátsó korlát és járófelület itt, az első korlát külön rétegen
yd = lambda x: 236 - 22 * math.sin(math.pi * max(0, min(1, (x - 404) / 188)))
def korlat(P, dy, sz, f, a):
    for i in range(402, 595):
        y = round(yd(i)) + dy; P.t(i, y - 17, 1, 3, sz); P.t(i, y - 17, 1, 1, f); P.t(i, y - 9, 1, 2, a)
    for k in range(8): x = 402 + k * 27; y = round(yd(x + 1)) + dy; P.t(x, y - 20, 4, 21, sz); P.t(x, y - 20, 1, 21, f); P.t(x - 1, y - 23, 6, 3, 'd8a040'); P.t(x, y - 24, 4, 1, 'f4d078')
korlat(L, -8, '8a2430', 'b84048', '6a1a28')
for i in range(402, 595): y = round(yd(i)); t(i, y - 8, 1, 14, '8a4a38' if i % 9 else '5a2c28'); t(i, y - 8, 1, 1, '6a1a28'); t(i, y + 5, 1, 1, 'c0785a'); t(i, y + 6, 1, 6, '7a1e2c'); t(i, y + 6, 1, 1, 'c23446'); t(i, y + 12, 1, 3, '0f2a38') if 416 < i < 582 else 0
L.im.convert('RGB').save('art/berlin/atrium.png')
# --- előtér: a híd első korlátja, műpálmák, cserép ---
E = Lap(W, 270); korlat(E, 6, 'b82c3a', 'e06058', '8a2430')
def palma(x, y, m, sz):
    E.t(x - 9, y - 15, 19, 15, 'c8ccd4'); E.t(x - 9, y - 15, 5, 15, 'eef0f4'); E.t(x + 5, y - 15, 5, 15, '8e96a8'); E.t(x - 10, y - 16, 21, 2, 'dfe3ea'); E.t(x - 8, y - 17, 17, 1, '4c3a34')
    for k in range(m): E.t(x - 2 + (k // 6) % 2, y - 17 - k, 4, 1, '7a5a40' if k % 5 else '5a4030')
    for a, h, c in ((-1.0, 24, 0), (-.55, 30, 1), (-.15, 26, 2), (.3, 30, 1), (.8, 25, 0), (1.15, 19, 0), (-1.35, 17, 0)):
        for k in range(h):
            u = k / h; q = x + math.sin(a) * k * 1.1; w = y - 17 - m - math.cos(a) * k * .8 + u * u * 15; g = int(5 * (1 - u) + 1)
            E.t(q, w, 2, 1, sz[c]); (E.t(q - (1 if a < 0 else 0), w, 1, g + 1, sz[c]), E.t(q, w, 1, 1, sz[2])) if k % 2 else 0
palma(341, 214, 26, ('2c5a4a', '3e7a58', '6ca878')); palma(664, 216, 20, ('2c5a4a', '3e7a58', '6ca878')); palma(1020, 214, 24, ('2c5a4a', '3e7a58', '6ca878'))
E.im.save('art/berlin/atrium_elol.png')
# --- lampionok: 0 ég, 1 kialudt ---
P = Lap(56, 34)
for f in range(2):
    x = f * 28; c = ('8a1c2a', 'c83440', 'f0683e', 'fcc060') if f == 0 else ('4a1c2c', '6e2a38', '8a3a40', '9c5048')
    P.t(x + 13, 0, 2, 4, '4a2a30'); P.t(x + 9, 4, 10, 2, 'd8a040'); P.ell(x + 13.5, 14, 12, 9, c[0]); P.ell(x + 13.5, 14, 10, 8, c[1]); P.ell(x + 13, 14, 7, 7, c[2]); P.ell(x + 13, 14, 3, 5, c[3])
    for q in (4, 9, 18, 23): P.t(x + q, 8 if q in (9, 18) else 10, 1, 13 if q in (9, 18) else 9, c[0])
    P.t(x + 9, 23, 10, 2, 'd8a040'); P.t(x + 13, 25, 2, 3, 'c83440'); [P.t(x + 11 + q * 2, 28, 1, 5, 'e06058') for q in range(3)]
P.im.save('art/berlin/lampion.png')
# --- utca: hóesés, a hotel oldala, szemben a torony ---
W2 = 640; U = Lap(W2, 270, H('2a3050')); t, d, ell, ir = U.t, U.d, U.ell, U.ir
d(0, 0, W2, 190, '323a60', '6c6a94', lambda i, j: (j - 20) / 150)
d(0, 110, W2, 80, None, 'c08a9c', lambda i, j: (j - 118) / 110 - abs(i - 380) / 700)
for _ in range(46): L2 = r.randrange(-40, W2), r.randrange(0, 118); U.folt(L2[0], L2[1], r.randrange(70, 190), r.randrange(5, 13), ['3a4268', '444c74', '545a84', '646690'][min(3, L2[1] // 32)], 9)
# távoli háztömbök, két rétegben
for lp, (c, f, y0) in enumerate((('5c608a', '8a8ab0', 158), ('444a72', 'e8b878', 170))):
    x = 150
    while x < W2:
        w = r.randrange(26, 58); hh = r.randrange(8, 40 - lp * 8); t(x, y0 - hh, w, 60 + hh, c); t(x, y0 - hh, w, 1, '7e82aa' if lp == 0 else '6a70a0')
        for q in range(x + 4, x + w - 4, 6):
            for y in range(y0 - hh + 5, 194, 7): r.random() < (.2 if lp else .28) and t(q, y, 2, 3, f)
        x += w + r.randrange(0, 7)
# a torony: karcsú szár, gömb, antenna, a csúcsa a felhőben
cx = 392
for y in range(60, 196): w = 5 + (y - 60) * .055 + max(0, y - 168) * .35; t(cx - w / 2, y, w, 1, '8e92b4'); t(cx - w / 2, y, w * .35, 1, 'b8bcd4'); t(cx + w * .22, y, w * .3, 1, '666c94')
ell(cx, 62, 14, 13, '5a6088'); ell(cx - 1, 61, 12, 11, '9298ba'); ell(cx - 4, 57, 6, 5, 'c8cce0'); [t(cx - 13 + q * 3, 63 + (q % 2), 2, 2, 'f8d890') for q in range(9)]; t(cx - 14, 67, 28, 1, '444a72')
for y in range(4, 50): w = 5 if y > 40 else 3 if y > 24 else 2; t(cx - w // 2, y, w, 1, 'd4d8e6' if (y // 6) % 2 else 'b84a54')
for x, y, w, h, c in ((330, 0, 130, 9, '4a5280'), (352, 7, 96, 8, '545c8a'), (300, 14, 88, 5, '444c74'), (396, 20, 84, 5, '4a5280')): U.folt(x, y, w, h, c, 9)
# a hotel sarka balra, a forgóajtó melege
U.poly([(0, 0), (150, 0), (150, 200), (0, 200)], '262c48'); d(0, 0, 150, 200, None, '343c5e', lambda i, j: .35 + i / 400)
for y in range(8, 118, 22):
    for k, x in enumerate(range(8, 146, 28)): e = r.random(); t(x - 1, y - 1, 20, 14, '1a1e34'); t(x, y, 18, 12, 'f0b86c' if e < .3 else '46507a'); t(x, y, 5 + k % 4, 12, 'b87a58' if e < .3 else '363e62'); t(x - 2, y + 13, 22, 2, 'dce4f0'); t(x + r.randrange(8), y + 12, 9, 1, 'dce4f0')
t(148, 0, 3, 200, '5c6690'); t(0, 122, 156, 12, '1a1e34'); t(0, 120, 156, 3, 'e4eaf4'); ir('HOTEL KOSMOPOL', 16, 125, 'f8d490', 1); t(74, 125, 1, 5, 'f8d490') if 0 else 0
d(40, 136, 74, 62, 'e09a54', 'fcd890', lambda i, j: 1 - (j - 136) / 90 - abs(i - 77) / 110); [t(x, 134, 3, 64, '1a1e34') for x in (38, 76, 113)]; t(38, 134, 78, 3, '1a1e34')
t(6, 142, 24, 44, '1a1e34'); t(8, 144, 20, 40, 'c8b8a0'); t(11, 148, 14, 14, '9c3038'); [t(11, 166 + k * 4, 14 - k % 2 * 4, 1, '4a3a44') for k in range(4)]
# csupasz fák, lámpa, megálló
def fa(x, y, h, c):
    def ag(x, y, a, h, v):
        if h < 3: return
        for k in range(int(h)): t(x + math.sin(a) * k, y - math.cos(a) * k, v, 1, c); (v > 1 or k % 3 == 0) and t(x + math.sin(a) * k, y - math.cos(a) * k - 1, 1, 1, 'dce4f0') if abs(a) > .5 else 0
        X, Y = x + math.sin(a) * h, y - math.cos(a) * h
        for s in (-1, 1): ag(X, Y, a + s * r.uniform(.3, .62), h * r.uniform(.6, .74), max(1, v - 1))
    ag(x, y, r.uniform(-.06, .06), h, 4)
fa(232, 204, 27, '2a2c4a'); fa(292, 200, 20, '363a5e'); fa(470, 200, 20, '363a5e')
# útszéli hó, járda, úttest
t(0, 192, W2, 6, '8c96ba'); [t(x, 190 - x % 5 % 3, 14, 4, 'c4cee2') for x in range(150, W2, 13)]
d(0, 198, W2, 72, 'b0bcd6', 'c6d0e4', lambda i, j: .5 + .25 * math.sin(i / 41 + j / 7) - (j - 198) / 160)
for _ in range(30): U.folt(r.randrange(-20, W2), r.randrange(202, 262), r.randrange(30, 90), r.randrange(2, 5), r.choice(['bcc8de', 'e4ecf4', '98a6c6']), 8)
d(30, 199, 110, 50, None, 'f8d8a0', lambda i, j: .75 - (j - 199) / 60 - abs(i - 78 - (j - 199) * .3) / 70)
for i, (x, y) in enumerate([(100 + k * 15, 238 + (k % 2) * 4 + (k * 7) % 3) for k in range(34)]): t(x, y, 5, 1, '7e8cb0'); t(x + 1, y + 1, 4, 1, '94a2c4')      # taposott ösvény a metróhoz
# metró: kék tábla, lejárat melege
t(560, 100, 3, 104, '1c2038'); t(546, 82, 30, 28, '16203c'); t(547, 83, 28, 26, '2456b0'); t(547, 83, 28, 1, '5c8ce0'); ir('U', 555, 86, 'f4f8ff', 4); t(545, 79, 32, 4, 'e8eef6')
t(588, 176, 52, 30, '1c2038'); d(592, 180, 48, 26, '7a5a4c', 'f0c078', lambda i, j: (j - 178) / 30); [t(592 + k * 4, 186 + k * 4, 60, 1, '4a3a44') for k in range(5)]; t(586, 172, 54, 4, '3a4466'); t(586, 169, 54, 4, 'e8eef6'); t(586, 172, 3, 34, '5c6690')
for x in (186, 508): t(x, 118, 3, 84, '1c2038'); t(x - 5, 112, 13, 8, '1c2038'); t(x - 3, 114, 9, 5, 'fce8b0'); t(x - 6, 109, 15, 3, 'e8eef6')
U.im.convert('RGB').save('art/berlin/utca.png')

# --- a vendéggép képernyője közelről; a lap tartalmát a jelenet írja rá ---
M = Lap(330, 226); M.t(0, 0, 330, 214, '161a2c'); M.t(2, 2, 326, 210, 'b8bcb4'); M.t(2, 2, 326, 3, 'e4e6dc'); M.t(2, 2, 3, 210, 'd4d6cc'); M.t(323, 5, 5, 207, '8a8e8c'); M.t(2, 207, 326, 5, '8a8e8c')
M.t(14, 13, 302, 182, '161a2c'); M.t(15, 14, 300, 180, 'e8ecf0'); M.t(15, 14, 300, 14, 'c4ccd8'); M.t(15, 28, 300, 1, '7e8aa4'); M.t(20, 17, 9, 8, 'f0f2f4'); M.t(32, 17, 9, 8, 'f0f2f4'); M.t(46, 17, 262, 8, 'ffffff'); M.t(22, 20, 5, 1, '4a5678'); M.t(22, 19, 1, 3, '4a5678'); M.t(34, 20, 5, 1, 'a0a8b8'); M.t(38, 19, 1, 3, 'a0a8b8')
M.t(296, 200, 8, 3, '5ac07a'); M.t(24, 199, 40, 5, '8a8e8c'); M.t(138, 214, 54, 6, '6a6e70'); M.t(108, 220, 114, 6, '9a9e9c'); M.t(108, 220, 114, 1, 'd4d6cc')
M.im.save('art/berlin/monitor.png')
