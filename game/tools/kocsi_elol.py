"""A kocsi nézetei a közelképek képpontjával (240×135-ös rács, kétszeres képpont; Virág, 2026-12-29: „MIXEL!”), a rácson rajzolva, lapos foltokból.
Futtatás a game/ mappából: python3 tools/kocsi_elol.py -> art/auto/szelvedo.png, szelvedo_eso.png, oldalablak.png, taj.png (ez a nyugat.py képéből)"""
import math, random
from PIL import Image, ImageDraw
W, H = 240, 135
C = lambda c: tuple(int(c[i:i + 2], 16) for i in (0, 2, 4)) + (255,)
class V:
    def __init__(s): s.im = Image.new('RGBA', (W, H)); s.d = ImageDraw.Draw(s.im)
    def t(s, x, y, w, h, c): s.d.rectangle((x, y, x + w - 1, y + h - 1), fill=C(c))
    def s(s, P, c): s.d.polygon(P, fill=C(c) if c else (0, 0, 0, 0))
    def e(s, x, y, a, b, c):
        for j in range(math.floor(y - b), math.ceil(y + b) + 1):
            q = 1 - ((j + .5 - y) / b) ** 2
            if q > 0:
                k = a * math.sqrt(q); x0, x1 = round(x - k), round(x + k)
                if x1 > x0: s.t(x0, j, x1 - x0, 1, c) if c else s.d.rectangle((x0, j, x1 - 1, j), fill=(0, 0, 0, 0))
    def ment(s, n): s.im.resize((480, 270), 0).save(f'art/auto/{n}.png', optimize=True)
