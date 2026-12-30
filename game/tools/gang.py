"""A körfolyosó Bluem ajtaja előtt (Virág, 2026-12-30: „azt sem tudom, hol vagyok”). Ugyanazon a rácson, mint a lakás belseje: az ajtó és a két ablak
ugyanott van, ezért amikor a fal lepereg, minden a helyén marad. A formák a lépcsőház képéé (art/lepcsohaz). -> art/lakas/gang.png. A korlát nincs előtte: metszetben látjuk, és nem vágja ketté Bluemet
python3 tools/gang.py"""
import random, math
from PIL import Image, ImageDraw
r = random.Random(12); W, H = 480, 270
def h(s): return tuple(int(s[i:i + 2], 16) for i in (0, 2, 4))
B = [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]
def dit(x, y, u): return u > (B[y % 4 * 4 + x % 4] + .5) / 16
im = Image.new('RGB', (W, H), h('16121c')); P = im.load(); d = ImageDraw.Draw(im); f = lambda x, y, w, v, c: d.rectangle((x, y, x + w - 1, y + v - 1), fill=h(c)) if w > 0 and v > 0 else None
# fal: sötét vakolat, a két lámpa és az ablakok körül fölmelegszik
F = [h(c) for c in ('2c232b', '392d31', '4c3b38', '655043', '80684e')]
LAMPA = [(262, 44, 118, 150), (311, 170, 74, 96)]
for y in range(22, 239):
    for x in range(W):
        u = .7 + max(2.9 * max(0, 1 - math.hypot((x - a) / c, (y - b) / e)) for a, b, c, e in LAMPA) + .5 * max(0, 1 - math.hypot((x - 191) / 90, (y - 120) / 120)) + .35 * math.sin(x / 47 + 1) * math.sin(y / 39)
        u = max(0, min(3.99, u)); i = int(u); P[x, y] = F[i + (1 if dit(x, y, u - i) else 0)]
