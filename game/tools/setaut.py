"""A kutyasétáltatás útja és Argosz (scripts/robogo.gd) -> art/robogo/ut.png, argosz.png. Futtatás a game/ mappából: python3 tools/setaut.py (a hazaut.py után)
A ház utcája folytatódik egy kisvárosban: háztartási bolt, a hosszú, egyenes utca a társasházakkal, bölcsi, videotéka, garázssor, park telefonfülkével, megállóval, focikapuval (Virág, 2026-12-30: „legyen nagyobb a besétálható táv”)."""
import math, random
from PIL import Image
sz = open('tools/hazaut.py').read(); exec(sz[:sz.index('# --- ég: ugyanazok')]); r = random.Random(77)
W = 2620; L = Lap(W, 270); t = L.t; jegenye, lomb = eszkoz(L); KERT = 1900      # eddig tartanak a házak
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
for a in range(850, 1500): k = (a - 850) / 650; [t(a, 66 + 18 * k + 46 * k * (1 - k) * 1.4 + q * 4, 1, 1, '5a4a48') for q in range(2)]
# --- a sarokház: hosszú, fehér, sárga párkánnyal, a két teteje nem egyforma magas (Virág, 2026-12-30: a kutyasétáltatós utca) ---
jegenye(896, 186, 84, ('3e5a40', '587a4c', '8ca45c'))
for x0, x1, y0, tm in ((916, 992, 86, 26), (988, 1166, 74, 32)):
    t(x0, y0, x1 - x0, 198 - y0, 'a49a9a')
    for j in range(y0, 198): q = max(x0, arnyek(x0, j, y0, 40 if x0 < 950 else 26)); t(q, j, x1 - q, 1, 'e4dccc' if j > y0 + 5 else 'b4a89c')
    t(x0, y0, x1 - x0, 13, 'dcb468'); t(x0, y0, x1 - x0, 4, 'a88454'); t(x0, y0 + 12, x1 - x0, 1, 'f0d490'); t(x0, y0 + 13, x1 - x0, 1, 'a89c94')
    for j in range(tm):
        a, b = x0 - 5 + (tm - j) * .35, x1 + 7 - (tm - j) * (.4 if x0 < 950 else 1.5); y = y0 - tm + j; t(a, y, b - a, 1, '8c7060' if j % 5 < 3 else '6c5450'); j % 5 == 1 and [t(a + 2 + k * 6 + j // 5 % 2 * 3, y, 3, 1, r.choice(['a48870', '7c6054', '987a64'])) for k in range(int((b - a - 6) / 6))]
    t(x0 - 6, y0 - 1, x1 - x0 + 13, 3, '5c4a46')
    t(x0, 187, x1 - x0, 11, '54403e'); t(x0, 187, x1 - x0, 1, '745a54')
for x, y, m in ((930, 42, 24), (1036, 30, 18), (1092, 34, 16)): t(x, y, 10, m, '94786a'); t(x, y, 4, m, '745c54'); t(x - 2, y, 14, 3, 'a88c7c'); t(x - 2, y + 3, 14, 1, '5c4844')
for x in (986, 1112): t(x, 88, 3, 100, '6a4a3c'); t(x + 2, 88, 1, 100, '94705a')
for k, x in enumerate((1010, 1052, 1130)):      # keskeny, magas ablakok, redőnyök félig
    t(x - 4, 114, 26, 48, 'dcb468'); t(x - 2, 116, 22, 44, '94503e'); t(x, 116, 18, 44, 'dcb468'); t(x + 2, 118, 14, 41, '3c4a5c'); m = (30, 16, 21)[k]; [t(x + 2, 118 + j, 14, 1, 'ccc4b8' if j % 3 else 'a49c98') for j in range(m)]; t(x + 2, 118 + m, 14, 41 - m, ('7c98a8', '5c98a0', 'e8e0d0')[k]); t(x + 8, 118 + m, 2, 41 - m, 'ece4d8'); t(x - 5, 161, 28, 3, 'ecd49c')
# barackszínű ház stukkós ablakkal, a sarokháztól keskeny vaskapu választja el; mögötte bodza
lomb(1182, 146, 24, 28, ('33482e', '476038', '667c42', '9aa050'), 420, (1182, 196))
X = 1194; t(X, 92, 102, 106, 'a87c70')
for j in range(92, 198): q = arnyek(X, j, 92, 40); t(q, j, X + 102 - q, 1, 'e8b890' if j > 97 else 'c0907a')
for j in range(30): t(X - 5 + (30 - j) * .3, 62 + j, 112 - (30 - j) * .6, 1, 'b87058' if j % 5 < 3 else '94543f'); j % 5 == 1 and [t(X - 2 + (30 - j) * .3 + k * 6 + j // 5 % 2 * 3, 62 + j, 3, 1, r.choice(['c88468', 'a86048'])) for k in range(16)]
t(X - 6, 91, 114, 3, '6a4a40'); t(X, 98, 102, 1, 'f4d4b0'); t(X, 185, 102, 13, '80584e'); t(X, 185, 102, 1, 'a4786a')
for k, x in enumerate((X + 18, X + 62)):
    t(x - 4, 122, 30, 42, 'f0d0a8'); [t(x + 11 - w, 116 + q, 2 * w, 1, 'f0d0a8') for q, w in enumerate((3, 6, 9, 11, 13, 14))]; t(x + 8, 118, 6, 3, 'c89478')      # stukkó az ablak fölött
    t(x, 126, 22, 35, '6e4438'); t(x + 2, 128, 18, 31, '3c4a5c'); t(x + 2, 128, 18, 11, '7c98a8'); t(x + 10, 128, 2, 31, '6e4438'); t(x + 2, 139, 18, 2, '6e4438'); k and (t(x + 2, 141, 5, 18, 'e8e0d0'), t(x + 15, 141, 5, 18, 'e8e0d0')); t(x - 5, 163, 32, 3, 'f4dcb8')
for x in range(1168, 1195, 4): t(x, 152 - round(7 * math.sin((x - 1168) / 26 * math.pi)), 1, 46 + round(7 * math.sin((x - 1168) / 26 * math.pi)), '2c2a34')      # íves vaskapu
t(1168, 162, 26, 1, '2c2a34'); t(1168, 180, 26, 1, '2c2a34'); t(1168, 184, 26, 13, '3a3842'); [t(x, 168, 2, 6, '4c4a56') for x in (1174, 1181, 1187)]
BAR = L.im.crop((1290, 0, 1304, 198))      # a barackszínű ház eresze: a hosszú utca elé kell
# --- emeletes ház az utcafronton, a földszintjén videotéka ---
X = 1296; t(X, 58, 250, 140, '9c8c98')
for j in range(58, 198): q = arnyek(X, j, 58, 96); t(q, j, X + 250 - q, 1, 'd4bca8' if j > 61 else 'a89088')
for j in range(26): t(X - 6 + j * .7, 57 - j, 262 - j * 1.4, 1, '7a4638' if j % 6 < 4 else '5c3028')
t(X - 6, 58, 262, 3, '5c4030'); t(X + 44, 24, 14, 20, 'a8705a'); t(X + 44, 24, 5, 20, '84543e'); t(X + 42, 22, 18, 3, '6a4a40'); t(X + 190, 20, 1, 22, '6a625c'); [t(X + 183 + k, 22 + k * 3, 15 - 2 * k, 1, '6a625c') for k in range(4)]      # kémény, tévéantenna
t(X, 122, 250, 3, 'b09a90'); t(X, 125, 250, 1, '7c6c74')
for k, x in enumerate((20, 76, 146, 204)): ablak(X + x, 76, 28, 34, k == 1)
t(X + 138, 104, 46, 2, '5a5460'); [t(X + 138 + q * 5, 98, 1, 16, '5a5460') for q in range(10)]; t(X + 138, 97, 46, 2, '7a7480'); t(X + 136, 114, 50, 4, '8c8088'); [t(X + 141 + q * 8, 99, 6, 9, col) for q, col in enumerate(('e8dcc8', '6c8cb0', 'e8dcc8', 'c86a5c'))]      # erkély teregetéssel
t(X, 180, 250, 18, '7c6c70'); t(X, 180, 250, 1, '9c8a8a')
t(X + 14, 119, 138, 27, '2a3036'); t(X + 14, 119, 138, 1, '4c565c'); t(X + 14, 145, 138, 1, '1a1e24');      # sötét üvegtábla, rajta a neon (tools/cegres.py)
t(X + 14, 146, 96, 38, '5a4a50'); t(X + 17, 149, 90, 32, '2c3448')      # cégtábla, kirakat
PL = (('c23a44', 'f0c860', '3a2430'), ('3a6c9c', 'e8dcc8', '1c3050'), ('e8a040', '7a2c34', 'f4e8c8'), ('4c7c5c', 'e8dcc8', '24402e'), ('7c5a94', 'f0a8b0', '3a2850'))
for k, (a, b2, c2) in enumerate(PL): x = X + 21 + k * 17; t(x, 152 + k % 2 * 2, 14, 21, a); t(x + 3, 156 + k % 2 * 2, 8, 9, c2); t(x + 5, 154 + k % 2 * 2, 4, 5, b2); t(x + 2, 169 + k % 2 * 2, 10, 2, b2)      # filmplakátok
for j in range(30): t(X + 98 - j, 149 + j, 3, 1, '4c5870') if j % 1 == 0 and j < 3 else None
t(X + 118, 146, 32, 52, '5a4a50'); t(X + 121, 149, 26, 46, '3c4a5c'); t(X + 121, 149, 26, 16, '7c98a8'); t(X + 121, 174, 26, 2, '5a4a50'); t(X + 143, 170, 2, 8, 'd8b04a'); t(X + 114, 196, 40, 3, 'a89a8c')
t(X + 184, 140, 36, 58, '6a4630'); t(X + 187, 143, 30, 55, '8a5a3a'); t(X + 190, 147, 11, 16, '7c98a8'); t(X + 203, 147, 11, 16, '7c98a8'); t(X + 201, 143, 2, 55, '6a4630'); t(X + 224, 160, 6, 10, 'b8b4b0'); [t(X + 225, 161 + q * 3, 4, 1, '6a6470') for q in range(3)]      # kapu, kaputelefon
# --- garázssor, minden ajtó más festék ---
X = 1572; t(X, 142, 156, 56, 'a49c98'); t(X - 3, 138, 162, 5, '6c666c'); t(X - 3, 138, 162, 1, '8c868c')
for k, (a, b2) in enumerate((('6a7c5c', '53644a'), ('8a4a3c', '6c3830'), ('5c7890', '486074'))):
    x = X + 7 + k * 50; t(x, 148, 43, 50, b2); t(x + 2, 150, 39, 48, a); t(x + 21, 150, 1, 48, b2); [t(x + 2, 160 + q * 11, 39, 1, b2) for q in range(4)]; t(x + 18, 173, 2, 4, 'c8c4b8')
t(X + 62, 189, 16, 6, '9a5a44'); t(X + 111, 192, 24, 6, '4c6478')      # rozsda, lekopott festék
# --- a park: lámpák, fák, telefonfülke, betonpingpong, kapu a füvön ---
sz_lampa = '''def lampa(x): t(x, 92, 4, 116, '6c7074'); t(x, 92, 1, 116, '9ca0a0'); t(x - 1, 196, 6, 12, '54585c'); t(x - 16, 90, 20, 2, '6c7074'); t(x - 22, 90, 14, 4, 'd8d8cc'); t(x - 22, 89, 14, 1, '54585c')'''
# a park a garázssor mellett kezdődik (Virág, 2026-12-30: „park van mellettünk”); később önálló helyszín lehet, ezért itt minden a PARK-tól jobbra van
PARK = 1764; ZARNY = ('3e5a40', '527048', '7a9450', '9caa58'); LOMBZ = ('46643e', '5a7a4a', '8c9c50', 'a8a858')
def nagyfa(x, y, m, q):      # öreg parkfa: vastag törzs, széles korona
    for j in range(int(m * .62)): w = 9 - 4 * j / (m * .62) + (3 if j < 4 else 0); z = 2.5 * math.sin(j / 19); t(x - w / 2 + z, y - j, w, 1, '5a4636'); t(x - w / 2 + z, y - j, 2, 1, '7a5e48')
    lomb(x + 2, y - m * .72, q, m * .3, LOMBZ, 200, (x + 2, y - m * .5))
for x, m in ((1800, 25), (1858, 30), (1922, 26), (1980, 32), (2046, 27), (2110, 31), (2170, 25), (2232, 30), (2296, 27), (2352, 32), (2414, 26), (2470, 31), (2532, 27), (2594, 32)): lomb(x, 184 - m, 40, m, ('3a5444', '4a6848', '64804e', '7c9254'), 200)      # a park túlsó széle: sűrű fasor
for i in range(PARK + 6, W): y = 183 + 1.5 * math.sin(i / 27) + math.sin(i / 8); t(i, y, 1, 200 - y, '7a8a4c'); t(i, y, 1, 1, '5c7048')
for _ in range(420): x = r.randrange(PARK + 8, W - 8); t(x, r.randrange(186, 198), r.randrange(3, 8), 1, r.choice(['8a9650', '66794a', 'a8a858']))
for i in range(1842, W): y = 190 + 2.4 * math.sin(i / 46); t(i, y, 1, 4, 'c4ac84'); t(i, y + 3, 1, 1, '9a8462')      # murvás sétaút
for i in range(1842, 1880): t(i, 193, 1, 6, 'c4ac84')
nagyfa(1800, 196, 132, 42); nagyfa(1912, 194, 112, 36); nagyfa(2130, 195, 126, 40); nagyfa(2268, 194, 110, 35)
for a, b in ((PARK, 1836), (1886, 1958), (2006, 2052)):      # alacsony, zöld vaskorlát, a járda felől kapuval
    t(a, 180, b - a, 2, '3e5c50'); t(a, 180, b - a, 1, '5c7c6a'); t(a, 193, b - a, 2, '3e5c50'); [t(x, 178, 1, 20, '3e5c50') for x in range(a + 3, b, 6)]
for x in (1836, 1880): t(x, 164, 7, 36, 'a89a8c'); t(x, 164, 2, 36, 'c8b8a4'); t(x + 5, 164, 2, 36, '84788a'); t(x - 1, 161, 9, 4, '8c8088'); t(x - 1, 161, 9, 1, 'b0a4a0')      # kapuoszlopok
# kerítések
lec(872, 912); kerfa(872, 912)
def jardafa(x, m, q):      # fiatal gömbkoronás fa a járda szélén, fehérre meszelt aljjal
    t(x, 200 - m, 4, m, '5a4636'); t(x + 3, 200 - m, 1, m, '8a6a4a'); t(x, 186, 4, 13, 'd8d0c0'); lomb(x + 2, 194 - m, q, q * .92, ('2e4a30', '46683c', '64864a', '94ac5c'), 260, (x + 2, 204 - m))
jardafa(980, 52, 19); jardafa(1106, 56, 21)
t(1024, 180, 50, 4, '9a6e4a'); t(1024, 180, 50, 1, 'b88a5c'); [t(x, 184, 4, 15, '6a4630') for x in (1028, 1066)]      # pad a kerítés előtt
# --- járda, fűsáv, út ---
def v(i, j): return W + 99
for j in range(198, 224):
    for i in range(868, W):
        if j < 217:
            if i < v(i, j): c = '6e6068' if j in (198, 215, 216) else '7e6e72' if i % 26 == 9 else 'c8b08e'
            elif 204 + 1.5 * math.sin(i / 23) < j < 215 + 1.5 * math.sin(i / 17): c = 'b49c74' if (i // 7 + j) % 9 else '9a8462'
            else: continue
            t(i, j, 1, 1, c)
t(868, 224, W, 46, '8c7e7c'); t(868, 224, W, 1, '4e4854')
for _ in range(46): L.folt(r.randrange(880, W), r.randrange(250, 266), r.randrange(24, 80), r.randrange(2, 4), r.choice(['86807e', '827674']), 6)
for x in (980, 1560, 2210): None
def katyu(cx, cy):
    for rx, ry, c in ((25, 9, '4c4852'), (22, 7, '5e4a40'), (18, 5, '3e3a48'), (16, 4, '82b0ce')):
        for j in range(-ry, ry + 1): w = rx * math.sqrt(max(0, 1 - (j / (ry + .5)) ** 2)) + r.uniform(-1.5, 1.5); t(cx - w, cy + j, 2 * w, 1, c)
    t(cx - 6, cy - 2, 12, 1, 'e6dcc0'); t(cx + 2, cy + 1, 7, 1, 'c4b8b0'); [t(cx + q, cy + s, 3, 2, '86807e') for q, s in ((-30, 3), (28, -4), (24, 7), (-22, -8))]
t(1966, 138, 32, 62, '4c5058'); t(1968, 146, 28, 52, '8ca4b0'); t(1968, 146, 9, 52, 'a8bcc4'); t(1981, 146, 2, 52, '4c5058'); t(1957, 137, 50, 10, 'd8a83e'); t(1957, 146, 50, 1, 'a87c2c'); t(1984, 156, 9, 15, '3a4450'); t(1986, 158, 5, 3, 'a8b0b0'); t(1984, 173, 9, 1, '3a4450')      # telefonfülke
megallo(2060)
# hinta: két láncos ülés, piros-kék csövek
for x in (2172, 2246): [t(x - 6 * q / 60 * 1.6, 138 + q, 3, 1, 'b8483e') for q in range(60)]; [t(x + 6 * q / 60 * 1.6, 138 + q, 3, 1, '8c3434') for q in range(60)]
t(2170, 136, 82, 3, '4a6c98'); t(2170, 136, 82, 1, '6c90b4')
for x in (2192, 2222): [t(x + z, 139, 1, 43, '8c9094') for z in (0, 12)]; t(x - 1, 182, 15, 2, '8a5a3a'); t(x - 1, 182, 15, 1, 'b07a4c')
t(2184, 197, 58, 2, 'b49c74')      # kikopott föld a hinta alatt
t(2292, 176, 46, 4, '9a6e4a'); t(2292, 176, 46, 1, 'b88a5c'); t(2292, 186, 46, 3, '9a6e4a'); [t(x, 176, 4, 22, '5c6068') for x in (2297, 2329)]      # pad
for x in range(2370, 2442, 5): [t(x + (y // 5 % 2) * 2, y, 1, 1, 'c8ccc8') for y in range(154, 196, 3)]
t(2366, 150, 3, 48, 'ece8dc'); t(2440, 150, 3, 48, 'ece8dc'); t(2366, 150, 77, 3, 'ece8dc'); t(2368, 153, 1, 45, 'b8b4b0'); t(2442, 153, 1, 45, 'b8b4b0'); t(2440, 180, 3, 9, 'a8683c')      # rozsdás focikapu
nagyfa(2572, 196, 130, 42)
for _ in range(70): x = r.randrange(1890, W); y = r.randrange(190, 197); 1950 < x < 2010 or 2050 < x < 2112 or t(x, y, 2, 1, r.choice(['e8d870', 'f0ece0', 'e8d870']))      # pitypang, százszorszép
for x in (1946, 2016, 2350, 2612): lomb(x, 192, 13, 6, ('46643e', '5a7a4a', '8c9c50', 'a8a858'), 60)
L.im.paste((0, 0, 0, 0), (0, 0, 866, 270)); b = u.crop((0, 0, 866, 270)); L.im.paste(b, (0, 0)); 
for i in range(502, 576):
    for j in range(230, 258): L.p[i, j] = H('8c7e7c')
REGIF = 866      # eddig a ház utcája
0; None      # a régi kátyú helyén folt van
t(858, 184, 16, 14, '6a7a44'); lomb(868, 180, 14, 17, ('33482e', '476038', '667c42', '9aa050'), 160, (868, 197))      # bokor a bolt sarkánál
# a varrat: a régi kép járdája és kertje fut tovább
for y in range(198, 270):
    for i in range(858, 874): L.p[i, y] = L.p[856 if i < 866 else 875, y] if y < 224 else L.p[856, y] if i < 866 + 4 * math.sin(y) else L.p[876, y]
# --- a hosszú, egyenes utca (Virág, 2026-12-30: „robogós köcsög vhol itt lakott, néha itt mentem el tehát a kutyával”): 1290-nél ékelődik be, ami utána jön, N-nel arrébb kerül ---
N = 1500; REGI = L.im; HV = 1290; L = Lap(W + N, 270); t = L.t; jegenye, lomb = eszkoz(L); r.seed(41)
L.im.paste(REGI.crop((0, 0, HV, 270)), (0, 0)); L.im.paste(REGI.crop((HV, 0, W, 270)), (HV + N, 0)); L.p = L.im.load(); VE = HV + N
for i in range(VE, VE + 6):
    for j in range(62, 198): L.p[i, j] = (0, 0, 0, 0)      # ami a barackszínű házból átlógna
cg = open('tools/cegres.py').read(); exec(cg[cg.index("EK = {"):cg.index('def sor(')]); st = open('tools/setalo.py').read(); exec(st[st.index('def tomb('):st.index('IR = {')])
exec(src[src.index('def termesko'):src.index('termesko(HX')])
for i in range(HV, VE): y = 181 + math.sin(i / 29) + math.sin(i / 9); t(i, y, 1, 24, '6a7a44')
for _ in range(420): t(r.randrange(HV, VE - 8), r.randrange(184, 198), r.randrange(3, 8), 1, r.choice(['8a9650', '54663c', 'a8a858']))
L.im.alpha_composite(BAR, (1290, 0)); L.p = L.im.load()
KEK = ('2c4a50', '456a6a', '6a8e88', '98b0a4')
def fa(x, m, c=ZOLD): fenyo(t, x, 199, m, c)
# háztartási bolt: földszintes, sárgászöld, a járdára kirakott gépekkel
X = 1318
for j in range(112, 198): q = max(X, arnyek(X, j, 112, 30)); t(X, j, q - X, 1, '98925c'); t(q, j, X + 170 - q, 1, 'd0c878')
for j in range(30): t(X - 6 + (30 - j) * .3, 82 + j, 182 - (30 - j) * .6, 1, 'b05444' if j % 5 < 3 else '8c3c34'); j % 5 == 1 and [t(X - 3 + (30 - j) * .3 + k * 6 + j // 5 % 2 * 3, 82 + j, 3, 1, r.choice(['c46a54', 'a04a3c'])) for k in range(28)]
t(X - 7, 111, 184, 3, 'e8e4d4'); t(X - 7, 114, 184, 1, '7c7048'); t(X, 186, 170, 12, '8c8460'); t(X, 186, 170, 1, 'aca478')
t(X + 14, 122, 142, 19, 'b03a34'); t(X + 14, 122, 142, 1, 'd86a58'); t(X + 14, 140, 142, 1, '702420'); tomb(t, 'HÁZTARTÁSI', X + 26, 128, 6, 8, 2, 1, 2, 'f4ecd8'); tomb(t, 'BOLT', X + 111, 128, 6, 8, 2, 1, 2, 'f4d878')
t(X + 14, 147, 62, 37, 'e8e4d4'); t(X + 17, 150, 56, 31, '3c4a58'); t(X + 17, 150, 56, 4, '2c3644')      # kirakat: lavórok, fazekak, seprű
for x, y, w, c, d in ((20, 170, 18, 'c84a44', '8c3434'), (22, 164, 15, '4c8cb0', '34647c'), (24, 158, 12, 'e0b850', 'a8842c')): t(X + x, y, w, 2, c); t(X + x + 1, y + 2, w - 2, 4, c); t(X + x + 1, y + 2, 3, 4, d)
for x, w, y in ((44, 11, 171), (57, 13, 169)): t(X + x, y, w, 181 - y, 'b8bcc0'); t(X + x, y, 3, 181 - y, '84888e'); t(X + x - 1, y, w + 2, 1, 'dce0e0'); t(X + x + w // 2, y - 2, 2, 2, '3a3640')
t(X + 50, 153, 2, 16, 'a87c4c'); t(X + 47, 163, 8, 5, 'c8a45c')
t(X + 88, 146, 30, 52, 'e8e4d4'); t(X + 91, 149, 24, 49, '34363e'); t(X + 93, 160, 9, 26, '4a4c50'); t(X + 104, 154, 9, 12, 'c8b890'); t(X + 86, 196, 34, 3, 'a89a8c')      # nyitott ajtó
# sarok: az óriási kék fenyő, alatta a kert, a kerítésen a molinó
lomb(1566, 158, 30, 22, ('3a5a3a', '527848', '7a9450', 'a8ac58'), 420, (1566, 198)); fa(1532, 172, KEK)
termesko(1494, 188, 92, 10, lambda i, j: i < 1512); t(1494, 187, 92, 1, 'e8d8b4')
[t(x, 160, 1, 27, '3e6c50') for x in range(1498, 1586, 5)]; t(1494, 160, 92, 2, '4e7c5c'); t(1494, 174, 92, 1, '3e6c50')
t(1499, 158, 82, 28, '78b868'); t(1499, 158, 82, 1, 'a4d48c'); t(1499, 185, 82, 1, '4c7c48'); tomb(t, 'KÉSÉLEZÉS', 1505, 165, 6, 7, 2, 1, 2, '1e4a34')
for k, w in enumerate((38, 52, 46)): [t(1505 + a, 175 + k * 3, r.randrange(2, 5), 1, '2c6444') for a in range(0, w, 5)]
t(1562, 178, 12, 2, '1e4a34'); [t(1574 + k, 176 + k, 1, 6 - 2 * k, '1e4a34') for k in range(3)]
# háromemeletes társasházak: durva vakolat, középen üvegfalú lépcsőház; minden ablak másképp van leeresztve, a négy oszlop egyforma
def tomb3(X, c, cs, cv):
    w = 176; y0 = 34
    for j in range(y0, 192): q = max(X, arnyek(X, j, y0, 26)); t(X, j, min(q, X + w) - X, 1, cs); t(q, j, X + w - q, 1, c)
    for _ in range(150): x = r.randrange(X + 2, X + w - 6); y = r.randrange(y0 + 6, 188); t(x, y, r.randrange(2, 6), 1, cv if x > arnyek(X, y, y0, 26) + 5 else cs)
    t(X - 3, y0 - 4, w + 6, 4, '6c6468'); t(X - 3, y0 - 4, w + 6, 1, '94888a'); t(X, y0, w, 2, cs)
    for x in (22, 140): t(X + x, y0 - 16, 16, 12, 'a07868'); t(X + x, y0 - 16, 5, 12, '7c5850'); t(X + x - 1, y0 - 18, 18, 2, '6c5450')
    t(X + 88, y0 - 22, 1, 18, '6a625c'); [t(X + 82 + k, y0 - 21 + k * 3, 13 - 2 * k, 1, '6a625c') for k in range(3)]
    for e in range(3):
        for k, x in enumerate((12, 124)):
            y = 50 + e * 42; W3 = 40; t(X + x - 2, y - 2, W3 + 4, 28, 'dcd4c4'); t(X + x - 2, y + 26, W3 + 4, 2, '8c7e74'); t(X + x, y, W3, 24, '3c4a5c'); t(X + x, y, W3, 9, '6c8898')
            f = r.randrange(5); m = (0, 9, 15, 24, 6)[f]
            if f in (0, 4): t(X + x + 2, y + 2, 9, 20, 'd8d0c0'); t(X + x + 30, y + 2, 9, 20, 'c8bfb0')      # függöny
            if f == 1: [t(X + x + 6 + a, y + 17 + a % 3, 3, 5, z) for a, z in ((0, '5a7a4a'), (4, '6c8c50'), (9, '5a7a4a'), (22, 'b04a4c'), (26, '5a7a4a'))]
            [t(X + x, y + j, W3, 1, 'd0c4b0' if j % 3 else 'a4988a') for j in range(m)]
            for a in (13, 27): t(X + x + a, y, 1, 24, 'dcd4c4' if f != 2 else '6a4630')
            if (e, k) in ((1, 0), (0, 1)): t(X + x - 1, y + 28, W3 + 2, 1, '6a625c'); [t(X + x + 3 + a * 8, y + 29, 6, 8, z) for a, z in enumerate(r.sample(['e8dcc8', '6c8cb0', 'c86a5c', 'e8dcc8', '8a7aa0', 'd8b870'], 4))]      # teregetés
    x = X + 72; t(x - 2, 48, 36, 104, '3a3c44')      # a lépcsőház üvege
    for j in range(5):
        for k, w2 in enumerate((6, 18, 6)): a = x + (0, 7, 26)[k]; t(a, 50 + j * 20, w2, 18, ('5c7888', '6c8c98', '54707f')[(j + k) % 3]); t(a, 50 + j * 20, w2, 5, '88a4ac'); (j + k) % 3 == 1 and t(a + 2, 57 + j * 20, 3, 8, 'a0b8bc')
    t(x - 2, 98, 36, 2, '8c8478')
    t(x - 8, 152, 48, 4, '8c8078'); t(x - 8, 152, 48, 1, 'b4a89c'); t(x, 156, 32, 32, '3a3c44'); t(x + 4, 158, 24, 30, '5c3428'); t(x + 4, 158, 24, 6, '6c8c98'); t(x + 15, 164, 2, 24, '3c2420'); t(x + 13, 175, 1, 4, 'c8b070'); t(x + 19, 175, 1, 4, 'c8b070'); t(x + 36, 166, 4, 8, 'b8b4b0')
    [t(x - 4 - k * 2, 187 + k * 4, 40 + k * 4, 4, ('b0a498', 'a4988c', '94887e')[k]) for k in range(3)]
    for a in (14, 126): t(X + a, 178, 34, 6, '2c3038'); t(X + a, 178, 34, 1, '6c6468')
    for a, y in ((60, 88), (114, 128), (60, 170)): t(X + a, y, 5, 4, '3a3234')
BL = (1604, 1822, 2040)
for x, m in ((1794, 128), (1808, 150), (2012, 140), (2030, 118)): fa(x, m)
for X, c in zip(BL, (('c0ac90', '8c7e7c', 'ae9a80'), ('d4a888', 'a07c74', 'c49878'), ('b8aa98', '847a7c', 'a6988a'))): tomb3(X, *c)
fa(1794, 112); fa(2008, 122); fa(2226, 132)
for x, a, b in ((1630, 20, 9), (1742, 24, 11), (1850, 22, 10), (1958, 26, 12), (2068, 20, 9), (2180, 24, 11)): lomb(x, 184, a, b, ('46643e', '5a7a4a', '8c9c50', 'b0b05c'), 150, (x, 196))
for X in BL:      # terméskő lábazat, zöld vaskerítés, kőoszlopos kiskapu
    for a, b in ((X - 18, X + 68), (X + 108, X + 194 if X != BL[1] else X + 200)):
        termesko(a, 188, b - a, 10, lambda i, j: False); t(a, 187, b - a, 1, 'e8d8b4'); [t(x, 166, 1, 21, '4c6a58') for x in range(a + 2, b, 5)]; t(a, 166, b - a, 2, '5c7c68'); t(a, 184, b - a, 1, '4c6a58')
    for x in (X + 66, X + 104): termesko(x, 162, 8, 36, lambda i, j: i < x + 2); t(x - 1, 160, 10, 2, 'e8d8b4')
# egyforma sorházak: egy hosszú tető, sok kis kémény, a tömb lakásonként más festék
X = 2246
for j in range(34): t(X - 5, 92 + j, 246, 1, 'b86048' if j % 5 < 3 else '94483a'); j % 5 == 1 and [t(X - 2 + k * 6 + j // 5 % 2 * 3, 92 + j, 3, 1, r.choice(['cc7458', 'a8543f'])) for k in range(40)]
for k, (c, cs) in enumerate((('e0a468', 'a47860'), ('e8b87c', 'ac8468'), ('dc9464', 'a06c5a'), ('e4c084', 'a88c6c'))):
    x = X + k * 59; w = 59; t(x, 126, w, 72, cs); [t(max(x, arnyek(x, j, 126, 12)), j, x + w - max(x, arnyek(x, j, 126, 12)), 1, c) for j in range(126, 198)]; t(x, 190, w, 8, cs); t(x + w - 1, 126, 1, 72, cs)
    t(x + 24, 78, 9, 18, 'a8705a'); t(x + 24, 78, 3, 18, '84543e'); t(x + 23, 76, 11, 2, '6a4a40')
    t(x + 8, 140, 24, 26, 'f0dcb8'); t(x + 10, 142, 20, 22, '3c4a5c'); t(x + 10, 142, 20, 8, '7c98a8'); t(x + 19, 142, 2, 22, 'e8d8b8'); t(x + 6, 166, 28, 2, 'c8a888'); k in (0, 2) and [t(x + 10, 142 + j, 20, 1, '8a5a3a' if j % 3 else '6a4630') for j in range(13 if k else 22)]
    t(x + 38, 146, 16, 52, '6a4630'); t(x + 40, 148, 12, 50, ('6c7c5c', '8a5a3a', '5c7890', '7a3c34')[k]); t(x + 42, 151, 8, 12, '7c98a8'); t(x + 36, 196, 20, 3, 'a89a8c')
t(X - 6, 125, 248, 3, '6a4a40'); t(X - 6, 91, 248, 1, 'd08468')
for x, m in ((2262, 34), (2322, 30), (2380, 38), (2440, 28)):
    for j in range(m): w = 5.5 * math.sin(min(1, (j + 2) / m * 1.3) * 1.57); t(x - w, 199 - m + j, 2 * w, 1, '3a5a40'); t(x + w * .1, 199 - m + j, w * .8, 1, '527848' if j % 4 else '6c9050')      # tuják
# bölcsi: alacsony ház a kert végében, fedett homokozók, óriásplatán, előtte sövény
X = 2500; t(X + 14, 138, 118, 60, 'e4d4ac'); t(X + 14, 138, 12, 60, 'b09c84'); [t(X + 8 + (22 - j) * .4, 116 + j, 130 - (22 - j) * .8, 1, 'c06a50' if j % 5 < 3 else '9c4c3c') for j in range(22)]; t(X + 8, 137, 130, 2, '6a4a40')
for x in (34, 62, 90): t(X + x, 146, 18, 16, 'f0e4c8'); t(X + x + 2, 148, 14, 12, '4c5a6c'); t(X + x + 2, 148, 14, 4, '7c98a8'); t(X + x + 4 + x % 5, 154, 4, 4, ('d85c50', 'e8c050', '5c9cc0')[x % 3])
for x in (X + 150, X + 232):      # fedett homokozók
    for a in (0, 44): t(x + a, 156, 3, 40, '7a5a40'); t(x + a, 156, 1, 40, '9c7854')
    for j in range(11): t(x - 6 + (10 - j) * 1.6, 146 + j, 59 - (10 - j) * 3.2, 1, '8c6a50' if j % 4 else '6a4c3c')
    t(x + 6, 170, 34, 4, 'd8c088')
t(X + 206, 160, 3, 24, 'c84a44'); [t(X + 209 + k, 160 + k, 3, 3, 'e8604c' if k % 6 < 5 else 'c84a44') for k in range(24)]; t(X + 202, 158, 9, 2, 'e8c050')      # csúszda
for j in range(112): w = 12 - 4.5 * j / 112 + (4 * (1 - j / 6) if j < 6 else 0); z = 3 * math.sin(j / 21); t(2700 - w + z, 198 - j, 2 * w, 1, 'a89c84'); t(2700 - w + z, 198 - j, w * .7, 1, '7c7468'); r.random() < .16 and t(2700 + z + r.uniform(-w * .4, w * .5), 198 - j, r.randrange(3, 6), r.randrange(3, 6), r.choice(['c8bc9c', '8c8c6c', 'd8ceb0']))      # platán: foltos kéreg
lomb(2664, 84, 54, 34, ('3a5638', '4a6c42', '728a48', '98a454'), 900, (2698, 118)); lomb(2738, 82, 54, 36, ('3a5638', '4a6c42', '728a48', '98a454'), 900, (2702, 118)); lomb(2700, 58, 92, 54, ('3e5c3c', '547646', '84984c', 'b0b45c'), 2600, (2700, 100))
for i in range(2492, VE + 8):      # nyírt sövény, itt-ott kiritkulva
    y = 170 + .8 * math.sin(i / 9); t(i, y, 1, 28, '46643e'); t(i, y, 1, 2, '84984c')
for _ in range(900): x = r.randrange(2492, VE + 6); y = r.randrange(173, 197); t(x, y, r.randrange(1, 4), 1, r.choice(['5a7a4a', '3a5236', '6c8a4c', '5a7a4a', '7a5a48']))
for x in range(2520, VE, 60): t(x, 166, 2, 32, '4e7c5c')
def oszlop(x):      # betonoszlop lámpával
    t(x, 62, 5, 148, '9c948c'); t(x, 62, 2, 148, '787070'); [t(x + 1, y, 3, 5, '6c6464') for y in range(80, 190, 16)]; t(x - 6, 66, 17, 2, '6a625c'); [t(x + a, 63, 2, 3, 'd8d8d0') for a in (-6, 9)]; t(x + 2, 50, 2, 13, '7c7c80'); [t(x + 2 - k, 50 - k // 3, 1, 2, '7c7c80') for k in range(18)]; t(x - 26, 43, 11, 4, 'c8c8c0'); t(x - 26, 43, 11, 1, '6c6c70')
OSZ = (1590, 1806, 2024, 2236, 2486)
# járda, murvás, poros padka, út
for j in range(198, 270):
    for i in range(HV, VE):
        s2 = False; k = 219 + 2 * math.sin(i / 31) + math.sin(i / 7); sz2 = min(1, (i - HV) / 40, (VE - i) / 40); m = 224 + sz2 * 6 + sz2 * 3 * math.sin(i / 43) + 2 * math.sin(i / 13)
        if j < k: c = '6e6068' if j in (198, 215, 216) else '7e6e72' if i % 26 == 9 else 'c8b08e'
        elif j < m and min(i - HV, VE - i) < 16 + 7 * math.sin(j * 1.3): c = '4c5e44' if s2 else '7a8a4c'
        elif j < m: c = '8c7a72' if s2 else 'd4bc94'
        else: c = '625c6c' if s2 and j < 248 + 5 * math.sin(i / 19) + 3 * math.sin(i / 7) else '8c7e7c'
        t(i, j, 1, 1, c)
for _ in range(420): x = r.randrange(HV, VE - 4); y = r.randrange(221, 229); t(x, y, r.randrange(1, 4), 1, r.choice(['a08c7c', '7c6c68', 'b8a484']))
for _ in range(60): x = r.randrange(HV, VE - 9); t(x, r.randrange(219, 224), r.randrange(3, 9), 2, r.choice(['7a8a4c', '5a7048', '8a9650']))
for _ in range(26): L.folt(r.randrange(HV, VE - 70), r.randrange(252, 266), r.randrange(24, 70), r.randrange(2, 4), r.choice(['86807e', '827674']), 6)
import sys; sys.path.insert(0, 'tools'); import vetulet, numpy as np
L.im = vetulet.fenybe(L.im, 0, 874); SZ = np.array(L.im)[..., 3] > 0; SZ[:, :0] = False; AM = vetulet.maszk(SZ, 270)      # az oszlopok és lámpák nélkül: azoknak a saját talpuktól indul az árnyéka
LA = (1262, 1756 + N, 2036 + N, 2492 + N)
for x in LA: vetulet.rud(AM, x, 4, 208, 116)
for x in OSZ: vetulet.rud(AM, x, 5, 210, 148)
vetulet.rud(AM, 1318 + 128, 23, 208, 183); vetulet.rud(AM, 1318 + 153, 22, 208, 181); vetulet.rud(AM, 1480, 7, 210, 189)      # mosógép, dobozok, tűzcsap
AM[198:] = vetulet.tiszta(AM[198:])
FENYES = L.im.copy(); SOTET = vetulet.vet(L.im, np.ones_like(AM)); L.im = vetulet.vet(L.im, AM); L.p = L.im.load(); EDDIG = np.array(L.im)
exec(sz_lampa)
for x in LA: lampa(x)
for x in OSZ: oszlop(x); t(x - 3, 209, 12, 2, '5e5460')
for a, b in zip((1262,) + OSZ, OSZ + (2790,)):      # vezetékek
    for q, d in ((0, 0), (5, 1)): [t(x, (64 if a != 1262 else 78 - 14 * (x - a) / (b - a)) + q + 26 * ((x - a) / (b - a)) * (1 - (x - a) / (b - a)) * 1.4, 1, 1, '5a4a48') for x in range(max(a, HV) + 6 * (a != 1262), b) if L.p[x, 40][3] == 0 or x % 1 == 0]
X = 1318
t(X + 128, 183, 23, 25, 'f0eee4'); t(X + 128, 183, 4, 25, 'b8b8b8'); t(X + 128, 183, 23, 5, 'd8d8d0'); t(X + 144, 185, 4, 2, 'b03a34'); L.ell(X + 141, 198, 7, 7, 'a8acb0'); L.ell(X + 141, 198, 5, 5, '4c5868'); t(X + 138, 195, 3, 2, '8ca4b0'); t(X + 126, 208, 26, 1, '5c5058')      # mosógép (kint, a járdán)
t(X + 153, 191, 22, 17, 'b88a58'); t(X + 153, 191, 5, 17, '8c6440'); t(X + 162, 191, 3, 17, 'd0a878'); t(X + 151, 208, 25, 1, '5c5058'); t(X + 155, 181, 17, 10, 'c89a68'); t(X + 155, 181, 4, 10, '9c7448')      # dobozok (kint, a járdán)
t(1480, 192, 7, 18, 'b83c34'); t(1481, 189, 5, 3, 'd85c4c'); t(1478, 197, 11, 4, 'd85c4c'); t(1480, 192, 2, 18, '842c2c'); t(1478, 210, 11, 1, '5e5460')      # tűzcsap
katyu(1660, 243)
u = np.array(L.im); m = (u == EDDIG).all(2, keepdims=True); K2 = u.shape[1] // 2      # két fél: van böngésző, amelyik 4096 képpontnál szélesebb képet nem bír
fold = np.concatenate([np.where(m, np.array(q), u)[198:] for q in (FENYES, SOTET)])      # a föld napfényben és árnyékban: ebből veszi a shaders/napos.gdshader a figurák árnyékát
for k in (0, 1): Image.fromarray(u[:, k * K2:(k + 1) * K2].copy()).save(f'art/robogo/ut_{k}.png', optimize=True); Image.fromarray(fold[:, k * K2:(k + 1) * K2].copy()).save(f'art/robogo/ut_fold_{k}.png', optimize=True)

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
