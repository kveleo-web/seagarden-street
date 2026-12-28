"""A ház közeli nézetének kinti része és apró figurái, kétszeres méretben (lásd haz_nagy.py). Kimenet: art/dupla/.
Az eget és az udvart újra megrajzolja; az apró állatok, babák, holmik sima élű átrajzolást kapnak (epx: a ferde élek egypixelesek lesznek), utána kézi részletek.
Futtatás a game/ mappából: python3 tools/haz_nagy_kint.py"""
import random
from PIL import Image, ImageDraw
def C(h): return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4)) + (255,)
r = random.Random(7)

def epx(im):      # kétszeres, a sarkokat a szomszédok döntik el; új szín nem keletkezik
    im = im.convert('RGBA'); w, h = im.size; p = im.load(); o = Image.new('RGBA', (w * 2, h * 2)); q = o.load()
    g = lambda x, y: (p[x, y] if p[x, y][3] else (0, 0, 0, 0)) if 0 <= x < w and 0 <= y < h else (0, 0, 0, 0)
    for y in range(h):
        for x in range(w):
            e, a, b, c, d = g(x, y), g(x, y - 1), g(x + 1, y), g(x - 1, y), g(x, y + 1); k = a != d and c != b
            q[x * 2, y * 2] = c if k and c == a else e; q[x * 2 + 1, y * 2] = b if k and a == b else e
            q[x * 2, y * 2 + 1] = c if k and c == d else e; q[x * 2 + 1, y * 2 + 1] = b if k and d == b else e
    return o

def felho(d, pts, a, b, c):
    d.polygon(pts, fill=C(a)); xs = [p[0] for p in pts]; ys = [p[1] for p in pts]; x0, x1, y0, y1 = min(xs), max(xs), min(ys), max(ys)
    d.polygon([(x + (x1 - x) * .22, y0 + (y - y0) * .55 + 1) for x, y in pts], fill=C(b))
    if c: d.polygon([(x0 + (x - x0) * .5 + (x1 - x0) * .3, y0 + (y - y0) * .28 + 1) for x, y in pts], fill=C(c))

