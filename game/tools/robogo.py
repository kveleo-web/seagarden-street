"""A robogós fiú utcája (scripts/robogo.gd) -> art/robogo/. Futtatás a game/ mappából: python3 tools/robogo.py
Nyári délután: balról a ház és a kapu, középen fal és diófa, jobbra, amit a kaputól nem látni: a kátyú és a másik kapu. Hang: hang/robogo.wav, robogo_duda.wav, robogo_cseng.wav"""
import math, random, wave, struct
src0 = open('tools/berlin.py').read(); exec(src0[:src0.index('W = 1120')].replace("os.makedirs('art/berlin', exist_ok=True)", ''))
r = random.Random(31)
W = 880; L = Lap(W, 270, H('7f9ab0')); t, d, ell = L.t, L.d, L.ell
# --- ég: nagy, lapos felhőfoltok, alacsonyan járó nap ---
EG = ['5a94c0', '6ca2c8', '82b0ce', '9abed2', 'b6ccd2', 'd0d6cc', 'e6dcc0']
# tiszta, lapos sávok szabálytalan széllel, pöttyözés nélkül: egy délutáni fény van, jobbról (Virág, 2026-12-29, átnézés)
def sik(x, y, w, h, c, f):      # lapos folt, amelyet az f(i, j) alakít
    for j in range(int(y), int(y + h)):
        for i in range(int(x), int(x + w)):
            if f(i, j): t(i, j, 1, 1, c)
