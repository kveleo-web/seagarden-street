"""A kocsi közelképei Virág GPT-rajzai szerint (2026-12-29), egyetlen képpontmérettel (Virág: „MIXEL!”): 240×135-ös rács, a játékban mindenütt kétszeres képpont.
A körvonal a rajz foltjaiból jön, simítva, és egyszer kerül a rácsra, ezért egyenletesek a lépcsői. Ami apró (szem, szemüveg, gomb, virág, tányér, kocsi), az közvetlenül a rácson készül.
Nagyítás nincs: nagyi mozdulata minden állásában külön, a rácson megrajzolt kép.
Futtatás a game/ mappából: python3 -I tools/kocsi_kozel.py <hat portré lapja> <nagyi a tányérral>
-> art/auto/papa_kozel.png, nagyi_kozel.png, nagyi_szemben.png (24 állás, alatta megharapva), nagyi_kinal.png (oldalról, 10 méret), hatar_or_kozel.png; tools/forras/kocsi_belul.png
Utána: auto_feny.py, szorny_kozel.py"""
import sys, math
import numpy as np
from PIL import Image, ImageDraw
from scipy.ndimage import gaussian_filter, map_coordinates
W, H = 240, 135
C = lambda c: tuple(int(c[i:i + 2], 16) for i in (0, 2, 4)) + (255,)
SOT, MENNY, FA, FAA, FAF, AJTO, CSIK, KERET, FEM, VAS = '32201e', '54382b', '7e4623', '69381d', '9b5d34', '43293b', '5e384f', '6f7090', '807898', '4e4c63'
BOR, BORA, BORS, LI, LIA, VIR, GAL, TAL, HAJ, HAJF, FEHER = 'cb8d79', 'ad6f5f', '88564d', '614371', '4c3355', 'bc5c96', 'cbbbb7', 'baaebf', '807898', '9e96b2', 'd9ced7'
class Vaszon:
    def __init__(s, w=W, h=H): s.im = Image.new('RGBA', (w, h)); s.d = ImageDraw.Draw(s.im); s.p = s.im.load()
    def t(s, x, y, w, h, c): s.d.rectangle((x, y, x + w - 1, y + h - 1), fill=C(c))
    def s(s, P, c): s.d.polygon([(round(x), round(y)) for x, y in P], fill=C(c))
    def e(s, x, y, a, b, c):      # ellipszis a rács közepeire mérve: szabályos lépcső
        for j in range(math.floor(y - b), math.ceil(y + b) + 1):
            q = 1 - ((j + .5 - y) / b) ** 2
            if q > 0:
                k = a * math.sqrt(q); x0, x1 = round(x - k), round(x + k)
                if x1 > x0: s.t(x0, j, x1 - x0, 1, c)
    def virag(s, x, y):
        for u, v in ((-1, -3), (-1, 1), (-3, -1), (1, -1)): s.t(x + u, y + v, 2, 2, VIR)
    def ra(s, im, x=0, y=0): s.im.alpha_composite(im, (x, y)); s.d = ImageDraw.Draw(s.im); s.p = s.im.load()