TETO, TETOA, TETOF, SOT = '5a4632', '3a2c26', '6e573a', '2b201f'
MU, MUA, MUF, FEM, FEMA, FEMF = '432e3b', '30202b', '5a3f4e', '6f7090', '4e4c63', '9a9cb4'
def szelvedo():
    v = V(); t, s, e = v.t, v.s, v.e; t(0, 0, W, H, TETO); t(0, 0, W, 2, '4c3a2b')
    for j in (0, 1):      # oldalt: sötét oszlop, kis ablak
        M = lambda P: [(239 - x if j else x, y) for x, y in P]
        s(M([(0, 22), (20, 16), (40, 15), (22, 94), (0, 94)]), TETOA); s(M([(36, 15), (42, 15), (26, 95), (18, 95)]), TETOF)
        s(M([(0, 25), (14, 24), (19, 27), (20, 34), (14, 77), (0, 77)]), FEMA); s(M([(0, 27), (13, 26), (17, 28), (18, 34), (12, 75), (0, 75)]), '1c2540'); s(M([(0, 58), (4, 52), (7, 60), (10, 55), (14, 63), (12, 75), (0, 75)]), '141a2c')
        s(M([(0, 78), (16, 78), (19, 95), (0, 95)]), MU)
    A = [(43, 15), (196, 15), (213, 93), (26, 93)]; k = V(); q = k.t
    q(0, 0, W, H, '151a2b')
    for x, y, w, h in ((30, 24, 70, 5), (90, 26, 90, 4), (150, 23, 60, 4), (44, 37, 50, 3), (60, 40, 70, 3), (130, 35, 70, 4), (150, 39, 50, 3)): q(x, y, w, h, '20293f')
    r = random.Random(4)
    for c, y0, lo, hi in (('252a42', 46, 6, 11), ('1a2036', 51, 7, 12)):
        for x in range(28, 214, 7):
            if 80 < x < 164: continue
            h = r.randint(lo, hi); u = x + r.randint(-1, 1)
            for i in range(h): w = 1 + i * 6 // h; q(u - w // 2, y0 + 11 - h + i, w, 1, c)
        q(26, y0 + 9, 190, 63 - y0 - 9, c)
    q(26, 62, 190, 40, '1a2032'); k.s([(82, 62), (164, 62), (216, 94), (22, 94)], '1f273d')
    for x, y, w, h in ((58, 76, 32, 5), (150, 70, 20, 4), (56, 88, 44, 4), (166, 82, 30, 5)): q(x, y, w, h, '263049')
    for i, (x, y) in enumerate(((160, 65), (166, 69), (173, 74), (180, 80), (188, 88))): k.s([(x, y), (x + 3 + i // 2, y), (x + 6 + i, y + 2 + i // 2), (x + 3 + i // 2, y + 2 + i // 2)], '7e8296')
    q(84, 49, 82, 13, '213a58')      # a határállomás
    for x in (89, 102, 115, 128, 154): k.s([(x, 51), (x + 7, 51), (x + 5, 60), (x - 2, 60)], '2b4d70'); q(x, 50, 8, 1, 'f3e6c8')
    q(83, 46, 84, 2, FEM); q(83, 48, 84, 1, FEMA)
    for x in (86, 125, 163): q(x, 49, 2, 13, FEMA)
    q(142, 51, 17, 11, '8b8ea2'); q(141, 50, 19, 2, 'a9abba'); q(144, 53, 9, 7, 'f3d3a0'); q(147, 54, 3, 3, '1a1c2a'); q(146, 55, 5, 1, '1a1c2a'); q(146, 57, 5, 1, '1a1c2a'); q(145, 58, 7, 2, '1a1c2a'); q(142, 60, 12, 1, 'a83440')
    for i in range(6): q(99 + i * 6, 58, 6, 1, 'e6ddd0' if i % 2 else 'c23a44')
    q(134, 56, 2, 7, '10131f'); q(103, 58, 11, 4, '27606e'); q(105, 56, 7, 2, '152a38'); q(103, 59, 2, 1, 'e04a4a'); q(112, 59, 2, 1, 'e04a4a'); q(106, 60, 5, 1, 'cfe0c0')
    k.s([(110, 64), (131, 64), (135, 71), (106, 71)], 'c4c6d0'); k.s([(112, 66), (129, 66), (132, 70), (109, 70)], '1a2134'); q(116, 67, 3, 4, '10131f'); q(123, 67, 3, 4, '10131f')
    q(104, 71, 34, 7, 'b2b4c2'); q(104, 71, 34, 1, 'dcdde2'); q(103, 78, 36, 3, '7a7d92'); q(108, 81, 5, 3, '0d101a'); q(130, 81, 5, 3, '0d101a')
    for x in (104, 132): q(x, 73, 6, 4, 'cf3038'); q(x + 2, 74, 2, 2, 'ffc49a')
    q(115, 73, 12, 4, 'ece6cc')
    for x in (116, 118, 120, 123, 125): q(x, 74, 1, 2, '2a2c3a')
    for x in (103, 131):
        for y, a, w in ((85, 1, 6), (87, 0, 8), (89, 2, 7), (91, 0, 9)): q(x + a, y, w, 1, '8e2734')
    m = Image.new('L', (W, H)); ImageDraw.Draw(m).polygon(A, fill=255); v.im.paste(k.im, (0, 0), m); v.d = ImageDraw.Draw(v.im)
    for a, b in ((48, 100), (140, 192)): s([(a, 15), (b, 15), (b - 2, 22), (a + 2, 22)], '776746'); t(a + 3, 22, b - a - 5, 1, 'a58f5e')
    t(75, 16, 9, 5, 'cfd6cd'); t(77, 18, 5, 1, '5a7898'); t(79, 14, 1, 3, 'c23a44'); t(113, 3, 14, 5, '3a2c26'); t(114, 4, 12, 3, 'c0ac78')
    t(119, 14, 2, 5, SOT); t(106, 18, 28, 9, SOT); t(107, 19, 26, 7, FEM); t(108, 20, 24, 5, '1f3352')      # visszapillantó
    t(112, 20, 17, 5, 'ab765c'); t(113, 21, 6, 4, 'b98468'); t(119, 22, 3, 3, 'b98468'); t(113, 21, 5, 1, '43312a'); t(123, 21, 5, 1, '43312a'); t(115, 23, 3, 1, '3a2622'); t(124, 23, 3, 1, '3a2622')
    t(120, 27, 1, 3, 'e6ddd0')
    for i, w in enumerate((1, 3, 3, 5, 3, 5, 7, 5, 7)): t(120 - w // 2, 30 + i, w, 1, '3f8a48' if i % 3 else '4c9a55')
    t(120, 39, 1, 1, '6a3a22')
    t(0, 94, W, 41, MU); t(18, 93, 204, 1, 'a07c4c'); t(18, 94, 204, 2, MUF); t(16, 103, 208, 1, MUA); t(24, 104, 192, 31, '38262f'); t(0, 118, W, 17, MUA)
    e(67, 114, 27, 25, '1c2236'); e(67, 114, 25.5, 23.5, '38262f'); t(41, 118, 53, 17, MUA); e(67, 114, 27, 25, '1c2236')      # kormány
    for y in range(90, 135):
        for x in range(42, 93):
            if ((x + .5 - 67) / 25.6) ** 2 + ((y + .5 - 114) / 23.6) ** 2 < 1: v.im.putpixel((x, y), C(MU if y < 103 else '38262f' if y < 118 else MUA))
    t(45, 97, 45, 12, '12172a')
    for x in (55, 67, 79): e(x, 103, 4.6, 4.6, 'b5602a'); e(x, 103, 3.6, 3.6, '201a20'); t(x, 101, 1, 2, 'f3e6c8'); t(x - 1, 100, 1, 1, 'f3e6c8')
    t(88, 92, 9, 4, '2c8290'); t(88, 92, 9, 1, '4fa6ae'); t(90, 90, 5, 2, 'ece6dc'); t(91, 89, 3, 1, 'ece6dc')
    for x in (92, 143):
        t(x, 99, 9, 7, '1a1c2a')
        for y in (100, 102, 104): t(x + 1, y, 7, 1, FEMA)
    t(103, 98, 34, 15, '14172a'); t(104, 99, 32, 13, '2a2d40'); t(106, 102, 28, 4, '1d4a34')
    for x in range(107, 133, 3): t(x, 103, 1, 2, '6aa85a')
    t(106, 102, 16, 1, '6aa85a'); t(107, 108, 3, 3, FEMF); t(130, 108, 3, 3, FEMF)
    for i in range(5): t(113 + i * 3, 109, 2, 2, FEM)
    s([(150, 93), (176, 93), (178, 97), (147, 97)], 'cfd6cd'); t(152, 95, 6, 1, 'c23a44'); t(158, 94, 5, 1, 'c23a44'); t(165, 95, 9, 1, '3a8a9a')
    t(159, 104, 56, 21, MUA); t(160, 105, 54, 19, MU); t(183, 106, 8, 2, FEM); s([(201, 101), (212, 101), (211, 106), (202, 106)], 'cfd6cd'); t(203, 103, 6, 1, '5a7898')
    t(107, 116, 26, 19, '14101a'); t(108, 117, 24, 18, '1f1620'); t(111, 118, 18, 4, FEMA); t(112, 119, 16, 2, '14172a'); t(114, 117, 3, 1, 'ece6cc'); t(120, 126, 1, 9, FEM); e(120.5, 125, 3.5, 3, '5a3520'); t(119, 123, 2, 1, 'a5683a')
    return v
def eso(v):
    im = v.im.copy(); p = im.load(); q = v.im.load(); r = random.Random(1988); hely = []
    jo = lambda x, y: 18 < y < 90 and 45 - (y - 15) * .2 < x < 195 + (y - 15) * .2 and not (y < 24 and (47 < x < 101 or 139 < x < 193)) and not (104 < x < 136 and y < 28) and not (114 < x < 126 and y < 41) and not (86 < x < 98 and y > 87)
    for _ in range(700):
        x, y = r.randint(24, 214), r.randint(18, 88)
        if not (jo(x - 1, y - 1) and jo(x + 2, y + 2)) or any(abs(x - a) < 5 and abs(y - b) < 4 for a, b in hely): continue
        hely.append((x, y)); n = r.choice((1, 1, 2)); 
        for i in range(n): p[x + i, y] = q[max(40, min(200, 240 - x)), max(20, min(88, 108 - y))]; p[x + i, y + 1] = C('55708c')
        if len(hely) > 95: break
    for _ in range(9):
        x, y = r.randint(50, 190), r.randint(24, 50)
        for i in range(r.randint(6, 18)):
            if jo(x, y + i): p[x, y + i] = C('41597a')
            if r.random() < .1: x += r.choice((-1, 1))
    o = V(); o.im = im; return o
def oldal():
    v = V(); t, s, e = v.t, v.s, v.e; t(0, 0, W, H, TETOA); s([(0, 0), (239, 0), (239, 5), (170, 7), (95, 10), (50, 17), (22, 26), (0, 34)], TETO); s([(239, 4), (170, 6), (95, 9), (50, 16), (22, 25), (0, 33), (0, 35), (22, 27), (50, 18), (95, 11), (170, 8), (239, 6)], TETOF)
    s([(0, 47), (8, 45), (0, 88)], FEMA); s([(0, 49), (6, 47), (0, 82)], '1c2540')
    s([(18, 98), (45, 34), (52, 23), (64, 17), (84, 15), (213, 13), (216, 16), (222, 98)], FEMA); s([(19, 97), (46, 34), (53, 24), (65, 18), (84, 16), (212, 14), (215, 17), (221, 97)], FEM)
    s([(22, 95), (48, 35), (55, 25), (66, 19), (85, 17), (212, 16), (214, 18), (219, 95)], None)
    t(11, 99, 211, 36, MU); t(11, 99, 211, 1, FEM); t(11, 100, 211, 1, MUA); t(14, 111, 206, 1, MUA); t(11, 126, 211, 9, MUA)
    s([(0, 102), (24, 102), (32, 108), (39, 134), (0, 134)], '7e4623'); s([(0, 102), (24, 102), (26, 104), (0, 104)], '9b5d34')
    for x in (8, 17, 26): t(x, 109, 1, 26, '69381d')
    t(53, 116, 15, 7, FEMA); t(53, 116, 15, 1, FEM); t(57, 119, 7, 1, '1a1c2a')
    for x, y in ((75, 117), (73, 119), (77, 119), (74, 121), (76, 121)): t(x, y, 2, 2, 'd0506a')
    t(75, 119, 2, 2, 'f3e6b8')
    t(86, 121, 58, 6, MUF); t(85, 122, 60, 4, MUF); t(87, 125, 57, 2, '4c3341')
    e(186.5, 115.5, 4.6, 4.6, FEMA); e(186.5, 115.5, 2.6, 2.6, FEM)
    for i in range(12): t(184 - i, 117 + i // 2, 2, 2, FEMF)
    e(171.5, 124.5, 3.4, 3.4, '1a1c2a')
    t(222, 0, 18, 135, TETO); t(222, 0, 1, 135, SOT); s([(227, 7), (231, 7), (235, 102), (231, 102)], FEMA); s([(228, 7), (229, 7), (233, 102), (232, 102)], FEM); t(230, 102, 7, 9, FEMA); t(230, 102, 7, 1, FEM); t(232, 107, 3, 2, 'a83440')
    return v
if __name__ == '__main__':
    v = szelvedo(); v.ment('szelvedo'); eso(v).ment('szelvedo_eso'); oldal().ment('oldalablak')
    im = Image.open('art/auto/taj.png').convert('RGB'); q = im.load(); o = Image.new('RGB', (W, H))
    for y in range(H):
        for x in range(W): n = [q[x * 2 + a, y * 2 + b] for a in (0, 1) for b in (0, 1)]; o.putpixel((x, y), max(sorted(set(n), key=sum, reverse=True), key=n.count))
    for _ in range(3):      # magányos porszem nem marad
        a = o.copy(); q = a.load()
        for y in range(1, H - 1):
            for x in range(1, W - 1):
                n = [q[x + 1, y], q[x - 1, y], q[x, y + 1], q[x, y - 1]]
                if q[x, y] not in n and sum(q[x, y]) < 330: o.putpixel((x, y), max(n, key=n.count))
    o.resize((480, 270), 0).save('art/auto/taj.png', optimize=True)
