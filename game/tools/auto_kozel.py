"""A hátsó ülés közelképei (Virág, 2026-12-29): a részletes arc és az üres arc között félúton. Két-három árnyalat, kevés vonal; a kalap, az orr, az állkapocs, a szemüveg és a haj azonosít.
Papa és nagyi arcát a meglévő képen egyszerűsíti (többször is futhat), nagyi kezét és a szendvicset maga rajzolja, öt méretben: közeledéskor a szendvics nő, nem az egész alak.
Futtatás a game/ mappából: python3 tools/auto_kozel.py -> art/auto/papa_kozel.png, nagyi_kozel.png, nagyi_kinal.png"""
import math, random, re
from PIL import Image, ImageDraw
H = lambda s, a=255: tuple(int(s[i:i + 2], 16) for i in (0, 2, 4)) + (a,)
def sima(P, zart=True, n=12):
    o = []; m = len(P)
    for i in range(m if zart else m - 1):
        a, b, c, e = [P[k % m] if zart else P[max(0, min(m - 1, k))] for k in (i - 1, i, i + 1, i + 2)]
        for q in range(n):
            t = q / n; o.append(tuple(.5 * (2 * b[k] + (c[k] - a[k]) * t + (2 * a[k] - 5 * b[k] + 4 * c[k] - e[k]) * t * t + (3 * b[k] - a[k] - 3 * c[k] + e[k]) * t ** 3) for k in (0, 1)))
    return o if zart else o + [P[-1]]
V, K, S = 'daa17c', 'c28866', '9c664c'      # bőr: világos, közép, árnyék

def papa():
    im = Image.open('art/auto/papa_kozel.png').convert('RGBA'); d = ImageDraw.Draw(im); p = im.load()
    F = lambda P, c: d.polygon(sima(P), fill=H(c))
    for y in range(114, 128):      # a sorompó és a túlsó part vonala nem fut az arcába: az orra előtt sötét az út
        for x in range(150, 216):
            if p[x, y][:3] not in (H(V)[:3], H(K)[:3], H(S)[:3]): p[x, y] = H('161c2e') if y > 125 else H('1d2a44')
    for y in range(66, 86):      # a világos lámpasor nem folytatja a szemöldökét
        for x in range(190, 214):
            if p[x, y][:3] in (H('fff6d0')[:3],) or (sum(p[x, y][:3]) > 600): p[x, y] = H('1d2a44')
    F([(224, 86), (262, 80), (296, 84), (292, 112), (288, 128), (270, 148), (244, 156), (226, 154), (224, 140), (222, 126), (219, 118), (216, 104)], K)
    F([(212, 82), (240, 74), (284, 74), (281, 86), (262, 86), (240, 88), (226, 93), (216, 92)], 'ab7354'); F([(216, 93), (226, 92), (236, 95), (228, 100), (219, 99)], 'b47b5a')      # a karima árnyéka, alatta a szeme
    d.line([(215, 94), (221, 96), (227, 95)], fill=H('5a3628'), width=1); d.line([(213, 88), (224, 87), (232, 89)], fill=H('8a8c98'), width=2)
    F([(213, 98), (219, 101), (220, 112), (214, 120), (203, 118), (198, 115), (206, 106)], V); F([(214, 113), (221, 111), (222, 118), (213, 121), (205, 120)], K)      # orr
    F([(207, 119), (216, 118), (224, 124), (224, 138), (214, 139), (206, 131), (205, 125)], K); F([(207, 119), (213, 119), (213, 130), (206, 131), (205, 125)], V); F([(206, 132), (214, 131), (216, 137), (209, 139)], 'b87860')
    d.line(sima([(205, 130), (212, 131), (219, 134)], False), fill=H('6b4030'), width=1)
    F([(212, 136), (222, 138), (226, 148), (220, 156), (211, 152), (208, 144)], V)
    # fül
    F([(290, 86), (299, 84), (306, 92), (305, 106), (298, 118), (291, 118), (288, 104)], K); F([(294, 93), (300, 92), (301, 102), (296, 110), (293, 104)], S)
    # nyak: az állkapocsnál keskenyebb, a gallérba fut
    for y in range(150, 171):
        for x in range(236, 262):
            if p[x, y][:3] in (H(S)[:3], H(K)[:3]) and x < 262 - (y - 150) * .25 and y > 157 - (x - 240) * .12: p[x, y] = p[x - 78, y]
    F([(262, 151), (278, 142), (292, 124), (300, 118), (322, 136), (320, 152), (324, 162), (300, 169), (262, 172), (257, 164)], S)
    im.save('art/auto/papa_kozel.png')