# lepergett vakolat: téglák
for cx, cy, w, v in ((36, 60, 24, 12), (440, 78, 30, 16), (252, 206, 18, 8)):
    for y in range(-v, v):
        for x in range(-w, w):
            q = (x / w) ** 2 + (y / v) ** 2 + .22 * math.sin((x + cx) // 4 * 1.9) * math.cos((y + cy) // 3 * 2.3)
            if q < .72:
                s = (cy + y) // 6; fuga = (cy + y) % 6 == 0 or (cx + x + s % 2 * 6) % 12 == 0
                P[cx + x, cy + y] = h('2a1c22' if fuga else ('6a3a38', '7a4540', '5a3034')[(s * 5 + (cx + x + s % 2 * 6) // 12 * 3) % 3])
# a fölső gang alja, konzolok, esővízcsatorna
f(0, 0, W, 22, '1a151f'); f(0, 12, W, 8, '3a3440'); f(0, 12, W, 1, '5c5460'); f(0, 20, W, 2, '100c14')
for x in range(20, W, 92):
    for k in range(16): f(x, 22 + k, 2, 1, '14101a'); f(x + 2, 22 + k, max(0, 16 - k), 1, '241d28' if k % 5 else '14101a')
f(405, 22, 5, 217, '2a2630'); f(405, 22, 1, 217, '4c4654'); f(403, 96, 9, 4, '3a3440'); f(403, 180, 9, 4, '3a3440')
def ablak(x, y, w, v, fug):      # keret, párkány, meleg üveg, osztás
    f(x - 5, y - 5, w + 10, v + 7, '7c7078'); f(x - 5, y - 5, w + 10, 1, 'a89c9e'); f(x - 5, y - 5, 1, v + 7, '94888c'); f(x + w + 4, y - 5, 1, v + 7, '4c434c'); f(x - 2, y - 2, w + 4, v + 4, '4a4048')
    for b in range(v):
        for a in range(w):
            u = 1.1 * max(0, 1 - math.hypot((a - w * .62) / w / .9, (b - v * .42) / v / .75)); i = int(u * 3.2); P[x + a, y + b] = [h(c) for c in ('b87438', 'd89a48', 'ecb85c', 'f8d484')][min(3, i + (dit(x + a, y + b, u * 3.2 - i) if i < 3 else 0))]
    for a in range(fug):      # a függöny két széle, redőkkel
        for q in (x + a, x + w - 1 - a): f(q, y, 1, v, ('8a2438', '6e1c32', 'a83444')[(a // 2) % 3])
def osztas(x, y, w, v, k):
    f(x + w // 2 - 1, y, 3, v, '8c8084'); f(x + w // 2 - 1, y, 1, v, 'b0a4a4')
    for b in k: f(x, y + b, w, 2, '8c8084'); f(x, y + b, w, 1, 'b0a4a4')
    f(x - 8, y + v + 2, w + 16, 5, '8c8084'); f(x - 8, y + v + 2, w + 16, 1, 'b8acac'); f(x - 6, y + v + 7, w + 12, 2, '221a22')
ablak(170, 48, 42, 132, 8); osztas(170, 48, 42, 132, (40, 86)); ablak(98, 48, 40, 58, 0); osztas(98, 48, 40, 58, (18,))
# az ajtó: fölül világító felülvilágító, kétszárnyú, kopott barna
f(292, 142, 38, 97, '5a4e54'); f(292, 142, 38, 1, '94888c'); f(292, 142, 1, 97, '7c7078'); f(296, 146, 30, 93, '2a1c1e')
f(298, 148, 26, 11, 'f0b45c'); f(298, 148, 26, 3, 'f8d484'); f(310, 148, 2, 11, '4a3028'); f(296, 159, 30, 3, '4a3028')
for x in (297, 312):
    f(x, 162, 14, 77, '6a4030'); f(x, 162, 1, 77, '8a5a40'); f(x + 13, 162, 1, 77, '452820')
    for y, v in ((167, 26), (199, 32)): f(x + 3, y, 8, v, '4e2e26'); f(x + 4, y + 1, 7, v - 1, '7a4c38'); f(x + 4, y + v - 1, 7, 1, '8e5c44')
f(313, 196, 2, 5, 'd8a848'); f(313, 196, 1, 2, 'f4d488'); f(292, 236, 38, 3, '3a3038')
f(300, 239, 24, 2, '6a4a3a'); f(300, 239, 24, 1, '8c6448')      # lábtörlő
# a csengő és a két névtábla helye (a betűt a játék írja rá)
f(337, 200, 5, 5, '8a7040'); f(338, 201, 3, 3, 'e8d8a8')
# egy kiszáradt virág, két hete még élt
f(352, 226, 13, 13, '7a3c30'); f(350, 224, 17, 3, '94503c'); f(350, 224, 17, 1, 'b06a4c'); f(352, 238, 13, 1, '4c241f')
for x, y, w, v in ((358, 208, 1, 16), (356, 213, 2, 1), (354, 214, 2, 4), (359, 210, 3, 1), (362, 211, 1, 5), (357, 207, 1, 1)): f(x, y, w, v, '7a6440')
f(353, 218, 2, 1, '94784a'); f(361, 216, 2, 1, '94784a'); f(369, 238, 3, 1, '94784a')
# a szomszéd sötét ajtaja és egy babakocsi helyett: bicikli nélkül, csak egy söprű
f(416, 142, 34, 97, '3c343c'); f(420, 146, 26, 93, '1c1620'); f(422, 148, 22, 11, '28263a'); f(420, 159, 26, 3, '2c2028')
for x in (421, 434): f(x, 162, 12, 77, '33303a'); f(x, 162, 1, 77, '4a4652'); f(x + 2, 167, 8, 26, '28252e'); f(x + 2, 199, 8, 32, '28252e')
f(405, 176, 2, 52, '6a5238'); f(402, 226, 8, 12, '8a6c40'); f(402, 226, 8, 2, '5a4428'); f(404, 230, 1, 8, '6a5230'); f(407, 230, 1, 8, '6a5230')
# lámpa a mennyezeten
f(260, 22, 4, 14, '2a2630'); f(253, 36, 18, 3, '4c4654'); f(256, 39, 12, 5, 'f8e8b0'); f(258, 44, 8, 1, 'e8c070')
# a gang kőlapja és ami alatta van
f(0, 239, W, 1, '7c7076'); f(0, 240, W, 7, '5a5058'); f(0, 247, W, 2, '2a232c')
for x in range(-6, W, 40): f(x, 240, 1, 7, '3e363f')
for x in range(296, 326): 
    for y in range(240, 247):
        if dit(x, y, .55 * (1 - abs(x - 311) / 15)): P[x, y] = h('a87c50')
f(0, 249, W, 21, '17121d')
for x in range(20, W, 92):
    for k in range(14): f(x, 249 + k, 2, 1, '0e0b13'); f(x + 2, 249 + k, max(0, 14 - k), 1, '241d28')
im.save('art/lakas/gang.png')
# a névtábla (Virág, 2026-12-30): Terrence házilag nyomtatott lapja, fekete-fehér arcképekkel; B félrefésült frufruval, T fullcapben. A feliratot a lakas.gd írja alá
PAP_, FEK, SZEL, RAG = 'b4aca6', '1c1820', '8a827e', 'a89a76'
def arckep(ki):      # 30x30, két szín
    m = Image.new('1', (30, 30), 1); e = ImageDraw.Draw(m); K = lambda q, c=0: e.polygon(q, fill=c); R = lambda x, y, x1, y1, c=0: e.rectangle((x, y, x1, y1), fill=c)
    if ki == 'B':
        K([(8, 3), (12, 1), (18, 1), (22, 3), (25, 8), (25, 17), (27, 29), (3, 29), (5, 17), (5, 8)])      # hosszú haj
        K([(9, 9), (22, 9), (22, 18), (19, 22), (17, 23), (14, 23), (12, 22), (9, 18)], 1); R(13, 22, 18, 25, 1); K([(13, 25), (18, 25), (23, 29), (8, 29)], 1)      # arc, nyak, váll
        K([(8, 5), (22, 5), (22, 7), (19, 8), (16, 9), (13, 11), (10, 13), (8, 14)])      # frufru félrefésülve
        for x, y in ((14, 6), (17, 5), (12, 8)): R(x, y, x + 1, y, 1)
        R(11, 14, 12, 15); R(18, 14, 19, 15); R(10, 13, 13, 13); R(17, 13, 20, 13)      # ugyanolyan szem, mint T-é
        R(14, 20, 17, 20)
    else:
        K([(7, 3), (9, 1), (12, 0), (17, 0), (20, 1), (22, 3), (23, 9), (6, 9)]); R(12, 3, 17, 7, 1); R(14, 4, 15, 6)      # fullcap, elöl folt
        R(3, 10, 26, 10); R(4, 11, 25, 11)      # széles, egyenes simléder
        for x, y in ((3, 24), (6, 27), (22, 27), (25, 24)): R(x, 12, x + 1, y)      # egyenes rasztatincsek
        R(9, 12, 20, 19, 1); R(11, 14, 12, 15); R(17, 14, 18, 15); R(10, 13, 13, 13); R(16, 13, 19, 13)      # arc, szem, szemöldök
        R(14, 17, 15, 17)
        K([(9, 17), (11, 19), (13, 18), (16, 18), (18, 19), (20, 17), (20, 22), (17, 26), (12, 26), (9, 22)]); R(13, 21, 16, 21, 1); e.point([(12, 20), (17, 20)], fill=1)      # szakáll, mosoly
        K([(10, 27), (19, 27), (26, 29), (3, 29)])
    return m
# távolról rendes kis névtábla a csengő fölött: két folt-arc, két sor
im = Image.open('art/lakas/gang.png').convert('RGBA'); q = lambda x, y, w, hh, c: im.paste(h(c) + (255,), (x, y, x + w, y + hh))
KICSI = (""".#####.
#######
##..###
#.....#
#.#.#.#
#.....#
##...##
##.#.##""", """.#####.
###.###
#######
#.....#
#.#.#.#
#.###.#
#.###.#
#.###.#""")
X0, Y0 = 336, 178; q(X0, Y0, 21, 18, PAP_); q(X0, Y0 + 17, 21, 1, SZEL); q(X0 + 20, Y0, 1, 18, SZEL)
for k, r_ in enumerate(KICSI):
    for j, sor in enumerate(r_.split()):
        for i_, c in enumerate(sor):
            if c == '#': im.putpixel((X0 + 2 + k * 9 + i_, Y0 + 2 + j), h(FEK) + (255,))
for y, w in ((12, 14), (14, 15)): q(X0 + 2, Y0 + y, w, 1, '6a6268')
q(X0 - 2, Y0 - 1, 4, 2, RAG); q(X0 + 19, Y0 - 1, 4, 2, RAG)
im.save('art/lakas/gang.png')
# közelről (Virág: „lehessen ránagyítani”): snitt.gd, 160x90-es rács háromszorosan
im = Image.new('RGBA', (160, 90)); P2 = im.load()
for y in range(90):
    for x in range(160):
        u = 1.2 + 1.9 * max(0, 1 - math.hypot((x - 44) / 120, (y - 18) / 90)) + .3 * math.sin(x / 23) * math.sin(y / 17); i = max(0, min(3, int(u))); P2[x, y] = F[i + (1 if dit(x, y, u - i) else 0)] + (255,)
q(0, 0, 22, 90, '2a1c1e'); q(0, 0, 15, 90, '6a4030'); q(14, 0, 1, 90, '452820'); q(0, 6, 9, 50, '4e2e26'); q(0, 7, 8, 49, '7a4c38'); q(0, 55, 8, 1, '8e5c44'); q(0, 64, 9, 26, '4e2e26'); q(0, 65, 8, 25, '7a4c38')      # az ajtó széle
q(18, 0, 12, 90, '5a4e54'); q(18, 0, 1, 90, '7c7078'); q(29, 0, 1, 90, '3a3038')
q(49, 11, 68, 63, '241c24'); q(47, 8, 68, 64, PAP_); q(47, 71, 68, 1, SZEL); q(114, 8, 1, 64, SZEL)
for ki, x in (('B', 50), ('T', 82)):
    m = arckep(ki); q(x - 1, 10, 32, 32, FEK)
    for j in range(30):
        for i_ in range(30): im.putpixel((x + i_, 11 + j), h(PAP_ if m.getpixel((i_, j)) else FEK) + (255,))
for x in (43, 111): q(x, 6, 8, 5, RAG); q(x, 10, 8, 1, '8a7c5c')
q(49, 79, 9, 9, '8a7040'); q(49, 79, 9, 1, 'c0a060'); q(51, 81, 5, 5, 'e8d8a8'); q(51, 85, 5, 1, 'b8a878')      # csengő
im.save('art/snitt/nevtabla.png')
# Terrence az ablakban, szemből, a saját színeiben: a feje a bal ablakszemben, a vállból induló karja a jobban integet (2 kép, 26x44; a bal széle a függöny)
im = Image.new('RGBA', (52, 44)); d = ImageDraw.Draw(im); C = lambda q: h(q) + (255,)
HAJ, HAJ2, BOR, BOR2, SZAK, POLO, POLO2 = map(C, ('4e3228', '6e4a36', 'cf946e', 'a46a52', '3c2620', '262038', '38305a'))
KAR = C('9a6048')      # az ablak világos, a kar előtte árnyékban
for k in range(2):
    o = k * 26; pl = lambda q, c: d.polygon([(o + a, b) for a, b in q], fill=c); r = lambda x, y, x1, y1, c: d.rectangle((o + x, y, o + x1, y1), fill=c)
    pl([(1, 3), (4, 0), (9, 0), (12, 3), (13, 9), (13, 24), (0, 24), (0, 9)], HAJ)      # haj a fej mögött
    r(4, 15, 9, 21, BOR2)      # nyak a pólóba fut
    pl([(0, 20), (4, 19), (6, 21), (8, 21), (10, 19), (14, 20), (18, 23), (17, 30), (15, 31), (15, 43), (0, 43)], POLO)      # póló, váll és ujj egyben
    pl([(3, 5), (5, 3), (9, 3), (10, 5), (10, 12), (8, 16), (5, 16), (3, 12)], BOR); r(3, 5, 4, 12, BOR2)
    pl([(3, 10), (5, 11), (8, 11), (10, 10), (10, 14), (8, 18), (5, 18), (3, 14)], SZAK)      # szakáll
    pl([(2, 6), (3, 2), (6, 1), (10, 2), (11, 6), (9, 4), (5, 4)], HAJ)
    for x, y in ((0, 27), (2, 24), (11, 25), (13, 22)): r(x, 6 if x in (0, 13) else 8, x, y, HAJ2); r(x + (1 if x < 6 else -1), 8, x + (1 if x < 6 else -1), y - 2, HAJ)      # raszták a vállon
    h_ = 0 if k == 0 else 2      # alkar a ruhaujjból föl, tenyér
    pl([(15, 26), (18, 24), (19, 25), (19 + h_, 13), (22 + h_, 13), (22, 28), (19, 30), (16, 30)], KAR); d.line([(o + 16, 30), (o + 19, 30), (o + 22, 28)], fill=BOR2)
    pl([(11, 20), (15, 21), (19, 25), (18, 31), (14, 31)], POLO2)
    r(18 + h_, 9, 22 + h_, 13, KAR); [r(18 + a + h_, 6 if a else 7, 18 + a + h_, 9, KAR) for a in (0, 2)]; r(22 + h_, 7, 22 + h_, 9, KAR); r(17 + h_, 11, 17 + h_, 12, KAR)
im.save('art/lakas/gang_terrence.png')
