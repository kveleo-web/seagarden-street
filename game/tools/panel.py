"""Terrence szüleinek terasza egy lakótelepi panel ötödikén (scripts/panel.gd) -> art/panel/*.png. Futtatás a game mappából.
Virág, 2026-12-28: tele növénnyel, a játszós dombra néz; bolt, rendelő, mászóka, óvoda, iskola a távolban; a panelek oldala, középen a lépcsőházi
ablaksorral, geometrikus színmezőkkel, nagy antennákkal."""
import math, random
from PIL import Image, ImageDraw
W, H = 480, 270
BAY = ((0, 8, 2, 10), (12, 4, 14, 6), (3, 11, 1, 9), (15, 7, 13, 5))
def h(c, a=255): return tuple(int(c[i:i + 2], 16) for i in (0, 2, 4)) + (a,)
def sima(p, zart=True, n=7):
    o = []; m = len(p)
    for i in range(m if zart else m - 1):
        a, b, c, d = [p[(i + k) % m] if zart else p[max(0, min(m - 1, i + k))] for k in (-1, 0, 1, 2)]
        for j in range(n):
            t = j / n; o.append(tuple(.5 * (2 * b[k] + (c[k] - a[k]) * t + (2 * a[k] - 5 * b[k] + 4 * c[k] - d[k]) * t * t + (3 * b[k] - a[k] - 3 * c[k] + d[k]) * t ** 3) for k in (0, 1)))
    return o + ([] if zart else [p[-1]])
class Kep:
    def __init__(s, c=None, m=(W, H)): s.im = Image.new('RGBA', m, h(c) if c else (0, 0, 0, 0)); s.d = ImageDraw.Draw(s.im)
    def f(s, p, c): s.d.polygon([(round(x), round(y)) for x, y in sima(p)], h(c))
    def e(s, p, c): s.d.polygon([(round(x), round(y)) for x, y in p], h(c))
    def v(s, p, c, w=1): s.d.line([(round(x), round(y)) for x, y in sima(p, False)], h(c), w)
    def l(s, x0, y0, x1, y1, c): s.d.line((round(x0), round(y0), round(x1), round(y1)), h(c))
    def r(s, x, y, w, g, c):
        if w >= .6 and g >= .6: s.d.rectangle((round(x), round(y), max(round(x), round(x + w) - 1), max(round(y), round(y + g) - 1)), h(c))