def nagyi():
    im = Image.open('art/auto/nagyi_kozel.png').convert('RGBA'); d = ImageDraw.Draw(im)
    F = lambda P, c: d.polygon(sima(P), fill=H(c)); L = lambda P, c, w=1: d.line(sima(P, False), fill=H(c), width=w)
    F([(214, 72), (228, 62), (246, 61), (264, 64), (277, 74), (281, 90), (277, 106), (267, 120), (252, 127), (238, 126), (224, 119), (213, 106), (209, 90)], V)
    F([(258, 63), (277, 74), (281, 90), (277, 106), (267, 120), (252, 127), (240, 126), (254, 116), (262, 102), (264, 84)], K)
    F([(209, 88), (203, 87), (203, 98), (208, 104), (213, 103)], K); F([(280, 88), (287, 87), (286, 98), (281, 104), (277, 103)], S)
    F([(217, 84), (228, 80), (237, 85), (235, 94), (224, 97), (216, 92)], 'cf9672'); F([(252, 85), (262, 81), (273, 86), (271, 94), (260, 97), (252, 93)], 'b87d5c')      # szemgödör
    L([(219, 91), (226, 94), (234, 91)], '7a4e3a'); L([(255, 92), (262, 94), (269, 91)], '6b4030')      # lesütött szem: a szendvicset nézi
    F([(243, 86), (246, 86), (249, 100), (249, 106), (242, 108), (239, 105), (243, 100)], 'cf9672'); L([(240, 108), (244, 110), (249, 108)], S)
    F([(236, 116), (243, 114), (252, 115), (246, 119), (240, 119)], 'bd7564'); L([(235, 115), (243, 117), (253, 114)], '8a4c42')
    F([(214, 100), (224, 101), (226, 110), (219, 112)], 'e2a98a')
    for x, y, fel in ((226, 88, 0), (262, 87, 0)):      # vékony, világos keret, átlátszó lencse
        d.ellipse((x - 14, y - 12, x + 14, y + 12), outline=H('b08a5c')); d.line([(x - 8, y - 3), (x - 4, y - 8)], fill=H('f0d8b8'))
    L([(240, 86), (244, 84), (248, 86)], 'b08a5c')
    # a haj: két nagy tömeg, kevés fény
    for P in ([(205, 45), (222, 34), (224, 38), (210, 48)],): pass
    im.save('art/auto/nagyi_kozel.png')

