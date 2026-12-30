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
for x in (276, 292): t(x, 104, 6, 48, '9a8088'); t(x, 104, 2, 48, 'b89a98'); t(x, 108, 6, 3, 'b86a5c')
for i in range(W): h = 158 + 3 * math.sin(i / 47 + 2); t(i, h, 1, 50, 'a8a458')
HATTER = L.im.copy()      # ami a végén is ilyen marad, az ég és domb: a hazaut.py ezt vágja ki
def jegenye(x, y, h, c):
    for j in range(h):
        u = j / h; w = (math.sin(min(1, u * 1.25) * math.pi * .62) ** .8) * h * .115 + r.uniform(-.8, .8)
        t(x - w, y - h + j, w * 2, 1, c[1]); t(x - w, y - h + j, w * .8, 1, c[0]); r.random() < .5 and t(x + w * r.uniform(.1, .7), y - h + j, 2, 1, c[2])
    t(x - 1, y - 2, 2, 5, c[0])
for x, h in ((848, 88),): jegenye(x, 172, h, ('3e5a40', '587a4c', '8ca45c'))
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
# --- balra a liget széle és a patak: két fás part közt fut hátra (Virág, 2026-12-30: „ez … fontos”) ---
r = random.Random(47)
for x, m, v in ((8, 60, 5), (30, 54, 4), (66, 50, 3), (88, 46, 3), (150, 48, 3), (172, 52, 4), (206, 58, 5), (232, 50, 4)): t(x, 180 - m - 30, v, m + 34, '5e5a4c'); t(x, 180 - m - 30, 1, m + 34, '7c7660')
for x, y, a, b in ((20, 112, 40, 30), (78, 118, 34, 24), (128, 126, 26, 18), (176, 116, 36, 26), (226, 118, 30, 26)): lomb(x, y, a, b, ('4a6a50', '5a7a56', '6e8c5c', '8ca468'), 300, (x, 168))
for i in range(0, 480): y = 166 + 2 * math.sin(i / 23) + math.sin(i / 7); t(i, y, 1, 34, '6a7a44')
for _ in range(330): x = r.randrange(0, 474); t(x, r.randrange(170, 198), r.randrange(2, 6), 1, r.choice(['8a9650', '54663c', 'a8a858']))
def patak(j):      # a meder közepe és fél szélessége az y magasságban
    u = (j - 164) / 34; return 124 - 14 * u + 5 * math.sin(u * 4.2), 3 + 27 * u ** 1.25
for j in range(164, 198):
    k, w = patak(j); m = 3 + 11 * (j - 164) / 34; e = r.uniform(-1, 1)
    t(k - w - m + e, j, 2 * (w + m), 1, '54623e'); t(k - w - m * .5 + e, j, m * .5 + 1, 1, '7a6248'); t(k + w, j, m * .6 + e, 1, '94785a')      # meredek, avaros part
    t(k - w, j, 2 * w, 1, '5c7a80'); t(k - w, j, w * .5, 1, '46606a'); j > 170 and t(k + w * .1 + 2 * math.sin(j / 3), j, w * .5, 1, '86a8ac')
for x, y, w in ((112, 191, 14), (118, 184, 9), (104, 195, 10), (122, 177, 5), (126, 188, 7)): t(x, y, w, 1, 'c8dcd4')
for _ in range(46): j = r.randrange(172, 198); k, w = patak(j); m = 3 + 11 * (j - 164) / 34; f = r.choice((-1, 1)); t(k + f * (w + m * r.uniform(.15, .8)), j, r.randrange(2, 4), 1, r.choice(['a8845c', 'b8986a', '6a5640']))
def torzs(x, y0, y1, v):
    for k in range(int(y1 - y0)): b = max(0, k - (y1 - y0 - 14)) * .45; q = 1.6 * math.sin(k / 13 + x); t(x + q - b, y0 + k, v + 2 * b, 1, '5a4636'); t(x + q + v * .6, y0 + k, max(1, v * .25), 1, '8a6a4a')