def kocsi():
    v = Vaszon(); t, s = v.t, v.s; t(0, 0, W, H, SOT); s([(0, 0), (239, 0), (239, 28), (170, 9), (0, 9)], MENNY)
    s([(46, 12), (169, 12), (182, 19), (212, 68), (41, 68)], KERET); A = [(48, 13), (168, 13), (180, 20), (208, 66), (43, 66)]
    k = Vaszon(); k.t(0, 0, W, 27, '192440'); k.t(0, 27, W, 21, '131a30'); k.t(0, 48, W, 30, '0f1527')
    for x in (55, 63): k.t(x, 30, 6, 6, '213251'); k.t(x + 2, 31, 3, 4, 'f3d394')
    k.t(61, 33, 2, 15, VAS); k.t(58, 37, 8, 1, VAS); k.t(58, 53, 8, 1, VAS); k.t(59, 57, 6, 1, VAS)
    for i in range(7): k.t(42 + i * 6, 48, 6, 2, 'ab475b' if i % 2 else 'cbbbb7')
    for x in (148, 171): k.s([(x - 1, 32), (x + 12, 32), (x + 15, 44), (x + 12, 49), (x - 1, 49), (x - 3, 44)], '213251'); k.t(x, 32, 12, 1, 'd5c5bf')
    k.t(171, 40, 6, 10, 'f3d394'); k.t(173, 42, 2, 8, '192440'); k.t(172, 55, 5, 1, 'caad9a'); k.t(173, 60, 3, 1, 'caad9a')
    m = Image.new('L', (W, H)); ImageDraw.Draw(m).polygon(A, fill=255); v.im.paste(k.im, (0, 0), m); v.d = ImageDraw.Draw(v.im)
    t(40, 71, 173, 64, AJTO); t(41, 69, 172, 2, CSIK); t(44, 73, 162, 1, SOT)
    t(33, 13, 2, 73, VAS); t(32, 9, 4, 4, KERET); t(32, 86, 4, 6, VAS); t(33, 88, 2, 2, '96364c')
    t(49, 80, 5, 5, FEM); t(51, 82, 1, 1, AJTO)
    for i in range(4): t(54 + i * 2, 84 + i, 3, 2, FEM)
    t(58, 88, 5, 2, SOT)
    s([(0, 18), (18, 18), (20, 20), (20, 37), (18, 39), (0, 39)], FA); t(0, 18, 18, 1, FAF); t(9, 40, 3, 5, FEM); s([(0, 45), (22, 45), (27, 52), (29, 134), (0, 134)], FA); t(0, 45, 22, 2, FAF)
    s([(205, 72), (239, 72), (239, 134), (192, 134), (194, 100), (197, 80)], FA); t(205, 72, 35, 2, FAF)
    for x, y in ((8, 52), (18, 52), (205, 79), (214, 79), (223, 79), (232, 79)): t(x, y, 1, 90, FAA)
    return v.im

# --- a rajz foltjai: minden szín külön mező, elsimítva; a rács a mezők közül a legerősebbet veszi ---
class Mezo:
    def __init__(s, A, m, szinek, sigma):      # szinek: név -> szín a rajzon
        s.n = list(szinek); Q = np.array([C(c)[:3] for c in szinek.values()], float); l = ((A[..., None, :3] - Q) ** 2).sum(-1).argmin(-1)
        s.f = np.stack([gaussian_filter((m & (l == i)).astype(np.float32), sigma) for i in range(len(Q))] + [gaussian_filter((~m).astype(np.float32), sigma)])
    def racs(s, X, Y):      # X, Y: a rajz pontjai
        g = np.stack([map_coordinates(f, [Y - .5, X - .5], order=1, cval=0) for f in s.f]); g[-1][(X < 0) | (Y < 0) | (X >= s.f.shape[2]) | (Y >= s.f.shape[1])] = 9
        return g.argmax(0)
    def kep(s, l, pal):
        o = np.zeros(l.shape + (4,), np.uint8)
        for i, n in enumerate(s.n):
            if n in pal: o[l == i] = C(pal[n])
        return Image.fromarray(o)
def olvas(p): im = Image.open(p).convert('RGBA'); return np.asarray(im).astype(float)
def kozepek(w, h, c, x0=0, y0=0): Y, X = np.mgrid[:h, :w]; return x0 + (X + .5) * c, y0 + (Y + .5) * c

