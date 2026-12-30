"""A sétálóutca (scripts/setalo.gd) -> art/setalo/. Futtatás a game/ mappából: python3 tools/setalo.py (a robogo.py után)
Nem valódi térkép, hanem core memory (Virág, 2026-12-30): tér két toronnyal, boltíves átjáró, bolti utca, Seagarden ÁRUHÁZ. Nappali színekkel készül, az estét a jelenet teszi rá.
utca.png: az alap. feny.png: ami este világít (nem sötétedik). kopas.png: az áruház mostani állapota, boltíváranként kerül elő. elol.png: ami Bluem előtt van. templom.png: messze, lassan megy. betuk.png: a cégér betűi."""
import math, random, os, re
from PIL import Image
sz = open('tools/hazaut.py').read(); exec(sz[:sz.index('# --- ég: ugyanazok')]); r = random.Random(57); os.makedirs('art/setalo', exist_ok=True)
cg = open('tools/cegres.py').read(); exec(cg[cg.index("EK = {"):cg.index('def sor(')])
W = 2620; F = 198      # F: a falak alja
A, FE, KO, EL = (Lap(W, 270) for _ in range(4)); t = A.t; f = FE.t; k_ = KO.t; e = EL.t; jegenye, lomb = eszkoz(A)
# --- betűk ---
PB = {}
for m in re.finditer(r'\t"(\\?.)": \[(\d+), "([^"]*)"\]', open('scripts/panelbetu.gd').read()): PB[m[1][-1]] = (int(m[2]), m[3].split('/'))
ALAP = dict(zip('ÁÉÍÓÚÖÜŐŰ', 'AEIOUOUOU'))
def pb(T, s, x, y, c):      # a dialóguspanel betűje; ékezet a nagybetű fölött
    for ch in s:
        if ch == ' ': x += 5; continue
        y0, rows = PB[ALAP.get(ch, ch)]
        for j, row in enumerate(rows):
            for i, b in enumerate(row): b == '#' and T(x + i, y + y0 + j, 1, 1, c)
        if ch in 'ÁÉÍÓÚ': q = len(rows[0]) // 2; T(q + x, y - 3, 2, 1, c); T(q + x - 1, y - 2, 2, 1, c)
        if ch in 'ÖÜ': T(x + 1, y - 3, 2, 2, c); T(x + len(rows[0]) - 3, y - 3, 2, 2, c)
        x += len(rows[0]) + 1
    return x
