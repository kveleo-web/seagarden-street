"""Az autóút haza (scripts/hazaut.gd) -> art/hazaut/. Futtatás a game/ mappából: python3 tools/hazaut.py  (a tools/robogo.py után)
Négy réteg, mindegyik egyetlen hosszú kép: a 0 képpontnál a ház van, jobbra Ausztria. A kocsi áll, ezek mennek jobbra, mindegyik a maga sebességével.
Nappali színekkel készül, ahogy a ház utcája (robogo.py); az estét a jelenet teszi rá, ezért nincs varrat a kettő között."""
import math, random, os
import numpy as np
from PIL import Image
b0 = open('tools/berlin.py').read(); exec(b0[:b0.index('W = 1120')].replace("os.makedirs('art/berlin', exist_ok=True)", ''))
src = open('tools/robogo.py').read(); r = random.Random(88); os.makedirs('art/hazaut', exist_ok=True)
UT = 7000; HA = 4400; SEB = {'messze': .06, 'domb': .15, 'fak': .4, 'kozel': 1.0}      # ugyanez: hazaut.gd
def resz(a, b): return src[src.index(a):src.index(b)]
JEG, LOMB = resz('def jegenye', 'for x, h in ((848'), resz('def lomb', '# a villanyvezeték')
def lap(nev): return Lap(480 + math.ceil(UT * SEB[nev]), 270)
def eszkoz(L):      # a robogo.py fái erre a lapra
    g = dict(L=L, t=L.t, r=r, math=math, random=random); exec(JEG, g); exec(LOMB, g); return g['jegenye'], g['lomb']
