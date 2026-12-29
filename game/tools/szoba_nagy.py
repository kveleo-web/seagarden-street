"""A padlásszoba nagyban: a szoba, a három gondolatkép, a poszterek és a bécsi álom 2x-es rajza, raszter nélkül (lásd haz_nagy.py). A jelenet mindig közelről látszik.
Kimenet: art/dupla/szobam.png, kamasz_poszter.png, becs_alom.png, becs_fenyo.png. Futtatás a game/ mappából: python3 tools/szoba_nagy.py"""
import math, random, sys
from PIL import Image, ImageDraw
sys.path.insert(0, 'tools')
import haz_nagy as hn
from haz_nagy import V, C, FA, VOR, ZOLD, FEH, KEK, LILA, konyvek
r = hn.r
def lap(w, h):
    v = V(); v.im = Image.new('RGBA', (w, h), (0, 0, 0, 0)); v.d = ImageDraw.Draw(v.im); return v
def viragszal(v, x, y, c, k):
    v.v((x, y + 3), (x + 2, y + 8), '7e8a4c'); v.p(x + 3, y + 5, '7e8a4c'); v.o(x - 2, y - 2, 5, 5, c); v.p(x, y - 1, k); v.p(x, y, 'fff0b8')

def szoba():
    v = lap(480, 270); r.seed(3)
    v.t(0, 0, 480, 204, 'b8a272'); v.t(0, 0, 480, 4, FEH[2]); v.t(0, 4, 480, 2, FEH[0]); v.t(0, 6, 480, 5, 'a08a5c'); v.t(0, 11, 480, 1, 'c8b484')
    v.s_([(0, 11), (10, 11), (6, 90), (12, 204), (0, 204)], 'a08a5c')
    for j, y in enumerate(range(26, 200, 22)):
        for x in range(18 + (j % 2) * 20, 478, 40): viragszal(v, x + r.randint(-1, 1), y + r.randint(-1, 1), 'a83a70', 'e07aa8')
    # padló: hosszú deszkák, eltolt végekkel
    v.t(0, 204, 480, 66, FA[2]); v.t(0, 204, 480, 5, FA[3]); v.t(0, 204, 480, 1, FA[5]); v.t(0, 209, 480, 1, FA[0])
    for y, h, vegek in ((210, 11, (62, 190, 330, 452)), (221, 13, (120, 262, 402)), (234, 16, (40, 210, 368)), (250, 20, (140, 312, 440))):
        v.t(0, y, 480, h, r.choice(['6a4026', '704528', '643b22'])); v.t(0, y, 480, 1, FA[3]); v.t(0, y + h - 1, 480, 1, FA[1]); v.erezet(4, y + 3, 470, h - 6, '5a341e', 12, False)
        for x in vegek: v.t(x, y, 1, h, FA[1]); v.p(x - 3, y + 3, FA[0]); v.p(x + 3, y + 3, FA[0])
    # szőnyeg
    v.s_([(124, 228), (366, 228), (394, 262), (100, 262)], '226474'); v.s_([(130, 231), (360, 231), (383, 258), (111, 258)], '2f8494'); v.s_([(136, 235), (354, 235), (370, 254), (123, 254)], '286e82')
    for i in range(9):
        x = 152 + i * 25; v.s_([(x - 9, 245), (x, 239), (x + 9, 245), (x, 251)], 'f0e6b8'); v.s_([(x - 4, 245), (x, 242), (x + 4, 245), (x, 248)], 'c85690'); v.p(x + 12, 245, '7cc4c4')
    for x in range(102, 392, 5): v.v((x, 262), (x - 1, 265), 'd8cca0')
    # ablak: éjszaka, dombon egy kivilágított ház
    v.t(174, 44, 86, 104, FEH[1]); v.t(174, 44, 86, 2, FEH[3]); v.t(258, 46, 2, 100, FEH[0]); v.t(180, 50, 74, 90, '232c48'); v.t(180, 96, 74, 44, '3a3862')
    v.s_([(180, 122), (196, 108), (214, 114), (232, 104), (254, 116), (254, 140), (180, 140)], '2a2848'); v.s_([(180, 130), (206, 122), (254, 132), (254, 140), (180, 140)], '20203a'); v.t(194, 121, 5, 6, 'f0b050'); v.t(193, 119, 7, 2, '1a182c')
    for x, y in ((192, 60), (206, 74), (232, 62), (244, 80), (200, 90), (238, 94), (224, 72)): v.p(x, y, 'f4ecb0')
    v.t(214, 46, 5, 98, FEH[2]); v.t(218, 46, 1, 98, FEH[0]); v.t(180, 92, 74, 4, FEH[2]); v.t(180, 95, 74, 1, FEH[0]); v.t(168, 145, 98, 5, FEH[3]); v.t(168, 149, 98, 2, FEH[0])
    v.t(158, 37, 116, 4, FA[2]); v.t(158, 37, 116, 1, FA[4]); v.o(154, 35, 7, 8, FA[3]); v.o(271, 35, 7, 8, FA[3])
    for s in (0, 1):
        X = lambda q: 164 + q if not s else 268 - q
        v.s_([(X(0), 41), (X(28), 41), (X(24), 70), (X(14), 104), (X(12), 146), (X(0), 146)], 'c85690'); v.s_([(X(28), 41), (X(24), 70), (X(14), 104), (X(17), 78), (X(22), 41)], 'e07aa8')
        for q in (5, 11, 17): v.v((X(q), 43), (X(int(q * .55)), 144), 'a83a70')
        v.t(min(X(0), X(15)), 102, 16, 3, 'f4b0cc'); v.t(min(X(0), X(13)), 143, 14, 2, 'e07aa8')
    # ajtótok, mögötte a folyosó
    v.t(384, 60, 76, 156, FEH[2]); v.t(384, 60, 76, 2, FEH[3]); v.t(384, 60, 2, 156, FEH[3]); v.t(458, 62, 2, 154, FEH[0]); v.t(391, 67, 62, 149, FEH[0]); v.t(392, 68, 60, 148, 'ecd894')
    for x in range(396, 452, 11): v.t(x, 68, 5, 118, 'f2e2a8')
    v.t(392, 68, 60, 6, 'd8b868'); v.t(392, 186, 60, 30, FA[2]); v.t(392, 186, 60, 2, FA[4]); v.t(392, 200, 60, 1, FA[1]); v.t(406, 98, 28, 22, FA[2]); v.t(406, 98, 28, 1, FA[4]); v.t(409, 101, 22, 16, '7c92ac'); v.s_([(409, 117), (417, 107), (424, 113), (431, 109), (431, 117)], ZOLD[2])
    return v.im

