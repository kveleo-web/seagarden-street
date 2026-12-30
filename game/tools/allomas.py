"""A kisállomás (scripts/vonat.gd, _allomas) -> art/vonat/allomas*.png. Futtatás a game/ mappából: python3 tools/allomas.py (a robogo.py után)
Virág, 2026-12-30: „Mehet az állomás”, a saját képei alapján, nevek nélkül. Balról a vágányok (vízdaru, őrház, magányos motorkocsi, ütközőbak), középen az épület, jobbra a tér, ahol apu vár.
Nappali színekkel készül, az éjszakát és a lámpafényt a végén számoljuk rá, lapos fokozatokban. allomas.png: ég minden lámpa; allomas_keso.png: már csak a peronlámpa. allomas_messze.png: lassan megy."""
import math, random, re
import numpy as np
from PIL import Image
sz = open('tools/hazaut.py').read(); exec(sz[:sz.index('# --- ég: ugyanazok')]); r = random.Random(26)
cg = open('tools/cegres.py').read(); exec(cg[cg.index("EK = {"):cg.index('def sor(')])
st = open('tools/setalo.py').read(); exec(st[st.index('def tomb('):st.index('IR = {')])
W, F = 1200, 204      # F: a falak alja; a járda 204–246
def kivil(im, f):      # a képpontokat egyenként átszínezi: f(rgb float tömb, x, y)
    a = np.array(im).astype(float); y, x = np.mgrid[0:a.shape[0], 0:a.shape[1]]; a[..., :3] = f(a[..., :3], x, y).clip(0, 255); return Image.fromarray(a.round().astype('uint8')).copy()
EJ = np.array([.30, .34, .54])
# --- messze: panelek, hagymatornyos kis templom, mellette a ferdén levágott, fehér, íves torony, gyárkémény ---
M = Lap(760, 270); q = M.t; jm, lm = eszkoz(M)
for i in range(760): h = 160 + 6 * math.sin(i / 80) + 2 * math.sin(i / 19); q(i, h, 1, 110, '6c7c88')
FENY = []
def panel(x, y, w, sotet='8a90a0'):
    q(x, y, w, 180 - y, sotet); q(x, y, 4, 180 - y, '747a8c')
    for a in range(x + 8, x + w - 6, 10):
        for b in range(y + 6, 168, 10): q(a, b, 5, 5, '545a70'); r.random() < .12 and FENY.append((a, b, 5, 5))
