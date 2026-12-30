"""A kutyasétáltatás útja és Argosz (scripts/robogo.gd) -> art/robogo/ut.png, argosz.png. Futtatás a game/ mappából: python3 tools/setaut.py (a hazaut.py után)
A ház utcája folytatódik: kockaház, parasztház gólyafészekkel, a falu széle, megálló, kőkereszt, szalmabálák (Virág, 2026-12-30: „legyen nagyobb a besétálható táv”)."""
import math, random
from PIL import Image
sz = open('tools/hazaut.py').read(); exec(sz[:sz.index('# --- ég: ugyanazok')]); r = random.Random(77)
W = 2620; L = Lap(W, 270); t = L.t; jegenye, lomb = eszkoz(L); FALU = 1900      # eddig tart a járda
K = ''.join(sz[sz.index(a):sz.index(b)] for a, b in (('def akac(', 'for x in range(1130, 1610'), ('def megallo(', 'megallo(1200)'))); exec(K)
u = Image.open('art/hazaut/kozel_0.png').convert('RGBA')
kerfa = lambda a, b: [(t(x, 164 + (x * 7 % 5 == 0), 5, 35, '8a6242'), t(x, 164 + (x * 7 % 5 == 0), 2, 35, 'b08658'), t(x + 1, 162 + (x * 7 % 5 == 0), 3, 2, 'b08658'), t(x + 4, 166, 1, 33, '6a4630')) for x in range(a, b, 8)]
def lec(a, b): t(a, 172, b - a, 3, '5a3e2c'); t(a, 188, b - a, 3, '5a3e2c')
# fű mindenhol a házak alatt, aztán mező
for i in range(870, W): y = 180 + 9 * max(0, min(1, (i - 1560) / 500)) + math.sin(i / 29) + math.sin(i / 9); t(i, y, 1, 224 - y, '6a7a44' if i < 1700 else '7a8a4c'); 1640 < i < 1700 and [t(i, j, 1, 1, '7a8a4c') for j in range(round(y), 224) if i > 1676 + 14 * math.sin(j / 4)]
for _ in range(1100): x = r.randrange(872, W); t(x, r.randrange(184, 222), r.randrange(3, 8), 1, r.choice(['8a9650', '54663c', 'a8a858']))
def ablak(x, y, w, h, virag=False):
    t(x - 3, y - 3, w + 6, h + 6, 'e8d8b8'); t(x - 3, y + h + 2, w + 6, 2, '9a7e66'); t(x, y, w, h, '3c4a5c'); t(x, y, w, h * .4, '7c98a8'); t(x + 2, y + 2, w * .3, h * .5, 'a8bcc0')
    t(x + w // 2 - 1, y, 2, h, '6a4630'); t(x, y + h // 3, w, 2, '6a4630')
    if virag:
        t(x - 4, y + h + 2, w + 8, 5, '7a4a34')
        for k in range(16): t(x - 4 + r.randrange(w + 6), y + h - 3 + r.randrange(5), 3, 2, r.choice(['c23446', 'dc5660', '5a7a4a', '46643e']))
arnyek = lambda x, j, y0, sz: x + sz - (j - y0) * .42
for a in range(850, 1650): k = (a - 850) / 800; [t(a, 66 + 18 * k + 46 * k * (1 - k) * 1.4 + q * 4, 1, 1, '5a4a48') for q in range(2)]
# --- kockaház: sátortető, két ablak, csempeszegély ---
for x, h in ((904, 88), (926, 76)): jegenye(x, 186, h, ('3e5a40', '587a4c', '8ca45c'))
X = 990; t(X, 92, 172, 94, 'a8866e')
for j in range(92, 186): q = arnyek(X, j, 92, 74); t(q, j, X + 172 - q, 1, 'dcb27a' if j > 95 else 'b08c66')
for j in range(46): a = 6 + (45 - j) * 1.1; t(X - 16 + a, 47 + j, 204 - 2 * a, 1, '9a4a38' if j % 6 < 4 else '743228'); j % 6 == 1 and [t(X - 16 + a + k * 7 + (j // 6 % 2) * 3, 47 + j, 4, 1, r.choice(['b05a44', 'a85240'])) for k in range(int((200 - 2 * a) / 7))]
t(X - 12, 92, 196, 3, '5c4030'); t(X + 60, 34, 14, 26, 'a8705a'); t(X + 60, 34, 5, 26, '84543e'); t(X + 58, 32, 18, 3, '6a4a40')
t(X, 164, 172, 22, '8e7464'); t(X, 164, 172, 1, 'b09480'); [t(X + k * 11 + (j % 2) * 5, 167 + j * 5, 9, 3, r.choice(['9a8070', '846a5c', 'a48a78'])) for k in range(15) for j in range(4)]
ablak(X + 22, 112, 42, 36, True); ablak(X + 108, 112, 42, 36, True)
lomb(X + 196, 156, 28, 30, ('33482e', '476038', '667c42', '9aa050'), 420)      # bodza a két ház közt
# --- hosszú parasztház tornáccal, az oromfala az utcára néz ---
X = 1300; t(X, 104, 96, 82, 'a49c98')
for j in range(104, 186): q = arnyek(X, j, 104, 40); t(q, j, X + 96 - q, 1, 'e6dcc4')
for j in range(36): t(X + 60, 68 + j, 54, 1, '7a4638' if j % 6 < 4 else '5c3028')      # a tető az oromfal mögött folytatódik
for j in range(48): w = j * 1.12; t(X + 48 - w, 57 + j, 2 * w, 1, 'd8ccb0' if j > 8 else 'c0b296'); t(X + 48 - w - 5, 57 + j, 7, 1, '6e4a3c'); t(X + 48 + w - 2, 57 + j, 7, 1, '8a5a48')
t(X + 42, 80, 11, 12, '4a3a34'); t(X, 170, 96, 16, '6a7c94'); t(X, 170, 96, 1, '8c9cb0'); ablak(X + 14, 122, 26, 32, True); ablak(X + 56, 122, 26, 32, True)
for j in range(36): t(X + 96 + j * .4, 68 + j, 150 - j * .1, 1, '7a4638' if j % 6 < 4 else '5c3028')      # a ház hosszan hátrafut, a tető oldalról
t(X + 96, 104, 156, 82, '8a8284'); [t(X + 100 + k * 30, 104, 6, 82, 'd8ccb4') for k in range(6)]; t(X + 96, 104, 156, 4, '5a4036'); t(X + 96, 172, 156, 14, '9a9088')
for k in range(5):      # muskátli függőcserépben a tornácon
    a = X + 118 + k * 30; t(a, 108, 1, 10, '5a4036'); t(a + 6, 108, 1, 10, '5a4036'); t(a - 1, 118, 9, 5, '8a4a34'); t(a, 123, 7, 1, '6a3428'); [t(a - 3 + r.randrange(12), 114 + r.randrange(7), 2, 2, r.choice(['c23446', 'dc5660', '5a7a4a', '46643e'])) for _ in range(18)]
# --- gólyafészek villanyoszlopon; a gólyák a jelenetben ---
t(1650, 74, 5, 134, '8a8c8c'); t(1650, 74, 2, 134, 'b4b6b0'); t(1632, 72, 41, 3, '6a5a4a')
for j in range(10): [t(1652 + r.gauss(0, 1) - (20 - abs(j - 5)) + k * 5 + r.randrange(-2, 3), 63 + j, r.randrange(4, 9), 1, r.choice(['5a4636', '7a5e44', '94785a', '463428'])) for k in range(8)]
akac(1742, 200, 118); akac(1812, 198, 96); lomb(1590, 188, 30, 14, ('46643e', '5a7a4a', '8c9c50', 'a8a858'), 180); lomb(1770, 192, 34, 11, ('46643e', '5a7a4a', '8c9c50', 'a8a858'), 180)
# kerítések
for a, b in ((888, 976), (990, 1186), (1238, 1300), (1396, 1560)): lec(a, b); kerfa(a, b)
t(1186, 162, 52, 37, '6a7c5c'); t(1186, 162, 52, 2, '8c9c70'); [t(1186 + k * 9, 164, 1, 35, '53644a') for k in range(6)]      # zöldre festett vaskapu
for x in (1182, 1236): t(x, 156, 8, 43, '94887a'); t(x, 156, 3, 43, 'b8a890'); t(x - 1, 153, 10, 4, 'b0785a')
t(1100, 180, 50, 4, '9a6e4a'); t(1100, 180, 50, 1, 'b88a5c'); [t(x, 184, 4, 15, '6a4630') for x in (1104, 1142)]      # pad a kerítés előtt
# --- járda, fűsáv, út; a járda a falu végén kitaposott ösvényben fogy el ---
def v(i, j): return FALU + 14 * math.sin(j / 3.1) + 9 * math.sin(j / 1.7)
for j in range(198, 224):
    for i in range(868, W):
        if j < 217:
            if i < v(i, j): c = '6e6068' if j in (198, 215, 216) else '8e7c80' if (i % 26 == 9 and j < 216) or j < 203 + (i // 8 % 3) else 'c8b08e'
            elif 204 + 1.5 * math.sin(i / 23) < j < 215 + 1.5 * math.sin(i / 17): c = 'b49c74' if (i // 7 + j) % 9 else '9a8462'
            else: continue
            t(i, j, 1, 1, c)
ar = lambda i, j: any(a - (j - 198) * .9 < i < b - (j - 198) * .9 for a, b in ((900, 1150), (1290, 1392), (1420, 1548), (1716, 1850), (2040, 2130), (2436, 2500)))
sot = {H(a): H(b) for a, b in (('c8b08e', '8e7c80'), ('b49c74', '7c6e68'), ('9a8462', '6a5e5c'), ('7a8a4c', '54663c'), ('6a7a44', '4c5e44'), ('8a9650', '5a7048'), ('a8a858', '66764a'))}
t(868, 224, W, 46, '8c7e7c'); t(868, 224, W, 1, '4e4854')
for i in range(868, W):
    for j in range(198, 270):
        if ar(i, j + 3 * math.sin(i / 5)):
            if j < 224: L.p[i, j] = sot.get(L.p[i, j], L.p[i, j])
            elif j < 246 + 5 * math.sin(i / 19) + 3 * math.sin(i / 7): L.p[i, j] = H('625c6c')
for _ in range(46): L.folt(r.randrange(880, W), r.randrange(250, 266), r.randrange(24, 80), r.randrange(2, 4), r.choice(['86807e', '827674']), 6)
for x in (980, 1560, 2210): L.folt(x, 240, 70, 14, '6c6468', 5)
def katyu(cx, cy):
    for rx, ry, c in ((25, 9, '4c4852'), (22, 7, '5e4a40'), (18, 5, '3e3a48'), (16, 4, '82b0ce')):
        for j in range(-ry, ry + 1): w = rx * math.sqrt(max(0, 1 - (j / (ry + .5)) ** 2)) + r.uniform(-1.5, 1.5); t(cx - w, cy + j, 2 * w, 1, c)
    t(cx - 6, cy - 2, 12, 1, 'e6dcc0'); t(cx + 2, cy + 1, 7, 1, 'c4b8b0'); [t(cx + q, cy + s, 3, 2, '86807e') for q, s in ((-30, 3), (28, -4), (24, 7), (-22, -8))]
katyu(1330, 243)
# --- a falu széle ---
megallo(2060); kereszt(2210)
for x, w in ((2380, 34), (2412, 36), (2396, 30)):
    y0 = 180 if x != 2396 else 158
    for j in range(28): k = w / 2 * math.sqrt(max(0, 1 - ((j - 13) / 15) ** 2)); t(x - k, y0 + j, 2 * k, 1, 'c8a858'); t(x - k, y0 + j, k * .8, 1, 'a08648'); j % 5 == 2 and t(x - k * .3, y0 + j, k, 1, 'e4cc80'); t(x - 2 + math.sin(j) * 2, y0 + j, 1, 1, '8a7038')
akac(2520, 204, 128)
for _ in range(90): x = r.randrange(1930, W); y = r.randrange(188, 203); t(x, y, 1, 4, '5a7a4a'); t(x - 1, y - 2, 3, 2, r.choice(['dc4a44', 'dc4a44', 'e8d870', '8a7ec4']))      # pipacs, búzavirág
for x in range(1940, W, 97): lomb(x, 196, 12, 5, ('5a7038', '7a8c48', 'a8a858', 'c8c070'), 40)
L.im.paste((0, 0, 0, 0), (0, 0, 866, 270)); b = u.crop((0, 0, 866, 270)); L.im.paste(b, (0, 0)); 
for i in range(502, 576):
    for j in range(230, 258): L.p[i, j] = H('625c6c' if 404 - (j - 198) * .9 + 5 * math.sin(j / 3) < i < 588 - (j - 198) * .9 and j < 246 + 5 * math.sin(i / 19) + 3 * math.sin(i / 7) else '8c7e7c')
0; L.folt(500, 233, 74, 18, '6c6468', 5)      # a régi kátyú helyén folt van
# a varrat: a régi kép járdája és kertje fut tovább
for y in range(198, 270):
    for i in range(858, 874): L.p[i, y] = L.p[856 if i < 866 else 875, y] if y < 224 else L.p[856, y] if i < 866 + 4 * math.sin(y) else L.p[876, y]
L.im.save('art/robogo/ut.png', optimize=True)

# --- Argosz: skótjuhász, 52x36, jobbra néz. 0-7 üget, 8-9 áll, 10-11 szimatol, 12 ül, 13-18 vágtázik ---
NYE = '46302a'; BUN, SOT, VIL, FEH, FAR, OR = 'b4682e', '84451f', 'd68e48', 'f4ead8', 'cbb9b0', '2a1c20'
def kutya(lab, fej=(0, 0), dol=0.0, farok=0.0, ny=0, ul=False, lev=0):
    q = Lap(52, 36); t = q.t; G = 33 - lev      # G: a talaj
    def szar(x0, y0, a, b, h1, h2, c1, c2):      # comb és szár, két szög; a mancs vízszintes
        x1, y1 = x0 + math.sin(a) * h1, y0 + math.cos(a) * h1; x2, y2 = x1 + math.sin(b) * h2, y1 + math.cos(b) * h2
        q.vonal(x0 - 1, y0, x1, y1, c1, 3); q.vonal(x1, y1, x2, y2, c2, 2); t(x2, y2, 3, 2, c2)
    by = G - 19 + ny; bx = 10      # a hát vonala; a mar és a far
    if ul:
        q.poly([(10, G - 3), (11, G - 10), (17, G - 18), (25, G - 22), (29, G - 14), (27, G - 4), (18, G)], BUN); q.poly([(10, G - 3), (11, G - 9), (15, G - 13), (21, G - 9), (21, G - 1), (12, G)], SOT); q.poly([(11, G - 9), (16, G - 17), (22, G - 21), (23, G - 15), (16, G - 9)], NYE); q.poly([(12, G - 4), (14, G - 10), (19, G - 8), (19, G - 2)], BUN)
        for x in (24, 27): t(x, G - 12, 3, 13, FAR if x == 24 else FEH); t(x, G, 5, 2, FAR if x == 24 else FEH)
        t(15, G, 8, 2, FEH); [t(3 + k, G - 2 + (k > 6), 1, 3, FEH if k < 3 else SOT) for k in range(9)]; hx, hy = 28, G - 26
        q.poly([(21, G - 23), (30, G - 24), (32, G - 15), (28, G - 9), (22, G - 13)], FEH); q.poly([(21, G - 23), (25, G - 23), (24, G - 13), (21, G - 14)], FAR)
    else:
        for (a, b), x, y in ((lab[1], 13, by + 9), (lab[3], 28, by + 10)): szar(x + 1, y, a, b, 6, 7, SOT, FAR)      # a túlsó lábak
        for k in range(13):      # lompos farok, fehér véggel
            u = k / 12; x = 11 - k * .85; y = by + 3 + u * 8 + math.sin(farok + u * 2) * 1.6 - farok * u * 3; t(x - 1, y - 1, 2, 2 + 3.4 * math.sin(min(1, u * 1.1 + .15) * math.pi), FEH if k > 9 else SOT if k % 3 == 0 else BUN)
        q.poly([(9, by + 5), (12, by + 1), (20, by), (30, by - 1), (34, by + 4), (32, by + 12), (25, by + 13), (18, by + 11), (11, by + 12)], BUN)
        q.poly([(10, by + 8), (18, by + 8), (26, by + 9), (26, by + 13), (18, by + 11), (11, by + 12)], SOT); q.poly([(10, by + 4), (12, by + 1), (20, by), (29, by - 1), (29, by + 3), (25, by + 6), (20, by + 5), (15, by + 7), (11, by + 6)], NYE); t(14, by + 1, 11, 1, '6e4a38')
        for k in range(8): t(18 + k * 1.4, by + 11 + k % 3, 2, 3, FAR if k % 2 else SOT)      # a has hosszú szőre
        for (a, b), x, y in ((lab[0], 13, by + 8), (lab[2], 29, by + 9)): szar(x, y, a, b, 6, 7, BUN, FEH)
        q.ell(13, by + 7, 4, 4, BUN)
        gx = 27 + fej[0] * .3; q.poly([(25, by - 2), (31, by - 5 + fej[1] * .4), (36, by - 1 + fej[1] * .5), (35, by + 8), (31, by + 14), (26, by + 9)], FEH); fej[1] > 6 and q.poly([(25, by - 2), (31, by - 1), (36, by + 5), (30, by + 6)], BUN)      # gallér: sűrű fehér sörény
        q.poly([(25, by - 2), (29, by - 4 + fej[1] * .3), (29, by + 6), (26, by + 9)], BUN); [t(29 + k, by + 9 + k % 2 * 2, 1, 4, FAR) for k in range(0, 6, 2)]; hx, hy = 32 + fej[0], by - 9 + fej[1]
    # fej: hosszú, lapos orr-hát, félig lekonyuló fül; dol: lefelé néz
    d = lambda k: dol * k
    if not ul or True: q.poly([(hx - 3, hy + 4), (hx + 4, hy + 2), (hx + 5, hy + 9), (hx - 2, hy + 12)], BUN if not ul else FEH)
    for k in range(15):
        h = 7 if k < 6 else 5 if k < 8 else 4 if k < 12 else 3; y = hy + (1 if k < 6 else 2.6 + (k - 6) * .12) + d(k)
        t(hx + k, y, 1, h, BUN); t(hx + k, y, 1, 1, VIL); k > 5 and t(hx + k, y + 2, 1, h - 2, FEH); k < 6 and t(hx + k, y + h - 1, 1, 1, SOT)
    t(hx + 14, hy + 3.4 + d(14), 2, 2, OR); t(hx + 9, hy + 6.2 + d(10), 4, 1, SOT); t(hx + 6, hy + 3 + d(5), 1, 2, OR); t(hx + 5, hy + 2 + d(5), 2, 1, SOT)
    q.poly([(hx - 1, hy + 2), (hx, hy - 1.6), (hx + 3, hy - 1.6), (hx + 4, hy + 2)], SOT); t(hx + 2, hy - 2, 3, 2, BUN); t(hx + 1, hy, 1, 2, FAR)      # fül, a hegye előrehajlik
    return q.im
A = []
for k in range(8):      # ügetés: az átlós lábak együtt
    f = k / 8 * 2 * math.pi; s = lambda e: (.55 * math.sin(f + e), .55 * math.sin(f + e) - .62 * max(0, math.cos(f + e)))
    A.append(kutya([s(0), s(math.pi), s(math.pi), s(0)], (0, round(.6 * math.sin(2 * f))), 0, .25 * math.sin(f), 0 if k % 4 else -1 + 1))
all_ = [(-.12, .12), (.1, .2), (.04, 0), (-.08, .02)]
A += [kutya(all_, (0, 0), 0, .1), kutya(all_, (0, 1), 0, .5), kutya(all_, (2, 11), .32, .3), kutya(all_, (3, 12), .32, .7), kutya(None, ul=True)]
for k in range(6):      # vágta: összehúzódik, kinyúlik
    f = k / 6 * 2 * math.pi; n = math.sin(f); A.append(kutya([(-1.0 * n, -.9 * n - .5 * (n < 0)), (-.8 * n + .2, -.8 * n), (1.0 * n, 1.1 * n - .6 * (n < 0)), (.8 * n + .2, 1.0 * n)], (1, round(-n)), 0, -.8 + .3 * n, 0, lev=round(1.6 * abs(n))))
o = Image.new('RGBA', (52 * len(A), 36)); [o.paste(a, (i * 52, 0)) for i, a in enumerate(A)]; o.save('art/robogo/argosz.png')
# nappali ég, ugyanaz, mint az utcán: állva marad, amíg a táj megy
m = src; exec(m[m.index('W = 880; L = Lap('):m.index('# --- messze')]); L.im.crop((0, 0, 700, 200)).convert('RGB').save('art/robogo/eg.png', optimize=True)