def butor():
    v = lap(480, 270); r.seed(5)
    # poszter, polc
    v.t(46, 16, 40, 54, 'a83a70'); v.t(46, 16, 40, 20, '8a2c60'); v.o(66, 24, 15, 15, 'fff0b8'); v.s_([(46, 56), (62, 38), (74, 50), (86, 56), (86, 70), (46, 70)], 'dc8a2c'); v.s_([(62, 38), (74, 50), (68, 60), (60, 48)], 'b8641e'); v.t(46, 66, 40, 4, 'f4b050')
    for x, y in ((44, 14), (82, 14)): v.t(x, y, 6, 4, FEH[1])
    konyvek(v, 32, 80, 54, 25); v.t(28, 104, 92, 5, FA[4]); v.t(28, 104, 92, 1, FA[5]); v.t(28, 108, 92, 1, FA[1])
    for x in (36, 108): v.s_([(x, 109), (x + 5, 109), (x + 5, 112), (x + 2, 117), (x, 117)], FA[2])
    v.o(96, 86, 17, 17, 'f0e6a8'); v.t(98, 101, 4, 3, 'd0c078'); v.t(107, 101, 4, 3, 'd0c078'); v.t(99, 83, 3, 5, 'f0e6a8'); v.t(107, 83, 3, 5, 'f0e6a8'); v.p(101, 93, '2a2430'); v.p(107, 93, '2a2430'); v.t(102, 96, 5, 2, 'dc9a9c'); v.t(102, 87, 5, 1, '6e5c3c'); v.o(97, 88, 4, 6, 'fff8d8')
    # ágy: patchwork takaró
    v.t(12, 152, 8, 88, FA[2]); v.t(12, 152, 2, 88, FA[4]); v.o(11, 147, 10, 8, FA[4]); v.t(164, 184, 8, 56, FA[2]); v.t(164, 184, 2, 56, FA[4]); v.o(163, 180, 10, 7, FA[4]); v.t(18, 224, 148, 9, FA[3]); v.t(18, 224, 148, 1, FA[5]); v.t(18, 232, 148, 1, FA[0])
    v.t(18, 204, 146, 20, FEH[1]); v.t(18, 204, 30, 20, FEH[2]); v.s_([(18, 188), (24, 182), (50, 181), (55, 186), (54, 200), (20, 202)], FEH[3]); v.v((24, 196), (48, 194), FEH[1]); v.v((30, 184), (36, 190), FEH[1]); v.t(19, 200, 35, 3, FEH[1])
    v.s_([(48, 197), (56, 194), (160, 195), (166, 199), (166, 224), (160, 228), (148, 225), (130, 229), (108, 225), (90, 229), (70, 226), (48, 228)], VOR[3]); v.t(52, 195, 108, 2, VOR[4])
    KOCKA = ['f0e6b8', VOR[1], 'f0e6b8', '9c2438', 'dc8a9c', 'f0e6b8', VOR[1]]
    for i in range(7): x = 56 + i * 16; v.t(x, 202, 13, 12, KOCKA[i]); v.t(x, 202, 13, 1, VOR[4] if i % 2 else 'fffbe6'); (v.t(x + 5, 206, 3, 3, 'c85690') if KOCKA[i] == 'f0e6b8' else v.p(x + 6, 208, 'f4b0b0'))
    for x in range(54, 166, 6): v.p(x, 217, 'f4b0b0')
    for x in (70, 108, 148): v.v((x, 219), (x - 2, 226), VOR[1])
    v.t(112, 233, 28, 10, '26242e'); v.t(112, 233, 28, 2, '44424e'); v.t(122, 236, 8, 3, 'e0b04e')      # bőrönd az ágy alatt
    # íróasztal, magnó, lámpa
    v.t(276, 168, 96, 6, FA[4]); v.t(276, 168, 96, 1, FA[5]); v.t(276, 173, 96, 1, FA[0]); v.t(280, 174, 8, 62, FA[2]); v.t(280, 174, 2, 62, FA[4]); v.t(360, 174, 8, 62, FA[1]); v.t(360, 174, 2, 62, FA[3])
    v.t(326, 174, 34, 34, FA[2]); v.doboz(328, 176, 31, 14, [FA[0], FA[3], FA[4]]); v.doboz(328, 192, 31, 14, [FA[0], FA[3], FA[4]]); v.t(340, 182, 7, 3, 'e0b04e'); v.t(340, 198, 7, 3, 'e0b04e')
    v.t(284, 140, 48, 28, '26242e'); v.t(284, 140, 48, 1, '6e6a7c'); v.t(284, 141, 1, 26, '44424e'); v.t(298, 135, 20, 2, '6e6a7c'); v.t(298, 135, 2, 5, '6e6a7c'); v.t(316, 135, 2, 5, '6e6a7c')
    for x in (287, 314): v.o(x, 148, 16, 16, '55525e'); v.o(x + 2, 150, 12, 12, '1c1a22'); v.o(x + 5, 153, 6, 6, '6e6a74'); v.p(x + 4, 152, 'a8a298')
    v.t(303, 148, 10, 9, 'a8a298'); v.t(304, 150, 8, 5, '26242e'); v.o(305, 151, 2, 3, 'e4ded0'); v.o(309, 151, 2, 3, 'e4ded0'); v.t(303, 160, 10, 3, VOR[3]); v.t(288, 143, 40, 2, '8a857c'); v.t(309, 142, 1, 4, 'dc5660')
    v.t(334, 164, 14, 4, FEH[2]); v.t(334, 164, 14, 1, FEH[3]); v.v((336, 163), (344, 161), 'c85690')
    v.o(344, 163, 18, 6, '226474'); v.v((352, 163), (349, 150), '6e6a74', 2); v.v((349, 150), (353, 140), '6e6a74', 2); v.s_([(349, 126), (367, 133), (360, 150), (340, 142)], '3a92a0'); v.v((349, 126), (367, 133), '7cc4c4'); v.v((342, 143), (359, 150), 'fff0b8'); v.s_([(352, 130), (356, 131), (348, 143), (344, 141)], '6cbcb8')
    return v.im

