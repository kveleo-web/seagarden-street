"""A bécsi vásárban talált osztrák női magazin (Virág, 2026-12-30): kinyitva, jobb oldalt parfümreklám. Szőke nő egy toronyház oldalában, csillagos fátyollal. A magazin, a parfüm és a nő kitalált.
160×90-es rács, a játékban háromszorosan (snitt.gd). Hat kocka, a fátyol lobog. -> art/snitt/magazin.png. Futtatás a game/ mappából."""
import math, random
from PIL import Image, ImageDraw
h = lambda s: tuple(int(s[i:i + 2], 16) for i in (0, 2, 4))
N = 6; lap = Image.new('RGB', (160 * N, 90)); BAY = [[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]
X0, Y0, X1, Y1 = 81, 4, 150, 85      # a reklám oldala
TALPAS = {'V': '###...###|.#.....#.|.#.....#.|.##....#.|..#...#..|..#...#..|..##..#..|...#.#...|...#.#...|...##....|....#....',
 'A': '....#....|....##...|...#.#...|...#.#...|..#..##..|..#...#..|..#####..|.#....##.|.#.....#.|.#.....##|###...###',
 'U': '###..###|.#....#.|.#....#.|.#....#.|.#....#.|.#....#.|.#....#.|.#....#.|.#....#.|.##..#..|..###...',
 'D': '######..|.#...##.|.#....#.|.#....##|.#....##|.#....##|.#....##|.#....##|.#....#.|.#...##.|######..',
 'R': '######..|.#...##.|.#....#.|.#....#.|.#...##.|.#####..|.#.##...|.#..#...|.#..##..|.#...#..|###..###',
 'Y': '###..###|.#....#.|.##..#..|..#..#..|..##.#..|...##...|...#....|...#....|...#....|...#....|..###...'}
TALPAS = {c: v.split('|') for c, v in TALPAS.items()}
def szinesz():      # az ablaknál áll, a fekete blézer a vállára vetve; a fény balról jön
    im = Image.new('RGB', (50, 57), h('8a867f')); d = ImageDraw.Draw(im); K, S, G, Z, V, F = map(h, ('161517', '323034', '5c5958', 'aaa59c', 'cfcac0', 'f2eee4')); P = im.load()
    d.rectangle((0, 0, 49, 3), fill=h('9c978f')); d.line((0, 4, 49, 4), fill=G)      # stukkó
    d.rectangle((0, 47, 49, 56), fill=S); d.line((0, 46, 49, 46), fill=V); d.rectangle((0, 43, 49, 45), fill=h('9c978f'))
    d.polygon([(0, 47), (18, 47), (30, 56), (4, 56)], fill=Z); d.polygon([(8, 47), (10, 47), (19, 56), (16, 56)], fill=S)      # az ablak fénye a parkettán
    d.rectangle((0, 6, 13, 42), fill=F); d.rectangle((5, 6, 6, 42), fill=Z); d.line((0, 18, 13, 18), fill=Z); d.line((0, 30, 13, 30), fill=Z); d.rectangle((13, 5, 14, 43), fill=G)
    d.polygon([(0, 5), (5, 5), (4, 20), (2, 34), (3, 46), (0, 46)], fill=V); d.line((2, 6, 1, 45), fill=Z)      # függöny
    d.rectangle((38, 9, 47, 22), fill=S); d.rectangle((39, 10, 46, 21), fill=F); d.line((41, 18, 44, 13), fill=G); d.line((42, 13, 45, 17), fill=S)      # egy rajz a falon
    d.polygon([(40, 36), (49, 35), (49, 52), (39, 52), (38, 43)], fill=K); d.polygon([(41, 37), (49, 36), (49, 42), (42, 43)], fill=S); d.rectangle((40, 53, 41, 55), fill=K)      # fotel
    d.polygon([(22, 54), (38, 54), (48, 56), (28, 56)], fill=K)      # árnyéka
    # nadrág: egyik láb a másik előtt
    d.polygon([(22, 32), (32, 32), (33, 42), (33, 53), (29, 53), (28, 42), (26, 40), (24, 46), (22, 53), (18, 53), (20, 43)], fill=G); d.polygon([(29, 33), (32, 33), (33, 42), (33, 53), (31, 53), (31, 43)], fill=S); d.line((22, 34, 20, 44), fill=h('7c7872'))
    d.polygon([(17, 53), (22, 53), (22, 55), (14, 55)], fill=K); d.polygon([(28, 53), (33, 53), (33, 55), (25, 55)], fill=K); d.line((15, 54, 17, 53), fill=Z)
    # ing, nyitott gallér
    d.polygon([(22, 18), (30, 18), (32, 33), (22, 33)], fill=F); d.polygon([(28, 19), (30, 19), (32, 33), (28, 33)], fill=Z); d.line((25, 22, 25, 32), fill=V); d.line((22, 31, 31, 31), fill=K)
    # a blézer a vállán, az ujja üresen lóg
    d.polygon([(23, 16), (19, 18), (17, 22), (16, 38), (20, 39), (22, 34), (23, 26)], fill=K); d.polygon([(30, 16), (35, 18), (37, 22), (38, 39), (33, 40), (31, 34), (30, 25)], fill=K)
    d.line((19, 19, 17, 28), fill=G); d.line((22, 20, 21, 33), fill=S); d.line((35, 21, 35, 39), fill=S); d.line((31, 19, 31, 30), fill=S)
    d.polygon([(21, 27), (23, 26), (23, 33), (20, 34)], fill=F); d.rectangle((20, 33, 22, 35), fill=V)      # az inge ujja, keze a zsebben
    # nyak, fej: az ablak felé néz
    d.polygon([(25, 12), (29, 12), (30, 17), (27, 21), (24, 17)], fill=V); d.polygon([(28, 12), (29, 12), (30, 17), (28, 19)], fill=G); d.line((23, 17, 25, 19), fill=F); d.line((30, 17, 28, 20), fill=Z)
    d.polygon([(23, 4), (29, 4), (30, 11), (28, 13), (25, 14), (23, 13), (23, 10), (22, 9), (23, 7)], fill=F); d.polygon([(27, 6), (30, 6), (30, 11), (28, 13), (26, 13), (27, 10)], fill=Z)
    P[23, 7] = S; P[24, 7] = S; P[23, 6] = G; P[24, 6] = G; P[23, 11] = G; P[24, 11] = G; P[25, 13] = V
    d.polygon([(22, 3), (24, 1), (28, 0), (31, 2), (32, 6), (31, 10), (29, 9), (28, 6), (25, 5), (23, 5)], fill=K); d.line((24, 2, 28, 1), fill=G); d.line((25, 3, 29, 3), fill=S)
    return im
SZINESZ = szinesz()
def kep(k):
    im = Image.new('RGB', (160, 90), h('b9b6dc')); d = ImageDraw.Draw(im); r = random.Random(4)
    for x, y, w in ((0, 12, 30), (120, 0, 40), (0, 60, 22), (140, 70, 20)): d.polygon([(x, y), (x + w, y - 3), (x + w + 8, y + 5), (x + 6, y + 8)], fill=h('dcd8f0'))
    d.polygon([(6, 7), (154, 7), (157, 88), (9, 89)], fill=h('7c78ac'))      # vetett árnyék a havon
    d.rectangle((6, 3, 79, 85), fill=h('f2ead8')); d.rectangle((80, 3, 152, 85), fill=h('e4dac4')); d.rectangle((76, 3, 79, 85), fill=h('d2c6ae')); d.line((80, 3, 80, 85), fill=h('9c8e80')); d.line((6, 86, 152, 86), fill=h('b4a894'))
    # bal oldal: cikk egy kitalált francia színészről, otthon (Virág, 2026-12-30: „a fotó fekete-fehér és marha elegáns, meg a tördelés is marha editorial”)
    im.paste(SZINESZ, (25, 25)); x = 10
    for c in 'VAUDRY':      # nagy, vékony talpas betűk
        for b, sor in enumerate(TALPAS[c]):
            for a, q in enumerate(sor):
                if q == '#': im.putpixel((x + a, 7 + b), h('1c1a1e'))
        x += len(TALPAS[c][0]) + 2
    for k_, w in enumerate((11, 12, 10, 12, 11, 12, 9, 0, 12, 11, 12, 6)):
        if w: d.line((9, 47 + k_ * 3, 8 + w, 47 + k_ * 3), fill=h('8c8480'))
    d.line((9, 42, 20, 42), fill=h('1c1a1e'))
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
    # az üveg (Virág, 2026-12-30): kék csillag, de ferdén dől, és a jobb ágai szárnyként megnyúlnak; a kupakján glória
    c = (133, 69); AG = [(-1.72, 13), (-.42, 17), (.62, 14), (2.08, 12), (2.95, 11)]; hegy = [(c[0] + r_ * math.cos(a), c[1] + r_ * math.sin(a)) for a, r_ in AG]
    SZOG = [a for a, _ in AG] + [AG[0][0] + 2 * math.pi]; volgy = [(c[0] + 5 * math.cos((SZOG[i] + SZOG[i + 1]) / 2), c[1] + 5 * math.sin((SZOG[i] + SZOG[i + 1]) / 2)) for i in range(5)]
    VIL, SOT = ('e4f4ff', '9cd0f0', '5c94ec', '7cb4f4', 'c4e4fc'), ('7cb4f4', '3c6ce0', '2444a8', '2c54c4', '5c94ec')
    for i in range(5): d.polygon([c, volgy[i - 1], hegy[i]], fill=h(VIL[i])); d.polygon([c, hegy[i], volgy[i]], fill=h(SOT[i]))      # minden ág két lapra csiszolva
    x, y = round(hegy[0][0]), round(hegy[0][1]); d.rectangle((x - 2, y - 1, x + 2, y + 3), fill=h('c8ccdc')); d.rectangle((x - 2, y - 1, x - 1, y + 3), fill=h('f4f4fc')); d.line((x + 2, y - 1, x + 2, y + 3), fill=h('8488a8'))
    d.line((x - 2, y - 4, x + 2, y - 4), fill=h('fce08c')); P[x - 3, y - 3] = P[x + 3, y - 3] = h('e8b040'); d.line((x - 2, y - 2, x + 2, y - 2), fill=h('e8b040'))
    P[c[0] - 1, c[1] - 1] = h('ffffff')
    return im
for k in range(N): lap.paste(kep(k), (k * 160, 0))
lap.save('art/snitt/magazin.png')