# --- nagyi ---
N = olvas(sys.argv[2]); K = N.shape[1] / W; NY, NX = np.mgrid[:N.shape[0], :N.shape[1]] / K
SZ = dict(haj=HAJ, hajf=HAJF, bor=BOR, bora=BORA, bork='c48674', bors=BORS, ruha=LI, ruha2='5c3e67', ruha3=LIA, vir=VIR, gal=GAL, tal=TAL, feher=FEHER, sot=SOT, ajto=AJTO, menny=MENNY, fa=FA, fa2=FAA, fa3=FAF, ker=KERET, ej='192440', ej2='131a30', ej3='0f1527', ej4='213251', csik=CSIK, piros='ab475b', piros2='96364c', kenyer='caad9a', sarga='f3d394', zold='70754c', vas=VAS, sarga2='ca8838')
Q = np.array([C(c)[:3] for c in SZ.values()], float); L = np.empty(N.shape[:2], int)
for i in range(0, N.shape[0], 64): L[i:i + 64] = ((N[i:i + 64, :, None, :3] - Q) ** 2).sum(-1).argmin(-1)
van = lambda *n: np.isin(L, [list(SZ).index(q) for q in n])
def sima(m, sg=1.15): return gaussian_filter(m.astype(np.float32), sg * K)
def mint(f, X, Y): return map_coordinates(f, [Y * K - .5, X * K - .5], order=1, cval=0)
GX, GY = kozepek(W, H, 1)
fej = (NY < 68) & (NX > 80) & (NX < 158)
hajm = fej & van('haj', 'hajf') & ~((NX > 101) & (NX < 137) & (NY > 28)); arcm = (NX > 98) & (NX < 141) & (NY > 23) & (NY < 72) & ~hajm & ((NY < 61) | van('bor', 'bora', 'bork', 'bors'))
def fejkep():
    v = Vaszon(); o = v.p
    H1, B1, F1 = (mint(sima(m), GX, GY) for m in (hajm, arcm | (fej & (NX > 101) & (NX < 137) & (NY > 28) & (NY < 61)), hajm & van('hajf')))
    for y in range(74):
        for x in range(78, 160):
            if B1[y, x] > .5 and B1[y, x] >= H1[y, x]: o[x, y] = C(BOR)
            elif H1[y, x] > .5 or (H1[y, x] + B1[y, x] > .5 and H1[y, x] > .2): o[x, y] = C(HAJF if F1[y, x] > .5 else HAJ)
    # az arc jobb szélén egyetlen árnyékforma, az áll alatt a nyakba fut
    for y in range(24, 74):
        for x in range(99, 142):
            if o[x, y] == C(BOR) and (y > 62 + (1 if abs(x - 120) < 8 else 0) or x > np.interp(y, [24, 27, 50, 57, 62], [134, 136, 136, 133, 126])): o[x, y] = C(BORA)
    for x in (104, 126): v.t(x, 33, 9, 2, HAJ)
    for x in (101, 122): v.t(x + 1, 36, 12, 1, GAL); v.t(x + 1, 44, 12, 1, GAL); v.t(x, 37, 1, 7, GAL); v.t(x + 13, 37, 1, 7, GAL); v.t(x + 5, 38, 5, 3, SOT)
    v.t(115, 39, 7, 1, GAL); v.t(116, 47, 7, 2, BORA); v.t(115, 55, 10, 2, 'ab475b'); v.t(125, 54, 1, 2, 'ab475b')
    return v.im
VT = Vaszon(); VT.ra(kocsi()); ures = VT.im.copy(); ures.convert('RGB').save('tools/forras/kocsi_belul.png')
VT.s([(86, 71), (153, 71), (155, 74), (155, 134), (84, 134), (84, 74)], LI); VT.t(87, 90, 2, 45, LIA); VT.t(151, 90, 2, 45, LIA)
VT.ra(fejkep())
for j in (0, 1): F = lambda P: [(239 - x if j else x, y) for x, y in P]; VT.s(F([(103, 69), (113, 69), (118, 73), (116, 77), (107, 77), (102, 73)]), GAL)
for y in range(80, 135, 7): VT.t(119, y, 3, 2, GAL)
for x, y in ((92, 80), (102, 88), (96, 101), (108, 112), (98, 124)): VT.virag(x, y); VT.virag(240 - x, y)
VT.im.resize((480, 270), 0).save('art/auto/nagyi_kozel.png', optimize=True)

# a mozdulat: le = ennyivel van lejjebb a tányér, m = ennyivel közelebb (nagyobb); a ruhaujj a vállánál rögzül
kez = (NY > 99.5) & (NY < 129) & van('bor', 'bora', 'bork', 'bors') & ((abs(NX - 120) > 28) | (NY > 121)) & (abs(NX - 120) < 50)
manzs = (NY > 107) & (NY < 126) & van('gal', 'feher') & (abs(NX - 120) > 41) & (abs(NX - 120) < 57)
ujj = (NY > 70.5) & van('ruha', 'ruha2', 'ruha3', 'vir', 'csik') & (abs(NX - 120) > 35) & ((NX > 37) | (NY > 110)) & (NX > 37) & (NX < 203)
def egyoldal(m):      # a bal kar a tisztább: a jobb a tükörképe
    m = m & (NX < 120); return m | m[:, ::-1]