panel(30, 112, 74); panel(118, 96, 44); panel(560, 108, 80); panel(652, 118, 52)
q(250, 92, 7, 74, 'a08c8c'); q(250, 92, 2, 74, 'bca4a0'); q(250, 98, 7, 4, 'a85a50')
X = 470; q(X, 128, 46, 48, 'c8ccd0'); q(X, 128, 8, 48, 'a0a6b0'); [q(X - 3 + k, 128 - k, 52 - 2 * k, 1, '8c5a50') for k in range(14)]      # templomhajó
q(X - 18, 106, 20, 70, 'd4d8d8'); q(X - 18, 106, 5, 70, 'a8aeb8'); q(X - 11, 114, 6, 12, '4c5468')
for j, w in enumerate((1, 1, 2, 3, 5, 7, 9, 10, 11, 11, 10, 8, 7, 8, 10, 11)): q(X - 8 - w, 90 + j, 2 * w, 1, '7c5048'); q(X - 8, 90 + j, w, 1, '94645a')
q(X - 9, 82, 1, 9, '4c5468'); q(X - 11, 85, 5, 1, '4c5468')
X = 452
for j in range(74): w = 11 + 9 * (j / 74) ** 2; x = X + 76 - 9 * (1 - j / 74) ** 2; y = 102 + j; q(x - w / 2, y, w, 1, 'dce0e0'); q(x - w / 2, y, w * .35, 1, 'aab0ba')
for k in range(9): q(X + 61 + k, 102 - k, 12 - k, 1, 'dce0e0'); q(X + 61 + k, 102 - k, 1, 1, 'aab0ba')
for x, a, b in ((10, 34, 16), (190, 44, 18), (330, 40, 14), (500, 46, 18), (700, 60, 20)): lm(x, 168, a, b, ('48584c', '566a54', '64785a', '74865e'), 200, (x, 190))
im = kivil(M.im, lambda a, x, y: a * EJ * .82 + np.array([10, 12, 26])); p = im.load()
for a, b, w, h in FENY: [im.putpixel((a + i, b + j), (214, 158, 84, 255) if j < 3 else (184, 122, 62, 255)) for i in range(w) for j in range(h)]
im.save('art/vonat/allomas_messze.png', optimize=True)
# --- közel ---
L = Lap(W, 270); t = L.t; jegenye, lomb = eszkoz(L)
for i in range(W): h = 178 + 1.6 * math.sin(i / 37) + math.sin(i / 11); t(i, h, 1, 40, '66764a')
# a kis fehér őrház: emelet, piros erkély, rajta a névtábla
X = 352; t(X, 78, 92, 104, 'd8dcd8'); t(X, 78, 16, 104, 'a8aeb4'); t(X, 134, 92, 2, 'b0b4b8')
for j in range(16): t(X - 7 + (15 - j) * .8, 62 + j, 106 - (15 - j) * 1.6, 1, '7c4a42' if j % 5 < 4 else '64383a')
t(X - 8, 77, 108, 3, '4c3438')
for x in (X + 14, X + 58): t(x - 2, 90, 24, 32, 'b86050'); t(x, 92, 20, 28, '4c5a68'); t(x + 9, 92, 2, 28, 'b86050'); t(x, 103, 20, 1, 'b86050')
t(X - 6, 122, 104, 3, '9c4a44'); [t(X - 6 + k * 5, 108, 1, 14, 'c05a4e') for k in range(21)]; t(X - 6, 107, 104, 2, 'c05a4e')
t(X + 10, 142, 14, 40, '6a7c88'); t(X + 12, 144, 10, 36, '7c909a'); t(X + 60, 146, 20, 18, 'b86050'); t(X + 62, 148, 16, 14, '4c5a68')
t(X + 1, 110, 90, 13, '2c5a9c'); t(X + 1, 110, 90, 1, '5c86bc'); tomb(t, 'SEAGARDEN', X + 6, 113, 7, 7, 2, 1, 2, 'ecece0')
# vágányok: kavics, rozsdás sínek, gyom; a hátsó vágány az ütközőbaknál ér véget
for y0, y1 in ((176, 184), (188, 204)):
    t(0, y0, 540, y1 - y0, '847c78'); [t(r.randrange(0, 540), r.randrange(y0, y1), r.randrange(1, 4), 1, r.choice(['6c6664', '9c948c', '746a64'])) for _ in range(420)]