def hid():      # ami az este gondolata: a kivilágított híd
    v = lap(480, 270); r.seed(8)
    for y, c in ((0, '1c2234'), (56, '202a40'), (96, '28304e'), (128, '34335a')): v.t(0, y, 480, 216 - y, c)
    for y, c in ((56, '202a40'), (96, '28304e'), (128, '34335a')):
        x = -20
        while x < 480: v.s_([(x, y), (x + 30, y - 4), (x + 74, y - 3), (x + 110, y)], c); x += r.randint(50, 110)
    for _ in range(40): v.p(r.randint(0, 479), r.randint(0, 90), r.choice(['f4ecb0', '7c88a8', 'c8cce0']))
    v.o(376, 24, 34, 34, 'fff0b8'); v.o(382, 29, 9, 9, 'ecdc9a'); v.o(395, 42, 6, 6, 'ecdc9a')
    x = 0
    while x < 480:
        w = r.randint(28, 48); m = r.randint(118, 164); f = r.choice(['221e2e', '262236', '544a74', '2a2640']); v.t(x, m, w, 190 - m, f); v.t(x, m, w, 2, '4a4668'); v.t(x + w - 2, m + 2, 2, 190 - m, '1a1826')
        if r.random() < .5: v.t(x + w // 2, m - 9, 3, 9, f); v.t(x + 5, m - 5, 8, 5, f)
        for a in range(x + 5, x + w - 6, 8):
            for b in range(m + 7, 184, 11):
                if r.random() < .42: v.t(a, b, 4, 6, r.choice(['fcc060', 'fff0b8', 'dc9034'])); v.t(a, b + 3, 4, 1, f)
        x += w
    v.t(0, 188, 480, 28, '226474'); v.t(0, 188, 480, 2, '1a4a5a')
    for _ in range(70): a, b = r.randint(0, 470), r.randint(192, 214); v.t(a, b, r.randint(4, 14), 1, r.choice(['fcc060', 'fff0b8', '3a92a0', '3a92a0', '184e60']))
    O = (84, 240, 396)
    for x in O: v.t(x - 5, 122, 10, 74, '55799a'); v.t(x - 5, 122, 3, 74, '86a4c0'); v.t(x + 3, 122, 2, 74, '3a5674'); v.t(x - 8, 194, 16, 4, '3a5674'); v.t(x - 7, 142, 14, 3, '86a4c0'); v.o(x - 6, 113, 12, 11, 'fff0b8'); v.o(x - 3, 115, 5, 5, 'fffbe6')
    F = lambda x: 124 + 50 * (1 - (abs(((x - O[0]) % 156) - 78) / 78) ** 2)
    for x in range(0, 480):
        y = int(F(x)); v.t(x, y, 1, 2, 'c8a878')
        if x % 7 == 0: v.p(x, y + 2, 'fff0b8')
        if x % 14 == 5: v.t(x, y + 2, 1, 174 - y, '6e88a4')
    v.t(0, 173, 480, 6, '55799a'); v.t(0, 173, 480, 1, 'b0c8dc'); v.t(0, 178, 480, 1, '2c4660')
    return v.im

def tenger():
    v = lap(480, 270); r.seed(4); SZ = ['6cbcb8', '58b0b2', '46a2aa', '3a92a0', '2f8294', '286e82', '225c72', '1e4e64']
    for i, c in enumerate(SZ):
        y = i * 26; v.t(0, y, 480, 218 - y, c); x = -30
        while i and x < 480: w = r.randint(60, 130); v.s_([(x, y), (x + w * .4, y - 5), (x + w, y)], c); x += r.randint(50, 120)
    fe = Image.new('RGBA', (480, 270), (0, 0, 0, 0)); f = ImageDraw.Draw(fe)      # fénysávok
    for x, w in ((40, 22), (142, 34), (260, 18), (352, 26)): f.polygon([(x, 0), (x + w, 0), (x + w * 1.5 + 40, 150), (x + 44, 150)], fill=(200, 240, 224, 46)); f.polygon([(x + 4, 0), (x + w - 6, 0), (x + w + 34, 110), (x + 42, 110)], fill=(200, 240, 224, 34))
    v.im.alpha_composite(fe); v.d = ImageDraw.Draw(v.im)
    v.s_([(0, 200), (50, 192), (94, 189), (140, 196), (200, 204), (262, 196), (318, 192), (380, 201), (440, 194), (480, 188), (480, 218), (0, 218)], 'f0e6b0'); v.s_([(0, 207), (90, 204), (210, 211), (330, 203), (480, 206), (480, 218), (0, 218)], 'e8b060'); v.t(0, 214, 480, 4, 'd89a48')
    for _ in range(24): v.t(r.randint(0, 474), r.randint(207, 215), r.randint(2, 5), 1, 'c88a3a')
    def hinar(x, m, c, vir=None):
        px = x
        for y in range(206, 206 - m, -1):
            px = x + 5 * math.sin((206 - y) / 15 + x); v.t(int(px) - 1, y, 3, 1, ZOLD[1]); v.p(int(px) - 1, y, ZOLD[c])
            if (206 - y) % 11 == 6: s = 1 if (y // 11) % 2 else -1; v.s_([(px, y), (px + 6 * s, y - 6), (px + 11 * s, y - 7), (px + 7 * s, y - 1)], ZOLD[c]); v.v((px, y), (px + 8 * s, y - 5), ZOLD[c + 1])
        if vir:
            a, b, k = vir; x, y = int(px), 206 - m
            for q, w in ((-9, 1), (0, 0), (8, 1)): v.o(x + q - 6, y - 9 + w * 6, 13, 13, a if not w else b)
            for q in (-9, 8): v.o(x + q - 4, y - 4, 6, 6, a)
            v.o(x - 4, y - 7, 6, 5, k); v.t(x - 1, y - 1, 3, 7, 'fff0b8'); v.t(x - 3, y + 1, 7, 3, 'fff0b8')
    R_, B_, S_, F_ = ('dc5660', 'c23446', 'f08c90'), ('c85690', 'a83a70', 'e88ab8'), ('fcc060', 'e09a34', 'fff0b8'), ('f4f0e4', 'd4ccc0', 'ffffff')
    for x, m, c, k in ((24, 88, 1, B_), (56, 46, 2, None), (106, 112, 1, R_), (134, 62, 2, S_), (188, 40, 1, None), (232, 74, 2, B_), (278, 124, 1, F_), (312, 50, 2, R_), (352, 96, 1, S_), (404, 54, 2, None), (428, 116, 1, B_), (458, 60, 2, ('fff0b8', 'e0d090', 'ffffff'))): hinar(x, m, c, k)
    def hal(x, y, a, b, s=1): v.s_([(x - 13 * s, y - 6), (x - 7 * s, y), (x - 13 * s, y + 6), (x - 11 * s, y)], b); v.o(x - 9, y - 5, 20, 11, a); v.t(x - 5, y + 2, 11, 2, b); v.t(x - 3, y - 4, 8, 1, 'fff0b8'); v.s_([(x - 3, y - 5), (x + 3, y - 9), (x + 4, y - 4)], b); v.t(x + 5 * s, y - 2, 2, 2, '1c1a22'); v.t(x, y - 1, 3, 3, b)
    for q in ((78, 53, 'e8903a', 'b8641e'), (336, 42, 'f4c8a4', 'd89a78'), (216, 85, 'c23446', '8a1c30'), (164, 126, 'f4c8a4', 'd89a78'), (400, 118, 'e8903a', 'b8641e')): hal(*q)
    for x, y in ((242, 38), (106, 70), (104, 82), (374, 90), (378, 78), (446, 46)): v.o(x, y, 5, 5, 'c8f0e4'); v.p(x + 3, y + 3, '6cbcb8')
    return v.im

def szinpad():      # plakátszerű, sugaras ég a boltok fölött
    v = lap(480, 270); r.seed(6); v.t(0, 0, 480, 200, '8e2c62')
    for a in range(-90, 91, 12):
        q, w = math.radians(a), math.radians(2.7); v.s_([(240, 200), (240 + 420 * math.sin(q - w), 200 - 420 * math.cos(q - w)), (240 + 420 * math.sin(q + w), 200 - 420 * math.cos(q + w))], 'dc8a2c'); v.v((240, 200), (240 + 420 * math.sin(q - w), 200 - 420 * math.cos(q - w)), 'f4b050')
    v.o(196, 156, 88, 88, 'f4b050'); v.o(206, 166, 68, 68, 'fcd68a')
    for x, m, w, n in ((0, 90, 68, 3), (76, 114, 80, 4), (332, 102, 64, 3), (400, 78, 80, 4)):
        v.t(x, m, w, 200 - m, '5e5488'); v.t(x, m, w, 3, 'c85690'); v.t(x, m, w, 1, 'f0a0c0'); v.t(x + w - 3, m + 3, 3, 197 - m, '4a4070'); v.t(x, m + 3, 2, 197 - m, '7468a0')
        for j in range((154 - m) // 20 + 0):
            for i in range(n): a = x + 8 + i * ((w - 14) // n); b = m + 10 + j * 19; be = r.random() < .6; v.t(a - 1, b - 1, 10, 13, '3a3260'); v.t(a, b, 8, 11, 'fcc060' if be else '2c2848'); v.t(a + 3, b, 1, 11, '5e5488'); v.t(a - 1, b + 12, 10, 1, '8a7eb4'); (v.t(a, b, 3, 5, 'fff0b8') if be else None)
        v.t(x + 6, 156, w - 14, 44, 'fff0b8'); v.t(x + 4, 152, w - 10, 6, VOR[2])
        for a in range(x + 4, x + w - 8, 8): v.t(a, 152, 4, 7, FEH[3]); v.o(a, 156, 4, 5, FEH[3]); v.o(a + 4, 156, 4, 5, VOR[3])
        for i in range(3): a = x + 14 + i * (w - 26) // 3; c = ['c85690', '3a92a0', 'dc8a2c'][i]; v.o(a + 2, 168, 5, 6, 'e8b890'); v.s_([(a, 175), (a + 9, 175), (a + 11, 193), (a - 2, 193)], c)      # ruhák a kirakatban
    for x in (75, 406): v.t(x - 1, 112, 4, 88, '1c1824'); v.t(x - 4, 194, 10, 6, '1c1824'); v.o(x - 9, 97, 20, 18, 'fff0b8'); v.o(x - 5, 100, 8, 8, 'fffbe6'); v.t(x - 5, 95, 12, 3, '1c1824')
    v.t(0, 198, 480, 20, '2a2638'); v.t(0, 198, 480, 2, 'c85690'); v.erezet(0, 203, 470, 12, '3a3450', 26, False); v.im.paste((0, 0, 0, 0), (0, 216, 480, 270))
    return v.im

def poszter():
    v = lap(480, 270); r.seed(9); X0, Y0 = 278, 28      # ONLY 4 YOU (kitalált)
    v.t(X0, Y0, 96, 94, '3a92a0'); v.t(X0, Y0 + 34, 96, 22, '6c6ea4'); v.t(X0, Y0 + 52, 96, 42, 'c85690')
    for i in range(6): v.v((X0 + 4 + i * 15, Y0 + 6 + i * 3), (X0 + 14 + i * 15, Y0 + 6 + i * 3), '94d2c8', 2)
    for x, y, b, b2, h, h2, ing, ing2, l in ((288, 56, 'daa07c', 'b87a5a', 'dcbc74', 'f4e2a8', 'dcd6c8', 'b4aea2', 1), (360, 56, 'e8b896', 'c8906e', '9c4a28', 'c8703e', 'dcd6c8', 'b4aea2', 0), (305, 49, 'a86a40', '7e4a2a', '1c1410', '3a2a20', 'f0b050', 'c8842c', 0), (343, 49, 'daa07c', 'b87a5a', '3a261c', '5a3e2c', '7a5ab0', '5a3e8a', 1), (324, 42, 'e8b896', 'c8906e', 'f4e2a8', 'fffbe6', 'dcd6c8', 'b4aea2', 1)):
        v.s_([(x - 5, y + 17), (x - 9, y + 22), (x - 8, 108), (x + 12, 108), (x + 13, 22 + y), (x + 9, y + 17)], ing); v.t(x + 8, y + 24, 4, 108 - y - 24, ing2); v.v((x - 5, y + 26), (x - 5, 107), ing2); v.s_([(x - 1, y + 14), (x + 5, y + 14), (x + 4, y + 25), (x + 1, y + 25)], b2)
        v.o(x - 4, y, 13, 17, b); v.t(x - 3, y + 11, 11, 1, b); v.o(x - 5, y - 4, 15, 9, h); v.t(x - 5, y, 3, 14 if l else 8, h); v.t(x + 7, y, 3, 14 if l else 8, h); v.t(x - 1, y - 3, 6, 1, h2); v.s_([(x + 2, y + 1), (x - 3, y + 6), (x - 3, y)], h); v.s_([(x + 2, y + 1), (x + 8, y + 6), (x + 8, y)], h)
        for q in (-1, 4): v.t(x + q, y + 7, 2, 1, '2a2028')
        v.t(x + 1, y + 13, 3, 1, 'a85a50')
    v.o(320, 66, 8, 7, 'e8b896'); v.t(312, 70, 10, 6, 'f4f0e4')
    v.t(X0, 106, 96, 16, 'f2c14e'); v.t(X0, 106, 96, 1, 'fff0b8')
    im = Image.open('art/haz/kamasz_poszter.png').convert('RGBA'); q = im.crop((145, 55, 185, 60)).resize((80, 10), 0); v.im.alpha_composite(q, (290, 109))
    for a, b in ((276, 26), (368, 26), (276, 119), (368, 119)): v.t(a, b, 8, 4, 'efe6d0')
    # MEADOWS (kitalált): hét testvér naplementében
    v.t(94, 8, 66, 66, 'e88a4e'); v.t(94, 8, 66, 24, 'f6b85a'); v.t(94, 32, 66, 8, 'f0a050'); v.o(132, 13, 18, 18, 'fff0b8'); v.t(94, 48, 66, 14, '56744c'); v.t(94, 48, 66, 2, '7a9a60')
    for x, m, h, ru in ((98, 32, 'dcbc74', '7a2652'), (147, 34, 'f4e2a8', '4a6a8a'), (106, 25, '6e5c3c', '3e5e44'), (139, 28, '9c4224', '3e5e44'), (114, 18, '40291f', '4a2e1e'), (131, 21, 'dcbc74', '4a3a78'), (122, 14, 'b8924a', '802c1c')):
        v.s_([(x - 1, m + 10), (x + 8, m + 10), (x + 10, 60), (x - 3, 60)], ru); v.o(x, m, 8, 10, 'e8b896'); v.o(x - 1, m - 2, 10, 6, h); v.t(x - 1, m, 2, 20, h); v.t(x + 7, m, 2, 20, h); v.p(x + 2, m + 5, '2a2028'); v.p(x + 5, m + 5, '2a2028'); v.t(x + 3, m + 11, 2, 48 - m, 'd8c8a0')
    v.o(120, 40, 14, 11, 'c8843c'); v.o(125, 43, 4, 4, '2a1d18'); v.t(133, 42, 14, 2, '4a2e1e'); v.t(94, 60, 66, 14, '802c1c'); q = im.crop((50, 31, 78, 36)).resize((56, 10), 0); v.im.alpha_composite(q, (100, 62))
    for a, b in ((92, 6), (154, 6), (92, 72), (154, 72)): v.t(a, b, 7, 3, 'efe6d0')
    # a legszőkébb fiú külön: középen elválasztott, fülig érő haj, széles állkapocs, farmering (a rúzsnyomokat a szobam.gd teszi rá)
    v.t(102, 124, 54, 62, 'd88aa8'); v.t(102, 124, 54, 26, 'e09ab6'); v.t(102, 166, 54, 20, 'b8608a')
    v.s_([(104, 186), (107, 176), (120, 170), (138, 170), (151, 176), (154, 186)], '55799a'); v.s_([(104, 186), (107, 176), (116, 172), (113, 186)], '3a5674'); v.s_([(121, 169), (137, 169), (133, 184), (126, 184)], 'ece6da'); v.v((120, 170), (125, 186), '86a4c0'); v.v((138, 170), (134, 186), '86a4c0')
    v.s_([(121, 158), (137, 158), (138, 171), (130, 178), (120, 171)], 'b87a5a'); v.s_([(116, 138), (142, 138), (142, 156), (138, 164), (133, 168), (125, 168), (120, 164), (116, 156)], 'd8a684'); v.s_([(116, 138), (120, 138), (119, 156), (123, 165), (120, 164), (116, 156)], 'c08a68')
    v.t(113, 146, 3, 8, 'c08a68'); v.t(142, 146, 3, 8, 'd8a684')
    v.s_([(112, 150), (111, 138), (115, 131), (122, 127), (136, 127), (143, 131), (147, 138), (146, 150), (142, 148), (141, 141), (134, 135), (129, 131), (124, 135), (117, 141), (116, 148)], 'd8bc74'); v.s_([(112, 150), (111, 138), (115, 131), (119, 129), (116, 137), (115, 148)], 'b0904e')
    for p0, p1 in (((130, 129), (139, 136)), ((134, 128), (143, 138)), ((126, 129), (119, 136))): v.v(p0, p1, 'ecd898')
    v.v((129, 128), (129, 131), 'b0904e')
    for x in (120, 132): v.t(x, 145, 7, 2, '8a6a3a'); v.t(x + 1, 148, 5, 2, '7a5440'); v.t(x + 2, 149, 3, 1, '3a4a5c')
    v.s_([(130, 149), (132, 156), (127, 157)], 'c08a68'); v.t(127, 157, 5, 1, 'a86e50'); v.t(125, 161, 9, 1, '9a4a44'); v.t(127, 162, 5, 1, 'c07a68'); v.t(127, 166, 5, 1, 'c08a68')
    for x, y in ((104, 127), (147, 129), (147, 160), (104, 160)): v.t(x, y, 3, 3, 'c23446'); v.t(x + 4, y, 3, 3, 'c23446'); v.t(x, y + 2, 7, 2, 'c23446'); v.t(x + 1, y + 4, 5, 1, 'c23446'); v.t(x + 3, y + 5, 1, 1, 'c23446')
    # köré gyűjtve, ami tőle van: jegy, újságcsík, celluxszal
    v.s_([(160, 172), (173, 169), (175, 176), (162, 179)], 'ecdcb0'); v.v((164, 174), (171, 172), '9c2438'); v.t(166, 169, 4, 3, 'efe6d0'); v.t(88, 128, 12, 16, 'efe6d0'); v.t(90, 130, 8, 8, 'd8a684'); v.t(90, 129, 8, 3, 'd8bc74'); v.v((90, 140), (97, 140), '8a857c'); v.v((90, 142), (95, 142), '8a857c'); v.t(92, 126, 4, 3, 'fffbe6')
    for a, b in ((100, 122), (151, 122), (100, 184), (151, 184)): v.t(a, b, 7, 3, 'efe6d0')
    for i, c in enumerate(['7a5ab0', '4aa4aa', 'f2c14e', 'c85690']):      # magazincsík
        x, y = 394 + i * 14, 18 + (i % 2) * 4; v.t(x, y, 12, 18, c); v.o(x + 2, y + 4, 8, 11, 'e8b896'); v.o(x + 1, y + 2, 10, 6, ['dcbc74', '40291f', 'b86a3a', 'f4e2a8'][i]); v.p(x + 4, y + 9, '2a2028'); v.p(x + 7, y + 9, '2a2028'); v.t(x + 5, y + 12, 3, 1, 'a85a50')
    for x, y, c in ((286, 144, 'c85690'), (328, 164, 'f2c14e'), (290, 165, '4aa4aa')): v.s_([(x, y), (x + 4, y - 1), (x + 4, y + 3), (x, y + 3)], c)
    # nappali ég az ablakban: pontosan ott, ahol a szoba képén éjszaka van az üvegben
    n = lap(480, 270); n.t(180, 50, 76, 92, 'a4c8d8'); n.t(180, 50, 76, 16, '94bcd0'); n.t(180, 94, 76, 20, 'd4e0dc'); n.s_([(180, 118), (202, 108), (222, 113), (240, 106), (256, 114), (256, 142), (180, 142)], '8aa886'); n.s_([(180, 130), (214, 124), (256, 130), (256, 142), (180, 142)], '729470'); n.s_([(196, 74), (202, 70), (210, 71), (213, 75)], 'eef2ec'); n.s_([(226, 66), (236, 62), (244, 66)], 'eef2ec'); n.t(200, 116, 7, 7, 'ece0cc'); n.s_([(198, 117), (203, 112), (209, 117)], VOR[2])
    ej = {C(c) for c in ('232c48', '3a3862', '2a2848', '20203a', 'f0b050', '1a182c', 'f4ecb0')}; sz = szoba()
    for y in range(50, 142):
        for x in range(180, 256):
            if sz.getpixel((x, y)) in ej: v.im.putpixel((x, y), n.im.getpixel((x, y)))
    return v.im

def becs():
    v = lap(960, 270); r.seed(12)
    for y, c in ((0, '1a1f3e'), (40, '22264c'), (78, '2c2e5a'), (112, '3c3870'), (146, '544a84'), (172, '6a5690')): v.t(0, y, 960, 270 - y, c)
    for y, c in ((40, '22264c'), (78, '2c2e5a'), (112, '3c3870'), (146, '544a84')):
        x = -30
        while x < 960: w = r.randint(70, 180); v.s_([(x, y), (x + w * .35, y - 6), (x + w * .8, y - 4), (x + w, y)], c); x += r.randint(60, 160)
    for _ in range(110): v.p(r.randint(0, 959), r.randint(0, 110), r.choice(['c8c4e8', 'f4ecd0', '8480b4']))
    def haz(x, w, m, c, sz, teto='2e2a50'):
        f = tuple; v.s_([(x + 6, m - 13), (x + w - 6, m - 13), (x + w + 2, m), (x - 2, m)], teto); v.s_([(x + 5, m - 15), (x + w - 5, m - 15), (x + w - 2, m - 11), (x + w // 2, m - 9), (x + 2, m - 11)], 'e4e0f0'); v.t(x, m, w, 216 - m, c[1]); v.t(x, m, 4, 216 - m, c[2]); v.t(x + w - 5, m, 5, 216 - m, c[0]); v.t(x - 3, m, w + 6, 4, 'e4e0f0'); v.t(x - 3, m + 4, w + 6, 2, c[0]); v.t(x + w - 26, m - 26, 8, 14, c[0]); v.t(x + w - 27, m - 28, 10, 3, 'e4e0f0')
        n = (w - 12) // sz
        for j, y in enumerate(range(m + 16, 200, 27)):
            for i in range(sz):
                a = x + 9 + i * n + (n - 13) // 2 - 2; be = r.random() < .62; v.t(a - 2, y - 2, 15, 21, c[2]); v.t(a, y, 11, 17, r.choice(['fcc060', 'fcd68a', 'f0a848']) if be else '22264c'); v.t(a + 5, y, 1, 17, c[1]); v.t(a, y + 6, 11, 1, c[1]); v.t(a - 3, y + 18, 17, 2, 'e4e0f0')
                if be: v.t(a, y, 2, 14, 'fff0c8'); v.t(a + 9, y, 2, 14, 'fff0c8')
    T = [('4a3452', '6e4a66', '8a627c'), ('644a4e', '84645e', 'a08078'), ('3e3a66', '544e80', '6e689a'), ('544060', '785a72', '94748c')]
    haz(0, 92, 92, T[0], 4); haz(94, 72, 72, T[1], 3); haz(172, 98, 98, T[2], 4)
    haz(502, 86, 84, T[3], 4); haz(590, 106, 102, T[2], 5); haz(698, 76, 68, T[1], 3); haz(778, 94, 94, T[0], 4); haz(872, 88, 80, T[2], 4)
    # a templom: csúcsos torony, cikcakkos tető
    TO = ('2a2650', '3a3468', '544c88'); v.s_([(352, 8), (376, 150), (328, 150)], TO[1]); v.s_([(352, 8), (358, 150), (328, 150)], TO[2]); v.s_([(352, 8), (376, 150), (364, 150)], TO[0]); v.t(351, 2, 2, 10, 'f0c860'); v.t(349, 5, 6, 2, 'f0c860')
    for y in range(40, 150, 16): w = (y - 8) * .17; v.t(int(352 - w), y, int(w * 2), 2, TO[0]); v.s_([(352 - w - 4, y + 2), (352 - w, y - 7), (352 - w + 2, y + 2)], TO[1]); v.s_([(352 + w + 4, y + 2), (352 + w, y - 7), (352 + w - 2, y + 2)], TO[0])
    v.t(330, 148, 46, 70, TO[1]); v.t(330, 148, 5, 70, TO[2]); v.t(370, 148, 6, 70, TO[0]); v.t(326, 146, 54, 4, 'e4e0f0'); v.t(346, 156, 14, 34, 'fcd68a'); v.o(346, 149, 14, 14, 'fcd68a'); v.t(352, 150, 2, 40, TO[0]); v.t(346, 168, 14, 2, TO[0]); v.o(344, 194, 18, 18, TO[0]); v.o(346, 196, 14, 14, 'f4f0e4'); v.v((353, 203), (353, 198), '1c1a22'); v.v((353, 203), (357, 204), '1c1a22')
    v.s_([(392, 106), (500, 106), (500, 156), (376, 156)], '3e6a5a')
    for j in range(5):
        for x in range(376 + max(0, 10 - j * 4), 498, 14): y = 108 + j * 10; v.v((x, y + 6), (x + 7, y), 'c88a4a', 2); v.v((x + 7, y), (x + 14, y + 6), '7a4a6a', 2)
    v.s_([(392, 104), (500, 104), (500, 108), (390, 108)], 'e4e0f0'); v.t(376, 156, 124, 60, TO[1]); v.t(374, 155, 128, 3, 'e4e0f0')
    for i in range(4): x = 389 + i * 27; v.o(x, 164, 13, 13, 'fcd68a'); v.t(x, 170, 13, 32, 'fcd68a'); v.t(x + 6, 165, 1, 37, TO[0]); v.t(x, 180, 13, 2, 'c85690'); v.t(x + 1, 171, 4, 8, 'fff0c8'); v.t(x + 8, 184, 4, 8, '7cc4c4')
    # hó
    v.t(0, 214, 960, 56, 'c4c6e4'); v.t(0, 214, 960, 2, 'e4e4f4')
    for x, y, w, h, c in ((-20, 228, 180, 14, 'a8a8d2'), (110, 222, 210, 18, 'e4e2f4'), (250, 240, 200, 16, 'e4e2f4'), (70, 252, 160, 14, 'a8a8d2'), (470, 226, 150, 15, 'a8a8d2'), (560, 246, 210, 16, 'e4e2f4'), (690, 226, 230, 14, 'e4e2f4'), (780, 250, 200, 16, 'a8a8d2'), (610, 260, 120, 8, 'a8a8d2')): v.s_([(x, y + h), (x + w * .16, y + h * .35), (x + w * .6, y), (x + w, y + h * .3), (x + w * .8, y + h * .8), (x + w * .4, y + h)], c)
    for _ in range(26): x = r.randint(0, 950); v.t(x, r.randint(232, 266), 4, 1, '9090c0')
    # bódék: ugyanott, mint a jelenet standjai
    for x, zo in ((52, 0), (176, 1), (584, 0), (704, 1), (820, 0)):
        A = (VOR[2], 'fff0c8') if not zo else ('2a6a4a', 'fff0c8'); v.t(x, 152, 98, 50, FA[1]); v.t(x + 6, 158, 86, 40, 'f0a848'); v.t(x + 6, 158, 86, 12, 'fcd68a'); v.t(x + 6, 194, 86, 4, 'c8743a')
        for i in range(8): a = x + 11 + i * 10; c = r.choice(['c23446', 'fffbe6', 'dc8a2c', '3a7a44', 'fffbe6']); v.t(a + 2, 158, 1, 5 + i % 3 * 2, FA[2]); v.o(a, 162 + i % 3 * 2, 5, 5, c); v.p(a + 1, 163 + i % 3 * 2, 'fffbe6')
        for i in range(6):
            a = x + 9 + i * 14; k = r.randint(0, 3)
            if k == 0: v.t(a, 184, 9, 11, 'fffbe6'); v.t(a + 3, 180, 3, 4, 'fffbe6'); v.t(a, 188, 9, 2, VOR[3])      # gyertya, bögre, mézeskalács, csomag
            elif k == 1: v.o(a, 182, 11, 12, '9a5a34'); v.t(a + 3, 186, 5, 1, 'fffbe6'); v.p(a + 3, 190, 'fffbe6'); v.p(a + 7, 190, 'fffbe6')
            elif k == 2: v.t(a, 185, 9, 9, VOR[3]); v.t(a + 9, 187, 2, 4, VOR[3]); v.t(a, 185, 9, 2, 'fffbe6'); v.p(a + 3, 182, 'fffbe6'); v.p(a + 5, 180, 'fffbe6')
            else: v.t(a, 184, 11, 11, 'e0a83e'); v.t(a + 4, 184, 2, 11, VOR[2]); v.t(a, 188, 11, 2, VOR[2]); v.t(a + 2, 181, 7, 3, VOR[3])
        v.t(x, 194, 98, 26, FA[2]); v.t(x - 2, 194, 102, 4, FA[4]); v.t(x - 2, 194, 102, 1, FA[5]); v.erezet(x + 2, 200, 94, 18, FA[1], 8)
        for a in range(x + 9, x + 96, 12): v.t(a, 198, 1, 22, FA[1])
        v.s_([(x - 2, 142), (x + 100, 142), (x + 106, 158), (x - 6, 158)], A[0])
        for i in range(7): a = x + 2 + i * 14; v.s_([(a, 142), (a + 7, 142), (a + 7 + (i - 3) * 1, 158), (a + (i - 3) * 1, 158)], A[1])
        for i in range(16): v.o(x - 6 + i * 7, 155, 7, 7, A[(i + 1) % 2])
        v.s_([(x - 4, 143), (x + 2, 136), (x + 30, 133), (x + 60, 136), (x + 96, 134), (x + 103, 143)], 'f4f2fc'); v.t(x - 4, 142, 107, 2, 'c4c6e4')
        for a in range(x, x + 96, 17): v.t(a, 143, 2, r.randint(3, 6), 'f4f2fc')
    return v.im

def fenyo():
    v = lap(128, 200); r.seed(2); v.t(58, 180, 12, 20, FA[1]); v.t(58, 180, 4, 20, FA[3])
    for m, al, w in ((18, 184, 62), (14, 152, 52), (10, 118, 42), (5, 84, 32), (0, 50, 22)):
        y0 = al - 46; v.s_([(64, y0), (64 + w, al - 6), (64 + w * .7, al), (64 + w * .35, al - 3), (64, al + 2), (64 - w * .35, al - 3), (64 - w * .7, al), (64 - w, al - 6)], '2a5a4a'); v.s_([(64, y0), (64 - w, al - 6), (64 - w * .7, al), (64 - w * .35, al - 3), (64 - 6, al)], '1e4a40'); v.s_([(66, y0 + 6), (64 + w * .8, al - 8), (64 + w * .4, al - 9)], '4a8a64')
        for _ in range(int(w * .7)): x = 64 + r.randint(-w + 8, w - 8); y = al - r.randint(4, 22); v.v((x, y), (x + (3 if x > 64 else -3), y + 4), '3a7458' if x > 64 else '2a5a4a') if abs(x - 64) < w * (y - y0) / 46 - 3 else None
        x = 64 - w + 1
        while x < 64 + w - 4: b = r.randint(5, 11); y = al - 7 + int(4 * (1 - abs(x - 64) / w)) ; v.o(x, y - 2, b, 5, 'e4e8f4'); v.t(x + 1, y + 2, b - 3, 1, 'a8b0d4'); x += b + r.randint(4, 9)
    return v.im
# --- egyetlen fény: az ablak (Virág, 2026-12-29, a „drapp, fénytelen szoba” után). A fal hűvös, lila félárnyék; az ablak körül egy
# lépcsővel világosabb, a padlón, a szőnyegen és az ágy szélén ott a napfolt, benne az ablakosztó árnyéka. Éles szélű síkok, raszter nélkül.
def benne(x, y, q):
    k = False
    for (x0, y0), (x1, y1) in zip(q, q[1:] + q[:1]):
        if (y0 > y) != (y1 > y) and x < (x1 - x0) * (y - y0) / (y1 - y0) + x0: k = not k
    return k
def fenyben(x, y):      # 0 mély árnyék, 1 félárnyék, 2 visszavert fény, 3 nap
    if 178 <= x < 258 and 42 <= y < 142: return 4 if 180 <= x < 256 else 3
    if 160 <= x < 272 and 36 <= y < 152: return 3
    if 384 <= x < 460 and 60 <= y < 216: return 2      # a folyosó
    if y >= 228 + (x > 330) * 0:
        u = (x - 196 - (y - 228) * 1.05) / (108 + (y - 228) * .5)
        if 0 < u < 1 and not .47 < u < .54 and not 243 <= y < 246: return 3
    if 206 <= y < 228 and 178 + (y - 206) * .8 < x < 286 + (y - 206) * 1.1: return 2
    if 150 < x < 170 and 188 < y < 222: return 3 if x > 163 else 2      # az ágy vége az ablak felé
    if 136 - (y - 194) * .4 < x < 168 and 194 < y < 229: return 2
    if 276 < x < 332 and 134 < y < 176: return 2      # az asztal ablak felőli fele
    if 276 < x < 372 and 168 <= y < 174: return 2
    return derit(x, y)
def derit(x, y):      # a fal az ablaktól távolodva halkan sötétedik
    d = math.hypot((x - 216) / 230, (y - 112) / 150); return round(max(0, min(1, 1.12 - d * 1.05)) * 14) / 14
FAL = {C(c) for c in ('b8a272', 'a08a5c', 'c8b484')}; VIRAG = {C(c) for c in ('a83a70', 'e07aa8', '7e8a4c', 'fff0b8')}
FENY = [(.40, .35, .56, 10, 6, 22), (.60, .52, .68, 12, 7, 18), (.86, .76, .76, 8, 4, 8), (1.12, 1.03, .84, 6, 2, 0), (1.06, 1.04, .96, 6, 4, 0)]
def feny(im, legf=9):
    q = im.load()
    for y in range(im.height):
        for x in range(im.width):
            c = q[x, y]
            if c[3]:
                k = min(legf, fenyben(x, y)) if not 180 <= x < 256 else fenyben(x, y)
                if c in FAL or c in VIRAG and not 162 < x < 270: k = derit(x, y)
                a, b = FENY[int(k)], FENY[min(4, int(k) + 1)]; m = [a[i] + (b[i] - a[i]) * (k - int(k)) for i in range(6)]
                q[x, y] = tuple(min(255, int(c[i] * m[i] + m[3 + i])) for i in range(3)) + (c[3],)
    return im
if __name__ == '__main__':
    o = Image.new('RGBA', (2400, 270), (0, 0, 0, 0))
    for i, f in enumerate((szoba, butor, hid, tenger, szinpad)): o.paste(feny(f()) if i < 2 else f(), (i * 480, 0))
    o.save('art/dupla/szobam.png'); feny(poszter(), 1).save('art/dupla/kamasz_poszter.png'); becs().save('art/dupla/becs_alom.png'); fenyo().save('art/dupla/becs_fenyo.png')