CW, CH, N = 500, 236, [1.0, 1.12, 1.25, 1.4, 1.56]
def kinal(k, ketkez, harapott):
    """a kéz és a szendvics k-szoros méretben, eleve ekkorára rajzolva"""
    ki = Image.new('RGBA', (CW, CH)); r = random.Random(5)
    q = lambda P: [(x * k, y * k) for x, y in P]
    def lap(): im = Image.new('RGBA', (CW, CH)); return im, ImageDraw.Draw(im)
    def F(d, P, c): d.polygon(sima(q(P)), fill=H(c))
    def L(d, P, c, w=1): d.line(sima(q(P), False), fill=H(c), width=max(1, round(w * k)))
    def E(d, x, y, a, b, c, f=0., n=11, z=.07, mag=0):      # szabálytalan szelet
        rr = random.Random(mag); P = []
        for i in range(n):
            t = i * math.tau / n; m = 1 + rr.uniform(-z, z); u, v = a * m * math.cos(t), b * m * math.sin(t); P.append((x + u * math.cos(f) - v * math.sin(f), y + u * math.sin(f) + v * math.cos(f)))
        F(d, P, c)
    d = ImageDraw.Draw(ki)
    # a másik kéz hátsó ujjai, a szendvics mögött
    # szalvéta: a kenyér alól lelóg, az ujjak között megtörik
    F(d, [(74, 74), (92, 58), (160, 60), (236, 74), (262, 92), (240, 108), (226, 132), (204, 124), (190, 146), (168, 126), (140, 142), (124, 122), (96, 126), (88, 104)], 'cfd6cd')
    F(d, [(168, 126), (190, 146), (204, 124), (226, 132), (240, 108), (250, 98), (200, 104), (176, 110)], 'aab6b0'); F(d, [(96, 126), (124, 122), (140, 142), (146, 122), (128, 108), (100, 110)], 'e6e8dd')
    L(d, [(168, 126), (172, 112)], '8c9c98'); L(d, [(204, 124), (208, 110)], '8c9c98'); L(d, [(124, 122), (126, 110)], 'aab6b0')
    # kenyér: szabálytalan, kézzel vágott karéj
    im, b = lap()
    HEJ = [(84, 62), (92, 44), (116, 34), (148, 29), (176, 34), (204, 38), (228, 50), (240, 68), (238, 88), (224, 104), (198, 108), (172, 116), (142, 108), (116, 102), (94, 88)]
    F(b, [(x, y + 9) for x, y in HEJ], '7a3e1c'); F(b, [(x, y + 5) for x, y in HEJ], '9c5a2a'); F(b, HEJ, 'b8783c')
    BEL = [(162 + (x - 162) * .93, 69 + (y - 70) * .9) for x, y in HEJ]; F(b, BEL, 'e6cc9a'); F(b, [(162 + (x - 162) * .86, 67 + (y - 70) * .8) for x, y in HEJ], 'f0e2b4')
    for i in range(9): L(b, [(104 + i * 14, 108 - abs(4 - i) * 2.2), (108 + i * 14, 110 - abs(4 - i) * 2.4)], '6a3416')
    # szalámi: egymásra csúszott, egyik széle fölpöndörödik
    for j, (x, y, a, bb, f) in enumerate([(112, 62, 19, 13, .2), (206, 62, 21, 14, .3), (138, 82, 23, 15, -.1), (182, 90, 24, 14, .15), (214, 82, 17, 12, .5), (156, 52, 20, 12, 0)]):
        E(b, x + 1, y + 2.4, a, bb, '7c2430', f, mag=j); E(b, x, y, a, bb, 'b04450', f, mag=j); E(b, x - 2, y - 1.4, a * .78, bb * .72, 'be5458', f, mag=j)
        rr = random.Random(j + 3)
        for _ in range(7):
            t, m = rr.uniform(0, 6.28), rr.uniform(.15, .75); xx, yy = (x + a * m * math.cos(t)) * k, (y + bb * m * math.sin(t)) * k; w = max(1, round(k)); b.rectangle((xx, yy, xx + w, yy + w - 1), fill=H('e0a098'))
    F(b, [(94, 58), (104, 48), (118, 50), (112, 56), (102, 62)], 'd06a66')
    # tojás: három karika, az egyik megdőlt, a másik kettő egymáson
    for j, (x, y, a, bb, f, sx, sy) in enumerate([(130, 58, 15, 11, -.25, 1, 0), (168, 70, 18, 13, .1, -2, 1), (190, 61, 15, 10, .4, 2, -1)]):
        E(b, x + 1, y + 2.6, a, bb, 'a89c88', f, z=.05, mag=j + 20); E(b, x, y, a, bb, 'f4eedc', f, z=.05, mag=j + 20); E(b, x + sx, y + sy + .6, a * .52, bb * .56, 'd88a30', f, z=.1, mag=j + 30); E(b, x + sx, y + sy, a * .46, bb * .46, 'f0b24c', f, z=.1, mag=j + 30)
    E(b, 208, 98, 13, 6.4, '4c5e2c', .2, mag=41); E(b, 207, 96.4, 12, 6, '93a05a', .2, mag=41)      # egy szelet csemegeuborka, félig lecsúszva
    if harapott:
        rag = [(150, 116, 13), (168, 108, 14), (187, 116, 12)]
        for x, y, a in rag:
            E(b, x, y - 2, a + 3.6, a + 2, 'e6cc9a', mag=int(x))
        u, m = lap()
        for x, y, a in rag: E(m, x, y + 1, a, a, 'ffffff', mag=int(x))
        F(m, [(140, 116), (196, 116), (200, 140), (136, 140)], 'ffffff')
        im.paste((0, 0, 0, 0), (0, 0), u.getchannel('A'))
    ki.alpha_composite(im); d = ImageDraw.Draw(ki)
    # bal kéz: alulról tartja, a tenyere a kenyér alatt, a hüvelykujja a szélén
    F(d, [(20, 92), (44, 88), (66, 86), (84, 92), (104, 104), (108, 116), (98, 124), (76, 122), (54, 116), (38, 116), (22, 118)], K)
    for P, c in (([(84, 106), (112, 110), (140, 113), (152, 117), (150, 123), (134, 124), (104, 122), (82, 118)], V), ([(82, 114), (110, 119), (134, 122), (142, 126), (138, 131), (120, 131), (92, 128), (76, 120)], K), ([(72, 118), (96, 125), (116, 129), (122, 133), (116, 137), (94, 134), (70, 126)], S)): F(d, P, c)
    F(d, [(46, 90), (62, 84), (80, 72), (96, 64), (105, 65), (106, 71), (96, 76), (86, 88), (84, 100), (70, 106), (50, 100)], V); F(d, [(86, 88), (84, 100), (70, 106), (56, 104), (72, 98), (80, 86), (90, 78)], K)
    F(d, [(99, 65), (105, 66), (105, 69), (100, 69)], 'e8bca0'); L(d, [(110, 116), (138, 119)], S)
    if ketkez:      # jobb kéz: oldalról igazítja, mutató- és középső ujja a karéj szélén
        F(d, [(238, 96), (252, 100), (268, 94), (274, 80), (256, 82)], S)
        F(d, [(306, 60), (290, 58), (274, 50), (258, 46), (240, 46), (228, 50), (224, 55), (230, 58), (246, 57), (252, 62), (238, 64), (230, 69), (233, 74), (246, 72), (254, 74), (246, 80), (240, 86), (244, 91), (254, 89), (264, 88), (280, 88), (292, 86), (306, 86)], K)
        F(d, [(296, 60), (276, 52), (258, 47.5), (240, 47.5), (230, 51), (228, 55), (244, 53), (260, 56), (276, 64), (292, 68)], V)
        L(d, [(252, 61), (264, 62), (274, 68)], S); L(d, [(254, 74), (264, 74), (270, 78)], S); F(d, [(225, 53), (231, 50.4), (232, 54), (227, 55.4)], 'e8bca0')
    # mandzsetta; a csukló keskenyebb a tenyérnél
    F(d, [(20, 86), (32, 84), (36, 100), (34, 120), (20, 122), (14, 104)], 'cfd6cd'); F(d, [(24, 104), (35, 104), (34, 120), (21, 122)], 'aab6b0')
    if ketkez: F(d, [(294, 55), (308, 54), (312, 72), (306, 91), (294, 89), (291, 72)], 'aab6b0'); F(d, [(300, 72), (311, 72), (306, 91), (296, 89)], '8c9c98')
    return ki
if __name__ == '__main__':
    papa(); nagyi()
    lap = Image.new('RGBA', (CW * 4, CH * len(N)))
    for j, k in enumerate(N):
        for i, (a, b) in enumerate(((1, 0), (1, 1), (0, 0), (0, 1))): lap.paste(kinal(k, a, b), (i * CW, j * CH))
    q = lap.quantize(64, method=Image.Quantize.FASTOCTREE, dither=0); lap.save('art/auto/nagyi_kinal.png', optimize=True)