def eg(ej):
    im = Image.new('RGBA', (960, 540)); d = ImageDraw.Draw(im); T = lambda x, y, w, h, c: d.rectangle([x, y, x + w - 1, y + h - 1], fill=C(c))
    S = [(0, '1c2234'), (96, '202a40'), (170, '26324a'), (236, '2c3a54'), (292, '383c60'), (330, '443c64')] if ej else [(0, '8698b4'), (96, '90a2be'), (170, '9aacc8'), (250, 'a8bcd0'), (306, 'b8ccd4'), (350, 'c8dad4')]
    for y, c in S: T(0, y, 960, 540 - y, c)
    for (y, c), (_, e) in zip(S[1:], S):      # a sávok széle hosszú, lapos hullám, nem raszter
        x = 0
        while x < 960: w = r.randint(40, 150); m = r.randint(2, 7); d.polygon([(x, y), (x + w * .3, y - m), (x + w * .75, y - m + 1), (x + w, y)], fill=C(c)); x += r.randint(50, 170)
    if ej:
        for _ in range(80): x, y = r.randint(0, 959), r.randint(0, 300); T(x, y, 1, 1, r.choice(['f4ecb0', '7c88a8', '7c88a8', 'c8cce0']))
        for x, y in ((122, 70), (590, 62), (268, 218), (836, 40)): T(x - 1, y, 3, 1, 'f4ecb0'); T(x, y - 1, 1, 3, 'f4ecb0')
        d.ellipse([866, 82, 906, 122], fill=C('f4ecb0')); d.ellipse([878, 78, 914, 112], fill=C('26324a')); d.ellipse([872, 98, 877, 103], fill=C('dcd08c')); d.ellipse([882, 113, 886, 117], fill=C('dcd08c'))
    F = ('33284e', '40345e', '4c406c') if ej else ('d8d0c4', 'e8e2d6', 'f4f0e4')
    for pts in ([(0, 62), (40, 44), (104, 44), (150, 54), (178, 68), (250, 70), (302, 73), (246, 88), (120, 94), (40, 88), (0, 90)], [(660, 42), (704, 20), (780, 24), (850, 12), (940, 14), (960, 22), (960, 68), (900, 66), (804, 78), (710, 62)], [(0, 186), (58, 180), (118, 198), (50, 212), (0, 212)], [(872, 184), (930, 178), (960, 178), (960, 206), (900, 202)]): felho(d, pts, *F)
    # dombok, házak, fák, kerítés
    K = {'domb': '26304a', 'domb2': '2e3a56', 'fal': '35334e', 'falv': '3f3c5a', 'teto': '25223a', 'ab': 'fcb850', 'abs': '22243a', 'torzs': '1a1420', 'lomb': ['1c3a34', '24483c', '2e5844'], 'fu': ['1c3632', '22403a', '2a4c40'], 'ker': ['2a2c48', '3a3c5c'], 'ol': ['2c1a1c', '3e2420', '14101a']} if ej else \
        {'domb': '7a8c5c', 'domb2': '8ea06c', 'fal': 'd4ccc0', 'falv': 'e8e2d6', 'teto': '9c2438', 'ab': '4c5478', 'abs': '4c5478', 'torzs': '4a2c1c', 'lomb': ['2e6a3c', '3e8248', '5a9c58'], 'fu': ['38743e', '418448', '58a054'], 'ker': ['b8b0a4', 'e4ded0'], 'ol': ['7a4a2c', '9a6038', '1c1410']}
    for s in (0, 1):
        X = lambda x: x if not s else 959 - x
        d.polygon([(X(0), 352), (X(36), 340), (X(80), 334), (X(116), 352), (X(170), 376), (X(210), 430), (X(0), 430)], fill=C(K['domb'])); d.polygon([(X(0), 366), (X(60), 352), (X(100), 374), (X(140), 430), (X(0), 430)], fill=C(K['domb2']))
        a, b = sorted((X(8), X(68))); teto = K['teto'] if s == 0 or ej else '9a4430'; fal = K['fal'] if s == 0 or ej else 'd4bc88'; falv = K['falv'] if s == 0 or ej else 'e4d0a0'
        T(a, 376, b - a + 1, 54, fal); T(a, 376, 14, 54, falv); T(a, 377, b - a + 1, 3, K['abs'] if ej else 'a8a298'); d.polygon([(a - 9, 378), ((a + b) // 2, 350), (b + 9, 378)], fill=C(teto))
        d.line([(a - 9, 378), ((a + b) // 2, 350), (b + 9, 378)], fill=C('4a4668' if ej else 'c85a5a')); T(a + 44, 352, 6, 14, teto)
        for k in range(3): d.line([(a + 2 + k * 9, 372 - k * 3), (b - 2 - k * 9, 372 - k * 3)], fill=C('1e1c32' if ej else '7e1c2e' if s == 0 else '7a3424'))
        for i, x in enumerate((a + 9, a + 36)):
            meleg = i == (1 if s == 0 else 0); T(x - 1, 391, 15, 15, falv); T(x, 392, 13, 13, K['ab'] if meleg else K['abs']); T(x + 6, 392, 1, 13, falv); T(x, 397, 13, 1, falv)
            if meleg and ej: T(x + 1, 398, 4, 7, 'dc9034')
        t = X(89); T(t - 2, 366, 5, 76, K['torzs']); d.line([(t, 392), (t - 14, 372)], fill=C(K['torzs']), width=2); d.line([(t, 382), (t + 13, 364)], fill=C(K['torzs']), width=2)
        for q, (x, y, w) in enumerate([(-28, 356, 26), (6, 350, 30), (-10, 338, 32), (-22, 346, 28), (14, 342, 22), (-14, 360, 24), (-4, 328, 24)]):      # lombcsomók: sötét hát, világos tető
            d.ellipse([t + x - w // 4, y, t + x + w * 3 // 4, y + w // 2 + 3], fill=C(K['lomb'][0])); d.ellipse([t + x - w // 4 + 2, y, t + x + w * 3 // 4 - 5, y + w // 3], fill=C(K['lomb'][1]))
            for _ in range(5): a_, b_ = t + x + r.randint(-w // 5, w // 2), y + r.randint(1, w // 4); T(a_, b_, 4, 1, K['lomb'][2])
    T(0, 428, 960, 112, K['fu'][0]); T(0, 428, 960, 2, K['fu'][1])
    for _ in range(330): x, y = r.randint(0, 955), r.randint(434, 536); c = r.choice(K['fu'][1:]); d.line([(x, y), (x - 1, y - 3)], fill=C(c)); d.line([(x + 2, y), (x + 3, y - 4)], fill=C(c)) if r.random() < .6 else None
    for _ in range(26): x, y = r.randint(0, 940), r.randint(446, 536); d.ellipse([x, y, x + r.randint(26, 60), y + 4], fill=C(K['fu'][1]))
    if not ej:
        for _ in range(30): x, y = r.randint(0, 955), r.randint(448, 534); T(x, y, 2, 2, r.choice(['f4f0e4', 'f0c0d4', 'fcd060']))
    for s in (0, 1):
        x0 = 0 if s == 0 else 860; T(x0, 450, 104 if s == 0 else 100, 3, K['ker'][0]); T(x0, 468, 104 if s == 0 else 100, 3, K['ker'][0])
        for i in range(13):
            x = x0 + i * 8; m = r.choice((0, 0, 1, -1)); d.polygon([(x, 480), (x, 446 + m), (x + 2, 443 + m), (x + 4, 446 + m), (x + 4, 480)], fill=C(K['ker'][1])); d.line([(x + 4, 447 + m), (x + 4, 480)], fill=C(K['ker'][0]))
    # kutyaól
    o0, o1, o2 = K['ol']; T(14, 490, 44, 34, o1)
    for y in (497, 505, 513): T(14, y, 44, 1, o0)
    T(55, 490, 3, 34, o0); d.pieslice([25, 498, 48, 524], 180, 360, fill=C(o2)); T(25, 511, 24, 13, o2); d.polygon([(8, 492), (36, 472), (64, 492)], fill=C('3c1c26' if ej else '9c2438')); d.line([(8, 492), (36, 472), (64, 492)], fill=C('58303a' if ej else 'dc5660')); T(31, 485, 11, 4, 'a8a298' if not ej else '55525e'); T(66, 519, 13, 4, '6e6a74'); T(67, 518, 11, 2, '9ab4c4' if not ej else '3a4a60')
    return im
o = Image.new('RGBA', (1920, 540)); o.paste(eg(True), (0, 0)); r.seed(7); o.paste(eg(False), (960, 0)); o.save('art/dupla/haz_eg.png')
for n in ('haz_allatok', 'haz_krampusz', 'haz_babak', 'haz_kacat', 'haz_romlas', 'papa_kicsi', 'anyu_lev1_ul', 'anyu_lev2_ul'): epx(Image.open(f'art/haz/{n}.png')).save(f'art/dupla/{n}.png')
t = Image.open('art/haz/haz_teve.png'); o = Image.new('RGBA', (t.width * 2, t.height * 2))      # tévélap: kockánként, hogy a szomszéd kocka ne szivárogjon át
for i in range(t.width // 44): o.paste(epx(t.crop((i * 44, 0, i * 44 + 44, 33))), (i * 88, 0))
o.save('art/dupla/haz_teve.png')

# a távoli nézet udvara ugyanennek a kicsinyítése (négy képpontból a leggyakoribb), így a két nézet egyezik, és raszter sincs
from collections import Counter
b = Image.open('art/dupla/haz_eg.png').convert('RGBA'); p = b.load(); k = Image.new('RGBA', (b.width // 2, b.height // 2)); q = k.load()
for y in range(k.height):
    for x in range(k.width): q[x, y] = Counter(p[x * 2 + i, y * 2 + j] for i in (0, 1) for j in (0, 1)).most_common(1)[0][0]
k.save('art/haz/haz_eg.png')