t(0, 0, W, 180, EG[0])
for q in range(1, 7): sik(0, 0, W, 180, EG[q], lambda i, j, q=q: j > q * 25 - 10 + 5 * math.sin(i / 71 + q) + 3 * math.sin(i // 5 * 5 / 23 + q * 2) - (i - 300) / 60)
for k in range(22):
    y = r.randrange(0, 128); L.folt(r.randrange(-60, W), y, r.randrange(80, 210), r.randrange(5, 14), (['8ebcd4', 'b4d0dc', 'dce4e0'] if y < 50 else ['dce4e0', 'f0ead8', 'c4d6da'])[r.randrange(3)], 11)
# --- messze: dombhát, két kémény, jegenyék ---
for i in range(W): h = 146 + 5 * math.sin(i / 90) + 2 * math.sin(i / 31); t(i, h, 1, 60, '8ea69a')
for x in (560, 576): t(x, 104, 6, 48, '9a8088'); t(x, 104, 2, 48, 'b89a98'); t(x, 108, 6, 3, 'b86a5c')
for i in range(W): h = 158 + 3 * math.sin(i / 47 + 2); t(i, h, 1, 50, 'a8a458')
def jegenye(x, y, h, c):
    for j in range(h):
        u = j / h; w = (math.sin(min(1, u * 1.25) * math.pi * .62) ** .8) * h * .115 + r.uniform(-.8, .8)
        t(x - w, y - h + j, w * 2, 1, c[1]); t(x - w, y - h + j, w * .8, 1, c[0]); r.random() < .5 and t(x + w * r.uniform(.1, .7), y - h + j, 2, 1, c[2])
    t(x - 1, y - 2, 2, 5, c[0])
for x, h in ((468, 74), (488, 88), (512, 80), (534, 92), (800, 90), (822, 78), (842, 96), (866, 84)): jegenye(x, 172, h, ('3e5a40', '587a4c', '8ca45c'))
# --- lomb: egymásra rakott, csipkés szélű foltok ---
def lomb(cx, cy, rx, ry, c, n, torzs=None):
    if n < 60:      # virágágy: apró, szórt foltok
        for k in range(n): x = cx + r.uniform(-rx, rx); y = cy + r.uniform(-ry, ry); t(x, y, r.randrange(2, 6), 2, c[r.randrange(4)])
        return
    # élő lomb (Virág, 2026-12-30: „nem elég természetes”): ágvégeken ülő, különböző nagyságú levélcsomók, hátul sötétek, elöl világosabbak; szabálytalan körvonal, lyukak, látszó ágak
    R = random.Random(int(cx * 7 + cy * 13 + rx * 3)); f1, f2, f3 = (R.uniform(0, 6.28) for _ in range(3)); nagy = rx > 20 and ry > 20
    kont = lambda a: 1 + .11 * math.sin(2 * a + f1) + .1 * math.sin(3 * a + f2) + .08 * math.sin(5 * a + f3)
    lyuk = [(cx + R.uniform(-.6, .6) * rx, cy + R.uniform(-.55, .5) * ry, R.uniform(.09, .16) * rx) for _ in range(4 if nagy else 0)]
    cs = []; db = int(max(7, min(130, rx * ry / 17)))
    while len(cs) < db:
        a = R.uniform(0, 6.283); q = R.random() ** .55; x = cx + math.cos(a) * rx * q * kont(a) * .84; y = cy + math.sin(a) * ry * q * kont(a) * (.84 if math.sin(a) < 0 or rx < 40 else .7)
        m = R.uniform(.55, 1.25) * (3.2 + min(rx, ry * 1.6) * .11) * (1.15 - .35 * q)
        if any((x - u) ** 2 + (y - v) ** 2 < (z + m * .7) ** 2 for u, v, z in lyuk): lyuk and R.random() < .08 and lyuk.pop(); continue
        cs.append((R.random() + .35 * (y - cy) / ry, x, y, m))
    cs.sort(); el = int(len(cs) * .5); tx, ty = torzs or (cx + R.uniform(-3, 3), cy + ry)
    def ag(x, y, v):      # az ág íve a törzstől a csomóig
        for k in range(24): u = k / 23; w = max(1, v * (1 - u)); t(tx + (x - tx) * u ** 1.5 - w / 2, ty + (y - ty) * u ** .8, w, 2, '5a4636' if k % 7 else '7a5e48')
    if nagy: [ag(x, y, 4) for _, x, y, _ in cs[::5]]
    for k, (z, x, y, m) in enumerate(cs):
        if nagy and k == el: [ag(x + R.uniform(-8, 8), y, 3) for _, x, y, _ in cs[el::9]]
        alap = (0 if k < len(cs) * .42 else 1); fel = (x - cx) / rx * .45 - (y - cy) / ry * .8 + R.uniform(-.25, .25)
        for b in range(int(-m * .62), int(m * .66) + 1): w = m * .92 * math.sqrt(max(0, 1 - (b / (m * .7)) ** 2)); t(x - w + R.uniform(-1.4, 1.4), y + b, 2 * w + R.uniform(-1, 1), 1, c[max(0, alap - (b > m * .12))])
        for _ in range(int(m * m * 1.05)):      # levelek: apró, fekvő jelek, a csomó napos felén világosabbak
            a = R.uniform(0, 6.283); q = R.random() ** .5 * 1.16; dx, dy = math.cos(a) * q, math.sin(a) * q * .76; l = dx * .5 - dy * 1.1 + R.uniform(-.3, .3)
            i = alap + (l > .22) + (l > .62 and fel > .05) + (l > .8 and fel > .45) - (l < -.35); t(x + dx * m, y + dy * m, R.choice((1, 2, 2, 3)), 1 if R.random() < .7 else 2, c[max(0, min(3, i))])
# a villanyvezeték a házak mögött fut: ami előtte áll (fa, tető), az takarja
t(850, 60, 4, 126, '5a4a40'); t(840, 70, 24, 2, '5a4a40'); [t(842 + k * 9, 66, 2, 4, 'c8d0c8') for k in range(3)]      # villanyoszlop
for k in range(3):
    for i in range(300, 850): y = 66 + 26 * (1 - ((i - 575) / 275) ** 2) - (850 - i) * .02; i % 1 == 0 and k < 2 and t(i, y + k * 4, 1, 1, '5a4a48')
# --- a ház: vakolat, két szint, cseréptető ---
def ablak(x, y, w, h, meleg, virag=False):
    t(x - 3, y - 3, w + 6, h + 6, 'e8d8b8'); t(x - 3, y + h + 2, w + 6, 2, '9a7e66'); t(x, y, w, h, '3c4a5c'); t(x, y, w, h * .4, '7c98a8'); t(x + 2, y + 2, w * .3, h * .5, 'a8bcc0')
    t(x, y, 4, h, 'e8dcc4'); t(x + w - 4, y, 4, h, 'd0bfa4'); t(x + w // 2 - 1, y, 2, h, '6a4630'); t(x, y + h // 3, w, 2, '6a4630')
    if virag:
        t(x - 4, y + h + 2, w + 8, 5, '7a4a34')
        for k in range(16): t(x - 4 + r.randrange(w + 6), y + h - 3 + r.randrange(5), 3, 2, r.choice(['c23446', 'dc5660', '5a7a4a', '46643e']))
t(24, 34, 262, 148, 'b48e76')
sik(24, 48, 262, 134, 'e2be8c', lambda i, j: i > 112 - (j - 48) * .42 + (i + j) % 2 * .1 and j > 47 + (286 - i) * .05)      # a napos rész; az eresz és a ház bal fele árnyékban
for x, y, w in ((150, 104, 26), (244, 158, 30), (60, 100, 22)): L.folt(x, y, w, 5, 'd4ae80' if x > 100 else 'a8826c', 4)
t(24, 108, 262, 3, 'a07e66'); t(90, 111, 196, 1, 'f0d6a6'); t(24, 164, 262, 18, '8e7464'); t(24, 164, 262, 1, 'b09480'); [t(24 + k * 19 + (k % 3) * 2, 168 + k % 2 * 5, 11, 1, '7a6258') for k in range(14)]
for j in range(36):      # tető, cserépsorok
    x0 = 10 + (35 - j) * .25; t(x0, j, 292 - (35 - j) * .5, 1, '8a3a34' if j % 6 < 4 else '6a2a2c')
    if j % 6 == 1: [t(x0 + k * 7 + (j // 6 % 2) * 3, j, 4, 1, r.choice(['a04a3c', 'b05a44', '963f38'])) for k in range(40)]
t(8, 34, 296, 3, '5c4030'); t(8, 37, 296, 2, 'a88462'); t(278, 37, 3, 145, '8c7a6c'); t(280, 39, 1, 143, 'f0d6a6')
ablak(52, 58, 38, 34, 1, True); ablak(130, 58, 38, 34, 0, True); ablak(212, 58, 38, 34, 0)
ablak(52, 122, 38, 30, 0); ablak(130, 122, 38, 30, 1)
t(208, 118, 34, 64, '6a4630'); t(211, 121, 28, 61, '8a5a3a'); t(215, 125, 20, 18, 'c8d0c0'); t(224, 125, 2, 18, '6a4630'); t(215, 148, 20, 26, '784c32'); t(235, 150, 2, 4, 'd8b04a'); t(204, 178, 42, 4, 'a89a8c'); t(200, 112, 50, 5, '7a3834'); t(200, 116, 50, 1, '5a2a2a')
# --- kert ---
t(0, 180, 480, 20, '6a7a44'); [t(r.randrange(0, 470), r.randrange(180, 198), 4, 1, r.choice(['8a9650', '54663c', 'a8a858'])) for _ in range(240)]
[t(14 + d * k / 40, 200 - k, 2, 1, '5a4636') for d in (-12, 2, 14) for k in range(40)]; lomb(14, 152, 26, 34, ('33482e', '476038', '667c42', '9aa050'), 330, (14, 198))
[t(434 + d * k / 40, 200 - k, 2, 1, '5a4636') for d in (-22, -9, 4, 17) for k in range(40)]; lomb(434, 158, 36, 34, ('33482e', '47603a', '5e7a44', '8c9c50'), 620, (434, 198))      # az orgona, virág nélkül

for x in (20, 60, 96, 140, 180): lomb(x + 12, 184, 14, 6, ('46643e', '5a7a4a', 'dc5660', 'f4e08a'), 34)
t(371, 118, 2, 60, '6a625c')      # a szárítókötél a kapuoszloptól az orgonáig: anyu mögött üres a levegő
for i in range(372, 410): t(i, 121 + 3 * math.sin((i - 372) / 38 * math.pi), 1, 1, 'e8e0cc')
for x, w, h, a, b in ((376, 15, 25, 'f4ead6', 'c8b8b0'), (394, 10, 16, 'b85a50', '8a3c40')):
    y = 123; t(x, y, w, h, b); t(x + 4, y, w - 4, h - 1, a); t(x + 2, y - 2, 2, 3, 'c8944c'); t(x + w - 3, y - 2, 2, 3, 'c8944c')
# --- terméskő fal és diófa: idáig látni a kaputól ---
# a fa a fal mögött áll: előbb a törzs és a lomb, aztán a fal, különben a törzs rálógna a kövekre (Virág, 2026-12-28)
[t(539 + 1.5 * math.sin(k / 9) - max(0, k - 34) * .3, 84 + k, 9 + max(0, k - 34) * .5, 1, '5a4636') or t(540 + 1.5 * math.sin(k / 9), 84 + k, 3, 1, '8a6a4a') for k in range(48)]; lomb(546, 56, 62, 42, ('2e4a30', '46683c', '64864a', '94ac5c'), 900, (543, 92))
t(474, 126, 110, 74, '8e8478'); 
for j in range(9):
    x = 474 - (j % 2) * 8
    while x < 584:
        w = r.randrange(13, 27); c = r.choice(['94887a', '94887a', '9c9080', '8a7e74']); t(max(474, x + 1), 127 + j * 8, min(w, 584 - x) - 2, 7, c); x > 540 - j * 5 and t(max(474, x + 1), 127 + j * 8, min(w, 584 - x) - 2, 2, 'c8b090'); x += w
t(470, 122, 118, 5, 'b0785a'); t(470, 122, 118, 1, 'd09a70')
# --- a szomszéd alacsony háza, amit a kaputól nem látni ---
t(610, 96, 210, 90, '8c9690'); sik(610, 102, 210, 84, 'c4c6a4', lambda i, j: i > 668 - (j - 102) * .42)
for j in range(34): t(600 + (33 - j) * .5, 64 + j, 230 - (33 - j), 1, '6e4a40' if j % 6 < 4 else '543632')
t(598, 97, 234, 3, '54402f'); t(610, 170, 210, 16, '7c7a70'); ablak(632, 118, 34, 30, 0); ablak(756, 118, 34, 30, 1, True)
t(690, 112, 44, 74, '5a4636'); [t(692 + k * 7, 114, 6, 72, '7a5e44' if k % 2 else '866a4c') for k in range(6)]      # nagy fakapu
t(584, 180, 296, 20, '6a7a44'); [t(r.randrange(584, 878), r.randrange(182, 198), 4, 1, r.choice(['8a9650', '54663c', 'a8a858'])) for _ in range(150)]
# --- járda, fű, út ---
t(0, 198, W, 18, 'c8b08e')
arny = lambda i, j: (404 - (j - 198) * .9 + 5 * math.sin(j / 3) < i < 588 - (j - 198) * .9) or i < 150 - (j - 198) * .9 or (610 - (j - 198) * .9 < i < 704 - (j - 198) * .9)
sik(0, 198, W, 18, '8e7c80', lambda i, j: arny(i, j) or j < 203 + (i // 8 % 3)); t(0, 198, W, 1, '6e6068')
for x in range(-6, W, 26): t(x + r.randrange(3), 199, 1, 17, '7e6e72')
t(0, 215, W, 2, '6e6068'); t(0, 217, W, 7, '8c9a4c'); sik(0, 217, W, 7, '4c5e44', arny); [t(r.randrange(W), 217 + r.randrange(6), 4, 1, r.choice(['8a9650', '54663c', 'a8a858'])) for _ in range(70)]
t(0, 224, W, 46, '8c7e7c'); sik(0, 224, W, 46, '625c6c', lambda i, j: arny(i, j) and j < 246 + 5 * math.sin(i / 19) + 3 * math.sin(i / 7)); t(0, 224, W, 1, '4e4854')
for _ in range(0): L.folt(r.randrange(-20, W), r.randrange(227, 266), r.randrange(24, 80), r.randrange(2, 5), r.choice(['68646e', '86807e', '746e76']), 6)
for x in (120, 700): L.folt(x, 240, 70, 14, '5c5862', 5)      # régi folt az aszfalton
# a kátyú: tört perem, sár, égszínű víz
def katyu(cx, cy):
    for rx, ry, c in ((25, 9, '4c4852'), (22, 7, '5e4a40'), (18, 5, '3e3a48'), (16, 4, '82b0ce')): 
        for j in range(-ry, ry + 1): w = rx * math.sqrt(max(0, 1 - (j / (ry + .5)) ** 2)) + r.uniform(-1.5, 1.5); t(cx - w, cy + j, 2 * w, 1, c)
    t(cx - 6, cy - 2, 12, 1, 'e6dcc0'); t(cx + 2, cy + 1, 7, 1, 'c4b8b0'); [t(cx + q, cy + s, 3, 2, '86807e') for q, s in ((-30, 3), (28, -4), (24, 7), (-22, -8))]
katyu(538, 243)
L.im.convert('RGB').save('art/robogo/utca.png')
# --- a kerítés, külön réteg; a kapu külön ---
K = Lap(W, 270); t = K.t
def kerites(a, b):
    t(a, 172, b - a, 3, '5a3e2c'); t(a, 188, b - a, 3, '5a3e2c')
    for x in range(a, b, 8): y = 164 + (x * 7 % 5 == 0); t(x, y, 5, 35, '8a6242'); t(x, y, 2, 35, 'b08658'); t(x + 1, y - 2, 3, 2, 'b08658'); t(x + 4, y + 2, 1, 33, '6a4630')
kerites(0, 322); kerites(368, 474); kerites(588, 676); kerites(748, 880)
for x in (318, 366): t(x, 156, 8, 43, '94887a'); t(x, 156, 3, 43, 'b8a890'); t(x - 1, 153, 10, 4, 'b0785a')
t(368, 170, 5, 8, '3e5e44'); t(368, 170, 5, 1, '6a8a64')
K.im.save('art/robogo/kerites.png')
G = Lap(42, 40); t = G.t; t(0, 8, 40, 3, '5a3e2c'); t(0, 27, 40, 3, '5a3e2c'); [(t(1 + k * 8, 1 + abs(k - 2), 5, 37 - abs(k - 2), '8a6242'), t(1 + k * 8, 1 + abs(k - 2), 2, 37 - abs(k - 2), 'b08658')) for k in range(5)]; t(34, 15, 5, 2, '3a3a44'); G.im.save('art/robogo/kapu.png')
# --- a robogó, 62×46, jobbra néz; 0: a fiúé, 1: a haveré ---
def robogo(c):
    q = Lap(62, 46); t, ell = q.t, q.ell; a, b, e, f = c; V = '1c1a26'
    for x in (10, 50): ell(x, 38, 7, 7, V); ell(x, 38, 5, 5, '34323e'); ell(x, 38, 3, 3, '8c9098'); t(x - 1, 37, 2, 2, 'd0d4d8')
    q.poly([(2, 27), (6, 23), (30, 23), (32, 28), (31, 38), (17, 38), (16, 32), (4, 32)], a); q.poly([(3, 27), (6, 24), (30, 24), (31, 28), (6, 29)], b); t(8, 25, 20, 1, e); t(16, 32, 15, 1, f)
    t(6, 20, 25, 4, '2a2430'); t(7, 20, 22, 1, '5a5060'); t(1, 26, 3, 3, 'dc5660'); t(13, 39, 14, 3, '6a6a74'); t(4, 38, 11, 3, '8c9098'); t(4, 38, 11, 1, 'c8ccd0')      # ülés, lámpa, kipufogó
    t(30, 36, 14, 3, a); t(30, 36, 14, 1, e)
    q.poly([(39, 13), (44, 11), (49, 27), (47, 38), (42, 38), (43, 28)], a); q.poly([(43, 12), (45, 12), (50, 27), (48, 36), (46, 28)], b); t(45, 16, 1, 9, e)
    t(49, 26, 3, 10, '6a6a74'); q.poly([(43, 32), (47, 29), (54, 30), (58, 35), (56, 36), (51, 32)], b)
    t(40, 9, 6, 5, a); t(44, 8, 4, 5, 'f4e4a8'); t(44, 8, 4, 1, 'fffbe6'); t(35, 12, 7, 2, V); t(38, 3, 1, 9, '6a6a74'); t(35, 1, 5, 4, '6a6a74'); t(36, 2, 3, 2, 'c4d0e4')      # lámpa, kormány, tükör
    return q.im
o = Image.new('RGBA', (124, 46)); o.paste(robogo(('8e2434', 'c23a44', 'ec8070', '5c1626')), (0, 0)); o.paste(robogo(('2c4a50', '44706c', '88a894', '1c3038')), (62, 0)); o.save('art/robogo/robogo.png')
# --- hang: kétütemű motor (egy körbeérő másodperc), duda, és a vezetékes csengője ---
S = 22050
def ki(nev, v):
    m = max(abs(x) for x in v); w = wave.open('hang/%s.wav' % nev, 'wb'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(S); w.writeframes(b''.join(struct.pack('<h', int(x / m * 24000)) for x in v)); w.close()
rr = random.Random(5); ut = [rr.uniform(.72, 1) for _ in range(62)]; v = []; lp = 0; z = [rr.uniform(-1, 1) for _ in range(S)]
for i in range(S):      # 62 robbanás másodpercenként, egyenetlen erővel, tompítva
    p = i / S * 62; k = int(p) % 62; u = p % 1; x = ut[k] * (math.exp(-u * 5) * math.sin(u * 2 * math.pi * 3.1) + .5 * math.exp(-u * 9) * z[i]) + .2 * math.sin(2 * math.pi * 124 * i / S); lp += (x - lp) * .3; v.append(lp)
ki('robogo', v)
n = int(S * .26); ki('robogo_duda', [min(1, i / 300, (n - i) / 900) * (math.tanh(2.2 * math.sin(2 * math.pi * 415 * i / S)) + .6 * math.tanh(2 * math.sin(2 * math.pi * 523 * i / S))) for i in range(n)])
n = int(S * 1.5); v = [0] * n
for k in range(26):      # két csésze, felváltva üti a kalapács
    f = (1180, 1490)[k % 2]; a = int(k * S * .04)
    for i in range(min(n - a, int(S * .45))): u = i / S; v[a + i] += math.exp(-u * 11) * (math.sin(2 * math.pi * f * u) + .5 * math.sin(2 * math.pi * f * 2.41 * u) * math.exp(-u * 20))
ki('robogo_cseng', v)