KEZ, KEZA, MANZS, UJJ = (sima(egyoldal(m), g) for m, g in ((kez, .8), (kez & van('bora', 'bors'), .8), (manzs, .8), (ujj | manzs | ((abs(NX - 120) > 50) & kez) | ((NY > 71) & (abs(NX - 120) > 35) & (abs(NX - 120) < 37)), 1.4)))
KX, KY = 120, 107
def tanyer(v, x, y, m, harapott):
    E = lambda a, b, r, q, c: v.e(x + a * m, y + b * m, r * m, q * m, c)
    E(0, 2, 36, 15, KERET); E(0, 0, 36, 15, TAL)
    w = Vaszon(v.im.width, v.im.height); F = lambda a, b, r, q, c: w.e(x + a * m, y + b * m, r * m, q * m, c)
    F(0, 1.5, 29, 10.5, FAA); F(0, -2, 29, 10.5, FAF); F(0, -2.5, 26.5, 8.8, 'caad9a')
    for a, b, r, q in ((-15, -5.5, 9.5, 5), (15.5, -5.5, 9, 5), (0, 1, 9, 4.6)): F(a, b, r, q, '96364c'); F(a, b - .8, r - 1.6, q - 1.2, 'ab475b')
    for a, b in ((0, -8), (13.5, 1)): F(a, b, 7.5, 3.9, FEHER); F(a, b, 3, 1.8, 'ca8838')
    F(-13, 2.5, 5, 2.2, '70754c')
    if harapott:
        a = np.asarray(w.im).copy(); Y, X = np.mgrid[:a.shape[0], :a.shape[1]] + .5
        def lyuk(n): return np.any([((X - x - u * m) / (r + n)) ** 2 + ((Y - y - z * m) / (q + n)) ** 2 < 1 for u, z, r, q in ((-8, 12, 7 * m, 6 * m), (1, 11, 9 * m, 8 * m), (10, 12, 7 * m, 6 * m))], 0)
        a[lyuk(2) & (a[..., 3] > 0)] = C('caad9a'); a[lyuk(0)] = 0; w = Vaszon(v.im.width, v.im.height); w.ra(Image.fromarray(a))
    v.ra(w.im)
def kezek(v, x, y, m, bal=False):
    h, w = v.im.height, v.im.width; Y, X = np.mgrid[:h, :w] + .5; qx, qy = KX + (X - x) / m, KY + (Y - y) / m
    kz, ka, mz = (mint(f, qx, qy) for f in (KEZ, KEZA, MANZS)); jo = (qx < 120) if bal else np.ones_like(qx, bool); o = v.p
    for j, i in zip(*np.nonzero(((kz > .5) | (mz > .5)) & jo)): o[int(i), int(j)] = C(GAL if mz[j, i] > kz[j, i] else BORA if ka[j, i] > .42 else BOR)
def ruhaujj(v, le, m):
    y1 = 98 + le; a, b = 52 * m, 83 + 40 * (m - 1)
    qy = np.where(GY < 78, GY, np.where(GY < y1, 78 + (GY - 78) * 20 / (y1 - 78), GY - le)); d = abs(GX - 120)
    x = np.where(d < a, d / m, 52 + (d - a) * 31 / (b - a)); qx = 120 + np.sign(GX - 120) * (d + (x - d) * np.clip((qy - 78) / 20, 0, 1)); f = mint(UJJ, qx, qy); o = v.p
    for j, i in zip(*np.nonzero((f > .5) & (GY > 71) & (d > 34) )): o[int(i), int(j)] = C(LI)
    def hova(x, y):
        d = 120 - x; t = min(1, max(0, (y - 78) / 20)); e = d * m if d < 52 else a + (d - 52) * (b - a) / 31
        return round(120 - (d + (e - d) * t)), round(y if y < 78 else 78 + (y - 78) * (y1 - 78) / 20 if y < 98 else y + le)
    for x, y in ((79, 88), (66, 98), (47, 113), (56, 121)): x, y = hova(x, y); v.virag(x, y); v.virag(240 - x, y)
    x, y = hova(52, 107); x2, _ = hova(66, 107); v.t(x, y, x2 - x, 1, LIA); v.t(240 - x2, y, x2 - x, 1, LIA)