def tomb(T, s, x, y, w, h, sv, b, koz, c, dol=0):      # vastag nagybetű; dol: hány soronként dől egyet
    for ch in s:
        if ch == ' ': x += w // 2; continue
        ww = sv if ch in 'IÍ' else w; q = betu({'Í': 'I', 'Ú': 'U', 'Ö': 'O', 'Ü': 'U', 'Ő': 'O', 'Ű': 'U'}.get(ch, ch), ww, h, sv, b)
        if ch == 'C': q = {(i, j) for i, j in q if not (i >= ww - sv and h - b - 2 <= j < h - b)}      # nyitott C, különben G-nek látszik
        for i, j in q: T(x + i + ((h - 1 - j) // dol if dol else 0), y + j, 1, 1, c)
        if ch in 'ÁÉÍÓÚ': [T(x + ww // 2 + 1 - j + (h // dol if dol else 0), y - 4 + j, sv, 1, c) for j in range(3)]
        if ch in 'ÖÜ': T(x + 1, y - 4, sv, sv, c); T(x + ww - 1 - sv, y - 4, sv, sv, c)
        if ch in 'ŐŰ': [T(x + q + 1 - j // 2 + (h // dol if dol else 0), y - 4 + j, 2, 1, c) for q in (2, ww - 3) for j in range(3)]
        x += ww + koz
    return x
IR = {'h': (10, [(0, 3), (3, 10), (3.6, 13), (2.4, 13.8), (1.8, 10), (1.8, .2), (3.2, 6), (5.4, 8.8), (7, 7), (6.6, 1.6), (8, 0), (10, 3)]), 'S': (15, [(-1, 2), (3, 0), (9, 1), (12, 5), (9, 9), (4, 13), (4, 17), (8, 19), (12, 17), (12, 13), (7, 14), (7, 6), (11, 1), (15, 3)]),
 'e': (9, [(0, 3), (4, 4.6), (6, 7.4), (4, 9), (1.4, 6), (1.4, 2), (4, 0), (7, 1.4), (9, 3.4)]), 'a': (10, [(0, 3), (3, 8.4), (6.4, 8.4), (3, 9), (.8, 4.6), (2.2, .2), (5, 1.4), (6.8, 8.6), (6.8, 2), (8, 0), (10, 3)]),
 'g': (10, [(0, 3), (3, 8.4), (6.4, 8.4), (3, 9), (.8, 4.6), (2.2, .4), (5, 1.6), (6.8, 8.6), (6.8, -3), (4, -7), (1.6, -5), (5, -1), (10, 3)]), 'r': (9, [(0, 3), (1.5, 9.4), (2.5, 8.6), (5.5, 8.2), (5, 3), (5.5, .2), (7.5, .4), (9, 3)]),
 'd': (10, [(0, 3), (3, 8.4), (6.4, 8.6), (3, 9), (.8, 4.6), (2.4, .2), (5.6, 1.6), (7.4, 9), (8.2, 18), (7.2, 9), (7, 2), (8.2, 0), (10, 3)]), 'n': (12, [(0, 3), (1.6, 8), (2.8, 9), (3.4, 7), (3.2, 0), (4.4, 5), (7, 9), (8.6, 7), (8.4, 1.6), (9.6, 0), (12, 3)]),
 'c': (8, [(0, 3), (3, 8.6), (6, 8), (3, 9), (1, 5), (2, .6), (5, 0), (8, 3)]), 'u': (11, [(0, 3), (1.6, 9), (1.8, 2), (3.6, 0), (6.4, 3), (7.4, 9), (7.4, 2), (8.8, 0), (11, 3)]), 'k': (10, [(0, 3), (3.4, 11), (4, 17), (2.4, 17), (1.8, 8), (1.6, 0), (2, 5), (5, 9), (6.6, 7.4), (3, 4.8), (5.6, 2.6), (7.4, 0), (10, 3)]),
 's': (8, [(0, 3), (3.6, 9.4), (4.4, 6.4), (6, 2.8), (4, 0), (.8, 1), (4, .2), (8, 3)]), 'z': (9, [(0, 3), (2, 8), (6.4, 8.6), (2, .6), (5, 0), (9, 3)])}
def sima(p, n=26):
    q = [p[0]] + p + [p[-1]]; o = []
    for a, b, c, d in zip(q, q[1:], q[2:], q[3:]):
        for u in range(n): z = u / n; o.append(tuple(.5 * (2 * b[i] + (c[i] - a[i]) * z + (2 * a[i] - 5 * b[i] + 4 * c[i] - d[i]) * z * z + (3 * b[i] - a[i] - 3 * c[i] + d[i]) * z ** 3) for i in (0, 1)))
    return o + [p[-1]]
def irott(s, x, y, K):      # betűnként a görbe pontjai; y: az alapvonal
    o = []; elozo = None
    for ch in s:
        w, p = IR[ch.replace('á', 'a')]; o.append([(x + a * K + .2 * b * K, y - b * K) for a, b in sima(p)]); ch == 'á' and o[-1].extend((x + (6 + .25 * u) * K, y - (12 + .3 * u) * K) for u in range(12)); x += w * K
    return o
def ecset(T, pts, R, c): [T(x, y, 1, 1, c) for x, y in {(math.floor(a + i), math.floor(b + j)) for a, b in pts for i in range(-3, 4) for j in range(-3, 4) if i * i + j * j <= R * R}]
# --- templom: két egyforma torony, homokszínű kő, sötétzöld órás sisak ---
T = Lap(760, 270); q = T.t; X = 200; KOV, KOF, KOS, KOM = 'd8c8a2', 'eadcb8', 'b09c80', '8c7a6c'
for i in range(760): h = 176 + 5 * math.sin(i / 60) + 2 * math.sin(i / 17); q(i, h, 1, 40, '6c8068')
def ab(x, y, w, h, c='4a4a58', iv=True): [q(x + (0 if j > w // 2 or not iv else round(w / 2 - math.sqrt(max(0, (w / 2) ** 2 - (w / 2 - j) ** 2)))), y + j, w - 2 * (0 if j > w // 2 or not iv else round(w / 2 - math.sqrt(max(0, (w / 2) ** 2 - (w / 2 - j) ** 2)))), 1, c) for j in range(h)]
X = 212; TW, KOZ = 46, 100; SZ = 2 * TW + KOZ      # karcsú homlokzat, a tornyok szorosan mellette (Virág fotói, 2026-12-30)
SIS, SIA, SIF = '3a4246', '262b32', '66746e'
q(X, 104, SZ, 100, KOV)
def oszl(x, y, w, h): q(x, y, w, h, KOF); q(x, y, 2, h, KOS); q(x - 1, y, w + 2, 3, KOF); q(x - 1, y + 3, w + 2, 1, KOS); q(x - 1, y + h - 3, w + 2, 3, KOF)
def ablakk(x, y, w, h, c='5a6070'): q(x - 3, y - 3, w + 6, h + 5, KOF); q(x - 3, y - 3, 1, h + 5, KOS); ab(x, y, w, h, c); q(x + w // 2, y + 2, 1, h - 2, '7c8494'); q(x - 4, y + h + 1, w + 8, 2, KOF); q(x - 4, y + h + 3, w + 8, 1, KOS); q(x - 4, y - 5, w + 8, 2, KOF)
for x in (X, X + TW + KOZ):
    q(x, 104, 7, 100, KOS); q(x + TW - 4, 104, 4, 100, KOF); oszl(x + 4, 116, 6, 76); oszl(x + TW - 10, 116, 6, 76); ablakk(x + 17, 132, 12, 24); q(x + 16, 176, 14, 10, '4a4a58'); q(x + 14, 173, 18, 2, KOF)
    q(x + 2, 88, TW - 4, 14, KOV); q(x + 2, 88, 7, 14, KOS); q(x + 19, 91, 8, 7, '4a4a58'); q(x - 1, 84, TW + 2, 4, KOF); q(x - 1, 88, TW + 2, 1, KOM)
    q(x + 4, 50, TW - 8, 34, KOV); q(x + 4, 50, 7, 34, KOS); ab(x + 16, 54, 14, 30, '2e303c'); [(q(x + v, 52, 4, 32, KOF), q(x + v, 52, 1, 32, KOS), q(x + v - 1, 52, 6, 2, KOF)) for v in (6, 11, 31, 36)]
    q(x + 1, 46, TW - 2, 4, KOF); q(x + 1, 50, TW - 2, 1, KOM)
    prof = [20, 19, 18, 18, 17, 17, 17, 17, 17, 17, 17, 16, 16, 15, 17, 17, 9, 9, 11, 13, 14, 14, 14, 13, 12, 10, 8, 6, 5, 5, 6, 6, 5, 4, 3, 2, 2, 1, 1]      # alul dob az órával, fölötte kis hagyma, gomb
    for h, m in enumerate(prof): y = 45 - h; q(x + 23 - m, y, 2 * m, 1, SIS); q(x + 23 - m, y, round(m * .6), 1, SIA); q(x + 23 + round(m * .5), y, max(1, round(m * .25)), 1, SIF); h in (14, 15) and q(x + 23 - m, y, 2 * m, 1, SIF)
    q(x + 22, -6, 2, 14, '20242a'); q(x + 20, -3, 6, 1, '20242a'); [q(x + 23 - w2, 33 + h, 2 * w2, 1, 'f0e8cc') for h, w2 in enumerate((3, 5, 5, 6, 6, 6, 5, 5, 3))]; q(x + 23, 34, 1, 4, '2a2c30'); q(x + 23, 37, 3, 1, '2a2c30')
M = X + TW + KOZ // 2
q(X - 2, 104, SZ + 4, 4, KOF); q(X - 2, 108, SZ + 4, 2, KOM); q(X, 112, SZ, 1, KOS)
q(M - 48, 88, 96, 16, KOV); q(M - 48, 87, 96, 2, KOF)      # attika, voluták, oromzat
for h in range(16): v = round(14 * (1 - h / 16) ** 2); q(M - 30 - v, 86 - h, 60 + 2 * v, 1, KOV); q(M - 30 - v, 86 - h, 4, 1, KOS); q(M + 28 + v, 86 - h, 2, 1, KOF)
q(M - 33, 68, 66, 3, KOF); q(M - 33, 71, 66, 1, KOM); [q(M - 20 + h, 76 + round(3 * math.sin(h / 40 * 3.14 * 2) ** 2), 2, 2, KOS) for h in range(40)]; T.ell(M, 77, 3, 3, KOF)
for h in range(17): q(M - 44 + h * 2.55, 103 - h, 88 - h * 5.1, 1, KOF if h < 2 else KOV); q(M - 44 + h * 2.55, 103 - h, 5, 1, KOF); q(M + 39 - h * 2.55, 103 - h, 5, 1, KOF)
T.ell(M, 97, 4, 3, KOS)
q(M - 4, 52, 8, 16, KOS); T.poly([(M - 6, 68), (M - 4, 55), (M + 4, 55), (M + 6, 68)], KOS); T.ell(M, 50, 2.6, 3, KOS); T.poly([(M - 4, 56), (M - 10, 53), (M - 10, 55), (M - 3, 60)], KOS); T.poly([(M + 4, 56), (M + 9, 58), (M + 8, 60), (M + 2, 60)], KOS); q(M + 2, 57, 2, 11, KOF)
for v in (-1, 1): T.ell(M + v * 23, 61, 2, 2, KOS); T.poly([(M + v * 26, 68), (M + v * 25, 63), (M + v * 20, 63), (M + v * 18, 68)], KOS); T.poly([(M + v * 21, 64), (M + v * 17, 60), (M + v * 16, 61), (M + v * 20, 66)], KOS)
[oszl(M + v, 116, 7, 76) for v in (-46, -30, 23, 39)]; ablakk(M - 7, 122, 14, 26); q(M - 21, 156, 42, 4, KOF); q(M - 21, 160, 42, 1, KOM); [(oszl(M + v, 161, 5, 36), T.ell(M + v + 2, 152, 2, 3, KOS)) for v in (-19, 14)]; ab(M - 10, 163, 20, 41, '4a3a3a'); q(M, 166, 1, 38, '2e2428')
# esti díszkivilágítás alulról: a templom saját képpontjai meleg színben, fölfelé lépcsőnként fogy (Virág fotója, 2026-12-30)
TF = Lap(760, 270)
for (i, j), c in {(i, j): T.p[i, j] for i in range(X - 4, X + SZ + 4) for j in range(28, 204)}.items():
    if c[3] < 200 or c[:3] in {H(z)[:3] for z in (SIS, SIA, SIF, '6c8068', '20242a')}: continue
    oldal = 1 if i < X + TW or i >= X + TW + KOZ else .82; u = (j - 28) / 176; szint = [.16, .3, .44, .58, .7, .8][min(5, int(u * 6 + .35 * math.sin(i / 19)))] * oldal; v = (c[0] * .5 + c[1] * .4 + c[2] * .1) / 215
    if 0 <= j + 9 < 270: TF.p[i, j + 9] = (min(255, int(255 * v)), min(255, int(186 * v)), int(92 * v), int(255 * szint))
TF.im.save('art/setalo/templom_feny.png', optimize=True)
for i in range(0, X - 10, 23): lombT = None
g = dict(L=T, t=T.t, r=r, math=math, random=random); exec(LOMB, g); [g['lomb'](x, 176 + (x * 7 % 9), 24, 15, ('3a5444', '4a6848', '64804e', '7c9254'), 120) for x in (12, 50, 92, 134, 176, 452, 492, 536, 580, 630, 680, 730)]
L2 = Lap(760, 270); L2.im.paste(T.im, (0, 9)); L2.im.save('art/setalo/templom.png', optimize=True)
# --- föld: a tér sárgás kőlapja, a sétálóutca díszburkolata ---
for j in range(F, 270):
    s = (j - F) / 72; so = [0, 5, 11, 19, 29, 41, 56, 74]; n = max(v for v in range(8) if so[v] <= j - F); ho = so[n] == j - F
    for i in range(W):
        lep = 26 + n * 7; fug = (i + n * 17 + round((i - W / 2) * 0)) % lep == 0; c = 'a89478' if ho or fug else ('d8c4a0' if (i // lep + n * 3) % 5 else 'cdb693') if i < 1008 - (j - F) // 6 else ('c8b8a4' if (i // lep + n * 3) % 4 else 'bcaa98'); t(i, j, 1, 1, c)
for x in range(1040, W, 9): [t(x + (j * 4 % 9), 224 + j, 7, 1, '9c6a5a' if (x // 9 + j) % 3 else '8a5a4e') for j in range(5)]      # téglaszínű sáv végig
# A tér kislánykorában még repedezett, toldozott-foldozott aszfalt volt, a kő később jött (Virág, 2026-12-30): az átjáró küszöbéig ez van.
ra = random.Random(19); HATAR = lambda j: 1006 - (j - F) // 6
def at(x, y, w, c): x = round(x); w = min(round(w), HATAR(y) - x); w > 0 and F <= y < 270 and t(x, y, w, 1, c)      # a küszöbön nem lóg át
for j in range(F, 270): at(0, j, 1010, 'a69c94')
def kopott(x, y, w, h, c):      # nagy, lapos, szabálytalan szélű folt
    b = v = 0
    for j in range(h):
        u = abs(j - h / 2) / (h / 2 + .1); b += ra.choice((-2, 0, 0, 2)); v += ra.choice((-3, 0, 0, 3)); at(x + u * u * w * .3 + b, y + j, w * (1 - u * u * .6) + v, c)
for x, y, w, h in ((30, 236, 190, 11), (300, 212, 150, 6), (410, 249, 230, 13), (700, 228, 170, 9), (840, 252, 150, 11), (150, 214, 90, 5)): kopott(x, y, w, h, 'b2a89e')
def toldas(bal, jobb, y, c, sz, fel=0):      # fölvágott és újraöntött darab: soronként megadott két széle van, kátrány csak a fölső és a bal szélén
    n = len(bal)
    for j in range(n):
        x, v = bal[j] - j // 3, jobb[j] - j // 3; at(x, y + j, v - x, c); at(x, y + j, 1 + (j % 5 == 2), sz)
        if j == 0: at(x, y, v - x, sz)
        elif jobb[j] > jobb[j - 1] + 1: at(jobb[j - 1] - j // 3, y + j, jobb[j] - jobb[j - 1], sz)
    for b, v in ((.12, .3), (.55, .2)): at(bal[-1] - n // 3 + (jobb[-1] - bal[-1]) * b, y + n, (jobb[-1] - bal[-1]) * v, 'b8aea4')      # a széle itt-ott kipereg
def szel(*q): return [v for v, n in q for _ in range(n)]      # (hol a széle, hány soron át)
SO, KO_, VI = ('847c7a', '6a6464'), ('8e8682', '746c6a'), ('988f89', '7e7672')
toldas(szel((92, 4), (90, 5), (93, 3)), szel((131, 3), (160, 7), (157, 2)), 221, *KO_)
toldas(szel((352, 9), (349, 6)), szel((402, 5), (399, 4), (421, 6)), 240, *SO)
toldas(szel((566, 3), (569, 3)), szel((607, 2), (611, 4)), 208, *VI)
toldas(szel((622, 6), (604, 8)), szel((671, 9), (668, 5)), 229, *KO_)
toldas(szel((655, 8), (652, 6)), szel((700, 4), (703, 6), (698, 4)), 239, *SO)
toldas(szel((902, 5), (905, 9)), szel((949, 4), (968, 7), (964, 3)), 240, *VI)
for j in range(F + 1, 270):      # hosszában fölbontott, majd betemetett árok: keresztben megy át a téren
    x = 812 - (j - F) * 1.15; w = 15 + (j - F) / 5 + (1, 1, 0, 0, 0, 2, 2, 1, 0, 0, 1)[j % 11]; at(x, j, w, KO_[0]); at(x, j, 1, KO_[1]); at(x + w - 1, j, 1, VI[1] if j % 7 < 4 else VI[0])
def reped(x, y, n, ir, le=.45, ag=1):      # vándorló repedés; ha elágazik, az ág széttart
    for k in range(n):
        lep_ = ra.randrange(3, 10); at(x if ir > 0 else x - lep_, y, lep_, '746c6a'); k % 4 == 1 and at(x if ir > 0 else x - lep_, y + 1, lep_ - 2, 'bab0a4')
        x += ir * lep_; y += (1 if le > 0 else -1) if ra.random() < abs(le) else 0
        if not F + 3 < y < 268: return
        if ag and k == n // 3: reped(x, y + (1 if le < 0 else -1), n // 2, ir, -le * 1.6, 0)
for q in ((8, 206, 15, 1, .5), (212, 236, 13, 1, -.5), (338, 212, 12, -1, .5), (462, 213, 15, 1, .6), (560, 247, 11, -1, .3), (880, 222, 12, 1, -.4), (985, 226, 9, -1, .6), (250, 258, 14, -1, -.3)): reped(*q)
for x, y, w in ((500, 232, 13), (868, 254, 17)):      # kipergett gödrök
    for j, (b, v) in enumerate(((3, w - 5), (1, w - 1), (0, w), (2, w - 3))): at(x + b, y + j, v, '746c6a' if j < 2 else '8a827e')
    at(x + 4, y + 4, w - 6, 'bcb2a6')
t(0, F, W, 1, '8a7868')
[t(1006 - (j - F) // 6, j, 8, 1, 'b0a090' if (j - F) % 14 else '8a7868') for j in range(F, 270)]; [t(1005 - (j - F) // 6, j, 1, 1, '8a7868') or t(1014 - (j - F) // 6, j, 1, 1, '8a7868') for j in range(F, 270)]      # kőküszöb: innen más a burkolat
# --- házak ---
def ablak(x, y, w, h, ker, eg=None, spal=None, tim=False):
    t(x - 2, y - 2, w + 4, h + 4, ker); t(x - 3, y + h + 1, w + 6, 2, ker); t(x, y, w, h, '3e4a60'); t(x, y, w // 2, h // 2, '6c86a0'); t(x + w // 2, y, 1, h, ker); t(x, y + h // 3, w, 1, ker)
    if tim: [t(x - 3 + j, y - 3 - j // 2 - 1, w + 6 - 2 * j, 1, ker) for j in range(0, 6)]
    if spal: [(t(v, y, 5, h, spal), [t(v + 1, y + 2 + z * 3, 3, 1, '3a5c48') for z in range((h - 3) // 3)]) for v in (x - 8, x + w + 3)]
    if eg: f(x, y, w, h, eg); f(x, y, w, 3, 'fff0c0'); f(x, y, 3, h, 'd89454'); f(x + w - 3, y, 3, h, 'd89454'); f(x + w // 2, y, 1, h, '8a5c40'); f(x, y + h // 3, w, 1, '8a5c40')
def haz(X, w, y0, fal, arny, disz, n, teto='a4523c', em=1, **o):
    t(X, y0, w, F - y0, fal); t(X, y0, 5, F - y0, arny); t(X, y0, w, 3, disz); t(X, y0 + 3, w, 1, arny); t(X - 2, y0 - 2, w + 4, 3, disz)
    for j in range(20): t(X + (j * .5 if o.get('szabad') else 0), y0 - 3 - j, w - (j if o.get('szabad') else 0), 1, teto if j % 5 < 3 else '843c2e'); j % 5 == 1 and [t(X + v + j % 2 * 3, y0 - 3 - j, 4, 1, 'b86a50') for v in range(6, w - 8, 9) if r.random() < .5]
    for v in o.get('kemeny', ()): t(X + v, y0 - 32, 9, 16, 'b08070'); t(X + v, y0 - 32, 3, 16, '8c6258'); t(X + v - 1, y0 - 34, 11, 3, '7a5650')
    kz = (w - n * 14) / (n + 1); y1 = 138 - 42 * em
    for z in range(em):
        for a in range(n): ablak(round(X + kz + a * (14 + kz)), y1 + 12 + z * 42, 14, 23, disz, r.choice([None, 'f0b860', 'f6cc7c']) if o.get('feny', 1) else None, o.get('spal'), z == 0 and o.get('tim'))
    t(X, 138, w, 3, disz); t(X, 141, w, 1, arny); t(X, F - 7, w, 7, arny)
def kirakat(x, w, ker, belso, ajto=True, mit=None):
    t(x, 154, w, 38, ker); t(x + 2, 156, w - 4, 32, '3a4458'); [t(x + 4 + j, 156 + j, 5, 1, '6a7e94') for j in range(20)]; f(x + 2, 156, w - 4, 32, belso); f(x + 2, 156, w - 4, 4, 'fff0c4'); f(x + 2, 184, w - 4, 4, 'a86c40'); mit and mit(x + 4, w - 8)
    if ajto: a = x + w + 5; t(a, 152, 20, 46, ker); t(a + 2, 154, 16, 42, '3a4458'); f(a + 2, 154, 16, 28, belso); t(a + 15, 176, 2, 5, 'd8b04a')
# tér jobb oldala: sárga saroktornyos, rózsaszín, okker; kávéház piros ponyvával
haz(446, 118, 78, 'ecc058', 'c89840', 'fbf0d4', 4, kemeny=(80,), tim=True)
for j in range(120): t(452, 78 + j, 40, 1, 'f2cc6c') if 78 + j < 140 else None
t(450, 60, 44, 80, 'f2cc6c'); t(450, 60, 6, 80, 'd0a048'); t(488, 60, 6, 80, 'f8dc90'); [t(450 + j * .9 - 3, 59 - j, 50 - 1.8 * j, 1, 'b05840' if j % 5 < 3 else '8c4030') for j in range(24)]; t(471, 26, 2, 11, '4a4450'); t(469, 30, 6, 2, '4a4450'); ablak(458, 72, 10, 22, 'fbf0d4', 'f6cc7c'); ablak(476, 72, 10, 22, 'fbf0d4'); ablak(458, 108, 10, 22, 'fbf0d4'); ablak(476, 108, 10, 22, 'fbf0d4', 'f0b860')      # zárt erkély
haz(564, 104, 88, 'e08c9c', 'b86a80', 'f4e4dc', 3, spal='4c7c64'); haz(668, 104, 70, 'd8bc94', 'b09070', 'f0e0c0', 3, teto='8a5a48', kemeny=(14, 78), tim=True)
def suti(x, w): [(f(x + 3 + z * 9, 176, 6, 5, c), f(x + 4 + z * 9, 174, 4, 2, 'fff4e0')) for z, c in enumerate(('c85a6a', '8a5a3c', 'e8a858', 'c85a6a', '7a9a5c')) if z * 9 < w - 6]; f(x, 181, w, 2, 'fff4e0')
def ora(x, w): [([f(x + 3 + z * 11 - 0, 164 + z % 2 * 6 + j, 7, 1, 'fff8e0') for j in range(7)], f(x + 6 + z * 11, 165 + z % 2 * 6, 1, 3, '3a2a30'), f(x + 6 + z * 11, 167 + z % 2 * 6, 3, 1, '3a2a30')) for z in range((w - 4) // 11)]
def konyv(x, w): [f(x + v, 176 - (v * 5 % 7), 3, 8 + (v * 5 % 7), r.choice(['b84a44', '3c6c8c', '4c7c5c', 'e8d8b0', '7a4a6c'])) for v in range(0, w - 2, 4)]
def virag(x, w): [(f(x + v, 172, 2, 12, '4c7c4c'), f(x + v - 1, 168 + v * 3 % 5, 5, 4, r.choice(['e05a6c', 'f0c850', 'f4e8f0', 'c87ab8']))) for v in range(2, w - 4, 6)]
def foto(x, w): [(f(x + 2 + v, 163, 11, 14, 'fff4e0'), f(x + 4 + v, 165, 7, 9, r.choice(['8a9ab0', 'b89a80', '7c8c7c'])), f(x + 6 + v, 167, 3, 3, 'e8c8a8'), f(x + 5 + v, 170, 5, 4, '5a4a60')) for v in range(0, w - 11, 15)]
def kalap(x, w): [(f(x + 2 + v, 178, 12, 2, c), f(x + 4 + v, 173, 8, 5, c), f(x + 4 + v, 176, 8, 2, sz), f(x + 7 + v, 180, 2, 3, '6a4a3c')) for v, c, sz in ((0, '7a3a3a', 'f0dcb8'), (14, '3a3444', 'b84a4c'), (28, '6a5a3a', '3a2c30'))]
def cipo(x, w): [(f(x + 3 + v, 178, 8, 3, c), f(x + 3 + v, 174, 4, 4, c)) for v, c in zip(range(0, w - 10, 13), ('7a3a3a', '3a3444', '8a5a3c', 'c8a070'))]; f(x, 181, w, 2, 'd8a868')
kirakat(456, 62, '6a3a34', 'f0b860', mit=suti); kirakat(576, 56, '4c7c64', 'f0b860', mit=konyv); kirakat(680, 54, '5a4a40', 'f0c070', mit=cipo)
for j in range(12): t(452 - j * .4, 143 + j, 92 + j * .8, 1, 'c8383c')
[t(452 + z * 16 - 3, 143, 8, 14, 'f0e4d0') for z in range(1, 6)]; [t(448 + z * 8, 155, 5, 2, 'c8383c' if z % 2 else 'f0e4d0') for z in range(12)]
ecs = lambda s, x, y, K, R, c, lit: [(ecset(t, p, R, c), ecset(f, p, R - .7, lit)) for p in irott(s, x, y, K)]
t(576, 141, 82, 12, '3c6450'); f(576, 141, 82, 12, '3c6450'); tomb(f, 'KÖNYV', 588, 144, 8, 8, 2, 2, 3, 'f8e4b0'); tomb(t, 'KÖNYV', 588, 144, 8, 8, 2, 2, 3, 'f0dcb0')
t(680, 139, 80, 14, '3a2c30'); f(680, 139, 80, 14, '3a2c30'); [tomb(T, 'CIPŐ', 694, 144, 9, 8, 2, 1, 4, c, 3) for T, c in ((f, 'f8b860'), (t, 'e8a850'))]
# kút: lépcsős talapzat, medence, oszlopon szobor
for j, (w, h, c) in enumerate(((132, 5, 'b4a894'), (108, 5, 'c4b8a2'), (90, 12, 'b0a490'))): y = (199, 194, 182)[j]; t(250 - w / 2, y, w, h, c); t(250 - w / 2, y, w, 2, 'e0d6c0'); t(250 - w / 2, y, w * .2, h, '948876')
t(209, 181, 82, 3, '7ca4b4')
KT, KA, KE = '9cb0a4', '6c8480', 'c4d0c0'      # világos, patinás tál magas talpon
t(244, 160, 12, 22, KT); t(244, 160, 4, 22, KA); t(241, 178, 18, 4, KT); t(241, 178, 5, 4, KA)
for j, m in enumerate((27, 28, 27, 24, 20, 15, 10)): t(250 - m, 153 + j, 2 * m, 1, KT); t(250 - m, 153 + j, m * .5, 1, KA)
t(222, 153, 56, 1, KE); t(225, 154, 50, 1, '7ca4b4')
BR, BS, BF = '5c6e74', '3a4854', '9aaeb0'      # korsós lány: egyik karja a feje fölött, a korsó a csípőjénél
A.poly([(243, 153), (246, 134), (244, 122), (246, 116), (254, 116), (257, 122), (256, 134), (259, 153)], BR); A.poly([(243, 153), (246, 134), (244, 122), (246, 116), (249, 117), (249, 136), (248, 153)], BS)
A.poly([(247, 117), (242, 111), (245, 104), (249, 102), (250, 105), (247, 107), (246, 111), (250, 116)], BS); A.ell(251, 110, 4, 5, BR); t(248, 105, 7, 3, BS); t(247, 107, 3, 8, BS); t(253, 109, 2, 4, BF)
A.poly([(254, 117), (259, 124), (258, 131), (255, 131), (256, 125), (252, 119)], BR); A.ell(258, 133, 5, 4, BS); t(261, 129, 3, 3, BS); t(256, 130, 5, 1, BF); t(255, 137, 1, 15, BF); t(251, 138, 1, 14, BS); t(253, 119, 1, 10, BF); t(245, 151, 13, 3, BS)
def kandelaber(x):
    t(x, 84, 4, 114, '3e5a50'); t(x, 84, 1, 114, '6a8a7a'); t(x - 3, 192, 10, 12, '3e5a50'); f(x - 22, 98, 48, 108, (0, 0, 0, 0)) if 0 else None; t(x - 2, 150, 8, 3, '3e5a50')
    for s in (-1, 1): [t(x + 1 + s * z, 88 - round(4 * math.sin(z / 14 * 3)), 2, 2, '3e5a50') for z in range(15)]; a = x + 2 + s * 15; t(a - 4, 88, 8, 2, '3e5a50'); t(a - 3, 90, 6, 7, 'f0e8d0'); f(a - 3, 90, 6, 7, 'fff0c0'); f(a - 1, 90, 2, 7, 'ffffff')
    for s in (-1, 1): lombka = [(t(x + 1 + s * 10 + r.randrange(-7, 7), 116 + r.randrange(-3, 6), 3, 2, c)) for c in ['4c7044'] * 22 + ['6a8a50'] * 14 + ['d84a50'] * 12]; t(x + (4 if s > 0 else -9), 114, 9, 1, '3e5a50'); t(x + 1 + s * 10 - 5, 121, 10, 4, '8a5a40')
kandelaber(388)
# gesztenye a tér bal szélén
for j in range(76): w = 11 - 4 * j / 76 + (4 if j < 4 else 0); t(66 - w / 2 + 2 * math.sin(j / 17), 206 - j, w, 1, '5a4636'); t(66 - w / 2 + 2 * math.sin(j / 17), 206 - j, 3, 1, '7a5e48')
lomb(66, 92, 62, 46, ('3a5840', '4c6e46', '6c8c50', '98a458'), 260, (68, 140)); t(100, 188, 50, 4, '9a6e4a'); t(100, 188, 50, 1, 'b88a5c'); t(100, 178, 50, 4, '9a6e4a'); [t(x, 178, 4, 28, '4c5a54') for x in (106, 140)]
# --- boltíves átjáró: belül sárga boltozat, elöl fehér ház ---
X0, X1 = 772, 1012; t(X0, 60, X1 - X0, F - 60, 'c8a050')
for i in range(X0, X1):
    for j in range(100, F): u = (i - X0 - 120) / 120; t(i, j, 1, 1, 'e2ba62' if j > 118 + 20 * u * u else 'c49a48')
for x in (800, 892, 988): t(x - 5, 108, 10, 90, 'cfa552'); t(x - 5, 108, 3, 90, 'a88040'); [t(x - 5 - j, 107 - j // 2, 10 + 2 * j, 1, 'cfa552') for j in range(12)]
t(X0, F, X1 - X0, 4, '8a7058'); t(816, 146, 26, 52, '5a4038'); t(819, 149, 20, 49, '7a5a48'); t(828, 149, 2, 49, '5a4038'); t(934, 142, 44, 38, '4a4a54'); t(936, 144, 40, 34, 'e8dcc0'); tomb(t, 'HUN', 941, 148, 8, 10, 2, 2, 3, 'a83a48'); tomb(t, 'TÁZIA', 941, 167, 5, 7, 1, 1, 2, 'a83a48')
t(891, 100, 2, 14, '2c2830'); t(886, 114, 12, 3, '2c2830'); f(888, 117, 8, 9, 'ffe8a0'); f(890, 119, 4, 5, 'ffffff')
e(X0 - 4, 62, X1 - X0 + 8, 136, 'f0ece4'); e(X0 - 4, 62, 6, 136, 'c4c0c8'); e(X0 - 6, 58, X1 - X0 + 12, 5, 'fcfaf4'); e(X0 - 6, 63, X1 - X0 + 12, 1, 'b4b0b8'); e(X0 - 4, 108, X1 - X0 + 8, 3, 'fcfaf4'); e(X0 - 4, 111, X1 - X0 + 8, 1, 'b8b4bc')
for j in range(24): e(X0 - 6 + j * .6, 57 - j, X1 - X0 + 12 - 1.2 * j, 1, '9c5a44' if j % 5 < 3 else '7a4434')
for x in (800, 856, 912, 968): e(x - 3, 72, 20, 30, 'fcfaf4'); e(x - 1, 74, 16, 26, '3a8a8c'); e(x + 1, 76, 5, 22, '4a5a74'); e(x + 8, 76, 5, 22, '4a5a74'); e(x + 1, 76, 5, 8, '8aa4b8'); e(x + 8, 76, 5, 8, '8aa4b8'); e(x + 1, 86, 12, 1, '3a8a8c')
for a, b in ((790, 866), (920, 996)):      # két nyílás, vastag kávával
    m = (a + b) / 2; R = (b - a) / 2
    for i in range(a - 5, b + 5):
        u = (i + .5 - m); ho = lambda R2, y: y - .62 * math.sqrt(max(0, R2 * R2 - u * u)); y1 = ho(R + 5, 152) if abs(u) < R + 5 else F; e(i, y1, 1, F - y1, 'e8c878' if u < 0 else 'c8a050')
        if a <= i < b: y2 = round(ho(R, 154)); [EL.p.__setitem__((i, j), (0, 0, 0, 0)) for j in range(y2, F + 12)]
e(X0 - 4, 190, 17, 8, 'b4b0b8'); e(871, 190, 44, 8, 'b4b0b8'); e(1001, 190, 15, 8, 'b4b0b8'); e(1007, 60, 4, 138, 'a85a3c'); e(1007, 60, 1, 138, 'd08a64'); e(1006, 180, 6, 18, '7c8894')
# --- bolti utca ---
haz(1016, 88, 84, 'b8c8a0', '8ca080', 'f0ecd8', 3, tim=True); haz(1104, 112, 66, 'e8d49c', 'c0a870', 'fbf2d8', 4, teto='8a5a48', kemeny=(20,)); haz(1216, 98, 88, 'c89cb0', 'a07890', 'f4e6e4', 3, spal='4c7c64', kemeny=(70,)); haz(1314, 120, 74, 'f0dcc0', 'c8ac90', 'fffaf0', 4, tim=True); haz(1434, 92, 90, 'd87c5c', 'ac5a44', 'f4e0c8', 3, teto='7a4a40'); haz(1526, 104, 70, 'a8c0c4', '7c98a4', 'f0f0ea', 3, kemeny=(60,), tim=True)
kirakat(1026, 44, '3c5c48', 'f0d080', mit=virag); kirakat(1116, 60, '6a4a3c', 'f0b860', mit=ora); kirakat(1226, 50, '8a4a5c', 'f4c884', mit=suti); kirakat(1330, 62, '3a4a6a', 'f0dca0', mit=foto); kirakat(1444, 46, '5a3a30', 'e8a858', mit=kalap); kirakat(1540, 52, '3c5a64', 'f0c878', mit=konyv)
def cegt(x, w, alap): t(x, 141, w, 12, alap); f(x, 141, w, 12, alap); t(x, 152, w, 1, '2a2430')
def ket(fn, *a, c, l): fn(t, *a[:-1], c, a[-1]) if isinstance(a[-1], tuple) else None
def felir(s, x, y, w, h, sv, b, koz, c, l, dol=0): tomb(t, s, x, y, w, h, sv, b, koz, c, dol); tomb(f, s, x, y, w, h, sv, b, koz, l, dol)
cegt(1026, 72, '3c5c48'); felir('RÓZSA', 1040, 145, 7, 7, 1, 1, 3, 'e8b8bc', 'ffb8c8'); cegt(1116, 86, '3a2a28'); felir('ÓRA', 1130, 144, 12, 8, 2, 2, 8, 'd8b868', 'ffd878'); cegt(1330, 88, '2c3c60'); felir('FOTÓ', 1346, 143, 11, 9, 3, 2, 3, 'e8e4d8', 'ffffff', 3); cegt(1444, 74, '7a2c34'); felir('KALAP', 1456, 144, 8, 7, 2, 1, 3, 'f0dcb8', 'fff0c8'); cegt(1540, 80, '2c4a54'); felir('TINTA', 1552, 144, 9, 8, 1, 1, 4, 'e8e8d8', 'e8f8f0')
t(1222, 133, 86, 20, '5a3040'); f(1222, 133, 86, 20, '5a3040'); t(1222, 133, 86, 1, 'c89cb0')
for p in irott('cukrászda', 1226, 149, .82): ecset(t, p, .9, 'f4e0d8'); ecset(f, p, .9, 'ffd0c0')
for x, c in ((1112, '3a2a28'), (1440, '7a2c34')): t(x - 14, 118, 16, 2, '2c2830'); t(x - 12, 120, 1, 4, '2c2830'); t(x - 3, 120, 1, 4, '2c2830')      # konzol a kis cégérnek (a cégért a jelenet lengeti)
# --- az áruház: bordás alumíniumdoboz üveg földszinten ---
AX, AW = 1650, 640; AV = AX + AW; t(1630, 60, 20, F - 60, 'b0a49c'); t(1630, 60, 20, 2, 'd8ccc0'); t(1630, 60, 4, F - 60, '8c8080')
t(AX, 30, AW, 116, 'b8bec8'); t(AX, 30, AW, 2, 'e4e8ec')
for x in range(AX, AV, 6): t(x, 32, 1, 114, '98a0ae'); t(x + 1, 32, 2, 114, 'ccd2da')
t(AX, 140, AW, 6, '8c94a4'); UX, UW = AX + 60, AW - 100; t(UX - 3, 103, UW + 6, 32, '6a7284'); t(UX, 106, UW, 26, '3c485c')
for x in range(UX, UX + UW, 36): t(x + 3, 106, 9, 26, '56687e'); f(x, 106, 36, 26, 'e8c878'); f(x + 3, 108, 30, 2, 'fffbe0'); f(x, 124, 36, 8, 'a87848'); [f(x + 3 + z * 5, 118 - (x + z * 3) % 5, 4, 6 + (x + z * 3) % 5, r.choice(['c86a50', '5c7c94', 'e8d8b8', '7a5c7c', '5a8068'])) for z in range(6)]; f(x + 17, 112, 5, 4, '8a5a48') if (x // 36) % 3 == 0 else None
for x in range(UX, UX + UW + 1, 36): t(x - 1, 104, 2, 30, '6a7284'); f(x - 1, 106, 2, 26, '5a4a4c')
GY = 156; t(AX - 8, 146, AW + 16, 8, 'd0d0cc'); t(AX - 8, 146, AW + 16, 1, 'f4f4ee'); t(AX - 8, 153, AW + 16, 3, '7c7c88'); t(AX, GY, AW, F - GY, '4a5468'); N = 10; BW = AW // N
SZI = ('2c5c8c', 'c8443c', 'e8a83c', '4c7c5c')      # festett kirakat: madarak, hullámok, táncolók
for n in range(N):
    x = AX + n * BW; t(x + 2, GY + 1, BW - 4, F - GY - 5, '3a465a'); [t(x + 8 + j, GY + 1 + j, 9, 1, '5c7088') for j in range(34)]; t(x, F - 4, BW, 4, '6c7080'); t(x + BW // 2, GY, 1, F - GY - 4, '6c7080')
    f(x + 2, GY + 1, BW - 4, F - GY - 5, 'f0d070'); f(x + 2, GY + 1, BW - 4, 4, 'fff4c0'); f(x + BW // 2, GY, 1, F - GY - 4, '8a7058'); f(x + 2, F - 8, BW - 4, 4, 'd8a850')
    if n == 5: f(x + 2, GY + 1, BW - 4, F - GY - 5, 'f8e4a0'); [f(x + v, GY + 6, 13, 36, 'fff4cc') for v in (4, 18, 33, 47)]; [f(x + v, GY + 6, 1, 36, '7a6a60') for v in (3, 17, 32, 46, 60)]; f(x + 28, 178, 2, 6, '7a6a60'); f(x + 35, 178, 2, 6, '7a6a60'); continue      # bejárat
    a, b, c, d = (SZI[(n + z) % 4] for z in range(4)); m = n % 3
    if m == 0:      # madár, a szárnya hullám
        FE.poly([(x + 10, 180), (x + 20, 168), (x + 36, 170), (x + 44, 162), (x + 50, 165), (x + 42, 180), (x + 28, 186)], a); FE.poly([(x + 20, 172), (x + 34, 172), (x + 30, 182), (x + 20, 180)], b); f(x + 46, 164, 2, 2, 'fff4c0'); f(x + 50, 165, 4, 2, c); [f(x + 6 + z, 176 + 3 * math.sin(z / 2.2), 2, 2, d) for z in range(12)]; [f(x + v, 188, 2, 3, d) for v in (26, 33)]
    elif m == 1:      # két táncoló
        for v, c1, c2 in ((16, a, b), (40, b, a)): FE.ell(x + v, 166, 4, 4, '8a4a3c'); FE.poly([(x + v - 4, 171), (x + v + 4, 171), (x + v + 11, 188), (x + v - 11, 188)], c1); f(x + v - 8, 182, 17, 2, c2); f(x + v - 3, 188, 2, 4, '8a4a3c'); f(x + v + 2, 188, 2, 4, '8a4a3c')
        [f(x + 20 + z, 174 - 3 * math.sin(z / 16 * 3.14), 2, 2, '8a4a3c') for z in range(17)]
    else:      # nagy virág, indák
        [FE.ell(x + 32 + 9 * math.cos(z * 1.047), 174 + 8 * math.sin(z * 1.047), 5, 5, (a, b)[z % 2]) for z in range(6)]; FE.ell(x + 32, 174, 5, 5, c); [(f(x + 6 + z, 184 - 5 * math.sin(z / 5), 2, 2, d), f(x + 57 - z, 184 - 5 * math.sin(z / 5), 2, 2, d)) for z in range(16)]
# kopás: a mai állapot
for _ in range(70): x = r.randrange(AX, AV - 4); y = r.choice([32, 32, 134]); h = r.randrange(10, 60 if y == 32 else 12); [k_(x + (z // 9 % 2), y + z, 2 if z < h * .6 else 1, 1, 'a09488' if z % 3 else '8c8078') for z in range(h)]
for n in range(8): x = r.randrange(AX + 10, AV - 40); k_(x, r.randrange(36, 90), 6 * r.randrange(2, 5), 18, 'a4a8b0')
for z, x in enumerate(range(UX, UX + UW, 36)): k_(x + 1, 106, 34, 26, ('5a6474', '4a5464', 'c4bcac', '4a5464', '6c6a6c')[z % 5]); z % 5 == 2 and [k_(x + 1, 106 + v, 34, 1, 'a8a090') for v in range(0, 26, 4)]
BOLT = ('KIADÓ', 'TELEFON', None, 'TURKÁLÓ', 'DOHÁNY', None, 'KIADÓ', 'KÖRÖM', 'ZÁLOG', 'KIADÓ'); BC = {'KIADÓ': ('b0aca4', '4a4650'), 'TELEFON': ('2c78a0', 'f4f4ec'), 'TURKÁLÓ': ('8a4a7c', 'f8e8a0'), 'DOHÁNY': ('5a4a3c', 'e8e0d0'), 'KÖRÖM': ('d85a8c', 'fff0f0'), 'ZÁLOG': ('e0b838', '3a2c28')}
for n, s in enumerate(BOLT):
    x = AX + n * BW; k_(x + 2, GY + 1, BW - 4, F - GY - 5, '4a5262')
    if s is None: [k_(x + 2, GY + 1 + j, BW - 4, 2, '8c8c90' if j % 4 else '74747c') for j in range(0, 37, 2)]; n == 5 and (k_(x + 2, GY + 1, BW - 4, 37, '3e4656'), [k_(x + v, GY, 1, 38, '7c808c') for v in (3, 17, 32, 46, 60)], k_(x + 20, 168, 10, 13, 'e8e4d8')); continue
    a, b = BC[s]; k_(x + 2, GY + 1, BW - 4, 15, a); w = pb(lambda *q: None, s, 0, 0, b); pb(k_, s, x + (BW - w) // 2 + 0, GY + 5, b)
    if s == 'KIADÓ': k_(x + 2, GY + 1, BW - 4, F - GY - 5, 'c8c4b8'); [k_(x + 2 + v, GY + 1 + (v * 7 % 9), 11, 28, 'bcb6a8') for v in range(0, 56, 14)]; k_(x + 8, 164, 47, 17, 'f0ecdc'); pb(k_, s, x + (BW - w) // 2, 169, 'a83838')      # újságpapírral letapasztva
    elif s == 'TELEFON': [k_(x + 6 + v, 176 + v % 3, 5, 9, ('c84a5c', '3a3a48', '5ca0a8', 'e8c048')[v // 8 % 4]) for v in range(0, 52, 8)]
    elif s == 'TURKÁLÓ': k_(x + 6, 175, 52, 1, 'a8a8b0'); [k_(x + 7 + v, 176, 5, 13 + v % 3, ('7a5c64', '5c6c7c', 'a08c6c', '6c7c64')[v // 6 % 4]) for v in range(0, 48, 6)]
    elif s == 'DOHÁNY': k_(x + 2, 172, BW - 4, 21, '6a5a4c'); k_(x + 26, 176, 12, 12, 'e8e0d0'); k_(x + 29, 179, 6, 6, '6a5a4c')
    elif s == 'KÖRÖM': [k_(x + 10 + v, 177, 5, 9, ('d84a5c', 'f0a0b8', '8a3a6c')[v // 9 % 3]) for v in range(0, 45, 9)]
    else: [k_(x + 8 + v, 178, 6, 7, 'd8b858') for v in range(0, 46, 12)]
# az előtető oszlopai: Bluem előtt
OSZL = [AX + 32 + z * 128 for z in range(5)]
for x in OSZL: e(x - 14, 150, 28, 66, 'a8a49c'); e(x - 14, 150, 6, 66, '84808a'); e(x + 9, 150, 5, 66, 'c8c4ba'); e(x - 16, 212, 32, 6, '8c8880'); e(x - 16, 146, 32, 5, 'c8c4bc'); [e(x + r.randrange(-12, 10), r.randrange(156, 210), 3, 1, '98948e') for _ in range(9)]; t(x - 12, 218, 34, 3, '9a8a80')
e(OSZL[1] - 8, 168, 16, 22, 'e8dcc0'); [e(OSZL[1] - 6, 171 + z * 4, 12 - z % 2 * 4, 1, '8a4a50') for z in range(4)]; e(OSZL[3] - 9, 162, 17, 13, 'd8d0bc'); e(OSZL[3] - 5, 172, 15, 18, 'c0c8c4'); [e(OSZL[3] - 3, 175 + z * 4, 10, 1, '6a6a78') for z in range(4)]
# --- az utca vége ---
t(2290, 74, 20, F - 74, 'a09484')
haz(2310, 96, 90, 'd0c4b0', 'a89c8c', 'e8e0d0', 3, teto='7a5448', feny=0); haz(2406, 214, 72, 'c0b49c', '9c907c', 'dcd4c0', 6, teto='84604e', feny=0, kemeny=(40, 150)); [t(x, 156, 40, 36, '6c6a70') or [t(x, 156 + j, 40, 1, '7c7a80') for j in range(0, 36, 3)] for x in (2322, 2424, 2500, 2560)]
[kandelaber(x) for x in (1310, 1630, 2402)]
# --- választási plakátok, 1990 (Virág, 2026-12-30): a kor formái, kitalált jelöltek; párt, jelszó, térkép nincs, csak Huntázia és az évszám ---
def magas(T, s, x, y, h, c, b=3, koz=1):      # keskeny, magas betű: a sorai nyúlnak
    M = {'H': '5575555', 'U': '5555557', 'N': '6555555', 'T': '7222222', 'Á': '2025755', 'Z': '7112447', 'I': '1111111', 'A': '2557555', 'L': '4444447', 'B': '6556556', 'E': '7446447', 'S': '7447117', '1': '2622227', '9': '7557117', '0': '7555557', 'D': '6555556', 'R': '6556655', 'O': '7555557'}
    for ch in s:
        m = M[ch]; w = 1 if ch == 'I' else 3
        for j in range(h):
            v = int(m[min(6, j * 7 // h)]); [T(x + i, y + j, 1, 1, c) for i in range(w) if v >> (w - 1 - i) & 1]
        x += w + koz
    return x
hos = lambda s: sum((1 if q == 'I' else 3) + 1 for q in s) - 1
def fejes(T, x, y, haj, bor, arny, ruha, ing, tipus):      # mellkép: 16 széles, 17 magas; lapos foltok
    T(x + 1, y + 13, 14, 4, ruha); T(x + 3, y + 12, 10, 1, ruha); T(x + 6, y + 12, 4, 3, ing); T(x + 7, y + 15, 2, 2, ing); T(x + 6, y + 10, 4, 3, arny)
    T(x + 5, y + 2, 7, 9, bor); T(x + 4, y + 5, 1, 3, bor); T(x + 5, y + 11, 6, 1, arny); T(x + 10, y + 4, 2, 6, arny)
    T(x + 4, y + 1, 8, 2, haj); T(x + 5, y, 6, 1, haj); T(x + 11, y + 2, 1, 4, haj); T(x + 4, y + 2, 1, 3, haj)
    T(x + 6, y + 5, 1, 1, haj); T(x + 9, y + 5, 1, 1, haj)
    if tipus == 'bajusz': T(x + 5, y + 8, 6, 1, haj); T(x + 5, y + 9, 1, 1, haj); T(x + 10, y + 9, 1, 1, haj)
    elif tipus == 'dauer': T(x + 3, y + 1, 2, 9, haj); T(x + 11, y + 2, 2, 8, haj); T(x + 4, y, 8, 2, haj); T(x + 2, y + 4, 1, 4, haj); T(x + 13, y + 4, 1, 4, haj); T(x + 7, y + 9, 2, 1, 'a84a50')
    else: T(x + 5, y + 5, 3, 1, '2c2a34'); T(x + 9, y + 5, 2, 1, '2c2a34'); T(x + 7, y + 9, 2, 1, arny)
def lap_(T, x, y, w, h, c, szel=None):
    T(x + 1, y + 1, w, h, '6a6478'); T(x, y, w, h, c)
    if szel: T(x, y, w, 1, szel); T(x, y + h - 1, w, 1, szel); T(x, y, 1, h, szel); T(x + w - 1, y, 1, h, szel)
def zold(T, x, y): lap_(T, x, y, 21, 31, '3a7454', 'e8dcc0'); fejes(T, x + 3, y + 2, '2c2a34', 'd8d0c4', 'a09a94', '45424e', 'f0ece0', 'bajusz'); T(x + 1, y + 19, 19, 11, 'e8dcc0'); magas(T, 'DR', x + 3, y + 21, 7, '3a7454'); T(x + 10, y + 27, 1, 1, '3a7454'); [T(x + 12, y + 21 + z * 3, 7 - z, 1, '7a9a84') for z in range(3)]
def krem(T, x, y): lap_(T, x, y, 21, 34, 'f0e6cc'); [magas(T, w, x + (21 - hos(w)) // 2, y + 3 + z * 10, 8, c) for z, (w, c) in enumerate((('HUN', '2c2a34'), ('TÁZIA', '2c2a34'), ('1990', 'c0483c')))]
def narancs(T, x, y):      # fametszet: valaki egy széket visz a hátán
    lap_(T, x, y, 21, 31, 'dc7c34'); K = '2c2430'
    T(x + 9, y + 10, 4, 4, K); T(x + 10, y + 14, 2, 1, K); T(x + 7, y + 15, 8, 2, K); T(x + 8, y + 17, 6, 4, K); T(x + 5, y + 9, 2, 6, K); T(x + 6, y + 14, 2, 2, K); T(x + 15, y + 9, 2, 6, K); T(x + 14, y + 14, 2, 2, K)
    T(x + 7, y + 21, 3, 3, K); T(x + 6, y + 23, 3, 3, K); T(x + 5, y + 25, 3, 1, K); T(x + 12, y + 21, 3, 3, K); T(x + 13, y + 23, 3, 3, K); T(x + 14, y + 25, 3, 1, K)
    T(x + 4, y + 7, 14, 2, 'f0d8a0'); T(x + 4, y + 2, 2, 6, 'f0d8a0'); T(x + 16, y + 2, 2, 6, 'f0d8a0'); T(x + 6, y + 4, 10, 1, 'f0d8a0'); T(x + 8, y + 17, 1, 4, '8a4a34'); T(x + 2, y + 27, 17, 1, K)
def kek(T, x, y): lap_(T, x, y, 21, 31, '88acc8'); fejes(T, x + 3, y + 3, '8a5a34', 'e0b498', 'b88870', 'a84a5c', 'f4ece0', 'dauer'); T(x, y + 20, 21, 11, 'f4ece0'); magas(T, '1990', x + 3, y + 22, 7, '3c5c84')
def tep(T, x, y, q, c): [T(x + a, y + b, w, 1, c) for a, b, w in q]      # letépett csík: a papír rostja látszik
# az átjáró pillérén, egymásra ragasztva
e(868, 188, 50, 26, 'a8a4b0'); e(868, 188, 50, 2, 'c8c4cc'); e(868, 190, 5, 24, '8a8698'); e(913, 190, 5, 24, 'bcb8c4'); e(866, 211, 54, 4, '8a8698'); [e(x, y, 1, 10, '948fa0') for x, y in ((889, 190), (902, 201), (880, 201))]; e(873, 200, 40, 1, '948fa0')      # előreálló kőlábazat: aki mögé ér, annak a lába sem látszik
zold(e, 870, 139); krem(e, 893, 137); tep(e, 870, 167, ((0, 0, 3), (0, 1, 5), (0, 2, 4), (0, 3, 7)), 'c8c4d0'); narancs(t, 843, 156)
# hirdetőoszlop a lámpa alatt
t(409, 142, 34, 3, '4c6e64'); t(413, 138, 26, 4, '5c8074'); t(419, 135, 14, 3, '4c6e64'); t(410, 145, 32, 59, 'b8ae9c'); t(410, 145, 4, 59, '948a80'); t(438, 145, 4, 59, 'ccc4b2'); t(408, 200, 36, 6, '6a6470'); t(408, 200, 36, 1, '8a8490')
kek(t, 411, 147); narancs(t, 420, 169); tep(t, 412, 176, ((0, 0, 6), (0, 1, 7), (0, 2, 4)), 'd8d0c0'); [t(410, y, 2, 1, '7c746c') for y in range(150, 198, 9)]
# az utca végén, a redőnyön ennyi maradt a zöldből
t(2432, 160, 21, 24, '708078'); fejes(t, 2435, 162, '5c5a62', '9c968e', '86807c', '64626a', 'a8a49c', 'bajusz'); tep(t, 2432, 178, ((0, 0, 21), (0, 1, 21), (0, 2, 21), (0, 3, 21), (0, 4, 21), (0, 5, 21)), '6c6a70'); tep(t, 2432, 177, ((0, 0, 4), (9, 0, 5), (18, 0, 3)), 'a8a49c'); tep(t, 2446, 160, ((0, 0, 7), (2, 1, 5), (3, 2, 4), (5, 3, 2)), '6c6a70')
A.im.save('art/setalo/utca.png', optimize=True); FE.im.save('art/setalo/feny.png', optimize=True); KO.im.crop((AX, 0, AV, 270)).save('art/setalo/kopas.png', optimize=True); EL.im.save('art/setalo/elol.png', optimize=True)
# --- a cégér: betűnként [x, szélesség]; sorok: kialudt, égő, fényudvar ---
SM = 72; B = Lap(AW, SM * 3); b = B.t; HOL = []; szk = '3c3440'
def betuk(pts_list, R, off, on, udv):
    for pts in pts_list:
        px = {(math.floor(a + i), math.floor(c + j)) for a, c in pts for i in range(-5, 6) for j in range(-5, 6) if i * i + j * j <= R * R}; x0 = min(a for a, _ in px); x1 = max(a for a, _ in px); HOL.append([x0, x1 - x0 + 1])
        for a, c in px: b(a + 1, c + 2, 1, 1, szk)
        yield pts, px
S1 = irott('Seagarden', 34, 46, 2.05); terkep = {}
def fest(pts, px, tel, off, on, udv, n):
    for a, c in px: b(a, c, 1, 1, off[0]); b(a, c + SM, 1, 1, on[0]); terkep.setdefault((a, c), n)
    for a, c in tel: b(a, c, 1, 1, off[1]); b(a, c + SM, 1, 1, on[1])
    for a in range(min(a for a, _ in px) - 7, max(a for a, _ in px) + 8):
        for c in range(0, SM):
            d = min((a - u) ** 2 + (c - v) ** 2 for u, v in px)
            if 0 < d < 49 and 0 <= a < AW: h = tuple(int(udv[i:i + 2], 16) for i in (0, 2, 4)); al = round(90 * (1 - d ** .5 / 7) ** 1.4); o = B.p[a, c + 2 * SM]; al > o[3] and B.p.__setitem__((a, c + 2 * SM), h + (al,))
n = 0
for pts, px in betuk(S1, 2.6, 0, 0, 0): fest(pts, px, {(math.floor(a + i), math.floor(c + j)) for a, c in pts for i in (0, 1) for j in (0, 1)}, ('6a6470', '9c969c'), ('e8b8a0', 'fffaf0'), 'ffd0b0', n); n += 1
# Áruház: ugyanaz a kézírás, rózsaszínben. Az Á a régi városi cégér nagy kezdőbetűjére hajaz (Virág, 2026-12-30): szív alakú hurok, benne egyenes szár, lent hegyben futnak össze.
AK = 2.75; AX0 = 324; AA = 48
Ah = sima([(24, 58), (12, 42), (2, 25), (3, 12), (14, 4), (28, 3), (39, 9), (44, 22), (47, 36), (51, 44), (57, 45), (64, 38)]); Asz = [(26 - 2 * z / 80, 4 + 54 * z / 80) for z in range(81)]; Ak = sima([(25, 33), (34, 29), (44, 29)]); Ae = [(49 + z * .15, 9 - z * .17) for z in range(40)]
S2 = [[(AX0 + a, b + 3) for a, b in Ah + Asz + Ak + Ae]] + irott('ruház', AX0 + 64, AA, AK)
for pts, px in betuk(S2, 2.9, 0, 0, 0): fest(pts, px, {(math.floor(a + i), math.floor(c + j)) for a, c in pts for i in (0, 1) for j in (0, 1)}, ('4e4454', '8a7484'), ('e0508c', 'ffe4f2'), 'ff60b8', n); n += 1
B.im.save('art/setalo/betuk.png', optimize=True); print('HOL', HOL, 'OSZL', OSZL)
