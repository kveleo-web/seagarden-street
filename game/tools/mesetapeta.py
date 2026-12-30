"""A mesetapéta (Virág, 2026-12-30: német mesetapéta a gyerekszobából, „teljes képernyős akárhová, pixelesen szépen átdolgozva, szimbolizálva a fantáziám triggerelődését”).
Saját alakok, egy ismétlődő mintadarab (240x270): art/tapeta/minta.png a mozgó alakok nélkül, és külön az alakok (agy, ludak, torpe, varkocs, macska, sun), amiket a scripts/mesetapeta.gd tesz rá.
Futtatás a game/ mappából: python3 tools/mesetapeta.py"""
import math, random
import numpy as np
from PIL import Image, ImageDraw
W, H = 240, 270
h = lambda s: tuple(int(s[i:i + 2], 16) for i in (0, 2, 4)) + (255,)
def kever(a, b, t): return tuple(round(a[i] + (b[i] - a[i]) * t) for i in range(3)) + (255,)
SOT, FENY = h('2c3444'), h('fff2cc')
class Lap:
    def __init__(s, w, hh, korbe=False): s.w, s.h, s.k = w, hh, korbe; s.a = np.zeros((hh, w, 4), 'uint8')
    def maszk(s, p, sima=True):      # zárt alak a megadott pontokon át; körbeér a minta szélén
        if sima:
            n = len(p); q = []
            for i in range(n):
                a, b, c, d = p[i - 1], p[i], p[(i + 1) % n], p[(i + 2) % n]
                for j in range(8):
                    t = j / 8; q.append(tuple(.5 * (2 * b[k] + (c[k] - a[k]) * t + (2 * a[k] - 5 * b[k] + 4 * c[k] - d[k]) * t * t + (3 * b[k] - a[k] - 3 * c[k] + d[k]) * t ** 3) for k in (0, 1)))
            p = q
        im = Image.new('1', (s.w * 3, s.h)); ImageDraw.Draw(im).polygon([(x + s.w, y) for x, y in p], fill=1); m = np.array(im)
        return m[:, :s.w] | m[:, s.w:2 * s.w] | m[:, 2 * s.w:] if s.k else m[:, s.w:2 * s.w]
    def fest(s, m, c, ar=2, vonal=True, fe=0):      # lapos folt, balról-föntről fény, jobbra-lent árnyék, saját sötétebb körvonal
        c = h(c) if isinstance(c, str) else c; s.a[m] = c; tol = lambda dx, dy: np.roll(np.roll(m, dy, 0), dx, 1)
        if ar: s.a[m & ~tol(-ar, -ar)] = kever(c, SOT, .2)
        if fe: s.a[m & ~tol(fe, fe)] = kever(c, FENY, .4)
        if vonal: s.a[m & ~(tol(1, 0) & tol(-1, 0) & tol(0, 1) & tol(0, -1))] = kever(c, SOT, .5)
    def alak(s, p, c, ar=2, vonal=True, sima=True, fe=0): m = s.maszk(p, sima); s.fest(m, c, ar, vonal, fe); return m
    def kor(s, x, y, r, c, q=1, **k): return s.alak([(x + math.cos(i * .7854) * r, y + math.sin(i * .7854) * r * q) for i in range(8)], c, **k)
    def p(s, x, y, w, hh, c):
        for i in range(w):
            X = int(x + i) % s.w if s.k else int(x + i)
            if 0 <= X < s.w: s.a[max(0, int(y)):max(0, int(y + hh)), X] = h(c)
    def ment(s, n): Image.fromarray(s.a).save(f'art/tapeta/{n}.png', optimize=True)
