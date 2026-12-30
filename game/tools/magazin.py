"""A bécsi vásárban talált osztrák női magazin (Virág, 2026-12-30): kinyitva, jobb oldalt parfümreklám. Szőke nő egy toronyház oldalában, csillagos fátyollal. A magazin, a parfüm és a nő kitalált.
160×90-es rács, a játékban háromszorosan (snitt.gd). Hat kocka, a fátyol lobog. -> art/snitt/magazin.png. Futtatás a game/ mappából."""
import math, random
from PIL import Image, ImageDraw
h = lambda s: tuple(int(s[i:i + 2], 16) for i in (0, 2, 4))
N = 6; lap = Image.new('RGB', (160 * N, 90)); BAY = [[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]
X0, Y0, X1, Y1 = 81, 4, 150, 85      # a reklám oldala
def kep(k):
    im = Image.new('RGB', (160, 90), h('b9b6dc')); d = ImageDraw.Draw(im); r = random.Random(4)
    for x, y, w in ((0, 12, 30), (120, 0, 40), (0, 60, 22), (140, 70, 20)): d.polygon([(x, y), (x + w, y - 3), (x + w + 8, y + 5), (x + 6, y + 8)], fill=h('dcd8f0'))
    d.polygon([(6, 7), (154, 7), (157, 88), (9, 89)], fill=h('7c78ac'))      # vetett árnyék a havon
    d.rectangle((6, 3, 79, 85), fill=h('f2ead8')); d.rectangle((80, 3, 152, 85), fill=h('e4dac4')); d.rectangle((76, 3, 79, 85), fill=h('d2c6ae')); d.line((80, 3, 80, 85), fill=h('9c8e80')); d.line((6, 86, 152, 86), fill=h('b4a894'))
    # bal oldal: a recept, kiflik egy tányéron
    d.rectangle((11, 17, 70, 40), fill=h('9c3a48')); d.ellipse((20, 19, 61, 39), fill=h('e8e2d8')); d.ellipse((24, 21, 57, 37), fill=h('c8c0bc'))
    for x, y in ((29, 24), (41, 23), (35, 29), (47, 29), (30, 32)): d.arc((x, y, x + 8, y + 6), 180, 360, fill=h('e8b468'), width=2); d.line((x + 2, y, x + 5, y), fill=h('fff4dc'))
    for i in range(9):
        for x0 in (11, 42): d.line((x0, 56 + i * 3, x0 + r.randint(19, 27), 56 + i * 3), fill=h('a89c94'))
    # az ég: négy sáv, köztük pöttyös átmenet
    P = d.im and im.load(); E = [h(c) for c in ('10205a', '183884', '2458b0', '5c8cd0')]
    for y in range(Y0, Y1 + 1):
        for x in range(X0, X1 + 1):
            u = (y - Y0) / 66 * 3.2 + (x - X0) / 70 * .4; i = min(3, int(u)); f = u - i
            if f > .7 and i < 3 and (f - .7) / .3 * 16 > BAY[y % 4][x % 4] + .5: i += 1
            P[x, y] = E[i]
    # a város lent: két sor ház, pár égő ablak
    for sor, (c, al) in enumerate((('3a5a98', 68), ('14204a', 74))):
        x = X0
        while x <= X1:
            w = r.randint(4, 8); t = al - r.randint(0, 9) + (4 if sor else 0); d.rectangle((x, t, min(X1, x + w - 1), Y1), fill=h(c))
            if r.random() < .3 and x + w // 2 <= X1: d.line((x + w // 2, t - 4, x + w // 2, t), fill=h(c))
            for _ in range(5 if sor else 2):
                a, b = x + r.randint(1, max(1, w - 2)), r.randint(t + 2, max(t + 3, Y1 - 2))
                if a < X1: P[a, min(b, Y1)] = h('f0c878' if (r.random() + (k % 2) * .06) > .3 else '6c88c0')
            x += w
    # a fátyol: a vállától kígyózik föl a szélben; belül világosabb hajtások, rajta csillagok
    def el(u, o): t = k / N * 2 * math.pi; return (104 + u * 41 + 3 * math.sin(u * 6 - t) * u + o * 5 * u, 38 - 25 * math.sin(max(0, u * 1.25 - .22) * 2.3) + 9 * u * u + 3 * math.sin(u * 7 - t + o) * u)
    U = [i / 24 for i in range(25)]; sz = lambda u: 2 + 9 * math.sin(min(1, u * 1.15) * math.pi * .8)
    fel = [(el(u, 0)[0], el(u, 0)[1] - sz(u) * .75) for u in U]; al = [(el(u, 1)[0], el(u, 1)[1] + sz(u)) for u in U]
    d.polygon(fel + al[::-1], fill=h('2038b0'))
    koz = [((a[0] + b[0]) / 2, (a[1] + b[1]) / 2) for a, b in zip(fel, al)]
    d.polygon(fel + koz[::-1], fill=h('3c5cdc')); q = [((a[0] * 3 + b[0]) / 4, (a[1] * 3 + b[1]) / 4) for a, b in zip(fel, al)]
    d.polygon(fel[4:18] + q[4:18][::-1], fill=h('7c9cf4'))
    for i, s in ((7, .3), (10, .75), (13, .4), (16, .8), (19, .35), (22, .6)):
        x, y = (round(a + (b - a) * s) for a, b in zip(fel[i], al[i]))
        for a, b in ((0, 0), (1, 0), (-1, 0), (0, 1), (0, -1)): P[x + a, y + b] = h('f4f0ff' if (a, b) == (0, 0) else 'b8c8ff')
    # a torony oldala: szegecselt acél, balról
    d.polygon([(X0, Y0), (X0 + 11, Y0), (X0 + 14, Y1), (X0, Y1)], fill=h('1c4454')); d.polygon([(X0, Y0), (X0 + 4, Y0), (X0 + 5, Y1), (X0, Y1)], fill=h('12303e')); d.line((X0 + 11, Y0, X0 + 14, Y1), fill=h('4c8c98'))
    for y in range(Y0 + 4, Y1, 9): P[X0 + 8 + (y - Y0) // 30, y] = h('7cb8bc'); P[X0 + 8 + (y - Y0) // 30, y + 1] = h('12303e')
    d.polygon([(X0, 76), (112, 76), (110, 79), (X0, 79)], fill=h('2c5c6c')); d.line((X0, 76, 112, 76), fill=h('7cb8bc')); d.polygon([(X0, 80), (106, 80), (X0 + 10, Y1), (X0, Y1)], fill=h('12303e'))
    # a nő: a párkányon áll, hátrafelé kapaszkodik, kihajol a város fölé
    B, B2, F, F2 = h('17131f'), h('382e48'), h('eab890'), h('b87a62')
    d.polygon([(100, 74), (104, 74), (104, 76), (100, 76)], fill=F2); d.polygon([(106, 74), (109, 74), (111, 76), (106, 76)], fill=F)      # láb, cipő
    d.polygon([(100, 75), (104, 75), (104, 76), (99, 76)], fill=B); d.polygon([(106, 75), (110, 75), (112, 76), (106, 76)], fill=B)
    d.polygon([(101, 34), (107, 33), (110, 39), (109, 45), (107, 49), (110, 56), (113, 66), (112, 72), (106, 74), (99, 73), (99, 62), (100, 53), (102, 46), (100, 39)], fill=B)
    d.polygon([(106, 35), (109, 39), (108, 45), (106, 49), (109, 57), (112, 66), (111, 71), (109, 71), (109, 64), (106, 55), (104, 49), (106, 43)], fill=B2)
    d.line((101, 36, 97, 42), fill=F, width=2); d.line((97, 42, 94, 36), fill=F, width=2); d.rectangle((93, 34, 95, 36), fill=F); d.line((100, 38, 97, 43), fill=F2)      # karja hátra, a peremen
    d.polygon([(103, 30), (107, 30), (108, 34), (102, 35)], fill=F); d.polygon([(103, 30), (104, 30), (104, 34), (102, 35)], fill=F2)      # nyak, a vállba fut
    d.polygon([(103, 22), (109, 22), (110, 25), (111, 27), (110, 28), (110, 30), (108, 32), (105, 31), (103, 28)], fill=F); d.polygon([(103, 25), (105, 26), (106, 31), (104, 30), (102, 28)], fill=F2)
    P[108, 25] = h('2c2438'); P[109, 25] = h('2c2438'); P[109, 29] = h('b8283c'); P[110, 29] = h('b8283c')
    G, G2, G3 = h('e8b040'), h('b87828'), h('fce08c')      # szőke, feltűzve
    d.polygon([(102, 20), (105, 17), (109, 18), (111, 21), (110, 23), (106, 23), (105, 26), (103, 28), (101, 25)], fill=G); d.polygon([(99, 18), (102, 16), (104, 18), (103, 23), (100, 23)], fill=G2); d.line((105, 18, 109, 19), fill=G3); d.line((103, 20, 104, 19), fill=G3)
    d.polygon([(102, 34), (107, 32), (110, 35), (107, 38), (102, 37)], fill=h('2038b0')); d.line((103, 34, 108, 34), fill=h('7c9cf4'))      # a fátyol a vállán átvetve
    # az üveg: toronyház alakú, benne kék parfüm
    d.rectangle((138, 62, 145, 80), fill=h('9cd0f0')); d.rectangle((138, 67, 145, 80), fill=h('3c6ce0')); d.rectangle((138, 62, 139, 80), fill=h('e4f4ff')); d.rectangle((140, 58, 143, 61), fill=h('e0e4f0')); d.line((141, 52, 141, 57), fill=h('e0e4f0')); d.line((145, 63, 145, 80), fill=h('2444a8'))
    for y in range(69, 80, 3): d.line((141, y, 143, y), fill=h('9cc0ff'))
    return im
for k in range(N): lap.paste(kep(k), (k * 160, 0))
lap.save('art/snitt/magazin.png')