torzs(44, 84, 196, 9); lomb(48, 48, 58, 44, ('2e4a30', '46683c', '64864a', '94ac5c'), 900, (48, 92))      # a diófa
torzs(190, 92, 194, 8); lomb(194, 58, 48, 42, ('33502f', '4e7040', '6e8e4c', '9cb060'), 800, (194, 100))
# --- az udvar a kapu mögött ---
t(334, 116, 2, 66, '6a625c'); [t(i, 119 + 3 * math.sin((i - 336) / 48 * math.pi), 1, 1, 'e8e0cc') for i in range(336, 384)]      # szárítókötél az oszloptól a ház sarkáig
for x, w, h, a, b in ((342, 16, 25, 'f4ead6', 'c8b8b0'), (363, 11, 16, 'b85a50', '8a3c40')):
    y = 121; t(x, y, w, h, b); t(x + 4, y, w - 4, h - 1, a); t(x + 2, y - 2, 2, 3, 'c8944c'); t(x + w - 3, y - 2, 2, 3, 'c8944c')
t(322, 180, 62, 18, 'b4a48c'); [t(r.randrange(322, 380), r.randrange(182, 198), r.randrange(3, 8), 1, r.choice(['9c8c78', 'c8b89c'])) for _ in range(26)]
[t(262 + d * k / 40, 200 - k, 2, 1, '5a4636') for d in (-22, -9, 4, 17) for k in range(40)]; lomb(262, 158, 34, 34, ('33482e', '47603a', '5e7a44', '8c9c50'), 620, (262, 198))      # az orgona, virág nélkül
# --- a ház (Virág, 2026-12-30, fotó alapján): két szint, kontytető, üvegtégla, fa redőny, terméskő lábazat, garázs ---
HX, HK, HV, EY, AL = 384, 468, 652, 54, 188      # bal széle, a kiugró tömb kezdete, jobb széle, eresz, alja
VIL, ARN = 'dcc8a2', 'a69588'
t(HX, EY, HK - HX, AL - EY, '94857c'); sik(HX, EY, HK - HX, AL - EY, 'cdb994', lambda i, j: HX + 46 - (j - EY) * .42 < i < HK - 9 and j > EY + 7)      # a hátrébb lévő rész: a kiugró tömb árnyéka a szélén
t(HK, EY, HV - HK, AL - EY, ARN); sik(HK, EY, HV - HK, AL - EY, VIL, lambda i, j: i > HK + 58 - (j - EY) * .42 and j > EY + 7)
for x, y, w in ((600, 108, 28), (548, 112, 20), (630, 72, 14)): L.folt(x, y, w, 4, 'd0ba94', 4)
# tető: hátul a hosszú gerinc, elöl a kiugró rész háromszöge
def cserep(j, a, b, c):
    t(a, j, b - a, 1, c[0] if j % 5 < 3 else c[1])
    if j % 5 == 1: [t(x, j, 3, 1, r.choice(c[2:])) for x in range(int(a) + 1 + j // 5 % 2 * 3, int(b) - 3, 6)]
for x, y in ((452, 1), (582, 3)): t(x, y, 11, 34, 'a05c48'); t(x, y, 4, 34, '7a4038'); t(x - 1, y, 13, 3, '6a4640'); [t(x + k % 2 * 5, y + 5 + k * 4, 5, 1, 'b87860') for k in range(6)]      # kémények
t(512, 0, 1, 14, '5a5460'); [t(507 + k, 2 + k * 3, 11 - 2 * k, 1, '5a5460') for k in range(3)]
for j in range(13, EY): u = (j - 13) / (EY - 13); cserep(j, 462 - 88 * u, 590 + 72 * u, ('7a5c4c', '5e4440', '8c6c56', '6c5048'))
for j in range(8, EY): u = (j - 8) / (EY - 8); cserep(j, 545 - 85 * u, 545 + 118 * u, ('9a7658', '7c5c48', 'b08c68', '8c6a50', 'a88260')); t(545 - 85 * u - 1, j, 2, 1, 'b8946c'); t(545 + 118 * u - 2, j, 2, 1, '7c5c48')
t(462, 12, 74, 2, 'a08064'); t(540, 24, 17, 11, '4e4440'); t(541, 25, 15, 8, '7c98a8'); t(542, 26, 6, 3, 'b4ccd0')      # gerinc, tetőablak
t(373, EY, 292, 3, '5c4236'); t(373, EY + 3, 292, 2, '8a6c58'); t(HX, EY + 5, HK - HX, 3, '6e605e'); t(HK, EY + 5, HV - HK, 3, '7c6c66')
for x in (HX + 3, HV - 6): t(x, EY + 3, 3, AL - EY - 5, '6a4a3c'); t(x + 2, EY + 3, 1, AL - EY - 5, '94705a')      # esőcsatorna
# lábazat: szabálytalan terméskő, sötét fugával
def termesko(x0, y0, w, h, arnyas, cel=None):
    f = cel or t; P = [(x0 + (k % n + .5 + r.uniform(-.34, .34) + (k // n % 2) * .4) * 11, y0 + (k // n + .5 + r.uniform(-.3, .3)) * 8, k) for n in [int(w / 11) + 2] for k in range(n * (int(h / 8) + 2))]; C = [r.choice((0, 0, 1, 2)) for _ in P]
    for j in range(int(y0), int(y0 + h)):
        for i in range(int(x0), int(x0 + w)):
            d = sorted((((i - a) / 1.2) ** 2 + (j - b) ** 2, k) for a, b, k in P)[:2]; fuga = math.sqrt(d[1][0]) - math.sqrt(d[0][0]) < 1.1
            f(i, j, 1, 1, ('54484a' if fuga else ('8c7e78', '80726e', '988a80')[C[d[0][1]]]) if arnyas(i, j) else ('7a6858' if fuga else ('d0bc98', 'bca888', 'dccaa6')[C[d[0][1]]]))
termesko(HX, 164, HK - HX, AL - 164, lambda i, j: not (HX < i < HK - 9)); termesko(HK, 160, HV - HK, AL - 160, lambda i, j: i < HK + 58 - (j - EY) * .42)
t(HK, 159, HV - HK, 1, 'e8d8b4'); t(HK, EY + 8, 1, AL - EY - 8, '8a7a72')
# üvegtégla: a lépcsőház
t(409, 66, 44, 58, '8a7c74'); t(411, 68, 40, 54, '465854')
for a in range(6):
    for b in range(8): c = r.choice(('6a8680', '748f88', '82a096', '5c7874')); x, y = 412 + a * 6.5, 69 + b * 6.6; t(x, y, 5.5, 5.6, c); t(x, y, 5.5, 1, '9cb8ac' if (a + b) % 3 else 'c4d6c8'); (a * 3 + b * 5) % 7 == 0 and t(x + 1, y + 1, 2, 2, 'c4d6c8')
t(406, 124, 50, 3, 'e0d0ac'); t(406, 127, 50, 1, '7a6c66')
def rablak(x, y, w, h, red):      # fehér, háromszárnyú ablak, csipkefüggöny, félig leengedett fa redőny
    t(x - 2, y - 2, w + 4, h + 4, '6e5a50'); t(x, y, w, h, '4c5a68'); t(x, y + red, w, h - red, 'e8e4d4')
    for k in range(3): a = x + 2 + k * (w - 1) // 3; b = (w - 1) // 3 - 2; t(a, y + red + 2, b, h - red - 4, '8c9ca4'); t(a, y + red + 2, b, 5, 'dcdccc'); [t(a + q, y + red + 7, 1, 2 + q % 4 // 2, 'dcdccc') for q in range(0, b, 2)]; t(a, y + red + 2, 1, h - red - 4, 'c4c8c0')
    for j in range(red): t(x, y + j, w, 1, 'c8924e' if j % 3 else '96683a')
    t(x, y + red, w, 1, '6e4c30'); t(x - 5, y + h + 2, w + 10, 3, 'ecdcb8'); t(x - 5, y + h + 5, w + 10, 1, '8c7a6c')
rablak(492, 70, 38, 32, 11); rablak(578, 70, 38, 32, 17); rablak(494, 128, 34, 23, 5)
t(574, 122, 46, 66, '7a5a44')      # garázs: fölül keskeny fa ablaksor, alatta kétszárnyú, fehér deszkakapu
[(t(576 + k * 15, 124, 12, 8, '4c5a68'), t(576 + k * 15, 124, 12, 2, '7c98a8')) for k in range(3)]
t(576, 135, 42, 53, 'dcd4c4'); [t(576 + k * 7, 135, 1, 53, 'b8aea4') for k in range(1, 6)]; t(596, 135, 2, 53, '8c8078'); t(576, 135, 42, 1, 'a89c94'); t(593, 160, 2, 5, '6a6a74'); t(599, 160, 2, 5, '6a6a74')
t(570, 188, 54, 10, 'a8988c'); t(570, 188, 54, 1, '7e6e72')
# a fal töve: elvadult növények; a lépcsőház előtt rózsabokor
for x, m in ((430, 34), (424, 26), (438, 28)): [t(x + (x - 430) * k / 26 + 1.5 * math.sin(k / 5), 194 - k, 1, 1, '54603a') for k in range(m + 10)]
lomb(431, 152, 17, 17, ('3c5434', '56703e', '748c4a', '9cac5a'), 90, (431, 190)); [t(431 + r.uniform(-14, 14), 152 + r.uniform(-13, 13), 3, 2, r.choice(['dc5660', 'c23446', 'e88890'])) for _ in range(15)]
for x in (480, 498, 520, 544, 634, 646): lomb(x + 2, 188, 12, 7, ('46643e', '5a7a4a', '8c9c50', 'c4b060'), 90)
# --- jobbra fehér fal, mögötte kert, aztán a kis vegyesbolt (Virág, 2026-12-30: „régen kis furaszagú mindenesbolt”) ---
[t(686 + d * k / 40, 150 - k, 2, 1, '5a4636') for d in (-10, 3, 12) for k in range(40)]; lomb(690, 116, 32, 28, ('3e5a3a', '5a7a46', '7c9a50', 'a8b45c'), 420, (686, 152)); lomb(720, 132, 20, 18, ('33482e', '476038', '667c42', '9aa050'), 200, (720, 154))
t(HV, 146, 80, 52, 'dcd4c4'); sik(HV, 146, 80, 52, 'aaa09c', lambda i, j: i < HV + 30 - (j - 146) * .42); t(HV, 190, 80, 8, '5e4844'); t(HV, 143, 80, 4, '6e4a40'); t(HV, 143, 80, 1, '94685a')
for x in (HV, 690, 724): t(x, 141, 10, 57, 'e8e0d0' if x > 680 else 'b0a6a2'); t(x + 8, 141, 2, 57, 'a49a98'); t(x, 190, 10, 8, '54403e'); t(x - 1, 138, 12, 4, '6e4a40'); t(x - 1, 138, 12, 1, '94685a')
BX, BV = 734, 862; t(BX, 98, BV - BX, 100, 'aca29e'); sik(BX, 98, BV - BX, 100, 'e4dccc', lambda i, j: i > BX + 34 - (j - 98) * .42 and j > 104)
for j in range(16): t(BX - 4 + (15 - j) * .4, 82 + j, 136 - (15 - j) * .8, 1, '8c8684' if j % 5 < 4 else '6c6668'); j % 5 == 1 and [t(BX + k * 6, 82 + j, 3, 1, 'a09a94') for k in range(21)]      # palatető
t(BX - 5, 97, 138, 3, '5c4a46'); t(BX, 188, BV - BX, 10, '5e4844'); t(BX, 188, BV - BX, 1, '7c625c'); t(BV - 4, 100, 3, 90, '6a4a3c')
z = open('tools/cegres.py').read(); exec(z[z.index('EK = {'):z.index('def sor(')]); z = open('tools/setalo.py').read(); exec(z[z.index('def tomb('):z.index('IR = {')])
t(BX + 10, 104, 110, 18, '7a2c34'); t(BX + 10, 104, 110, 1, 'a04a48'); t(BX + 10, 121, 110, 1, '54202a'); tomb(t, 'VEGYESBOLT', BX + 16, 108, 8, 10, 2, 1, 2, 'f0e0b8')      # festett bádogtábla
t(BX + 12, 130, 58, 42, '6e5a50'); t(BX + 14, 132, 54, 38, '3c4a54'); t(BX + 14, 132, 54, 3, '2c3640')      # kirakat: két polc áru
for y in (150, 168): t(BX + 14, y, 54, 2, 'c8b48c')
for k, (w, h, c, c2) in enumerate(((7, 11, 'e8e0c8', '3a6c9c'), (5, 8, 'c23a44', 'f0e0b8'), (5, 8, 'c23a44', 'f0e0b8'), (8, 6, 'd8b050', '8a5a2a'), (6, 12, '4c7c5c', 'e8e0c8'), (6, 9, 'e8a040', '7a2c34'))): x = BX + 16 + k * 8.6; t(x, 150 - h, w, h, c); t(x, 150 - h // 2 - 2, w, 2, c2)
for k, (w, h, c, c2) in enumerate(((11, 13, 'e8e0c8', 'c23a44'), (6, 10, '8cb0bc', 'e8e0c8'), (6, 10, '8cb0bc', 'e8e0c8'), (10, 7, 'b08650', 'd8b478'), (9, 12, '5c7ca4', 'f0e8d0'))): x = BX + 16 + (0, 13, 20, 28, 41)[k]; t(x, 168 - h, w, h, c); t(x + 1, 168 - h + 3, w - 2, 3, c2)
t(BX + 8, 172, 66, 3, 'c8bca8')
t(BX + 82, 128, 32, 60, '6e5a50'); t(BX + 85, 131, 26, 57, '2a2830')      # nyitott ajtó, csíkos műanyag légyfüggönnyel
for k in range(9): c = ('c86058', 'e8dcc0', '5c8c94')[k % 3]; q = 57 - (k * 5 % 4); t(BX + 85 + k * 3, 131, 2, q, c); t(BX + 85 + k * 3, 131 + 30 + k % 4 * 4, 2, 9, '8c4c4c' if k % 3 == 0 else 'a8a08c' if k % 3 == 1 else '40686c')
t(BX + 80, 188, 36, 6, 'a89a8c'); t(BX + 80, 188, 36, 1, 'c8bca8')
t(BX + 48, 184, 26, 14, '8a6242'); [t(BX + 48, 184 + k * 5, 26, 1, '5a3e2c') for k in range(3)]; [t(BX + 50 + k * 4, 181 + k % 2, 5, 4, ('b08e5c', '94744a')[k % 2]) for k in range(6)]      # láda krumpli
t(BX + 118, 158, 2, 38, 'b08658'); t(BX + 115, 190, 8, 8, 'd0a850'); t(BX + 115, 190, 8, 1, 'c23a44')      # seprű a falnak támasztva
[t(862 + k, 187 + k * .3 + math.sin(k), 1, 11 - k * .3 - math.sin(k), '6a7a44') for k in range(18)]; t(HV, 196, 210, 2, '8c7c7a')
# --- járda, fű, út ---
t(0, 198, W, 18, 'c8b08e')
t(0, 198, W, 1, '6e6068')      # az árnyékot a végén a vetulet.py számolja
for x in range(-6, W, 26): t(x, 199, 1, 17, '7e6e72')
t(0, 215, W, 2, '6e6068'); t(0, 217, W, 7, '8c9a4c'); [t(r.randrange(W), 217 + r.randrange(6), 4, 1, r.choice(['8a9650', '54663c', 'a8a858'])) for _ in range(70)]
t(0, 224, W, 46, '8c7e7c'); t(0, 224, W, 1, '4e4854')
for _ in range(0): L.folt(r.randrange(-20, W), r.randrange(227, 266), r.randrange(24, 80), r.randrange(2, 5), r.choice(['68646e', '86807e', '746e76']), 6)
# a kátyú: tört perem, sár, égszínű víz
def katyu(cx, cy):
    for rx, ry, c in ((25, 9, '4c4852'), (22, 7, '5e4a40'), (18, 5, '3e3a48'), (16, 4, '82b0ce')): 
        for j in range(-ry, ry + 1): w = rx * math.sqrt(max(0, 1 - (j / (ry + .5)) ** 2)) + r.uniform(-1.5, 1.5); t(cx - w, cy + j, 2 * w, 1, c)
    t(cx - 6, cy - 2, 12, 1, 'e6dcc0'); t(cx + 2, cy + 1, 7, 1, 'c4b8b0'); [t(cx + q, cy + s, 3, 2, '86807e') for q, s in ((-30, 3), (28, -4), (24, 7), (-22, -8))]
katyu(538, 243)
for x in range(72, 158, 14): t(x, 176, 2, 24, 'c8c4bc'); t(x + 1, 176, 1, 24, '8c8890')      # csőkorlát a patak fölött
t(70, 175, 90, 2, 'e0dcd0'); t(70, 177, 90, 1, '8c8890'); t(70, 186, 90, 1, 'c8c4bc'); t(66, 197, 98, 4, 'a49c94'); t(66, 197, 98, 1, 'ccc4b4')
import numpy as np
a, b = np.array(HATTER.convert('RGB')), np.array(L.im.convert('RGB')); UTCA = L.im; m = np.where((a == b).all(2), 0, 255).astype('uint8'); m[182:] = 255; Image.fromarray(m).save('tools/forras/utca_maszk.png')
# --- a kerítés, külön réteg; a kapu külön ---
K = Lap(W, 270); t = K.t
def kerites(a, b):
    t(a, 172, b - a, 3, '5a3e2c'); t(a, 188, b - a, 3, '5a3e2c')
    for x in range(a, b, 8): y = 164 + (x * 7 % 5 == 0); t(x, y, 5, 35, '8a6242'); t(x, y, 2, 35, 'b08658'); t(x + 1, y - 2, 3, 2, 'b08658'); t(x + 4, y + 2, 1, 33, '6a4630')
def kovacs(t, a, b, iv=0):      # fehér kovácsoltvas: álló pálcák, fölül csigák, alul lemez
    n = b - a; ny = lambda x: 164 - iv * math.sin((x - a) / n * math.pi)
    for x in range(a, b): t(x, ny(x), 1, 2, 'f0ece0'); t(x, ny(x) + 2, 1, 1, 'a8a4a4')
    for x in range(a, b, 5): t(x, ny(x), 1, 32 + 164 - ny(x), 'e8e4d8')
    for x in range(a + 5, b - 4, 10): t(x - 2, 169, 5, 1, 'f0ece0'); t(x - 3, 170, 1, 3, 'f0ece0'); t(x + 3, 170, 1, 3, 'c8c4bc'); t(x - 2, 173, 5, 1, 'c8c4bc')
    t(a, 180, n, 1, 'e8e4d8'); t(a, 186, n, 11, 'dcd8cc'); t(a, 186, n, 1, 'f4f0e4'); t(a, 196, n, 1, 'a8a4a4')
kovacs(t, 224, 318); kovacs(t, 374, 466)
for x in (220, 316, 366, 464): termesko(x, 157, 9, 42, lambda i, j, x=x: i > x + 5, t); t(x - 1, 154, 11, 4, 'c0ac90'); t(x - 1, 157, 11, 1, '7a6858')
t(377, 172, 10, 7, 'f0ece0'); t(377, 178, 10, 1, 'a8a4a4'); t(379, 174, 6, 1, '7a7480'); t(379, 176, 4, 1, '7a7480')      # levélszekrény, olvashatatlan névvel
K.im.save('art/robogo/kerites.png')
G = Lap(42, 40); kovacs(lambda x, y, w, h, c: G.t(x, y - 159, w, h, c), 0, 41, 4); G.t(20, 1, 2, 37, 'c8c4bc'); G.t(23, 20, 4, 2, '3a3a44'); G.im.save('art/robogo/kapu.png')
import sys; sys.path.insert(0, 'tools'); import vetulet      # az árnyék: a ház, a fák, a kerítés és a kapu valódi körvonala elfektetve
sz = (a != b).any(2) | (np.array(K.im)[..., 3] > 0); sz[159:199, 326:368] |= np.array(G.im)[..., 3] > 0
e = np.array(UTCA)      # este nincs nap: a házon sem és a földön sem (haza.gd, hazaut.py)
for q, z in (('a69588', 'dcc8a2'), ('94857c', 'cdb994'), ('aaa09c', 'dcd4c4'), ('aca29e', 'e4dccc')): s_ = (e[:198, :, :3] == vetulet.H(q)).all(2); e[:198][s_, :3] = vetulet.H(z)
Image.fromarray(e).convert('RGB').save('art/robogo/utca_este.png')
vetulet.vet(UTCA, vetulet.maszk(sz, 270)).convert('RGB').save('art/robogo/utca.png')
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