def fenyo(L, x, y, m, c, r):      # csipkés szélű emeletek, a fény balról
    c = h(c); L.p(x - 1, y - 5, 3, 6, '6a5046'); n = max(4, m // 9)
    for e in range(n - 1, -1, -1):
        w = m * .34 * (e + 1) / n + 1; t = y - m + m * .9 * e / n; b = t + m * .3; bal, jobb = [], []; k = max(2, int(w / 3.2))
        for i in range(k + 1): u = i / k; bal += [(x - w * u, t + (b - t) * u ** .8), (x - w * u + 1.5, t + (b - t) * u ** .8 - 1.5)]; jobb += [(x + w * u, t + (b - t) * u ** .8), (x + w * u - 1.5, t + (b - t) * u ** .8 - 1.5)]
        alja = [(x + w * (1 - 2 * i / (2 * k)), b - (3 if i % 2 else 0) + r.randrange(2)) for i in range(2 * k + 1)]; ma = L.maszk(jobb + alja + bal[::-1], False); L.a[ma] = c; X = np.arange(L.w)[None, :].repeat(L.h, 0)
        d = (X - x + L.w // 2) % L.w - L.w // 2 if L.k else X - x; L.a[ma & (d > w * .12)] = kever(c, SOT, .26); al = ma & ~np.roll(ma, -2, 0); L.a[al] = kever(c, SOT, .42); L.a[ma & (d < -w * .3) & ~np.roll(ma, 1, 0)] = kever(c, FENY, .35)
def lomb(L, x, y, w, hh, c, r, virag=None):
    c = h(c)
    for i in range(int(w * hh / 34)):
        a, q = r.random() * 6.28, math.sqrt(r.random()); X, Y = x + math.cos(a) * w * q / 2, y + math.sin(a) * hh * q / 2; t = (Y - y) / hh + (X - x) / w * .5; s = 2 + r.random() * 2.4
        L.kor(X, Y, s, kever(c, SOT, .3) if t > .22 else c if t > -.12 else kever(c, FENY, .28), q=.75, ar=0, vonal=False)
    for i in range(int(w * hh / 60) if virag else 0):
        a, q = r.random() * 6.28, math.sqrt(r.random()); X, Y = int(x + math.cos(a) * w * q / 2.2), int(y + math.sin(a) * hh * q / 2.2); v = h(virag); L.p(X, Y, 2, 2, virag); L.a[Y, X % L.w] = kever(v, FENY, .5); L.a[Y + 1, (X + 1) % L.w] = kever(v, SOT, .3)
def fonat(L, x, y, n, m, c, w=4.0, hull=lambda i: 0):      # hajfonat: egymásba csúszó, ferde tincsek
    for i in range(n):
        X, Y, o = x + hull(i), y + i * m, 1 if i % 2 else -1; L.alak([(X - o * w * .5, Y - m * .2), (X + o * w * .8, Y - m * .7), (X + o * w, Y + m * .3), (X + o * w * .2, Y + m * 1.1), (X - o * w * .8, Y + m * .9)], c, ar=1, fe=1)
def teteje(L, p, c, r):      # cserepes tető
    m = L.alak(p, c, ar=0, sima=False); ys, xs = np.where(m); c = h(c)
    for Y, X in zip(ys, xs):
        s = (Y - ys.min()); q = L.a[Y, X]
        if s % 4 == 3 and tuple(q) == c: L.a[Y, X] = kever(c, SOT, .3)
        elif s % 4 == 2 and (X + (s // 4 % 2) * 2) % 5 == 0 and tuple(q) == c: L.a[Y, X] = kever(c, SOT, .24)
        elif s % 4 == 0 and tuple(q) == c and (X * 7 + s) % 11 < 4: L.a[Y, X] = kever(c, FENY, .3)
def minta():
    L = Lap(W, H, True); r = random.Random(7); L.a[:] = h('c9d6cf')
    for y, c in ((26, 'd6dccb'), (52, 'e6e2c9'), (80, 'efe6cc')): L.alak([(-1, y + 5), (40, y - 4), (85, y + 6), (130, y - 3), (190, y + 5), (241, y - 2), (241, 130), (-1, 130)], c, ar=0, vonal=False)
    for x, y, w, hh, c in ((60, 14, 74, 12, 'eeead6'), (190, 40, 70, 10, 'f4eed8'), (120, 60, 84, 9, 'f6f0dc'), (14, 44, 50, 9, 'e4e6d6')): L.alak([(x - w / 2, y + 3), (x - w * .3, y - hh * .4), (x - w * .08, y - hh * .2), (x + w * .1, y - hh * .7), (x + w * .34, y - hh * .1), (x + w / 2, y + 3), (x + w * .1, y + hh * .4), (x - w * .2, y + hh * .3)], c, ar=0, vonal=False)
    # távoli dombok, havas falu
    L.alak([(-1, 92), (30, 84), (70, 92), (110, 82), (150, 90), (200, 80), (241, 91), (241, 150), (-1, 150)], 'd9ddc8', ar=0, vonal=False)
    for x, y, m in ((96, 88, 0), (104, 87, 9), (111, 89, 0), (120, 88, 0)):
        L.p(x, y - 6, 7, 7, 'c4b8a4'); L.alak([(x - 1, y - 5), (x + 3.5, y - 10 - m), (x + 8, y - 5)], 'f4f0e2', ar=0, sima=False); L.p(x + 3, y - 3, 1, 2, '6c6670')
    L.alak([(-1, 104), (40, 96), (90, 106), (140, 98), (180, 108), (241, 100), (241, 200), (-1, 200)], 'cfcf9e', ar=0, vonal=False)
    L.alak([(100, 112), (150, 104), (200, 112), (241, 108), (260, 170), (100, 170)], 'b9c08a', ar=0, vonal=False)
    # az óriás: a dombon ül, a patakban áztatja a lábát, és a térdén alszik valami
    L.alak([(158, 128), (170, 124), (186, 130), (194, 146), (190, 160), (204, 178), (170, 178), (172, 160), (160, 144)], 'a8c8cc', ar=0, vonal=False)
    for x, y in ((166, 134), (178, 148), (184, 164), (172, 158)): L.p(x, y, 7, 1, 'e6f0e6')
    L.alak([(172, 122), (180, 112), (206, 108), (222, 112), (236, 130), (248, 160), (246, 186), (168, 186), (166, 150)], '9cae7c', ar=5, vonal=False, fe=2); L.alak([(168, 128), (178, 118), (188, 122), (186, 150), (172, 152)], 'a49c8c', ar=3)
    for x, y in ((206, 126), (218, 140), (198, 144), (226, 156), (210, 160)): L.p(x, y, 5, 1, '7c9468'); L.p(x + 2, y - 2, 1, 2, '7c9468')
    BOR, KEK, SZAK = 'e2b490', '5c7f94', 'b0683c'
    L.alak([(176, 112), (188, 116), (180, 134), (178, 150), (168, 151), (170, 134)], BOR); L.alak([(162, 112), (174, 110), (170, 130), (166, 146), (155, 147), (159, 130)], BOR, fe=1)      # lábszárak
    L.alak([(190, 92), (212, 96), (214, 116), (196, 122), (172, 122), (156, 118), (158, 107), (174, 103)], KEK, ar=3, fe=1); L.alak([(172, 112), (196, 112), (194, 113), (174, 114)], '48667a', ar=0, vonal=False); L.alak([(156, 116), (168, 120), (167, 125), (155, 121)], KEK, ar=1); L.alak([(172, 121), (185, 121), (183, 127), (172, 126)], KEK, ar=1)      # nadrág
    L.alak([(188, 64), (202, 60), (214, 70), (218, 92), (212, 106), (194, 106), (186, 92)], 'efe2c4', ar=3)      # ing: hajlott hát
    L.alak([(189, 72), (197, 74), (194, 92), (180, 106), (168, 110), (165, 104), (180, 96)], 'efe2c4', ar=2, fe=1); L.alak([(172, 101), (170, 111), (161, 112), (160, 105)], BOR)
    L.alak([(186, 44), (196, 42), (202, 50), (200, 64), (190, 68), (182, 62), (177, 58), (181, 52)], BOR); L.alak([(180, 60), (188, 58), (196, 62), (194, 76), (184, 84), (176, 74)], SZAK, ar=2, fe=1)
    L.alak([(181, 50), (184, 40), (196, 36), (206, 44), (206, 60), (199, 66), (198, 54), (190, 48)], SZAK, ar=2, fe=1); L.p(182, 55, 4, 1, '7c5848')
    L.p(161, 97, 5, 4, '8c6c58'); L.p(162, 95, 5, 3, '8c6c58'); L.p(164, 97, 3, 4, 'd05c48'); L.p(166, 96, 1, 1, '34343e'); L.p(167, 97, 1, 1, 'e0b040'); L.p(158, 97, 3, 1, '6c5448')      # vörösbegy a kézfején
    # torony
    L.alak([(10, 48), (44, 48), (46, 190), (6, 190)], 'd9c4a0', ar=6, sima=False)
    for i in range(60):
        x, y = r.randrange(10, 40), r.randrange(52, 180); L.p(x, y, r.randrange(4, 8), 1, r.choice(('b89c7c', 'c8b08c', 'ecdcb8')))
    L.alak([(4, 24), (50, 24), (48, 52), (6, 52)], 'e8d6b0', ar=4, sima=False); teteje(L, [(0, 26), (27, -2), (54, 26)], 'b8604c', r); L.p(26, -2, 2, 6, 'd8a848')
    for x in range(6, 48, 7): L.p(x, 50, 4, 5, 'c4a884')
    L.alak([(18, 48), (18, 35), (27, 29), (36, 35), (36, 48)], '4a4658', ar=0); L.p(16, 47, 22, 2, 'a87c58')
    # rózsás udvar fala
    L.alak([(54, 118), (76, 110), (118, 112), (146, 120), (148, 160), (50, 160)], 'c8a888', ar=3, sima=False); teteje(L, [(56, 117), (76, 104), (118, 106), (146, 118), (146, 122), (118, 113), (76, 112), (56, 124)], 'b8604c', r)
    for x in (72, 90, 108, 126): L.alak([(x, 146), (x, 130), (x + 5, 125), (x + 10, 130), (x + 10, 146)], '8a7468', ar=0)
    lomb(L, 58, 138, 34, 40, '7c9468', r, 'c8566c'); lomb(L, 142, 134, 30, 34, '7c9468', r, 'c8566c'); lomb(L, 100, 156, 96, 18, '87a070', r, 'd8748a')
    lomb(L, 22, 172, 50, 40, '6c8a68', r, 'c8566c'); lomb(L, 224, 142, 36, 32, '8aa06c', r)
    # hátsó fenyők
    for x, y, m in ((60, 196, 46), (238, 194, 60), (216, 190, 44), (134, 190, 42), (8, 214, 58), (184, 196, 40)): fenyo(L, x, y, m, '7ea49c', r)
    # kuglófház: kemence, füst, öregasszony, macska helye
    L.alak([(148, 178), (200, 178), (202, 214), (146, 214)], 'e8bc78', ar=5, sima=False); L.alak([(140, 182), (143, 166), (152, 152), (168, 146), (182, 146), (197, 152), (204, 166), (207, 182), (175, 186)], '9c5c40', ar=5, fe=2)
    for i in range(6): x = 148 + i * 9; L.alak([(x, 180), (x + 1, 160 - 9 * math.sin(i / 6 * 3.14)), (x + 4, 154 - 9 * math.sin(i / 6 * 3.14)), (x + 5, 180)], '7e4836' if i % 2 else 'b47450', ar=0, vonal=False)
    L.alak([(150, 158), (160, 150), (176, 145), (192, 150), (200, 160), (194, 163), (188, 157), (182, 164), (174, 156), (166, 163), (160, 157)], 'f6ead0', ar=1); L.kor(175, 144, 4, 'c84c50', ar=1, fe=1)
    L.p(188, 132, 8, 18, 'a86850'); L.p(188, 132, 3, 18, 'c08468'); L.p(186, 131, 12, 2, '7c4c40')
    L.alak([(180, 214), (180, 198), (186, 191), (192, 198), (192, 214)], '7a4c3c', ar=2); L.p(189, 206, 1, 1, 'e8c86c'); L.p(153, 192, 16, 13, '6a4a3c'); L.p(154, 193, 14, 11, 'f8dc88'); L.p(160, 193, 1, 11, '6a4a3c'); L.p(154, 198, 14, 1, '6a4a3c')
    for x, c in ((150, 'c84c50'), (157, 'f6ead0'), (164, '6c9c8c'), (171, 'd8a848')): L.kor(x, 185, 2, c, ar=0)
    # elöl: tisztás, két sor fenyő
    L.alak([(-1, 214), (40, 208), (90, 216), (130, 210), (180, 216), (241, 210), (241, 271), (-1, 271)], 'c6c48c', ar=0, vonal=False); L.alak([(-1, 238), (60, 230), (120, 240), (190, 232), (241, 238), (241, 271), (-1, 271)], 'd8d2a0', ar=0, vonal=False)
    for x, y, m in ((40, 226, 56), (226, 228, 62), (112, 222, 44), (208, 224, 40), (134, 224, 54)): fenyo(L, x, y, m, '4c7f7c', r)
    # öregasszony a kosarával, hajlott háttal, oldalról
    L.alak([(160, 210), (170, 208), (178, 214), (181, 232), (156, 232), (157, 218)], 'a85868', ar=3, fe=1); L.alak([(156, 204), (164, 197), (174, 199), (178, 210), (170, 216), (160, 214)], '5a6c80', ar=2, fe=1)
    L.alak([(162, 202), (156, 211), (149, 217), (147, 213), (154, 206)], '5a6c80', ar=1); L.p(146, 213, 3, 3, BOR); L.alak([(147, 199), (151, 194), (156, 191), (161, 195), (160, 203), (153, 204)], BOR, ar=1); L.alak([(151, 194), (155, 188), (163, 189), (166, 197), (161, 204), (158, 197)], 'efe2c4', ar=1); L.alak([(140, 217), (154, 217), (152, 226), (142, 226)], 'b88450', ar=2, sima=False); L.p(143, 215, 3, 3, 'c84c50'); L.p(148, 215, 3, 3, 'c84c50'); L.p(168, 212, 2, 3, 'f0dc98')
    # nagy lány ül a füvön, háttal-oldalt, szőkésbarna copffal; az ölében a sün
    SZ, HAJ = '7c9cb0', 'c89a58'
    L.alak([(62, 238), (82, 232), (106, 240), (114, 256), (106, 266), (76, 268), (52, 262)], SZ, ar=4, fe=1)      # szoknya
    for i in range(9): L.p(60 + i * 6, 246 + (i * 5) % 14, 2, 2, 'e8e4cc')
    L.alak([(106, 256), (120, 258), (132, 262), (131, 267), (116, 266), (104, 266)], 'efe2c4', ar=1); L.alak([(128, 257), (136, 260), (135, 268), (127, 267)], '9c4c44', ar=1)      # láb, cipő
    L.alak([(70, 208), (84, 207), (91, 218), (91, 236), (80, 242), (66, 240), (64, 222)], 'efe2c4', ar=3, fe=1)      # ingváll
    L.alak([(66, 214), (90, 212), (91, 220), (90, 238), (70, 240), (65, 228)], '9c4c5c', ar=3); L.alak([(82, 213), (90, 217), (97, 230), (106, 238), (103, 243), (92, 238), (83, 226)], 'efe2c4', ar=2, fe=1); L.alak([(103, 236), (110, 239), (109, 244), (102, 243)], BOR, ar=0)      # kar
    L.alak([(77, 200), (86, 200), (86, 210), (76, 211)], BOR, ar=1); L.alak([(78, 178), (92, 177), (96, 186), (98.6, 193), (96, 195), (95, 203), (86, 206), (78, 200)], BOR, ar=1); L.p(91, 190, 3, 1, '8c5c4c'); L.p(89, 197, 3, 2, 'dc9080')
    L.alak([(92, 176), (84, 170), (71, 173), (65, 186), (68, 202), (78, 207), (86, 200), (86, 190), (93, 184), (97, 184)], HAJ, ar=3, fe=2)
    fonat(L, 65, 203, 8, 4.6, HAJ, 4.5, lambda i: -i * .5)
    L.alak([(58, 239), (66, 239), (65, 247), (59, 247)], HAJ, ar=1); L.p(59, 238, 7, 2, 'c84c50')
    # róka, aki a fa mögül leskel; nyúl; béka koronával
    R = 'c8743c'; L.alak([(114, 222), (124, 218), (130, 226), (130, 236), (118, 236)], R, ar=2, fe=1); L.alak([(128, 233), (134, 226), (134, 217), (139, 218), (141, 228), (133, 237)], R, ar=2, fe=1); L.alak([(134, 218), (136, 213), (139, 218), (137, 221)], 'faf4e2', ar=0)
    L.alak([(108, 213), (109, 206), (113, 210), (117, 210), (121, 206), (122, 214), (117, 220), (111, 220), (104, 218)], R, ar=1, sima=False, fe=1); L.alak([(105, 217), (112, 216), (114, 220), (109, 221)], 'faf4e2', ar=0, vonal=False); L.p(103, 217, 2, 2, '34343e'); L.p(110, 214, 3, 1, '34343e'); L.p(116, 220, 9, 2, '5c7f94'); L.p(122, 222, 3, 7, '5c7f94'); L.p(116, 234, 3, 3, '34343e'); L.p(124, 234, 3, 3, '34343e')
    L.alak([(204, 254), (212, 248), (220, 252), (221, 261), (206, 262)], 'e8dcc8', ar=2, fe=1); L.kor(204, 250, 4, 'e8dcc8', ar=1); L.alak([(204, 247), (205, 238), (208, 238), (207, 248)], 'e8dcc8', ar=0); L.p(202, 249, 1, 1, '34343e'); L.kor(221, 256, 2, 'faf4e2', ar=0)
    L.alak([(26, 262), (30, 256), (36, 256), (40, 262), (38, 266), (28, 266)], '7c9c5c', ar=1, fe=1); L.p(29, 254, 3, 3, '7c9c5c'); L.p(34, 254, 3, 3, '7c9c5c'); L.p(30, 255, 1, 1, '34343e'); L.p(35, 255, 1, 1, '34343e'); L.p(30, 252, 6, 2, 'e8c04c'); L.p(30, 251, 1, 1, 'e8c04c'); L.p(32, 250, 2, 2, 'e8c04c'); L.p(35, 251, 1, 1, 'e8c04c')
    # margaréta, gomba, fű
    for i in range(34):
        x, y = r.randrange(W), r.randrange(244, 268)
        if 48 < x < 138 or 198 < x < 226 or 22 < x < 44: continue
        L.p(x, y, 1, 4, '7c9468'); L.p(x - 1, y - 1, 3, 1, 'faf4e2'); L.p(x, y - 2, 1, 3, 'faf4e2'); L.p(x, y - 1, 1, 1, 'e0b040')
    for x, y in ((14, 262), (236, 264)): L.p(x - 1, y - 4, 3, 5, 'f2e6cc'); L.alak([(x - 5, y - 4), (x - 3, y - 8), (x + 2, y - 9), (x + 6, y - 4)], 'c84c40', ar=1); L.p(x - 2, y - 7, 1, 1, 'faf4e2'); L.p(x + 2, y - 6, 1, 1, 'faf4e2')
    L.ment('minta'); return L
def alakok():
    L = Lap(60, 34)      # repülő ágy: aki benne fekszik, a paplan alól kilógó lábbal alszik
    L.p(4, 12, 3, 18, '7c4c3c'); L.p(53, 16, 3, 14, '7c4c3c'); L.kor(5, 11, 3, 'd8a848', ar=1); L.kor(54, 15, 2.5, 'd8a848', ar=1); L.alak([(5, 22), (55, 22), (55, 28), (5, 28)], '9c6448', ar=2, sima=False)
    L.alak([(7, 16), (13, 12), (19, 15), (18, 22), (8, 22)], 'faf4e2', ar=1); L.kor(15, 13, 4.5, 'e2b490', ar=1); L.alak([(11, 11), (14, 6), (19, 8), (26, 4), (23, 10), (19, 12)], 'c84c50', ar=1); L.kor(26, 5, 2, 'faf4e2', ar=0)
    L.alak([(16, 18), (26, 12), (38, 14), (49, 16), (51, 25), (40, 30), (28, 27), (17, 25)], '6c94a0', ar=3, fe=1)
    for x, y in ((24, 17), (32, 22), (40, 18), (45, 23), (28, 23)): L.p(x, y, 2, 2, 'e8c86c')
    L.alak([(48, 17), (52, 13), (55, 12), (55, 17), (51, 20)], 'e2b490', ar=0); L.ment('agy')
    L = Lap(48, 14)      # vadlúd, három szárnyállás
    for k in range(3):
        o = k * 16; L.alak([(o + 1, 7), (o + 5, 5.5), (o + 10, 6), (o + 15, 5), (o + 10, 8.5), (o + 5, 9)], '4c5668', ar=0, vonal=False); L.p(o + 13, 5, 2, 1, 'd8a848'); y = (1, 6, 12)[k]; L.alak([(o + 5, 7), (o + 6, y), (o + 9, 7)], '343c4c', ar=0, vonal=False, sima=False)
    L.ment('ludak')
    L = Lap(4 * 30, 40)      # törpe lámpással, négy lépés; a lámpa a kezében lóg
    for k in range(4):
        o = k * 30; e = (0, 1, 0, 1)[k]; a, b = ((-4, 4), (0, 1), (4, -4), (1, 0))[k]
        for d, c in ((a, '4a3c3c'), (b, '5c4a44')): L.alak([(o + 12 + d - 2, 31), (o + 12 + d + 2, 31), (o + 12 + d + 5, 38), (o + 12 + d - 2, 38)], c, ar=0, sima=False)
        L.alak([(o + 7, 15 + e), (o + 17, 15 + e), (o + 20, 33), (o + 13, 35), (o + 4, 33)], '9c4c44', ar=3, fe=1); L.p(o + 6, 26 + e, 13, 2, '5c3c34')
        L.alak([(o + 11, 10 + e), (o + 18, 11 + e), (o + 19, 18 + e), (o + 15, 25 + e), (o + 10, 17 + e)], 'efe6d6', ar=1); L.p(o + 14, 10 + e, 5, 4, 'e2b490'); L.p(o + 18, 11 + e, 2, 2, 'd89880')
        L.alak([(o + 6, 12 + e), (o + 9, 5 + e), (o + 4, 1 + e), (o + 13, 3 + e), (o + 18, 10 + e), (o + 13, 10 + e), (o + 10, 14 + e)], '7a3640', ar=1, fe=1)
        L.alak([(o + 10, 18 + e), (o + 14, 18 + e), (o + 22, 20 + e), (o + 22, 23 + e), (o + 13, 23 + e)], 'b05c50', ar=1); L.p(o + 22, 20 + e, 2, 3, 'e2b490'); L.p(o + 23, 23 + e, 1, 2, '4a3c3c'); L.p(o + 21, 25 + e, 5, 7, '4a3c3c'); L.p(o + 22, 26 + e, 3, 5, 'fce48c')
    L.ment('torpe')
    L = Lap(12, 134)      # aranyvarkocs a toronyból: a játék csak annyit mutat belőle, amennyi leért
    fonat(L, 6, 3, 22, 5.2, 'e0b050', 4.0)
    L.p(3, 117, 7, 2, 'c84c50'); L.alak([(3, 119), (9, 119), (10, 127), (6, 132), (3, 126)], 'e0b050', ar=1); L.ment('varkocs')
    L = Lap(2 * 22, 18)      # fekete macska: ül, farkat csóvál
    for k in range(2):
        o = k * 22; L.alak([(o + 6, 8), (o + 12, 8), (o + 14, 17), (o + 4, 17)], '34343e', ar=1); L.alak([(o + 3, 4), (o + 4, 1), (o + 6, 3), (o + 8, 1), (o + 10, 4), (o + 9, 9), (o + 4, 9)], '34343e', ar=0, sima=False); L.p(o + 4, 5, 1, 1, 'e8c86c'); L.p(o + 7, 5, 1, 1, 'e8c86c')
        L.alak([(o + 12, 15), (o + 17, 14), (o + (20 if k else 17), 8), (o + (21 if k else 19), 9), (o + 19, 16), (o + 13, 17)], '34343e', ar=0)
    L.ment('macska')
    L = Lap(2 * 22, 16)      # sün: összegömbölyödve, aztán kidugja az orrát
    for k in range(2):
        o = k * 22; L.alak([(o + 2, 14), (o + 3, 7), (o + 9, 3), (o + 15, 6), (o + 17, 14)], '7c5c4c', ar=3)
        for i in range(9): x = o + 3 + i * 1.6; L.p(x, 5 + abs(i - 4) * .8, 1, 2, 'c8a888'); L.p(x, 9 + i % 2, 1, 2, 'a88468')
        if k: L.alak([(o + 14, 9), (o + 20, 12), (o + 15, 14)], 'dcb490', ar=0); L.p(o + 20, 11, 1, 1, '34343e'); L.p(o + 16, 10, 1, 1, '34343e')
    L.ment('sun')
if __name__ == '__main__':
    minta(); alakok(); m = Image.open('art/tapeta/minta.png'); o = Image.new('RGBA', (480, 270))
    for x in (0, 240): o.paste(m, (x, 0))
    for x in (0, 240):
        for n, k, w, px, py in (('agy', 0, 60, 76, 16), ('ludak', 0, 16, 60, 74), ('ludak', 1, 16, 76, 68), ('ludak', 2, 16, 92, 72), ('varkocs', 0, 12, 21, 46), ('macska', 0, 22, 190, 216), ('sun', 1, 22, 92, 227), ('torpe', 0, 30, 134, 230), ('torpe', 2, 30, 156, 229), ('torpe', 1, 30, 178, 230)):
            q = Image.open(f'art/tapeta/{n}.png'); q = q.crop((k * w, 0, k * w + w, q.height)); o.alpha_composite(q, (x + px, py))
    o.resize((1920, 1080), 0).convert('RGB').save('/tmp/claude-0/s/137674499259/scratchpad/n.png')