R = random.Random(5)
def antenna(k, x, y, m, fajta, c='3a3440', c2='6c6474'):
    """m: magasság. 0: yagi, 1: rács, 2: tányér, 3: nagy árboc kikötőkötéllel"""
    k.r(x, y - m, 1, m, c)
    if fajta == 0:
        k.r(x - 7, y - m, 15, 1, c)
        for i, l in enumerate((7, 5, 5, 4, 3)): k.r(x - 7 + i * 3.5, y - m - l // 2, 1, l, c)
    elif fajta == 1:
        for j in range(4): k.r(x - 5, y - m + j * 3, 11, 1, c)
        k.r(x - 5, y - m, 1, 10, c); k.r(x + 5, y - m, 1, 10, c)
    elif fajta == 2: k.f([(x - 4, y - m - 3), (x + 1, y - m - 5), (x + 3, y - m), (x, y - m + 4), (x - 3, y - m + 2)], 'd8d4c8'); k.f([(x - 1, y - m - 3), (x + 2, y - m - 4), (x + 2, y - m + 1), (x, y - m + 3)], 'a8a49c'); k.l(x - 2, y - m, x - 7, y - m - 3, c)
    else:
        for j in range(0, m, 5): k.r(x - 1, y - m + j, 3, 1, c2 if j % 10 else c)
        k.l(x, y - m + 4, x - 11, y, c2); k.l(x, y - m + 4, x + 11, y, c2)
        for j, l in enumerate((9, 9, 7, 5)): k.r(x - l, y - m + j * 4, l * 2 + 1, 1, c)
        for o in (-1, 1): k.r(x + o * 9, y - m - 2, 1, 7, c); k.r(x + o * 7, y - m + 6, 1, 5, c)

def hezag(k, x, y, w):
    for i in range(int(w)): q = k.im.getpixel((x + i, y)); k.im.putpixel((x + i, y), tuple(int(v * .86) for v in q[:3]) + (255,))

def falkep(k, x, y, w, m, alakok):
    """egyetlen nagy színmező a fal közepén, rézsútos, szögletes formákból; a pontok a fal arányában (0–1)"""
    kep = Image.new('RGBA', (w, m)); d = ImageDraw.Draw(kep)
    for c, pts in alakok: d.polygon([(round(a * (w - 1)), round(b * (m - 1))) for a, b in pts], h(c))
    k.im.alpha_composite(kep, (x, y))

def oldal(k, x, y, w, em, szin, minta, sz=6, tav=False):
    """panelház az oldala felől: két színes falmező, középen a lépcsőház ablaksora. em: emelet, sz: egy szint magassága"""
    m = em * sz; a, b, c, d = szin      # alap, árnyék, mező1, mező2
    k.r(x, y - m, w, m, a); kx = x + w / 2
    if isinstance(minta, list): falkep(k, x, y - m, w, m, minta)
    elif minta == 0:      # egymásra tolt negyedkörök
        for j in range(0, em, 4):
            t = y - m + j * sz; g = min(4, em - j) * sz
            for yy in range(g):
                u = math.sqrt(max(0, 1 - (yy / (4 * sz)) ** 2)) * (w / 2 - 5); k.r(x + 1, t + yy, u, 1, c); k.r(x + w - 1 - math.sqrt(max(0, 1 - ((4 * sz - yy) / (4 * sz)) ** 2)) * (w / 2 - 5), t + yy, math.sqrt(max(0, 1 - ((4 * sz - yy) / (4 * sz)) ** 2)) * (w / 2 - 5), 1, d)
    elif minta == 1:      # háromszögek
        for j in range(0, em, 3):
            t = y - m + j * sz; g = min(3, em - j) * sz
            k.e([(x, t), (kx - 5, t), (x, t + g - 1)], c if j % 2 == 0 else d); k.e([(x + w - 1, t), (x + w - 1, t + g - 1), (kx + 5, t + g - 1)], d if j % 2 == 0 else c)
    else:      # lépcsőző tömbök
        for j in range(em):
            u = (w / 2 - 5) * ((j * 2 // 3) % 4 + 1) / 4; k.r(x, y - m + j * sz, u, sz, c); k.r(x + w - u, y - m + (em - 1 - j) * sz, u, sz, d)
    if not isinstance(minta, list): k.r(kx - 5, y - m, 10, m, b); k.r(kx - 4, y - m, 8, m, 'cfc6b4' if not tav else a)
    for j in range(em):      # lépcsőházi ablakok, félszinttel eltolva
        yy = y - m + j * sz + 1; g = sz - 2
        fel = R.random(); cc = 'f2d088' if fel < .16 else '4c6674' if fel < .7 else '6a8892'
        k.r(kx - 3, yy, 6, g, cc); k.r(kx, yy, 1, g, 'a09a90'); k.r(kx - 3, yy, 6, 1, 'e4dccc' if not tav else cc)
    if not tav:
        for j in range(em + 1): hezag(k, x, y - m + j * sz, w) if j else None      # panelhézag
        for j in range(em): k.r(kx - 3, y - m + j * sz + 1, 6, sz - 2, 'f2d088' if j in (3, 8) else '4c6674' if j % 3 else '6a8892'); k.r(kx, y - m + j * sz + 1, 1, sz - 2, 'b8b0a0')
        k.r(x + w - 2, y - m, 2, m, b)
    k.r(x - 1, y - m - 2, w + 2, 2, '8c8478' if not tav else b)

def homlok(k, x, y, w, em, szin, sz=6, osz=9):
    """a hosszú oldal: loggiák, köztük színes mellvédek"""
    m = em * sz; a, b, c, d = szin; k.r(x, y - m, w, m, a)
    for j in range(em):
        for i in range(int(w // osz)):
            xx = x + 1 + i * osz; yy = y - m + j * sz
            if i % 3 == 1:      # loggia
                k.r(xx, yy + 1, osz - 1, sz - 1, '4a4650'); k.r(xx, yy + sz - 3, osz - 1, 3, c if (i // 3 + j // 2) % 2 else d)
                if R.random() < .3: k.r(xx + 1, yy + 1, 3, 2, R.choice(['e4dccc', 'c86a5a', '7aa0a8']))
                elif R.random() < .3: k.r(xx + 2, yy + 1, 4, 2, '6a8a54')
            else: k.r(xx + 1, yy + 2, osz - 4, sz - 3, 'f2d088' if R.random() < .1 else R.choice(['5a7480', '6a8892', '4c6674'])); k.r(xx + 1, yy + 2, osz - 4, 1, 'e4dccc')
        k.r(x, y - m + j * sz, w, 1, b)
    k.r(x - 1, y - m - 2, w + 2, 2, '8c8478')

def oldalrol(k, x0, x1, t0, t1, b0, b1, oszl, em, rajz):
    """hosszú homlokzat térben: x0 a közeli, x1 a távoli éle; t/b a tető és a föld magassága ott. Az ablak mindig egyenes, csak a sor lépcsőzik."""
    h0, h1 = b0 - t0, b1 - t1
    def X(u): q = 1 / (1 / h0 + (1 / h1 - 1 / h0) * u); return x0 + (x1 - x0) * (h0 - q) / (h0 - h1)
    for i in range(oszl):
        a, b = sorted((round(X(i / oszl)), round(X((i + 1) / oszl)))); f = ((a + b) / 2 - x0) / (x1 - x0); t = t0 + (t1 - t0) * f; g = (b0 + (b1 - b0) * f - t) / em
        for j in range(em): y = round(t + j * g); rajz(k, i, j, a, y, b - a, round(t + (j + 1) * g) - y)

def fa(k, x, y, m, faj, sz):
    a, b, c = sz
    k.f([(x - m * .2, y - 1), (x + m * .3, y - 3), (x + m * .85, y), (x + m * .4, y + m * .14), (x - m * .1, y + 3)], '4e6a40')
    if faj == 'jegenye':
        k.r(x, y - 5, 2, 5, '5a4636'); k.f([(x, y - m), (x + 4, y - m * .7), (x + 5, y - m * .35), (x + 3, y - 4), (x - 2, y - 4), (x - 4, y - m * .35), (x - 3, y - m * .7)], a)
        for _ in range(int(m * .7)): yy = y - 5 - R.random() * (m - 9); u = 3.4 * math.sin(math.pi * min(.95, (y - yy) / m)); k.r(x + R.uniform(-u, u * .3), yy, 2, 2, b if R.random() < .7 else c)
    else:
        if faj == 'nyir':
            k.r(x, y - m * .6, 2, m * .6, 'e4dccc'); [k.r(x, y - q, 1, 1, '5a4636') for q in range(3, int(m * .6), 4)]
        else: k.r(x - 1, y - m * .5, 3, m * .5, '5a4636')
        for _ in range(int(m * 1.3)):
            u = R.random() * math.tau; q = math.sqrt(R.random()); xx = x + math.cos(u) * q * m * .38; yy = y - m * .68 + math.sin(u) * q * m * .32
            s = R.choice((3, 4, 5)); k.r(xx - s / 2, yy - s / 2, s, s - 1, a if yy > y - m * .6 or R.random() < .25 else b if R.random() < .72 else c)

k = Kep('a4c6cc')
for y in range(150):      # ég: két árnyalat, pöttyös átmenettel
    for x in range(W):
        t = y / 120 + (BAY[y // 2 % 4][x // 2 % 4] / 16 - .5) * .3
        k.im.putpixel((x, y), h('9cc0ca' if t < .35 else 'b4d0d0' if t < .75 else 'd0dacc'))
for pts, a, b in [([(60, 40), (92, 24), (140, 20), (178, 30), (216, 28), (250, 44), (222, 54), (170, 50), (130, 58), (88, 52)], 'e8e0d0', 'd0cabe'), ([(270, 26), (306, 14), (356, 18), (392, 10), (440, 22), (432, 34), (380, 32), (340, 40), (300, 36)], 'e8e0d0', 'd0cabe'), ([(196, 76), (240, 66), (290, 70), (330, 64), (352, 74), (300, 82), (240, 84)], 'e4d8c4', 'd0c8ba')]:
    k.f(pts, b); k.f([(x + (sum(p[0] for p in pts) / len(pts) - x) * .06, y - 3) for x, y in pts], a)
# Az ötödikről nézünk le: a szemmagasság a házak ötödik emelete (y = 122), a föld alattunk terül el, a lapostetőkre rálátni.
k.f([(-20, 120), (60, 108), (130, 112), (210, 102), (300, 110), (380, 104), (500, 113), (500, 160), (-20, 160)], '9cb4b0')
for x, m in ((280, 40), (290, 46), (302, 36)):      # az erőmű kéményei
    k.r(x, 124 - m, 3, m, 'b8aca4'); [k.r(x, 124 - m + j * 7, 3, 3, 'b0685c') for j in range(3)]
for x, w, em in ((262, 14, 8), (310, 24, 9), (336, 16, 8)): oldal(k, x, 133, w, em, ('c4c0b4', 'a8a89f', 'b89c84', '94acac'), [('b07c64', [(.1, .1), (.9, .3), (.4, .55)]), ('8ca8a8', [(.1, .1), (.4, .55), (.1, .9)]), ('c8a868', [(.4, .55), (.9, .3), (.85, .9), (.1, .9)])], 4, True)
for x in (269, 322, 344): antenna(k, x, 133 - {269: 32, 322: 36, 344: 32}[x] - 2, 8, 0, '7c7c80', '94949a')
k.e([(226, 73), (252, 73), (243, 90), (242, 134), (236, 134), (235, 90)], 'c8bfb0'); k.e([(243, 73), (252, 73), (243, 90), (242, 134), (240, 134), (240, 90)], 'a49a8e')      # a víztorony: bordás tölcsér karcsú száron
for i, x in enumerate((229, 233, 237, 241, 245, 249)): k.l(x, 74, 236 + i, 89, 'e2dac8' if x < 240 else '8c8278')
k.r(225, 70, 28, 3, 'e2dac8'); k.r(243, 70, 10, 3, 'b8ae9e'); k.r(225, 73, 28, 1, '8c8278'); k.r(238, 63, 1, 7, '5a5460'); k.r(236, 65, 5, 1, '5a5460')
k.f([(-10, 134), (100, 128), (220, 131), (330, 128), (490, 132), (490, 280), (-10, 280)], '86a062')      # a lakótelep földje
for _ in range(90): x = R.randrange(150, 360); k.r(x, 126 + R.randrange(10), R.randrange(4, 9), 3, R.choice(['5e7a50', '6e8a5a', '8aa06a']))
k.e([(-5, 150), (120, 143), (260, 141), (380, 143), (485, 150), (485, 156), (380, 148), (260, 146), (120, 148), (-5, 156)], 'a8a49c'); k.v([(-5, 153), (120, 145), (260, 143), (380, 145), (485, 153)], 'c4c0b4')      # út
for x, y, c in ((172, 143, 'c23446'), (198, 142, 'e8dcc8'), (246, 142, '4c7490'), (338, 143, 'd8a04c')): k.r(x, y - 2, 9, 4, c); k.r(x + 2, y - 3, 5, 2, '3a4650'); k.r(x, y + 2, 9, 1, '7a7a74')
# a házak: egyetlen nagy, rézsútos falkép a lépcsőházi ablaksor körül
FA = [('c8653f', [(.08, .3), (.62, .06), (.92, .2), (.5, .5), (.2, .52)]), ('8a3a34', [(.62, .06), (.92, .2), (.72, .34), (.5, .22)]), ('e0a848', [(.2, .52), (.5, .5), (.92, .2), (.94, .55), (.6, .78)]), ('3f7f86', [(.06, .58), (.2, .52), (.6, .78), (.44, .95), (.1, .84)]), ('f0d9a0', [(.36, .36), (.62, .27), (.52, .5), (.3, .51)]), ('24505c', [(.6, .78), (.94, .55), (.92, .8), (.44, .95)])]
FC = [('3f7f86', [(.06, .1), (.5, .16), (.9, .42), (.42, .5)]), ('24505c', [(.06, .1), (.42, .5), (.1, .62)]), ('a8433c', [(.42, .5), (.9, .42), (.94, .7), (.56, .9), (.24, .74)]), ('d8893c', [(.1, .62), (.42, .5), (.24, .74), (.56, .9), (.12, .93)]), ('f0d9a0', [(.5, .16), (.94, .08), (.9, .42), (.7, .29)]), ('6e2a34', [(.62, .47), (.9, .42), (.94, .7), (.74, .8)])]
SZA = ('dccfb4', 'b4a68c', 'c8653f', 'e0a848')
# a menta torony: elöl loggiák, sötét csík apró ablakokkal, a tűzfalán egyetlen, árnyalatnyi, rézsútos lapokból álló mező
k.e([(150, 60), (157, 55), (157, 154), (150, 154)], '3f7468'); k.r(157, 55, 36, 99, 'a8cfc4'); k.r(193, 60, 8, 94, '5c9486')
for j in range(12):
    y = 58 + j * 8; k.r(157, y - 1, 36, 1, 'd4e8e0'); k.r(196, y + 2, 2, 3, 'e8f0ea' if j % 3 else '3a5a58')
    for i in range(5):
        x = 159 + i * 7; q = (i * 7 + j * 5) % 13; k.r(x, y, 6, 7, '3a4c50'); k.r(x, y + 4, 6, 3, '86b8aa')
        if q in (2, 9): k.r(x, y, 6, 4, 'dce8e4'); k.r(x + 2, y, 1, 4, '8aa8a4'); k.r(x + 4, y, 1, 4, '8aa8a4')
        elif q == 5: k.r(x, y, 6, 3, 'e0c890')
        elif q == 11: k.r(x + 1, y + 1, 4, 3, 'f2d088')
falkep(k, 201, 60, 24, 94, [('c0dcd2', [(0, 0), (1, 0), (1, 1), (0, 1)]), ('dcefe8', [(0, 0), (.62, 0), (.3, .22), (0, .3)]), ('a4ccc0', [(.3, .22), (.98, .1), (.9, .36), (.34, .44)]), ('e8f6f0', [(.34, .44), (.9, .36), (.62, .62), (.1, .66)]), ('90bcb0', [(0, .3), (.3, .22), (.34, .44), (.1, .66), (0, .62)]), ('b0d4c8', [(.62, .62), (1, .4), (1, .82), (.7, .88)]), ('98c4b8', [(.1, .66), (.62, .62), (.7, .88), (.2, .96)]), ('dcefe8', [(0, .78), (.2, .96), (.1, 1), (0, 1)])])
k.r(156, 53, 38, 2, 'e4f0ea'); k.r(193, 58, 33, 2, 'e4f0ea'); k.r(164, 47, 20, 6, '86b8aa'); k.r(164, 47, 20, 1, 'd4e8e0')
antenna(k, 160, 53, 10, 1); antenna(k, 174, 47, 25, 3); antenna(k, 189, 53, 17, 0); antenna(k, 200, 58, 9, 2); antenna(k, 215, 58, 19, 0)
def lapos(x, y, w, g, t, a, b, teto):      # alacsony ház, a tetejére rálátunk
    k.e([(x - 1, y), (x + w, y), (x + w + 9, y + 4), (x + 4, y + 4)], '6c8850'); k.r(x, y - g, w, g, a); k.r(x + w - 2, y - g, 2, g, b)
    k.e([(x, y - g - 1), (x + 6, y - g - t), (x + w + 5, y - g - t), (x + w - 1, y - g - 1)], teto); k.r(x, y - g - 1, w, 2, b); k.l(x + 6, y - g - t, x + w + 5, y - g - t, 'e4dccc')
lapos(162, 163, 60, 13, 9, 'd8b87c', '9c7c4c', 'b0a898')      # iskola, órával, tornapályával
for j in range(2):
    for i in range(8): k.r(165 + i * 7, 151 + j * 6, 5, 4, '5a7480' if (i + j) % 5 else 'f2d088')
for i in range(4): k.r(176 + i * 11, 144, 5, 2, '8a8478'); k.r(176 + i * 11, 144, 5, 1, 'd0e0e0')
k.r(187, 147, 9, 8, 'e8dcc4'); k.r(190, 149, 3, 4, 'fffbe6'); k.r(191, 149, 1, 2, '3a3440'); k.r(191, 151, 2, 1, '3a3440')
lapos(236, 163, 34, 8, 9, 'e49a78', 'a85a4c', 'c87058')      # óvoda: napocska a tetején, homokozó az udvaron
for i in range(4): k.r(239 + i * 8, 157, 5, 4, ['5a8c90', 'f2d088', '5a7480', '6a8892'][i])
k.r(253, 148, 5, 3, 'f6d060'); k.r(250, 149, 1, 1, 'f6d060'); k.r(260, 149, 1, 1, 'f6d060'); k.r(255, 146, 1, 1, 'f6d060'); k.e([(246, 167), (260, 167), (263, 171), (248, 171)], 'e0c88c'); k.l(246, 167, 260, 167, 'b0744a')
lapos(284, 164, 24, 9, 8, 'dce0d8', 'a0a8a4', 'c0c8c4'); k.r(293, 156, 2, 6, '3f8a5c'); k.r(291, 158, 6, 2, '3f8a5c'); k.r(286, 159, 4, 5, '5a7480'); k.r(300, 158, 5, 3, '6a8892')      # rendelő zöld kereszttel
k.e([(228, 167), (346, 167), (350, 175), (222, 175)], '9c9a96'); k.l(228, 167, 346, 167, 'c4c0b4')      # parkoló
for i, c in enumerate(('c23446', '4c7490', 'e8dcc8', '3a3c48', 'e0b030', '8a9aa4', 'e8dcc8', '3a3c48', '5c8a6c', 'c23446', '8a9aa4')):
    x = 230 + i * 10 + (i > 4) * 4; k.r(x, 169, 7, 4, c); k.r(x + 1, 168, 5, 2, '3a4650'); k.r(x + 1, 167, 5, 1, c); k.r(x, 173, 7, 1, '5c5a5c')
lapos(312, 165, 42, 9, 8, 'd8d0c0', '8c8478', 'a09888'); k.r(311, 155, 44, 4, 'c8303a'); k.r(311, 155, 44, 1, 'ec6a60'); k.r(311, 158, 44, 1, '8a1c2c'); k.r(314, 160, 14, 4, 'f2d088'); k.r(331, 160, 4, 5, '3c3844'); k.r(338, 160, 12, 4, '5a7480'); k.r(339, 162, 4, 2, '6a9a5c'); k.r(345, 162, 3, 2, 'd8893c')
k2, k3 = Kep(), Kep()
# a domb fölülről: fényes oldala balra, árnyéka jobbra, körben ösvény, átlósan kettő
k2.f([(66, 214), (90, 190), (150, 176), (236, 171), (316, 177), (384, 192), (412, 216), (380, 242), (300, 256), (180, 256), (96, 242)], '789656')
k2.f([(210, 182), (270, 178), (330, 186), (380, 204), (386, 224), (330, 244), (250, 250), (262, 220), (244, 198)], '64824c')
k2.f([(92, 212), (118, 193), (170, 182), (230, 180), (258, 190), (268, 208), (250, 232), (196, 244), (130, 238)], '92ae60')
k2.f([(140, 206), (170, 192), (216, 188), (240, 196), (236, 210), (204, 220), (160, 220)], 'a8c06c'); k2.f([(176, 202), (204, 195), (226, 199), (214, 208), (186, 210)], 'b8cc78')
for _ in range(170):
    x = R.randrange(50, 430); y = R.randrange(178, 250); k2.r(x, y, R.randrange(2, 5), 1, R.choice(['a8c06c', '6e8c50', '7e9c58', 'b8c878']))
for q, w in (([(44, 236), (96, 226), (140, 232), (190, 222), (212, 204), (260, 196), (312, 192), (350, 178)], 4), ([(230, 172), (222, 186), (214, 202)], 3), ([(214, 204), (262, 222), (330, 226), (440, 238)], 3)):
    k3.v([(x, y + 2) for x, y in q], 'a8946c', w); k3.v(q, 'cdb990', w)
def arny(x, y, w, g=3): k3.f([(x, y), (x + w * .5, y - g * .4), (x + w, y + g * .3), (x + w * .6, y + g), (x + 2, y + g * .8)], '56743f')
arny(314, 209, 40, 5)      # gömbmászóka, belelátni
for o in (-13, -9, -4, 0, 4, 9, 13):
    k3.v([(328, 194), (328 + o * .8, 199), (328 + o, 209)], 'c23446' if o % 2 else '3f7f86')
k3.v([(315, 205), (321, 208), (328, 209), (335, 208), (341, 205)], 'd8893c'); k3.v([(315, 205), (322, 202), (334, 202), (341, 205)], 'b06a30'); k3.v([(319, 199), (328, 201), (337, 199)], 'd8893c')
arny(170, 209, 44, 5); k3.r(170, 192, 2, 16, '6a5a50'); k3.r(178, 192, 2, 16, '6a5a50'); [k3.r(170, 196 + j * 4, 9, 1, 'a09080') for j in range(3)]; k3.e([(167, 192), (171, 188), (183, 188), (180, 192)], 'c23446'); k3.r(167, 192, 13, 1, '8a2434')
k3.v([(180, 192), (189, 199), (197, 206), (205, 208)], 'e0a848', 4); k3.v([(181, 195), (189, 202), (197, 209), (205, 210)], 'a8743c')
arny(276, 216, 34, 4)
for x in (280, 302): k3.l(x, 198, x - 4, 214, '8a5636'); k3.l(x, 198, x + 4, 216, '8a5636')
k3.r(280, 197, 23, 2, 'b0744a')
arny(174, 235, 26, 4); k3.e([(174, 230), (192, 230), (195, 234), (176, 234)], 'c88a58'); k3.r(174, 227, 18, 2, '8a5636'); k3.r(177, 234, 1, 3, '4a4038'); k3.r(193, 234, 1, 3, '4a4038')      # pad
k.im.alpha_composite(k2.im, (0, 0), (0, 9)); 
for x, m, f in ((160, 24, 'nyir'), (228, 26, 'jegenye'), (277, 20, 'nyir'), (313, 28, 'jegenye'), (226, 18, 'nyir')): fa(k, x, 172, m, f, ('4e6a44', '6a8a50', '94a860'))
k.im.alpha_composite(k3.im, (0, 0), (0, 17))
# elöl két hosszú ház térben. Balra a barna erkélyes: a tűzfalán házszám és lila sáv; jobbra a pasztell, piros-sárga kockákkal.
k.f([(40, 200), (92, 200), (156, 170), (214, 178), (190, 192), (110, 214), (40, 216)], '56743f')
k.e([(40, 36), (92, 26), (92, 206), (40, 197)], 'd8c6a0'); k.e([(40, 33), (92, 23), (92, 27), (40, 37)], '8c8478'); k.e([(44, 60), (47, 60), (47, 198), (44, 198)], 'c4b08a')
for j in range(1, 10): k.l(40, 36 + j * 16.1, 92, 26 + j * 18, 'c4b08a')
for j, c in enumerate(('a8a4b4', '948ea4', '80788e', '80788e')): y = 34 + j * 42; k.e([(62, y + 5), (76, y + 2), (76, y + 38), (62, y + 40)], c); k.e([(73, y + 3), (76, y + 2), (76, y + 38), (73, y + 38)], '6c6480')
for q in ((65, 82, 1, 4), (65, 86, 4, 1), (68, 82, 1, 9), (71, 81, 4, 1), (71, 81, 1, 4), (71, 85, 4, 1), (74, 85, 1, 5), (71, 89, 4, 1)): k.r(*q, 'f0e8d8')      # házszám: 45
def erkelyes(k, i, j, x, y, w, g):
    k.r(x, y, w, g, 'b8aa94'); k.r(x, y, w, 1, '988a78')
    if i % 4 in (1, 2):      # erkély: barna mellvéd, kilóg, alatta árnyék; itt-ott beépítve vagy ponyvával
        q = (i // 4 * 7 + j * 5) % 11; k.r(x, y + 1, w, g - 1, '4a3c3c'); k.r(x, y + g - max(4, g * .45), w, max(4, g * .45), '7c4a38' if q % 3 else '8a7468'); k.r(x, y + g - max(4, g * .45), w, 1, 'b0785a'); k.r(x, y + g - 1, w, 1, '4a2c28')
        if q == 4: k.r(x, y + 1, w, 3, '3f8a5c')
        elif q == 7: k.r(x, y + 2, w, g * .45, '8aa8b0')
        elif q == 2 and i % 4 == 1: k.r(x + 1, y + 3, 3, g * .3, 'e4dccc')
        elif q == 9: k.r(x, y + g * .4, w, 2, '6a9a5c')
    elif w > 2: q = (i * 5 + j * 3) % 13; k.r(x + 1, y + g * .3, w - 2, g * .45, 'f2d088' if q == 0 else 'e4dccc' if q in (3, 8) else '4c6674'); k.r(x + 1, y + g * .3 + round(g * .45), w - 2, 1, 'd8ccb8')
k.e([(92, 23), (154, 59), (154, 62), (92, 27)], '7c746c'); oldalrol(k, 92, 154, 27, 62, 206, 171, 12, 10, erkelyes); k.r(92, 26, 1, 180, 'f0e0bc')
antenna(k, 86, 24, 20, 1); antenna(k, 108, 32, 23, 0); antenna(k, 124, 42, 24, 3); antenna(k, 141, 52, 12, 2, '3a3440')
KOCKA = {(1, 1): 'c8453c', (3, 2): 'e8b83c', (4, 4): 'c8453c', (5, 1): 'e8b83c', (5, 5): 'c8453c', (8, 1): 'c8453c', (9, 3): 'e8b83c', (9, 6): 'c8453c', (12, 2): 'e8b83c', (12, 4): 'c8453c', (2, 6): 'e8b83c', (3, 6): 'c8453c', (2, 7): 'c8453c', (3, 7): 'e8b83c', (14, 5): 'e8b83c', (15, 6): 'c8453c', (7, 8): 'd8893c', (6, 8): 'd8893c', (14, 1): 'c8453c'}
def pasztell(k, i, j, x, y, w, g):
    c, a = (('b8c8dc', '98aac4'), ('c0d490', 'a0b874'), ('b8c8dc', '98aac4'), ('dcdca4', 'bcbc84'))[(i + (1 if j > 5 else 0)) // 4 % 4]; c = KOCKA.get((i, j), c)
    k.r(x, y, w, g, c)
    if w > 2: q = (i * 7 + j * 5) % 17; k.r(x + 1, y + g * .3, w - 2, g * .45, 'f2d088' if q == 0 else 'f0ece0' if q in (4, 9, 13) else '4c6674'); k.r(x + 1, y + g * .3, w - 2, 1, 'f0ece0')
    if (i, j) not in KOCKA: k.r(x, y, w, 1, a)
k.e([(456, 26), (350, 70), (350, 74), (456, 31)], '8c8478'); k.f([(346, 163), (456, 200), (456, 214), (380, 206), (322, 180), (316, 172)], '56743f'); oldalrol(k, 456, 350, 30, 74, 206, 163, 17, 10, pasztell)
antenna(k, 360, 68, 12, 1); antenna(k, 374, 62, 24, 3); antenna(k, 393, 54, 21, 0); antenna(k, 412, 46, 10, 2)
for x, y, m, f, o in ((62, 216, 40, 'lomb', 0), (104, 210, 30, 'lomb', 1), (142, 198, 26, 'nyir', 0), (236, 228, 14, 'lomb', 0), (344, 184, 22, 'lomb', 1), (372, 200, 32, 'nyir', 0), (404, 212, 36, 'lomb', 0), (436, 220, 42, 'lomb', 1), (96, 246, 24, 'lomb', 0)): fa(k, x, y, m, f, ('44603e', '60804a', '8ca45a') if not o else ('6e7434', '94943c', 'c8b84c'))
k.im.convert('RGB').save('art/panel/hatter.png')

# A terasz: szűk, a figurák kétszer akkorák, mint máshol (Virág, 2026-12-28: „sokkal klausztrofóbabb”). Szemmagasság y = 138; ami közelebb van, onnan széttart.
BX, JX, FY, PY = 106, 374, 37, 247      # a nyílás: bal és jobb fal, födém, padló
l = Kep()
l.e([(0, 0), (479, 0), (JX, FY), (BX, FY)], 'b8ac94'); l.e([(0, 0), (479, 0), (460, 7), (20, 7)], 'a89c86'); l.e([(BX, FY - 4), (JX, FY - 4), (JX, FY), (BX, FY)], '8c806c')
for x in (150, 240, 330): l.l(240 + (x - 240) * 1.7, 0, x, FY - 4, '9c907a')
l.e([(0, 0), (BX, FY), (BX, PY), (0, 285)], 'd2c09a'); l.e([(BX - 9, FY - 3), (BX, FY), (BX, PY), (BX - 9, PY + 3)], 'b0a07c'); l.r(BX - 1, FY, 1, PY - FY, '7c705a')
l.e([(479, 0), (JX, FY), (JX, PY), (479, 285)], 'b8a47e'); l.e([(JX, FY), (JX + 6, FY - 2), (JX + 6, PY + 2), (JX, PY)], 'e4d4ae'); l.r(JX, FY, 1, PY - FY, '7c705a')
for x, y, w in ((66, 40, 7), (74, 58, 4), (88, 70, 6), (402, 50, 6), (410, 66, 4), (436, 150, 7), (84, 146, 4)): l.r(x, y, w, 1, 'a8986f')
# bal oldalt az ajtó a szobába, mellette polc
l.e([(0, 92), (52, 104), (52, 266), (0, 284)], 'efe6d2'); l.e([(0, 98), (47, 109), (47, 212), (0, 222)], '46343a'); l.e([(0, 98), (47, 109), (47, 111), (0, 100)], '2c2630'); l.r(47, 108, 2, 105, 'c4b89c'); l.e([(0, 230), (46, 219), (46, 260), (0, 275)], 'dcd0b8'); l.e([(0, 230), (46, 219), (46, 220), (0, 231)], 'b8ac94')
l.e([(20, 104), (47, 110), (47, 212), (36, 214), (31, 180), (24, 140)], 'e8dcc4'); l.e([(36, 108), (47, 110), (47, 212), (42, 213), (40, 170)], 'c8b89c'); l.e([(27, 106), (30, 107), (35, 150), (37, 200), (33, 180)], 'fff6e2')      # függöny
l.r(8, 150, 12, 13, 'f2c878'); l.r(8, 150, 12, 2, 'fbe4b0'); l.r(13, 163, 2, 26, '241c26'); l.e([(0, 189), (24, 187), (24, 190), (0, 193)], '7a4a38'); l.r(44, 176, 4, 9, '8c8478')
FE = lambda x, y: 138 + (y - 138) * (1 + (abs(x - 240) - 134) / 134 * .42)      # a falon futó vízszintes él
def polc(x0, x1, y, c='a8744a'):
    l.e([(x0, FE(x0, y)), (x1, FE(x1, y)), (x1, FE(x1, y) + 4), (x0, FE(x0, y) + 4)], c); l.e([(x0, FE(x0, y)), (x1, FE(x1, y)), (x1, FE(x1, y) + 1), (x0, FE(x0, y) + 1)], 'd89a68')
# a jobb falon befőttek: lecsó, uborka, baracklekvár
for y in (92, 122): polc(378, 472, y)
for y, sor in ((92, ('c84a30', 'c84a30', '8a9a44', 'e0943c', 'c84a30', '8a9a44')), (122, ('e0943c', '8a9a44', 'c84a30', 'c84a30', 'e0943c', '8c3048'))):
    for i, c in enumerate(sor):
        x = 381 + i * 15 + i * i * .5; w = 9 + i * .7; yy = FE(x + w / 2, y); g = 15 + i; l.r(x, yy - g, w, g, c); l.r(x, yy - g, 2, g, 'f0c8a0'); l.r(x + w - 2, yy - g, 2, g, '6a3428'); l.r(x, yy - g - 3, w, 4, ('e8e0d0', 'c23446', '4c7490')[i % 3]); l.r(x + 2, yy - g + 6, w - 5, 5, 'f4ead8'); l.r(x + 3, yy - g + 8, w - 7, 1, 'a89880')
# korlát
l.e([(BX, PY), (JX, PY), (479, 269), (0, 269)], 'a48a68'); 
for i in range(11):
    x = 90 + i * 30; q = lambda xx, yy: 240 + (xx - 240) * (1 + (yy - PY) / 60)
    l.e([(q(x, PY), PY), (q(x + 29, PY), PY), (q(x + 29, 256), 256), (q(x, 256), 256)], ('b89c78', 'ac9070', 'c0a682')[i % 3]); l.e([(q(x + 15, 258), 258), (q(x + 44, 258), 258), (q(x + 44, 270), 270), (q(x + 15, 270), 270)], ('c0a682', 'b89c78', 'ac9070')[i % 3])
l.r(BX, PY - 2, JX - BX, 2, '6e5c48')
for x in range(BX + 2, JX - 1, 9):
    if not 196 <= x < 284: continue
    l.r(x, 204, 3, 40, '5a4c50'); l.r(x, 204, 1, 40, '84747a')
for x0, x1 in ((BX, 196), (285, JX)):
    l.r(x0, 204, x1 - x0, 39, 'c88a34')
    for i in range(x1 - x0): l.r(x0 + i, 204, 1, 39, ('d89c40', 'c88a34', 'e4b058', 'b87828', 'd09038')[(i // 2 * 7 + i // 5) % 5])
    for y in (212, 226, 239): l.r(x0, y, x1 - x0, 1, '8c5a20')
l.r(BX, 195, JX - BX, 9, 'ece4d0'); l.r(BX, 195, JX - BX, 2, 'fffbf0'); l.r(BX, 201, JX - BX, 3, 'c4b89c'); l.r(BX, 242, JX - BX, 3, 'c4b89c')
for x, y, w in ((214, 198, 6), (251, 199, 4), (268, 197, 5), (232, 200, 3)): l.r(x, y, w, 1, 'b89468')
# szárítókötél, törülköző
l.l(BX, 47, JX, 50, 'e8e0d0'); l.e([(300, 48), (326, 49), (326, 92), (300, 91)], 'dc8c74'); l.e([(319, 49), (326, 49), (326, 92), (319, 91)], 'b86a58'); l.r(300, 80, 26, 2, 'f4dcc4'); l.r(300, 84, 26, 1, 'f4dcc4'); l.r(303, 46, 2, 5, '4c7490'); l.r(321, 47, 2, 5, 'e8b83c')
l.im.save('art/panel/loggia.png')

# növények: külön kép, hogy a szél mozgathassa. Mindegyiknek más a levele.
Z = (('2c4a34', '3f6a42', '5c8a4c', '8cb060'), ('34503a', '4c7850', '76a060', 'a8c878'), ('3a4a3c', '5a7a5c', '86a07c', 'b8c8a0'), ('4a5a2c', '6e823a', '98a84c', 'c8cc74'))
def cserep(k, x, y, w, g, c='b8603c'):
    s = {'b8603c': ('8a4028', 'b8603c', 'd88858'), '4c7490': ('34566e', '4c7490', '7ca4bc'), 'e4dccc': ('b8b0a0', 'e4dccc', 'fffbe6'), '8a5a78': ('643e58', '8a5a78', 'b07c9c')}[c]
    k.e([(x - w / 2, y - g), (x + w / 2, y - g), (x + w * .38, y - 1), (x - w * .38, y - 1)], s[1]); k.e([(x + w * .18, y - g), (x + w / 2, y - g), (x + w * .38, y - 1), (x + w * .14, y - 1)], s[0]); k.r(x - w / 2 - 1, y - g - 2, w + 2, 3, s[1]); k.r(x - w / 2 - 1, y - g - 2, w + 2, 1, s[2]); k.r(x + w * .25, y - g - 1, w * .25 + 1, 2, s[0]); k.r(x - w / 2 + 2, y - g + 2, 1, g - 5, s[2])
def level(k, x, y, u, hossz, sz, a, b):      # hegyes levél u szögben
    c, s = math.cos(u), math.sin(u); P = lambda t, o: (x + c * t * hossz - s * o * sz, y + s * t * hossz + c * o * sz)
    k.e([P(0, 0), P(.35, -1), P(.7, -.7), P(1, 0), P(.7, .7), P(.35, 1)], a); k.e([P(0, 0), P(.35, -1), P(.7, -.7), P(1, 0)], b)
def anyosnyelv(k, x, y, m, z, n=6, s=1):
    for i in range(n):
        a = (i - (n - 1) / 2) / n; g = m * (1 - abs(a) * .7) * (1 if i % 2 else .86); xx = x + a * 9 * s; dx = a * 12 * s; w = 2.4 * s
        k.e([(xx - w / 2, y), (xx - w + dx * .5, y - g * .5), (xx + dx, y - g), (xx + w + dx * .5, y - g * .5), (xx + w / 2, y)], z[1]); k.v([(xx - w * .7 + dx * .3, y - g * .3), (xx - w * .8 + dx * .6, y - g * .6), (xx + dx, y - g)], 'c8cc74')
        for j in range(2, int(g), 5): k.r(xx - w * .4 + dx * j / g, y - j, w, 1, z[0])
def muskatli(k, x, y, m, c, z=Z[1]):
    for _ in range(int(m * 1.7)): u = R.uniform(-2.8, -.3); q = R.random() ** .6 * m; xx = x + math.cos(u) * q * .9; yy = y + math.sin(u) * q * .75; k.r(xx - 2, yy - 1, 4, 3, z[1 if yy > y - m * .3 else 2]); k.r(xx - 1, yy - 1, 2, 1, z[3])
    for i in range(5):
        xx = x + (i - 2) * m * .32 + R.uniform(-1, 1); yy = y - m * (.75 + .3 * R.random()); k.l(xx, yy, x + (i - 2) * 2, y - 3, z[0])
        for dx, dy, n in ((-2, 0, 0), (0, 1, 0), (2, 0, 0), (-1, -1, 1), (1, -1, 1), (0, -2, 2), (0, 0, 1)): k.r(xx + dx, yy + dy, 2, 2, c[n])
def pafrany(k, x, y, m, z, n=11, le=.6):
    for i in range(n):
        o = (i / (n - 1) - .5) * 2; L = m * (1 - .15 * abs(o)); el = None
        for t in range(int(L)):
            u = t / L; xx = x + o * L * u * .95; yy = y - m * .75 * math.sin(u * math.pi * le) * (1 - abs(o) * .45) + u * u * m * .35 * abs(o); s = 2.6 * math.sin(math.pi * min(1, u + .12))
            k.r(xx, yy - s, 1, s * 2 + 1, z[1 if t % 3 == 0 else 2] if o < .3 else z[1 if t % 3 else 0])
            k.r(xx, yy, 1, 1, z[3])
def futo(k, x, y, hossz, z, n=5, szel=7):      # csüngő futóka
    for i in range(n):
        g = hossz * (.55 + .45 * R.random()); a = (i - (n - 1) / 2) * szel / n * 1.6
        for t in range(0, int(g), 1):
            xx = x + a * min(1, t / 8) + math.sin(t / 7 + i) * 1.4; k.r(xx, y + t, 1, 1, z[0])
            if t % 4 == i % 4: o = 1 if t // 4 % 2 else -1; k.r(xx + (1 if o > 0 else -3), y + t - 1, 3, 3, z[1]); k.r(xx + (1 if o > 0 else -3), y + t - 1, 2, 1, z[2 if t % 3 else 3])
def nagylevel(k, x, y, m, z):      # monstera
    for i, u in enumerate((-2.75, -2.3, -1.9, -1.55, -1.15, -.75, -.35)):
        L = m * (.62 + .38 * math.sin(i * 1.9 + .7) ** 2); xx = x + math.cos(u) * L; yy = y + math.sin(u) * L; k.v([(x, y), (x + math.cos(u) * L * .5, y + math.sin(u) * L * .62), (xx, yy)], z[0]); s = m * .19
        k.f([(xx, yy - s), (xx + s * 1.2, yy - s * .5), (xx + s * 1.1, yy + s * .6), (xx, yy + s * 1.3), (xx - s * 1.1, yy + s * .6), (xx - s * 1.2, yy - s * .5)], z[1]); k.f([(xx, yy - s), (xx, yy + s * .9), (xx - s * .9, yy + s * .5), (xx - s * 1.1, yy - s * .4)], z[2])
        for o in (-.5, .1, .7): k.l(xx + s * .4, yy + o * s, xx + s * 1.3, yy + o * s + 1, z[0]); k.l(xx - s * .5, yy + o * s, xx - s * 1.3, yy + o * s + 1, z[0])
        k.l(xx, yy - s, xx, yy + s, z[3])
def kaktusz(k, x, y, m): k.f([(x - 4, y), (x - 5, y - m * .5), (x - 3, y - m), (x + 3, y - m), (x + 5, y - m * .5), (x + 4, y)], Z[2][1]); [k.r(x + o, y - m + 1, 1, m - 1, Z[2][2]) for o in (-3, 0, 3)]; [k.r(x + o, y - m + 2 + j * 3, 1, 1, 'fffbe6') for o in (-4, -1, 2, 4) for j in range(int(m / 3))]; k.r(x - 1, y - m - 2, 3, 2, 'dc6a9c')
def paradicsom(k, x, y, m):
    k.r(x, y - m, 1, m, '8a6a42')
    for j in range(int(m * 1.4)): yy = y - R.random() * m; xx = x + R.uniform(-7, 7) * (1 - (y - yy) / m * .5); level(k, xx, yy, R.uniform(-2.8, .2), 5, 1.6, Z[3][1], Z[3][2])
    for a, b in ((-5, .3), (4, .42), (-3, .62), (5, .7), (0, .25)): k.r(x + a, y - m * b, 4, 4, 'c8402c'); k.r(x + a, y - m * b, 2, 1, 'f08a5c'); k.r(x + a + 1, y - m * b - 1, 2, 1, Z[0][1])
PIR, ROZ, FEH = ('9c2434', 'd03c44', 'f08078'), ('a03c70', 'dc6a9c', 'f8b0cc'), ('c8b8b0', 'f0e4dc', 'fffbf4')
def lada(n, x, w, c):      # fekete, a korlátra akasztott virágláda
    n.r(x, 199, w, 15, '2e2c34'); n.r(x, 199, w, 2, '4c4a54'); n.r(x + w - 3, 201, 3, 13, '1c1a22')
    for o in (6, w - 10): n.r(x + o, 193, 4, 9, '2e2c34'); n.r(x + o, 193, 1, 9, '4c4a54')
    for i in range(w // 13): muskatli(n, x + 7 + i * 13, 200, 17, c[i % len(c)])
def csungo(n, x, y, g, z, sz=16):
    n.l(x, 30, x - 11, y, '8c7a64'); n.l(x, 30, x + 11, y, '8c7a64'); n.e([(x - 14, y), (x + 14, y), (x + 9, y + 13), (x - 9, y + 13)], 'b8603c'); n.r(x - 15, y - 1, 30, 3, 'd88858'); n.r(x + 5, y + 2, 5, 10, '8a4028'); futo(n, x, y, g, z, 9, 30); pafrany(n, x, y, sz, z, 11)
n = Kep()      # hátul
lada(n, 112, 44, (PIR, ROZ)); lada(n, 290, 40, (FEH, PIR))
csungo(n, 134, 56, 56, Z[0]); csungo(n, 352, 60, 50, Z[1])
cserep(n, 128, 256, 30, 26); nagylevel(n, 128, 231, 66, Z[0]); cserep(n, 166, 256, 20, 18, 'e4dccc'); anyosnyelv(n, 166, 238, 52, Z[2], 7, 1.2)
cserep(n, 318, 256, 24, 20, '8a5a78'); pafrany(n, 318, 235, 40, Z[1], 15); cserep(n, 344, 256, 22, 18); paradicsom(n, 344, 238, 74); cserep(n, 366, 258, 30, 26, '4c7490'); nagylevel(n, 372, 233, 74, Z[1])
n.r(196, 238, 22, 3, 'a8744a'); n.r(196, 238, 22, 1, 'd89a68'); n.r(198, 241, 3, 15, '7a4a30'); n.r(213, 241, 3, 15, '7a4a30'); cserep(n, 207, 238, 15, 12, 'e4dccc'); kaktusz(n, 207, 226, 18)      # hokedlin a kaktusz
n.im.save('art/panel/hatul.png')
n = Kep()      # a második látogatásra ez is ott van
lada(n, 158, 34, (ROZ, FEH)); csungo(n, 286, 54, 40, Z[3]); csungo(n, 180, 50, 46, Z[1]); cserep(n, 292, 257, 18, 16); anyosnyelv(n, 292, 241, 44, Z[0], 6, 1.1); cserep(n, 148, 258, 20, 17, '8a5a78'); pafrany(n, 148, 241, 30, Z[3], 11)
n.im.save('art/panel/hatul2.png')
n = Kep()      # a harmadikra még ez is
lada(n, 252, 34, (PIR, FEH)); csungo(n, 234, 48, 34, Z[0]); cserep(n, 186, 258, 24, 20, '4c7490'); nagylevel(n, 186, 238, 54, Z[1]); cserep(n, 270, 257, 18, 15, 'e4dccc'); pafrany(n, 270, 242, 32, Z[1], 13)
futo(n, 108, 60, 120, Z[1], 4, 10); futo(n, 370, 40, 110, Z[0], 4, 10)
n.im.save('art/panel/hatul3.png')
n = Kep()      # elöl, a figurák előtt
cserep(n, 22, 286, 44, 28); nagylevel(n, 26, 258, 74, Z[0]); cserep(n, 458, 288, 46, 30, 'e4dccc'); anyosnyelv(n, 456, 260, 82, Z[0], 9, 1.9); futo(n, 462, 0, 78, Z[1], 9, 36); futo(n, 22, 0, 74, Z[3], 8, 34)
n.im.save('art/panel/elol.png')
n = Kep(); cserep(n, 414, 284, 32, 20, '4c7490'); pafrany(n, 414, 264, 50, Z[1], 15); futo(n, 64, 6, 92, Z[1], 7, 26)
n.im.save('art/panel/elol2.png')
n = Kep(); cserep(n, 74, 284, 34, 20, '8a5a78'); pafrany(n, 74, 264, 52, Z[3], 15); futo(n, 414, 6, 110, Z[3], 7, 26); nagylevel(n, 478, 170, 70, Z[1]); nagylevel(n, 0, 120, 52, Z[0])
n.im.save('art/panel/elol3.png')

# Bluem polca: krémek, parfümök, köztük a kapott növény (scripts/noveny.gd)
p = Kep('5e9a9c')
for y in range(0, 210, 26):
    for x in range(-20, W, 40):
        xx = x + (20 if y // 26 % 2 else 0); c = R.choice(['68a4a4', '5e9a9c', '64a0a0', '5a9498']); p.r(xx, y, 39, 25, c); p.r(xx, y, 39, 1, '86bcb8'); p.r(xx, y, 1, 25, '78b0ae'); p.r(xx + 38, y, 1, 25, '4a8288')
        p.r(xx + 39, y, 1, 26, '3f7278'); p.r(xx, y + 25, 40, 1, '3f7278')
for y in range(0, 206):      # délutáni fénysáv az ablakból
    for x in range(W):
        u = (x + y * .55 - 150) / 120
        if 0 < u < 1 and (u < .46 or u > .54) and BAY[y % 4][x % 4] < 9: q = p.im.getpixel((x, y)); p.im.putpixel((x, y), (min(255, q[0] + 26), min(255, q[1] + 20), min(255, q[2] + 4), 255))
p.r(0, 206, W, 16, 'e8dcc8'); p.r(0, 206, W, 2, 'fffbf0'); p.r(0, 220, W, 4, 'b8a890'); p.r(0, 224, W, 46, '3a6268'); p.r(0, 224, W, 7, '2c4e54')
p.im.convert('RGB').save('art/panel/polc.png')
NW, NH = 130, 150
n = Kep(m=(NW * 5, NH))
SZ = [(('2c4a34', '3f6a42', '5c8a4c', 'c8cc74')), (('3a4c30', '58703e', '7c9048', 'd0cc78')), (('56522c', '7c7238', 'a4944a', 'd8c47c')), (('5c4426', '8a6a34', 'ae8c48', 'd4b878')), (('4c3626', '745236', '96724a', 'b89464'))]
for k_, z in enumerate(SZ):      # öt állapot: áll, megdől, meghajlik, eldől, összezsugorodik
    ox = k_ * NW + NW / 2; hajl = (0, .22, .55, 1.0, 1.25)[k_]; zs = (1, 1, .94, .84, .66)[k_]
    for i in range(7):
        a = (i - 3) / 3; g = (94 - abs(a) * 26 + (8 if i % 2 else 0)) * zs; ir = a * .42 + (.12 if a >= 0 else -.12) * (k_ > 0); x, y = ox + a * 11, 112; bal, jobb = [], []
        N = 22; szog = ir * .7; w0 = 5.4 * (1 - .12 * k_)
        for t in range(N + 1):
            u = t / N; szog = ir * (.5 + u) + (1 if ir >= 0 else -1) * hajl * (.6 + .5 * abs(a)) * u ** 1.5 * 1.9; x += math.sin(szog) * g / N; y -= math.cos(szog) * g / N; y = min(y, 128 - (0 if abs(x - ox) > 22 else 18)); w = w0 * math.sin(math.pi * min(1, .28 + u * .72)) + .2
            nx, ny = math.cos(szog), math.sin(szog); bal.append((x - nx * w, y - ny * w)); jobb.append((x + nx * w, y + ny * w))
        n.e(bal + jobb[::-1], z[1]); kz = [((b[0] * 2 + j[0]) / 3, (b[1] * 2 + j[1]) / 3) for b, j in zip(bal, jobb)]; n.e(bal + kz[::-1], z[2])
        for t in range(3, N - 2, 3): n.l(*bal[t], (bal[t + 1][0] + jobb[t + 1][0]) / 2, (bal[t + 1][1] + jobb[t + 1][1]) / 2, z[0])
        n.d.line([(round(q[0]), round(q[1])) for q in bal], h(z[3])); n.d.line([(round(q[0]), round(q[1])) for q in jobb], h(z[0]))
    n.e([(ox - 24, 108), (ox + 24, 108), (ox + 18, 149), (ox - 18, 149)], '4c7490'); n.e([(ox + 9, 108), (ox + 24, 108), (ox + 18, 149), (ox + 7, 149)], '34566e'); n.r(ox - 27, 102, 54, 9, '5c86a2'); n.r(ox - 27, 102, 54, 2, '94b8cc'); n.r(ox + 10, 104, 17, 7, '41677f'); n.r(ox - 27, 111, 54, 1, '2c4a60'); n.r(ox - 19, 114, 2, 26, '7ca4bc')
    if k_ > 2:
        for a, b in ((-40, 145), (-34, 147), (34, 146), (42, 147)): n.e([(ox + a, b), (ox + a + 8, b - 2), (ox + a + 11, b + 1), (ox + a + 3, b + 2)], z[1])
n.im.save('art/panel/noveny.png')
u = Kep(m=(44 * 10, 80))      # tíz üveg és tégely, mind más
def alap(i, w, g, a, b, c, ives=0):
    x = i * 44 + 22 - w / 2; y = 80 - g
    if ives: u.f([(x, y + g * .5), (x + w * .16, y + 2), (x + w * .5, y), (x + w * .84, y + 2), (x + w, y + g * .5), (x + w * .86, 79), (x + w * .14, 79)], b); u.f([(x + w * .7, y + 3), (x + w - 1, y + g * .5), (x + w * .84, 78), (x + w * .66, 78)], a); u.f([(x + 3, y + g * .5), (x + w * .2, y + 5), (x + w * .3, y + 6), (x + w * .16, y + g * .7)], c)
    else: u.r(x, y, w, g, b); u.r(x + w - 4, y, 4, g, a); u.r(x + 2, y + 2, 2, g - 5, c); u.r(x, y, w, 1, c); u.r(x, 79, w, 1, a)
    return x, y
x, y = alap(0, 26, 34, 'b0607c', 'e08ca4', 'fad0d8', 1); u.r(18, 38, 8, 8, 'c8a04c'); u.r(18, 38, 8, 2, 'f6dc94'); u.f([(12, 34), (22, 26), (32, 34), (22, 40)], 'c8a04c'); u.f([(14, 33), (21, 28), (24, 33), (20, 37)], 'f6dc94')
x, y = alap(1, 30, 20, 'c0b4a4', 'f0e8dc', 'fffdf6'); u.r(64 - 12 - 1, 52, 32, 9, '3a3440'); u.r(51, 52, 32, 2, '6c6474'); u.r(56, 67, 20, 1, 'a8433c'); u.r(60, 71, 12, 1, 'b8a890')
x, y = alap(2, 18, 46, '8a5a24', 'd89a3e', 'f8d890'); u.r(105, 22, 10, 12, '2a2632'); u.r(105, 22, 3, 12, '5a5464'); u.r(103, 50, 12, 14, 'f4ead8'); u.r(105, 55, 8, 1, '8a6a42'); u.r(106, 59, 6, 1, '8a6a42')
x, y = alap(3, 24, 26, '3a5a78', '6c9cc0', 'c0e0ec', 1); u.r(150, 44, 8, 11, 'd8d4dc'); u.r(150, 44, 3, 11, 'fffffa'); u.r(155, 44, 3, 11, 'a09cac')
x, y = alap(4, 34, 16, '9c4c68', 'd07c94', 'f4b8c4'); u.r(179, 56, 38, 9, 'e8c078'); u.r(179, 56, 38, 2, 'fbe8b4'); u.r(208, 58, 9, 7, 'b8904c')
x, y = alap(5, 15, 52, 'b8b0a4', 'ece4d8', 'fffdf6'); u.r(239, 16, 7, 12, 'c8a04c'); u.r(234, 14, 12, 4, 'c8a04c'); u.r(234, 14, 12, 1, 'f6dc94'); u.r(236, 44, 11, 18, '7a9c74'); u.r(239, 48, 5, 1, 'e8f0dc')
x, y = alap(6, 28, 38, '46285a', '7a4a94', 'b890cc', 1); u.r(282, 34, 8, 8, '2a2632'); u.f([(277, 32), (286, 22), (295, 32), (286, 37)], 'e8dcf0'); u.f([(286, 24), (293, 32), (286, 36)], 'b8a4c4')
x, y = alap(7, 26, 24, '2c5a50', '4c8c78', '9cd0b8'); u.r(316, 48, 28, 8, 'f0e8dc'); u.r(316, 48, 28, 2, 'fffdf6'); u.r(322, 64, 16, 8, 'e8f0dc'); u.r(325, 67, 10, 1, '2c5a50')
x, y = alap(8, 20, 36, 'a83a2c', 'dc6848', 'fab088'); u.r(369, 32, 10, 12, 'e8dcc8'); u.r(369, 32, 3, 12, 'fffbf0'); u.r(367, 56, 13, 10, 'fbe8c8')
x, y = alap(9, 32, 28, 'a88c4c', 'e0c884', 'fdf0c4', 1); u.r(413, 40, 10, 12, 'a8386e'); u.r(413, 40, 3, 12, 'dc6a9c'); u.f([(409, 38), (418, 30), (427, 38), (418, 43)], 'a8386e'); u.f([(411, 38), (417, 32), (419, 38)], 'dc6a9c')
u.im.save('art/panel/uvegek.png')

# a kaktusz öt hete ugyanott, a végén ecsettartó
n = Kep(m=(90 * 5, 110))
for i, (z, m, d) in enumerate(((Z[2], 46, 0), (Z[3], 44, 2), (('56522c', '7c7238', 'a4944a', 'd8c47c'), 36, 7), (('5c4426', '8a6a34', 'ae8c48', 'd4b878'), 24, 13), (Z[2], 0, 0))):
    x = i * 90 + 45; n.e([(x - 17, 78), (x + 17, 78), (x + 12, 109), (x - 12, 109)], 'e4dccc'); n.e([(x + 7, 78), (x + 17, 78), (x + 12, 109), (x + 5, 109)], 'b8b0a0')
    if m:
        n.f([(x - 10, 74), (x - 12 + d * .3, 74 - m * .5), (x - 8 + d, 74 - m), (x + 7 + d, 74 - m), (x + 12 + d * .5, 74 - m * .5), (x + 10, 74)], z[1])
        for o in (-7, -1, 5): n.v([(x + o, 73), (x + o + d * .4, 74 - m * .5), (x + o * .8 + d, 75 - m)], z[2] if o < 5 else z[0], 2)
        for j in range(4, m, 6): [n.r(x + o + d * (j / m) ** 2, 74 - j, 2, 1, 'fffbe6') for o in (-10, -4, 2, 8)]
        if i == 0: n.r(x - 4, 74 - m - 5, 9, 6, 'dc6a9c'); n.r(x - 1, 74 - m - 6, 3, 3, 'f8b0cc')
    else:      # sminkecsetek
        for o, g, c, w in ((-9, 34, '2a2632', 7), (-2, 46, 'a83a2c', 9), (6, 38, 'c8a04c', 5), (11, 28, '3a5a78', 8)): n.l(x + o * .6, 76, x + o, 76 - g, c); n.l(x + o * .6 + 1, 76, x + o + 1, 76 - g, c); n.r(x + o - 1, 74 - g, 4, 4, 'd8d4dc'); n.f([(x + o - w / 2 + 1, 74 - g), (x + o - w / 2, 68 - g), (x + o + 1, 62 - g), (x + o + w / 2 + 1, 68 - g), (x + o + w / 2, 74 - g)], '5a3a34'); n.r(x + o, 65 - g, 1, 7, '8a5a4a')
    n.r(x - 19, 74, 38, 7, 'f4ecdc'); n.r(x - 19, 74, 38, 2, 'fffdf6'); n.r(x + 8, 76, 11, 5, 'c8c0b0')
n.im.save('art/panel/kaktusz.png')