ALL = 24; lap = Image.new('RGBA', (W * 6, H * 8))
for n in range(ALL):
    u = n / 8; le, m = (16 * (1 - u), 1) if u < 1 else (-(u - 1) * 5 / 1.875 * 2, 1 + (u - 1) / 1.875 * .36); le = round(le)
    for b in (0, 1):
        v = Vaszon(); ruhaujj(v, le, m); tanyer(v, KX, KY + le, m, b); kezek(v, KX, KY + le, m); lap.paste(v.im, (n % 6 * W, (n // 6 + b * 4) * H))
lap.save('art/auto/nagyi_szemben.png', optimize=True)
lap = Image.new('RGBA', (200 * 2, 100 * 10))      # oldalról: a tányér közepe a cellában (110, 44)
for n in range(10):
    for b in (0, 1): v = Vaszon(200, 100); m = 1 + n * .085; tanyer(v, 110, 44, m, b); kezek(v, 110, 44, m, True); lap.paste(v.im, (b * 200, n * 100))
lap.save('art/auto/nagyi_kinal.png', optimize=True)

# --- papa és az őr a hat portré lapjáról ---
A = olvas(sys.argv[1])
def portre(x0, y0, x1, y1, szinek, c):
    q = A[y0:y1, x0:x1]; m = Mezo(q, q[..., 3] > 150, szinek, 8.5); w, h = int((x1 - x0) / c), int((y1 - y0) / c); X, Y = kozepek(w, h, c); return m, m.racs(X, Y)
P_ = dict(kalap='8f5529', kalaps='6e4024', szalag='3c2824', bor='ca9676', borar='ad765c', nyak='94604b', haj='9a9ba8', hajs='7e7e8b', pul='697142', puls='4e5632')
c = 3.55; m, l = portre(130, 34, 460, 480, P_, c); i = {n: k for k, n in enumerate(m.n)}; w, h = l.shape[::-1]
bork = np.isin(l, [i['bor'], i['borar'], i['nyak']]); G = lambda P: [((x - 130) / c, (y - 34) / c) for x, y in P]
z = Image.new('L', (w, h), 1); d = ImageDraw.Draw(z)      # három lapos bőrfolt, egyenes határral; a fül világos
d.polygon(G([(130, 150), (288, 150), (290, 196), (280, 235), (200, 316), (130, 330)]), fill=0); d.polygon(G([(228, 318), (300, 298), (345, 262), (360, 345), (225, 345)]), fill=2); d.polygon(G([(301, 206), (326, 206), (326, 232), (314, 244), (301, 236)]), fill=0)
l[bork] = np.array([i['bor'], i['borar'], i['nyak']])[np.asarray(z)][bork]
# a kalap: fény és árnyék egyenes, a szalag vízszintes; fölötte csak kalap lehet
Yl, Xl = kozepek(w, h, c, 130, 34)[1], kozepek(w, h, c, 130, 34)[0]
f = (l < len(m.n)) & (Yl < 184) & ~bork & ~np.isin(l, [i['haj'], i['hajs']]); l[f] = i['kalap']; l[f & (((Yl < 148) & (Xl > np.interp(Yl, [40, 70, 100, 131], [302, 318, 316, 302]))) | ((Yl > 160) & (Xl > 186)))] = i['kalaps']; l[f & (Yl > 131) & (Yl < 148)] = i['szalag']
f = np.isin(l, [i['haj'], i['hajs']]); l[f] = i['haj']; l[f & (Xl > 349)] = i['hajs']
f = (Yl > 318) & np.isin(l, [i[n] for n in ('pul', 'puls', 'kalap', 'kalaps', 'szalag', 'haj', 'hajs')]); l[f] = i['pul']; l[f & (Xl > np.interp(Yl, [330, 400, 440], [312, 372, 380]))] = i['puls']
pal = dict(kalap='8c4e28', kalaps='6b3a22', szalag='3a2423', bor=BOR, borar=BORA, nyak='965a4e', haj='968fa4', hajs='7a7488', pul='676640', puls='4c4d32')
v = Vaszon(w, 127); f = m.kep(l, pal); v.ra(f); v.ra(f.crop((0, h - 1, w, h)).resize((w, 127 - h), 0), 0, h); T = lambda x, y, a, b, c_: v.t(round((x - 130) / c), round((y - 34) / c), a, b, c_)
T(193, 192, 9, 2, pal['hajs']); T(199, 210, 5, 3, SOT); T(169, 241, 5, 2, BORA); T(170, 267, 10, 2, BORS)
T(237, 351, 34, 2, pal['puls'])
for a in range(7): T(277 + a * 4, 432 - a * 5, 2, 2, pal['puls'])
T(277, 432, 2, 40, pal['puls'])
k = Vaszon(); k.ra(ures); k.ra(v.im, 74, 8); k.im.resize((480, 270), 0).save('art/auto/papa_kozel.png', optimize=True)

O_ = dict(sapka='383a45', ellen='1f2126', bor='c69276', borar='aa755c', nyak='a06d57', haj='3a2622', jel='cd9a48', gall='c8c4b8', nykend='2f3657', kabat='34353e', kabats='292b31', bajusz='352420')
c = 5.6; m, l = portre(1060, 36, 1470, 480, O_, c); i = {n: k for k, n in enumerate(m.n)}; w, h = l.shape[::-1]; X, Y = kozepek(w, h, c, 1060, 36); r = l.copy(); be = l < len(m.n)
bork = np.isin(l, [i[n] for n in ('bor', 'borar', 'nyak')]) | (be & (Y > 166) & (Y < 300) & (abs(X - 1270) < 74))
sap = be & (Y < 164); r[sap] = i['sapka']; r[sap & (Y > 117)] = i['ellen']; r[bork & ~sap] = i['bor']; r[bork & ~sap & (X > 1310)] = i['borar']; r[bork & (Y > 290)] = i['nyak']
hj = be & (Y > 160) & (Y < 192) & (abs(X - 1270) > 69); r[hj] = i['haj']
kb = be & (Y > 322) & ~np.isin(l, [i['gall'], i['nyak'], i['bor'], i['borar']]); r[kb] = i['kabat']; r[kb & (X > np.interp(Y, [322, 390], [1312, 1361]))] = i['kabats']
v = Vaszon(w, 91); f = m.kep(r, O_); v.ra(f); v.ra(f.crop((0, h - 1, w, h)).resize((w, 91 - h), 0), 0, h); T = lambda x, y, a, b, q: v.t(round((x - 1060) / c), round((y - 36) / c), a, b, q); U = lambda P, q: v.s([((x - 1060) / c, (y - 36) / c) for x, y in P], q)
U([(1217, 308), (1236, 312), (1254, 330), (1254, 356), (1240, 350)], 'c8c4b8'); U([(1323, 308), (1304, 312), (1286, 330), (1286, 356), (1300, 350)], 'c8c4b8'); T(1254, 326, 6, 60, '2f3657')
T(1262, 92, 3, 5, 'cd9a48'); T(1256, 97, 5, 3, 'cd9a48')
for x in (1216, 1292): T(x, 174, 6, 1, '6b4634'); T(x + 8, 194, 3, 2, '352420')
T(1258, 222, 5, 2, 'aa755c'); T(1242, 238, 10, 2, '352420'); T(1231, 249, 14, 2, '352420'); T(1254, 266, 6, 1, 'a4685a')
o = Image.new('RGBA', (200, 200)); f = v.im.resize((w * 2, 182), 0); o.paste(f, (100 - w // 2 * 2, 18)); o.save('art/auto/hatar_or_kozel.png')