def ment(L, nev): L.im.save(f'art/hazaut/{nev}.png', optimize=True); print(nev, L.im.size)
ZOLD = ('2a4438', '3a5a44', '527450', '7c9460')      # fenyő: mély, közép, fényes, él
def fenyo(t, x, y, m, c=ZOLD):      # csipkés szélű emeletek, a fény jobbról; a törzs a földig ér
    t(x - 1, y - 8, 3, 8, '4a3828'); n = max(4, m // 13); w0 = m * .21
    for e in range(n):
        a = y - m + e * (m - 6) / n; h = (m - 6) / n * 1.55; w = w0 * (.24 + .76 * (e + 1) / n) * r.uniform(.9, 1.08)
        for j in range(int(h)):
            u = j / h; k = w * u ** .8; b = k + r.choice((-1, 0, 0, 1)); f = k + r.choice((-1, 0, 0, 1)); q = round(a + j)
            if q >= y - 3: break
            t(x - b, q, b + f + 1, 1, c[1]); t(x - b, q, (b + f) * (.42 + .1 * math.sin(j)), 1, c[0])
            if j % 4 in (1, 2) and k > 3: t(x + k * .25, q, k * .5, 1, c[2])
            if j % 5 == 3 and k > 5: t(x + k * .62, q, k * .3, 1, c[3])
        for k in range(int(w)):      # lelógó ágvégek
            if k % 3 == 0 and a + h < y - 3: t(x - w + 2 * k + r.randrange(2), round(a + h) - 1, 2, r.randrange(1, 4), c[0])
    t(x, y - m - 3, 1, 5, c[1])
# --- ég: ugyanazok a felhők kétszer, borús alkonyban és éjszaka; a jelenet lassan viszi át egyiket a másikba ---
W = 700; est = (.36, .38, .6); ej = lambda h: '%02x%02x%02x' % tuple(int(v * q) for v, q in zip(H(h)[:3], est))
ALK = ['2c3458', '3a3e64', '544a70', '7c5a74', 'a86c6c', 'd08a62', 'eab070']; EJJ = [ej(c) for c in ['5a94c0', '5f98c2', '6ca2c8', '78a9ca', '82b0ce', '8eb8d0', '9abed2']]
FEL = (['262e50', '343a60', '4a4468'], ['6a5270', '94666c', 'c4806a']); FEJ = ([ej(c) for c in ('4e86b2', '6ea4c8', '7cacc8')], [ej(c) for c in ('6a9cc0', '8ebcd4', 'a4c4cc')])
fol = [(r.randrange(-60, W), r.randrange(0, 150), r.randrange(110, 280), r.randrange(8, 22), r.randrange(3)) for _ in range(26)]
for nev, eg, fe in (('eg_alkony', ALK, FEL), ('eg_ej', EJJ, FEJ)):
    L = Lap(W, 200, H(eg[0])); r2 = random.Random(4); st = r.getstate()
    for q in range(1, 7):
        for i in range(W): y = q * 25 + 6 + 5 * math.sin(i / 71 + q) + 3 * math.sin(i // 5 * 5 / 23 + q * 2) - i * .012; L.t(i, y, 1, 200 - y, eg[q])
    for x, y, w, h, c in fol: random.seed(x * y + w); L.folt(x, y, w, h, fe[y > 84][c], 11)
    L.im.convert('RGB').save(f'art/hazaut/{nev}.png', optimize=True)
# --- messze: jobbra havas hegyek, balra elfogynak ---
L = lap('messze'); W = L.im.width; t = L.t
def gerinc(cs, c):      # csúcsok között törött gerinc
    y = np.interp(range(W), [a for a, _ in cs], [b for _, b in cs]); z = 0; ki = []
    for i in range(W): z = max(-3, min(3, z + r.choice((-1, 0, 0, 1)))) if i % 3 == 0 else z; ki.append(round(y[i] + z)); t(i, ki[-1], 1, 200 - ki[-1], c)
    return ki
CS = [(0, 178), (300, 174), (440, 160), (490, 142), (520, 146), (562, 112), (586, 124), (620, 84), (648, 108), (690, 72), (720, 98), (760, 62), (796, 92), (836, 74), (W, 104)]
g = gerinc(CS, '7c94ac')
for i in range(W):      # hó a csúcsokon, cakkos aljjal, a jobb oldal fényes
    m = max(0, (132 - g[i]) * .42 + 4 * math.sin(i * .9) + 3 * math.sin(i * .37))
    if m > 2: t(i, g[i], 1, m, 'e4e8e4' if g[min(W - 1, i + 4)] > g[max(0, i - 4)] else 'b0c0cc')
    if g[min(W - 1, i + 5)] <= g[max(0, i - 5)] and m > 2: t(i, g[i] + m, 1, 200, '6c849e')
g = gerinc([(0, 180), (300, 178), (480, 160), (570, 142), (680, 134), (780, 126), (W, 132)], '64808c'); ment(L, 'messze')
# --- dombok: jobbra erdős hegyoldal, balra lapos szántók, falu, kémények ---
L = lap('domb'); W = L.im.width; t = L.t; jegenye, lomb = eszkoz(L)
ho = [round(np.interp(i, [0, 460, 760, 940, 1180, W], [164, 163, 158, 144, 136, 130]) + 4 * math.sin(i / 53) + 2 * math.sin(i / 19)) for i in range(W)]
for i in range(W): t(i, ho[i], 1, 200 - ho[i], '9aa06a' if i < 790 else '5c7a58')
for y in range(130, 200):      # az erdő széle ferdén, szabálytalanul fogy el
    for i in range(740, 830):
        if y >= ho[i]: t(i, y, 1, 1, '9aa06a' if i < 784 + (y - 150) * .7 + 9 * math.sin(y / 5) + 5 * math.sin(y / 2.1) else '5c7a58')
for x in range(800, W, 5): m = r.randrange(9, 17); fenyo(t, x + r.randrange(-1, 2), ho[min(W - 1, x)] + 6 + r.randrange(0, 8), m, ('46645a', '4e6e5e', '5c7c66', '6c8a6e'))
for k in range(26): x = r.randrange(860, W); L.folt(x, r.randrange(158, 192), r.randrange(30, 90), r.randrange(3, 8), r.choice(['6e8c5a', '86a064', '4e6e50']), 7)
for y, c in ((171, 'b0a868'), (177, '86905a'), (183, 'a4a062'), (190, '7a8452')):      # szántók
    for i in range(0, 900): q = y + 2 * math.sin(i / 40 + y); t(i, q, 1, 200 - q, c) if i < 800 + (y - 170) * 4 else None
for x in (168, 184): t(x, 118, 6, 50, '9a8088'); t(x, 118, 2, 50, 'b89a98'); t(x, 123, 6, 3, 'b86a5c')
for x, w in ((40, 15), (62, 12), (84, 18), (112, 13), (236, 14), (256, 17), (590, 13), (610, 17), (634, 12)):      # falu
    t(x, 162, w, 9, 'c8b898'); t(x, 162, w * .4, 9, 'a08e84'); [t(x - 1 + j * .7, 162 - j - 1, w + 2 - j * 1.4, 1, '8a4a3e') for j in range(6)]
t(100, 144, 7, 27, 'd0c4ac'); t(100, 144, 2, 27, 'a89a94'); [t(100 + j * .45, 143 - j, 7 - j * .9, 1, '5e4a50') for j in range(8)]
for x, w, m in ((4, 30, 40), (128, 26, 46), (198, 44, 34), (262, 24, 52), (296, 48, 36)):      # a kisváros: négyemeletes panelek, tízemeletes toronyház (Virág, 2026-12-30: „ez egy kisváros”)
    t(x, 172 - m, w, m, 'c4bcae'); t(x, 172 - m, w * .3, m, '9c9498'); t(x, 171 - m, w, 1, '7c767c'); t(x + w * .5, 167 - m, 6, 4, 'a8a09c')
    [t(x + 3 + a * 5, 175 - m + b * 6, 3, 3, '6c7c90' if (a * 3 + b * 5 + x) % 4 else 'a8b8bc') for a in range(int((w - 4) / 5)) for b in range(int((m - 4) / 6))]
for x, m in ((18, 30), (28, 34), (140, 32), (212, 36), (222, 30), (300, 34), (372, 28), (470, 32), (480, 36), (560, 30), (640, 34), (734, 28)): jegenye(x, 172, m, ('4c6a50', '64845a', '8ca464'))
for x in (54, 130, 198, 280, 336, 398, 440, 520, 600, 690, 770): lomb(x, 168, 13, 6, ('4c6a50', '5c7c54', '7c9458', '8ca464'), 70)
ment(L, 'domb')
# --- fák: jobbra sűrű fenyves és egy gazdaság, középen üres sáv, balra jegenyék, akácok, víztorony ---
L = lap('fak'); W = L.im.width; t = L.t; jegenye, lomb = eszkoz(L)
for i in range(W): y = 178 + 2 * math.sin(i / 37) + math.sin(i / 11); t(i, y, 1, 206 - y, 'a0a05c' if i < 1960 else '6a8a50'); 1900 < i < 1960 and [t(i, j, 1, 1, '6a8a50') for j in range(round(y), 206) if i > 1938 + 16 * math.sin(j / 4) - (j - 178)]
for _ in range(620): x = r.randrange(W); t(x, r.randrange(181, 204), r.randrange(4, 14), 1, r.choice(['8a9050', 'b4ac64', '7a8448'] if x < 1960 else ['5a7a48', '7e9c58', '4e6c44']))
TANYA = (2480, 3010); H2 = ('365648', '42644e', '4e7054', '5c7e5c')
def hazikó(x):      # osztrák gazdaság: fehér földszint, fa emelet, széles eresz, virágláda
    t(x, 148, 92, 38, 'ece4d0'); t(x, 148, 30, 38, 'b8b0b0'); t(x, 124, 92, 25, '8a5c3c'); t(x, 124, 30, 25, '6a4634'); [t(x + k * 6, 124, 1, 25, '6e4830') for k in range(16)]
    for j in range(22): t(x - 14 + j * 1.5, 124 - j, 120 - j * 3, 1, '7a4a3c' if j % 5 else '5e362e')
    t(x - 14, 125, 120, 2, '4a3028'); t(x + 64, 96, 8, 14, 'c8bca8'); t(x + 63, 95, 10, 2, '6e4a40')
    for a, b in ((12, 130), (42, 130), (70, 130), (12, 156), (70, 156)): t(x + a - 2, b - 2, 16, 15, 'f0e8d8' if b > 150 else 'a87850'); t(x + a, b, 12, 11, '3c4a5c')
    for a in (10, 40, 68): t(x + a, 143, 16, 3, '6e4630'); [t(x + a + k * 2, 141 + k % 2, 2, 2, r.choice(['c23446', 'dc5660', '5a7a4a'])) for k in range(8)]
    t(x + 42, 156, 14, 30, '6a4630'); t(x + 44, 158, 10, 28, '8a5a3a')
for x in range(2230, W, 13):
    if not any(a - 16 < x < a + 108 for a in TANYA): fenyo(t, x + r.randrange(-4, 5), 180 + r.randrange(0, 4), r.randrange(52, 84), H2)
for x in range(2010, 2230, 21): fenyo(t, x, 181, r.randrange(30, 54), H2)
[hazikó(x) for x in TANYA]
for x in range(2270, W, 34):
    if not any(a - 38 < x < a + 118 for a in TANYA): fenyo(t, x + r.randrange(-6, 7), 192 + r.randrange(0, 8), r.randrange(70, 112))
def akac(x, y, m):      # magas, féloldalas törzs, laza, lapos lombfoltok, közte átlátszik az ég
    for j in range(int(m * .72)): t(x + 3 * math.sin(j / 15), y - j, 4 if j < m * .4 else 2, 1, '5a4636'); j < m * .4 and t(x + 3 * math.sin(j / 15), y - j, 1, 1, '7a5e48')
    for a, b, q in ((-13, .56, 12), (11, .6, 13), (-4, .74, 15), (13, .82, 10), (-10, .87, 11), (3, .95, 9)):
        for j in range(8): t(x + a * j / 9, y - m * (b - .16) - j * m * .016, 2, 2, '5a4636')
        lomb(x + a, y - m * b, q, 6, ('4a6044', '64804c', '8c9c50', 'b4ac5c'), 90)
for x in range(1130, 1610, 26): jegenye(x + r.randrange(-3, 4), 184, r.randrange(74, 104), ('3e5a40', '587a4c', '8ca45c'))      # jegenyesor
for x, m in ((560, 84), (660, 72), (690, 92), (820, 80), (1010, 88), (1046, 70), (1700, 84), (1760, 74), (1880, 88), (2060, 66)): akac(x, 190, m)
for x in (330, 344, 370, 860, 878, 890): jegenye(x, 184, r.randrange(66, 90), ('3e5a40', '587a4c', '8ca45c'))
# a víztorony, gyerekszemmel (Virág, 2026-12-30: „ettől szabályosan rettegtem kiskoromban”, „lehet még brutálisabb”, „magasabb és szabályosabb”, „geometriailag stabil ovális legyen az alja, a teteje is íveljen”): magasabb a képernyőnél, ezért külön kép (torony.png), a mező mögött áll.
# A kép fölnéz rá, ahogy odaérnek; a piros lámpa és a hang: hazaut.gd (TORONY). Az antennák Virág emléke miatt vannak rajta („mintha mindig ott lettek volna”), nem az évszám szerint.
WT = 760; TX, TY = 90, 60      # a torony képén a közép, és hány képponttal lóg a képernyő fölé
def torony():
    T = Lap(180, 250); q = lambda x, y, w, h, c: T.t(TX + x, TY + y, w, h, c)
    FEL, PE, TA, ALJ = 63, 72, -4, 190      # a tartály fél szélessége, a pereme, a teteje, a szár alja
    # minden kör ugyanabból a szemmagasságból látszik: minél följebb van, annál jobban ível (kor: ennyivel van följebb a közepe, mint a széle)
    ry = lambda y, w: max(0, (182 - y) * .105) * w / FEL
    kor = lambda x, y, w: round(ry(y, w) * math.sqrt(max(0, 1 - ((x + .5) / w) ** 2)))
    sz = lambda y: round(26 + 9 * (ALJ - y) / (ALJ - PE)); SZ = sz(PE)
    tabla = lambda x, w: min(7, int((math.asin(max(-1, min(1, (x + .5) / w))) / math.pi + .5) * 8))      # nyolc egyforma tábla a henger felénk eső oldalán
    for x in range(-FEL, FEL):      # az alja: tiszta ellipszis
        k = kor(x, PE, FEL); q(x, PE - k - 4, 1, 2 * k + 5, '1c1a28'); q(x, PE + k, 1, 1, '55515f')
    for g in range(-75, 256, 15):      # sugárban futó, egyforma bordák a peremtől a szárig
        a = math.radians(g); n = 60
        if math.sin(a) > -.35:
            for k in range(n): m = 1 - .46 * k / n; q(round((FEL - 1) * math.cos(a) * m), round(PE + (ry(PE, FEL) - 1) * math.sin(a) * m), 1, 1, '45414f')
    for x in range(-SZ, SZ):      # a szár elöl takarja az alja közepét, a teteje ugyanúgy ível
        y0 = PE - kor(x, PE, SZ)
        for y in range(y0, ALJ):
            w = sz(y)
            if -w <= x < w: d = y - y0; q(x, y, 1, 1, (('24222f', '282633', '2e2b38', '33303d', '38343f', '3d3943', '403c45', '38343f') if d < 9 else ('322f3d', '3b3745', '46424e', '504c57', '59555e', '625e65', '68646a', '5a565e') if d < 15 else ('3e3a4a', '4a4654', '57535f', '64606a', '706c74', '7c7878', '86827e', '76727a'))[tabla(x, w)])
    for y in range(PE + 34, ALJ, 26):      # a zsaluzás gyűrűi
        for x in range(-sz(y), sz(y)): q(x, y - kor(x, y, sz(y)), 1, 1, '3a3646' if x < 0 else '56525e')
    for x in range(-FEL - 1, FEL + 1):      # a tartály egyenes oldalú henger, függőleges, halványan eltérő festésű táblákkal
        w = FEL + 1; y0, y1 = TA - kor(x, TA, w), PE - kor(x, PE, w); k = tabla(x, w)
        q(x, y0, 1, y1 - y0, ('484e54', '565c60', '666e6e', '76807c', '7e8882', '88928c', '929a94', '7e8684')[k])
        q(x, y0 + 10, 1, y1 - y0 - 20, ('4c5258', '5e6468', '747a78', '8c8e84', '848e88', '949c94', 'a8aa9e', '8c9490')[k])
        q(x, y1 - 3, 1, 3, '363a42' if x < 0 else '484e54')
    for x in range(-FEL - 2, FEL + 2): y0 = min(TA - kor(x, TA, FEL + 2), TA - 4); q(x, y0 - 2, 1, 4, '444a50' if x < 0 else '5c6466'); x > 8 and q(x, y0 - 2, 1, 1, 'a8aaa0')      # a tető pereme
    for x in (17, 27): y0 = 30 - kor(22, 30, FEL); q(x, y0, 5, 11, '12101c'); q(x, y0, 5, 1, '3a3e44'); q(x, y0 + 11, 5, 1, 'a2a498')      # két szellőző egymás mellett
    for y in range(PE + 12, ALJ): q(14, y, 1, 1, '26242f'); q(18, y, 1, 1, '26242f'); y % 4 == 0 and q(15, y, 3, 1, '34313e')      # vaslétra
    q(-9, 154, 15, 30, '12101c'); q(-9, 154, 15, 1, '3c3947')
    AN = '34313f'; hol = lambda x: min(TA - kor(x, TA, FEL + 2), TA - 4) - 2
    q(-1, -55, 3, 55 + hol(0), AN); [q(-5, y, 11, 1, AN) for y in (-49, -42)]; [q(d, -52, 2, 12, '7c7e84') for d in (-6, 5)]      # középső árboc
    for k, x in enumerate((-62, -51, -38, -24, 24, 38, 51, 61)):      # antennák, tükörképben; kerek tányérokkal
        m = (15, 9, 13, 8)[k if k < 4 else 7 - k]; q(x, hol(x) - m, 1, m + (14 if abs(x) > 60 else 6), AN); q(x - 2, hol(x) - m + 2, 5, 1, AN)
        if k % 2 == 0: a = hol(x) - m + 4; q(x + 1, a + 1, 6, 4, '9ea0a0'); q(x + 2, a, 4, 6, '9ea0a0'); q(x + 2, a + 5, 4, 1, '6a6c74')
    T.im.save('art/hazaut/torony.png', optimize=True)
torony()
for x, y, a, b, n in ((WT - 62, 146, 28, 23, 700), (WT + 58, 154, 22, 17, 440)):      # két öreg fa a tövénél
    for q in range(int(188 - y)): w = 3 + (q > 188 - y - 5); t(x - w + math.sin(q / 11), y + q, 2 * w, 1, '5a4636'); t(x - w + math.sin(q / 11), y + q, 2, 1, '7a5e48')
    lomb(x, y, a, b, ('33502f', '4a6a40', '64864e', '94a054'), n, (x, y + b * .55))
for x in (200, 250, 392, 545, 640, 780, 930, 1080, 1260, 1450, 1650, 1820, 1910, 1990): lomb(x, 188, r.randrange(16, 26), 8, ('46643e', '5a7a4a', '8c9c50', 'a8a858'), 100)
ment(L, 'fak')
# --- közel: az út, a széle, és ami mellette van; balra a ház utcája ég nélkül ---
L = lap('kozel'); W = L.im.width; t = L.t; jegenye, lomb = eszkoz(L)
for i in range(860, W): y = 191 + 2 * math.sin(i / 29) + math.sin(i / 9); t(i, y, 1, 224 - y, '7a8a4c' if i < HA else '5e7e4a')
for _ in range(3600): x = r.randrange(870, W); t(x, r.randrange(195, 222), r.randrange(3, 9), 1, r.choice(['8a9650', '54663c', 'a8a858'] if x < HA else ['4c6a40', '7a9a54', '6a8a4c']))
t(860, 216, W, 8, 'a0947e'); [t(r.randrange(870, W), r.randrange(217, 223), r.randrange(2, 7), 1, r.choice(['8c8070', 'b4a88c'])) for _ in range(1000)]
t(860, 224, W, 46, '6e6874'); t(860, 224, W, 1, '4e4854')
for _ in range(210): L.folt(r.randrange(870, W), r.randrange(228, 266), r.randrange(24, 90), r.randrange(2, 5), r.choice(['68626e', '767080', '625c6a']), 6)
for x in range(900, W, 64): t(x + 2, 246, 30, 2, 'd8d0c0'); t(x, 248, 30, 1, 'd8d0c0')      # felezővonal
def nyil(x, y, w, h, c, a, ir):      # nyíl alakú útjelző két lábon (Virág, 2026-12-30): ir -1 balra, 1 jobbra mutat
    for k in (24, w - 28): t(x + k, y + h - 3, 4, 211 - y - h, '7a8090'); t(x + k, y + h - 3, 1, 211 - y - h, 'b8bcc4')
    for j in range(h):
        d = min(j, h - 1 - j); q = [(0, 'f0ece0')] + ([(3, a if j > h - 7 else c)] if 2 <= j < h - 2 else [])
        for e, sz in q:
            hegy = (d - (e * .7 if e else 0)) * 1.0; b = 0 if not e else 2
            if ir < 0: t(x + h // 2 - hegy, y + j, w - h // 2 + hegy - b, 1, sz)
            else: t(x + b, y + j, w - h // 2 + hegy - b, 1, sz)
def tabla(x, y, w, h, c):      # kétlábú tábla, a feliratot a jelenet írja rá
    t(x + 14, y + h - 2, 4, 210 - y - h, '7a8090'); t(x + w - 18, y + h - 2, 4, 210 - y - h, '7a8090'); t(x, y, w, h, 'f0ece0'); t(x + 2, y + 2, w - 4, h - 4, c)
x = HA + 520
while x < W + 60:
    if not any(a - 40 < x < b + 40 for a, b in ((6130, 6240), (5200, 5290))): fenyo(t, x, 206, r.randrange(92, 146)); r.random() < .5 and fenyo(t, x + r.randrange(26, 44), 207, r.randrange(70, 110))
    x += r.randrange(150, 330)
for x in range(HA + 200, W, 130): t(x, 196, 5, 22, 'ece8dc'); t(x, 196, 2, 22, 'b8b4b0'); t(x, 201, 5, 5, '30303a'); t(x + 1, 202, 3, 2, 'e08a2a')      # osztrák terelőoszlop
for a in (5480, 6500): t(a, 206, 320, 4, 'b8bcc4'); t(a, 206, 320, 1, 'e0e4e4'); t(a, 209, 320, 1, '7a8090'); [t(x, 210, 3, 9, '6a7080') for x in range(a + 6, a + 320, 24)]      # szalagkorlát
nyil(6130, 114, 118, 36, 'b0306a', '8a2454', 1); nyil(5190, 118, 104, 30, '1f3a5a', '182c46', -1)
# határ: tető, két oszlop, fülke
x = HA - 340; t(x, 84, 270, 3, 'c8ccd0'); t(x, 87, 270, 10, '8c94a4'); t(x, 97, 270, 3, '5c6478'); [t(x + k * 15, 88, 1, 8, '747c90') for k in range(18)]
for k in (16, 246): t(x + k, 100, 8, 112, '9aa0ac'); t(x + k, 100, 3, 112, 'c4c8cc'); [t(x + k, 176 + j * 12, 8, 6, 'e0a030' if j % 2 == 0 else '3a3a44') for j in range(3)]
t(x, 208, 270, 9, 'a8a49c'); t(x, 208, 270, 1, 'c8c4b8')
t(x + 108, 134, 76, 76, 'd8d2c0'); t(x + 108, 134, 20, 76, 'a8a49c'); t(x + 102, 129, 88, 6, '7a8292'); t(x + 114, 144, 40, 30, '3c4a5c'); t(x + 160, 144, 18, 62, '6c7484'); t(x + 163, 148, 12, 22, '3c4a5c'); t(x + 108, 180, 50, 3, 'b84a42'); t(x + 108, 183, 50, 3, 'f0ece0'); t(x + 108, 186, 50, 3, '4a7a50')
for x in range(HA - 54, HA + 170, 16): t(x, 176, 3, 32, '8c94a4'); t(x, 184, 16, 1, 'a8b0bc'); t(x, 194, 16, 1, 'a8b0bc')      # drótkerítés
# itthon: villanyoszlopok, akácok, buszmegálló, kőkereszt, kilométerkő
for x in range(1000, HA - 400, 230): t(x, 78, 4, 134, '6a5448'); t(x, 78, 1, 134, '8a7058'); t(x - 9, 86, 22, 2, '5a4a40'); [t(x - 8 + k * 9, 82, 2, 4, 'c8d0c8') for k in range(3)]
for a in range(850, 3990):
    k = (a - 1000) % 230 / 230 if a >= 1000 else (a - 850) / 150; [t(a, (82 if a >= 1000 else 66 + 16 * k) + 40 * k * (1 - k) + q * 3, 1, 1, '5a4a48') for q in range(2)]
for x, m in ((1330, 100), (1400, 124), (1700, 112), (2010, 122), (2075, 98), (2560, 118), (2900, 106), (2960, 126), (3370, 110), (3740, 120), (3810, 100)): akac(x, 207, m)
def megallo(x):
    t(x, 158, 54, 4, '8c94a4'); t(x, 162, 54, 2, '5c6478'); t(x + 4, 164, 46, 44, 'b4b8a8'); t(x + 4, 164, 12, 44, '8c9088'); t(x + 8, 190, 38, 4, '8a5a3a'); t(x + 10, 194, 3, 14, '5a3a28'); t(x + 41, 194, 3, 14, '5a3a28'); t(x + 24, 170, 13, 15, 'ece4c8'); [t(x + 26, 172 + k * 3, 9, 1, '8a8478') for k in range(4)]
def kereszt(x):
    t(x, 160, 6, 40, 'c4bca8'); t(x, 160, 2, 40, '948c84'); t(x - 9, 170, 24, 6, 'c4bca8'); t(x - 9, 175, 24, 1, '948c84'); t(x - 6, 198, 18, 12, 'aca494'); t(x - 6, 198, 5, 12, '847c78'); [t(x - 4 + k * 3, 206 - k % 2, 3, 3, c) for k, c in enumerate(['dc5660', 'f4e08a', '5a7a4a', 'dc5660', 'e8dcc4'])]
megallo(1200); megallo(3060); kereszt(2280)
for x in (1180, 2180, 3180): t(x, 204, 8, 13, 'ece8dc'); t(x, 204, 3, 13, 'b8b4b0')
for x, w in ((2660, 26), (2704, 30), (2726, 24)):      # szalmabálák
    for j in range(24): k = w / 2 * math.sqrt(max(0, 1 - ((j - 11) / 13) ** 2)); t(x - k, 186 + j, 2 * k, 1, 'c0a45c'); t(x - k, 186 + j, k * .8, 1, '988050'); j % 5 == 2 and t(x - k * .3, 186 + j, k, 1, 'dcc47c')
x = 930
while x < HA - 420: lomb(x, 201, r.randrange(18, 30), r.randrange(8, 13), ('46643e', '5a7a4a', '8c9c50', 'a8a858'), 130); x += r.randrange(110, 260)
# a ház utcája: az ég és a mögötte lévő dombok kiszedve
u = np.array(Image.open('art/robogo/utca_este.png').convert('RGB')); volt = np.array(Image.open('tools/forras/utca_maszk.png')) == 0      # a maszkot a robogo.py adja: ég és domb
k = Image.fromarray(np.dstack([u, np.where(volt, 0, 255).astype('uint8')])); L.im.paste((0, 0, 0, 0), (0, 0, 880, 270)); L.im.paste(k, (0, 0))
for y in range(198, 270):      # a falu burkolata szabálytalan széllel fogy el
    q = 880 + 26 + 18 * math.sin(y / 5) + 9 * math.sin(y / 2.3) + (y - 224) * .5
    for i in range(870, int(q)): L.p[i, y] = L.p[869, y]
ker = Image.open('art/robogo/kerites.png').convert('RGBA'); L.im.alpha_composite(ker)      # a kaput a jelenet rajzolja, mert kinyílik
for k in range(2): L.im.crop((k * 3740, 0, (k + 1) * 3740, 270)).save(f'art/hazaut/kozel_{k}.png', optimize=True)
k = Image.open('art/auto/franchia.png').convert('RGBA'); q = k.load()      # a kocsi, miután kiszálltak
for x in range(36, 114):
    for y in range(10, 26):
        if q[x, y][:3] in (H('4a4e62')[:3], H('7c8094')[:3]): q[x, y] = H('1c2436')
k.save('art/hazaut/kocsi_ures.png')
# szembejövő kocsik: ugyanaz a rajz csomag nélkül, három másik fényezéssel
alap = Image.open('art/auto/franchia.png').convert('RGBA'); sor = Image.new('RGBA', (160, 192))
for n, (a, b) in enumerate((((214, 222, 226), .9), ((112, 156, 138), 1.0), ((176, 74, 66), 1.0))):
    k = alap.copy(); q = k.load()
    for x in range(160):
        for y in range(64):
            c = q[x, y]
            if y < 6: q[x, y] = (0, 0, 0, 0)
            elif c[3] and c[0] > c[2] + 14 and c[0] - c[1] < 60: v = min(1.25, (c[0] * .5 + c[1] * .5) / 118) * b; q[x, y] = tuple(min(255, round(z * v)) for z in a) + (255,)
    sor.paste(k, (0, n * 64))
sor.save('art/hazaut/szembe.png')