for x in range(4, 540, 11): t(x, 192, 7, 9, '6a5648'); t(x, 192, 7, 1, '84705c')
for x in range(70, 540, 9): t(x, 178, 6, 4, '6a5648')
for y, c, v in ((178, 'a08878', 70), (182, 'a08878', 70), (192, 'b0a49c', 0), (200, 'b0a49c', 0)): t(v, y, 540 - v, 1, c); t(v, y + 1, 540 - v, 1, '5c4a44')
t(0, 184, 540, 5, '66764a'); [t(r.randrange(0, 540), r.randrange(180, 189), 1, r.randrange(3, 8), r.choice(['7c8c50', '566840', '9c9a58'])) for _ in range(190)]
t(62, 160, 5, 24, '4c4854'); t(76, 164, 4, 20, '4c4854'); t(56, 160, 30, 9, 'd8b040'); [t(57 + k * 7, 160, 3, 9, '3a3640') for k in range(4)]; t(54, 162, 3, 5, '6c6874'); [t(48 + k * 5, 172 + k % 2 * 3, 2, 12, '7c8c50') for k in range(9)]
# vízdaru: rozsdás oszlop, lehajló kar
X = 292; t(X, 98, 9, 84, '8c5c48'); t(X, 98, 3, 84, 'a87258'); t(X + 7, 98, 2, 84, '64403a'); t(X - 3, 174, 15, 8, '6c4c42'); t(X - 2, 126, 13, 3, '64403a'); t(X - 2, 94, 13, 5, '7c5044')
for k in range(46): t(X - k, 99 + max(0, k - 34) ** 1.6 * .6, 1, 6, '8c5c48'); t(X - k, 99 + max(0, k - 34) ** 1.6 * .6, 1, 1, 'a87258')
t(X - 50, 130, 8, 12, '7c5044'); t(X - 47, 142, 2, 7, '4c3c3a'); t(X + 14, 128, 1, 16, '4c3c3a'); L.ell(X + 14, 126, 4, 4, '8c5c48')
# magányos motorkocsi a hátsó vágányon, sötéten
X = 100; t(X + 3, 138, 146, 38, 'c04a3c'); t(X, 144, 152, 32, 'c04a3c'); t(X + 3, 138, 146, 4, 'd8d4c0'); t(X, 160, 152, 5, 'e0b848'); t(X + 8, 134, 134, 4, '8c8a90'); t(X + 50, 131, 30, 3, '74727c'); t(X, 144, 2, 32, '8c342e'); t(X + 150, 144, 2, 32, '8c342e'); t(X + 6, 176, 140, 4, '3a3640')
for a, w in ((26, 22), (51, 22), (76, 22), (101, 22)): t(X + a, 145, w, 12, '3c4a5a'); t(X + a, 145, w, 3, '54687a'); t(X + a + w // 2, 145, 1, 12, '8c342e')
t(X + 2, 145, 9, 13, '3c4a5a'); t(X + 141, 145, 9, 13, '3c4a5a')
for a in (13, 127): t(X + a, 142, 11, 34, 'a83e34'); t(X + a + 2, 145, 7, 13, '3c4a5a')
[L.ell(X + k, 179, 4, 4, '2c2a34') for k in (20, 34, 116, 130)]
X = 24; t(X - 3, 166, 11, 18, 'c8c8c4'); t(X - 3, 166, 3, 18, '9c9ca0'); [t(X + 1 + (78 - j) // 26, 88 + j, 4, 1, 'c8443c' if j // 10 % 2 else 'e8e4d8') for j in range(82)]; t(X - 6, 168, 5, 9, '4c4854')      # sorompó, égnek állva
# --- az épület ---
BX, BV = 516, 868; K = (BX + BV) // 2; FAL, FAA, KER = 'e4d8b8', 'c8b898', 'e0b080'
def tegla(x, y, w, h):
    t(x, y, w, h, '6c4a4a')
    for j in range(0, h, 4):
        for i in range(-8 + j // 4 % 2 * 4, w, 8): a = max(0, i); b = min(w, i + 7); b > a and t(x + a, y + j, b - a, 3, r.choice(('5c3e42', '64464a', '5c3e42', '785250')))
tegla(K - 66, 38, 132, 22); tegla(K - 40, 22, 80, 38); t(K - 68, 36, 28, 2, '8c6460'); t(K + 40, 36, 28, 2, '8c6460'); t(K - 42, 20, 84, 2, '8c6460')      # lépcsős téglatömb a tetőn
L.ell(K, 41, 12, 12, '8c6460'); L.ell(K, 41, 9, 9, '2c3040'); t(K, 33, 1, 17, '6c4a4a'); t(K - 8, 41, 17, 1, '6c4a4a')      # kerek ablak
t(BX, 66, BV - BX, F - 66, FAL); t(BX - 16, 56, BV - BX + 32, 4, 'a85044'); t(BX - 16, 60, BV - BX + 32, 5, '8c3c38'); t(BX - 16, 65, BV - BX + 32, 2, '5c2c30'); t(BX, 67, BV - BX, 4, FAA)      # széles, mélyvörös eresz
for x in (BX, BV - 34): tegla(x, 74, 34, 46); tegla(x, 136, 34, 62)
t(BX - 4, 126, BV - BX + 8, 4, KER); t(BX - 4, 130, BV - BX + 8, 2, 'a87c60'); t(BX, 198, BV - BX, 6, '9c8478')
for x, y, w, h in ((560, 98, 2, 16), (790, 178, 26, 6), (616, 188, 22, 5)): t(x, y, w, h, FAA)
def abl(x, y, w, h, c='4a5868'):
    t(x - 4, y - 4, w + 8, h + 8, KER); t(x - 4, y - 4, 1, h + 8, 'b08864'); t(x - 2, y - 2, w + 4, h + 4, '9c5c3c'); t(x, y, w, h, c); t(x, y, w, 4, '34404e'); t(x, y + h * .4, w, 2, '9c5c3c'); t(x - 5, y + h + 3, w + 10, 2, 'f0e0b8')
for x in (K - 112, K - 50, K + 28, K + 90): abl(x, 80, 22, 34)
t(K - 63, 120, 126, 15, '2454a4'); t(K - 63, 120, 126, 1, '5c88cc'); t(K - 63, 134, 126, 1, '1c3c7c'); tomb(t, 'VASÚTÁLLOMÁS', K - 58, 125, 8, 7, 2, 1, 2, 'f0f0e4')
[t(x, 138, 7, 5, '8c7c70') for x in (K - 128, K - 74, K + 64)]      # szellőzőrácsok
L.ell(K, 146, 9, 9, '4c4854'); L.ell(K, 146, 7, 7, 'f0ecd8'); [t(K + round(6 * math.sin(a * math.pi / 6)), 146 - round(6 * math.cos(a * math.pi / 6)), 1, 1, '6c6874') for a in range(12)]; t(K, 142, 1, 5, '2c2a34'); t(K - 3, 146, 4, 1, '2c2a34')
# bejárat: üvegajtó, mögötte a váróterem
t(K - 34, 158, 68, 40, KER); t(K - 34, 158, 1, 40, 'b08864'); t(K - 30, 161, 60, 37, '7c4a38'); t(K - 28, 163, 56, 35, 'd8b87c'); t(K - 28, 188, 56, 10, 'a8845c'); t(K - 22, 182, 18, 2, 'ece4d0'); t(K - 22, 178, 18, 2, 'ece4d0'); t(K - 21, 184, 2, 7, '4c4854'); t(K - 7, 184, 2, 7, '4c4854')      # lécpad
t(K + 6, 172, 14, 10, '5c4a44'); t(K + 6, 169, 14, 2, '2454a4'); [t(K + 7 + k * 3, 172, 1, 10, '8c8078') for k in range(5)]      # rácsos, üres árusablak
for x in (K - 15, K - 1, K + 13): t(x, 163, 2, 35, '7c4a38')
t(K - 28, 166, 56, 1, '7c4a38')
# a büfé: ép tábla, mögötte sötét, üres helyiség
X = K - 128; t(X - 3, 162, 64, 34, KER); t(X, 165, 58, 28, '7c4a38'); t(X + 2, 167, 54, 24, '262c3a'); t(X + 2, 184, 54, 2, '3c4454'); t(X + 8, 176, 10, 8, '343c4a'); t(X + 40, 172, 1, 12, '3c4454'); t(X + 37, 171, 7, 2, '3c4454'); t(X + 28, 165, 2, 28, '7c4a38'); t(X - 5, 194, 68, 2, 'f0e0b8')
t(X - 1, 147, 60, 12, 'f0ead4'); t(X - 1, 158, 60, 1, 'b0a48c'); tomb(t, 'BÜFÉ', X + 12, 151, 7, 7, 2, 1, 2, 'b03a34')
abl(K + 76, 164, 26, 26, '2c3444'); t(K + 78, 170, 9, 12, 'd8ccb0'); t(K + 90, 168, 9, 13, 'c89a84'); t(K + 79, 172, 7, 3, '8c5048'); t(K + 91, 173, 7, 1, '7c6c64')      # kifakult plakátok az üveg mögött
# lépcső, virágtartók
for k in range(3): t(K - 42 - k * 4, 198 + k * 3, 84 + k * 8, 3, 'b8aca0'); t(K - 42 - k * 4, 198 + k * 3, 84 + k * 8, 1, 'dcd0c0')
for x in (K - 72, K + 72):
    for j in range(12): w = 15 - j * .35; t(x - w, 197 + j, 2 * w, 1, 'a8a098' if j else 'd0c8bc'); t(x - w, 197 + j, w * .5, 1, '8c847e')
    for a, b, m, c in ((-8, 193, 5, '4c5830'), (7, 193, 5, '4c5830'), (0, 191, 7, '56643a'), (-5, 192, 4, '6c783e'), (5, 190, 4, '6c783e'), (-1, 188, 3, '8c8c48')): L.ell(x + a, b, m, m * .8, c)
    [t(x + a, b, 2, 2, 'c0605c') for a, b in ((-9, 190), (-3, 186), (3, 190), (8, 188))]
# --- a tér: hullámos tetejű betonkerítés ovális lyukakkal, mögötte kopasz gyümölcsfák, elöl a nagy hársfa ---
for x, a, b in ((990, 30, 20), (1062, 26, 17), (1150, 34, 22)): lomb(x, 148, a, b, ('4a4c3c', '5c5c40', '74683e', '94783e'), 160, (x, 186))
for i in range(BV + 6, W):
    y = 158 + 5 * math.cos((i - BV) / 40 * 2 * math.pi); t(i, y, 1, F - y, 'd4d4cc'); t(i, y, 1, 2, 'f0eee0'); t(i, y + 2, 1, 1, 'a4a4a4')
for x in range(BV + 26, W, 40):
    L.ell(x, 180, 7, 12, '9c9c9c'); L.ell(x + 1, 180, 6, 11, '58684a'); t(x + 19, 154, 3, F - 154, 'b4b4b0'); t(x + 21, 154, 1, F - 154, '8c8c90')
t(BV + 6, 198, W, 6, 'a4a09c')
x = 926
for j in range(100): w = 7 - 2.4 * j / 100 + (4 * (1 - j / 7) if j < 7 else 0); z = 2 * math.sin(j / 23); t(x - w + z, 209 - j, 2 * w, 1, '5a4636'); t(x + w * .2 + z, 209 - j, w * .8, 1, '7c6048')
lomb(x, 76, 52, 50, ('4c5830', '6c7034', '948438', 'c0a048'), 1300, (x, 112))
# kerékpártartó, egy bicikli (másé)
X = 806; t(X - 4, 190, 60, 1, '7c8088'); [(t(X - 4 + k * 14, 190, 1, 15, '7c8088'), t(X - 2 + k * 14, 190, 1, 15, '7c8088')) for k in range(5)]
def kor(cx, cy, R, c): [t(cx + R * math.cos(a / 40 * math.pi), cy + R * math.sin(a / 40 * math.pi), 1, 1, c) for a in range(80)]
for a in (0, 22): kor(X + 8 + a, 199, 7, '3c3a44'); t(X + 8 + a, 199, 1, 1, 'b0b0b4')
for a, b, c, d in ((8, 199, 17, 199), (8, 199, 14, 190), (14, 190, 26, 190), (17, 199, 26, 190), (13, 188, 17, 199), (26, 187, 30, 199)): L.vonal(X + a, b, X + c, d, 'c8404a')
t(X + 11, 187, 6, 2, '2c2a34'); t(X + 24, 185, 7, 1, 'b0b0b4')
# járda, fű
for j in range(F, 247):
    for i in range(W): L.p[i, j] = H(('b0a49c', 'a89c94', 'b4a8a0')[((i + (j - F) // 10 * 17) // 46 + (j - F) // 10) % 3])
t(0, F, 540, 3, 'd0c8b8'); t(0, F + 3, 540, 1, '7c7470'); [t(x, F, 1, 3, 'a49c90') for x in range(0, 540, 30)]
for j in range(F + 10, 246, 10): [t(i, j, 1, 1, '8c827c') for i in range(W) if (i * 7 + j) % 31]
for j in range(4): [t(i + (j * 17), F + 4 + j * 10, 1, 9 if j < 4 else 6, '948a84') for i in range(0, W, 46)]
for k in range(3): t(K - 42 - k * 4, 198 + k * 3, 84 + k * 8, 3, 'b8aca0'); t(K - 42 - k * 4, 198 + k * 3, 84 + k * 8, 1, 'dcd0c0')
for x in (K - 72, K + 72): [t(x - 15 + j * .35, 197 + j, 30 - j * .7, 1, 'a8a098') for j in range(6, 12)]; t(x - 12, 209, 26, 1, '7c7470')
t(918, 204, 17, 6, '5a4636'); t(912, 208, 28, 3, '6a5c48')
t(0, 246, W, 2, '7c7470'); t(0, 248, W, 22, '5c6c44'); [t(r.randrange(0, W), r.randrange(247, 266), 1, r.randrange(3, 7), r.choice(['6c7c4a', '4c5c3c', '84864e'])) for _ in range(620)]
for _ in range(210): x = int(r.gauss(926, 74)); 868 < x < 1190 and t(x, r.randrange(207, 262), 3, 1, r.choice(['a87c34', 'c89a40', '8c6434']))      # lehullott levelek
def lampa(x): t(x, 98, 3, 110, '5c606c'); t(x, 98, 1, 110, '848894'); t(x - 1, 198, 5, 10, '484c58'); t(x - 22, 96, 25, 2, '5c606c'); t(x - 30, 96, 14, 4, 'c0c0b8'); t(x - 30, 95, 14, 1, '484c58')
lampa(480); lampa(1092)
# --- éjszaka: lapos fokozatokban ráülő lámpafény ---
def fenyek(keso):
    A = [((453, 101), 150, 1.35, 1.0, 'le'), ((1065, 101), 150, 1.05, 1.0, 'le')]
    if keso: A = A[1:]
    else: A += [((K, 184), 96, .8, 1.0, 'kor'), ((K, 140), 60, .5, 1.0, 'kor')]
    return A
MELEG = np.array([1.05, .86, .60])
def ejjel(a, x, y, keso):
    fe = np.zeros(x.shape)
    for (lx, ly), R, ero, _, m in fenyek(keso):
        d = np.hypot(x - lx, (y - ly) * (.8 if m == 'le' else 1.15)) / R
        v = ero * np.clip(1 - d, 0, 1) ** .9
        if m == 'le': v = v * np.clip((y - ly + 6) / 8, 0, 1) * np.clip(1.6 - np.abs(x - lx) / (18 + .62 * np.clip(y - ly, 0, 999)), 0, 1)
        fe = np.maximum(fe, v)
    fe = np.where((x < 500) & (y < 176), 0, fe)      # az őrház, a vízdaru messzebb van, a peronlámpa nem éri el
    fe = np.where((x >= 478) & (x < 485) & (y > 98) & (y < 176), .5, fe)
    n = 9; b = np.array(B4)[y % 4, x % 4] / 16      # a járdán pöttyös, a falon sima az átmenet
    fe = np.where(y > F, np.floor(fe * n + b) / n, fe).clip(0, 1)[..., None]
    return a * (EJ * (1 - fe) + MELEG * fe * .92 + .04)
for keso, nev in ((0, 'allomas'), (1, 'allomas_keso')):
    im = kivil(L.im, lambda a, x, y: ejjel(a, x, y, keso)); D = Lap(W, 270); D.im = im; D.p = im.load(); u = D.t
    for x in ((453, 1065) if not keso else (1065,)): u(x - 3, 98, 14, 2, 'fff4d0'); u(x - 3, 100, 14, 1, 'f0d090')
    if not keso:      # világít: a váró, az óra, az őrház egyik ablaka
        o = L.im.crop((K - 28, 163, K + 28, 198)); o = kivil(o, lambda a, x, y: a * np.array([1.12, 1.0, .82])); im.paste(o, (K - 28, 163)); D.p = im.load()
        for x in range(K - 7, K + 8):
            for y in range(139, 154):
                if (x - K) ** 2 + (y - 146) ** 2 <= 49: D.p[x, y] = L.p[x, y]
        u(410, 92, 9, 11, 'f0c070'); u(410, 104, 9, 3, 'e0a858'); u(421, 92, 9, 11, 'f0c070'); u(421, 104, 9, 3, 'e0a858')
        u(422, 97, 6, 6, '6c4a3c'); u(420, 103, 10, 4, '6c4a3c')      # a forgalmista háta
    im.save(f'art/vonat/{nev}.png', optimize=True)
# --- ég: sötétkék, nagy, lapos felhőfoltokkal; a képernyővel együtt marad ---
E = Lap(480, 270, H('141a30')); u = E.t
for k, c in enumerate(('18203a', '1c2643', '222d4c', '2a3554', '333d5a')):
    for i in range(480): y = 40 + k * 28 + 5 * math.sin(i / 60 + k) + 2 * math.sin(i / 17 + k * 2); u(i, y, 1, 270, c)
rr = random.Random(5); [u(rr.randrange(480), rr.randrange(0, 118), 1, 1, rr.choice(('8c94ac', 'c8cad0', '5c6888'))) for _ in range(64)]
r.seed(8)
for x, y, w, h, c in ((-40, 34, 210, 13, '202a48'), (20, 28, 110, 9, '2a3656'), (250, 62, 260, 15, '26304e'), (330, 56, 130, 10, '34405e'), (60, 96, 230, 12, '2e3858'), (120, 91, 100, 8, '3c4866'), (380, 112, 160, 10, '3a4462')): E.folt(x, y, w, h, c, 9)
E.ell(398, 34, 9, 9, 'e8dcb4'); E.ell(395, 31, 3, 3, 'd0c09a'); E.ell(401, 38, 2, 2, 'd0c09a')
E.im.save('art/vonat/allomas_eg.png', optimize=True)
