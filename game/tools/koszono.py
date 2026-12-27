"""A demó záró képeslapja (Virág, 2026-12-28: „kézírásos köszi… iylen képeslapra mehet a szöveg majd”). python3 tools/koszono.py
Eleje: a körút fele, ahol a játékos járt. Hátulja: köszönet, alatta a Huntázia Parkplacc első refrénje. A betűk tollvonások; a
koszono_toll.png képpontjainak színe a sorrend (R*256+G), abból írja ki a játék (scripts/koszono.gd). B: 1 köszönet, 2 refrén, 3 cím."""
import math, random, unicodedata
from PIL import Image, ImageDraw
from huntazia import C, ir, szel
B = {      # tollvonások: alapvonal 0, kisbetű teteje -6, szár -11
 'a': (7, '5,-5 3,-6 1,-5 0,-2.5 1,0 3,0 5,-2|5,-6 5,-1 6,0'), 'b': (6.5, '.5,-11 0,-5 0,-.5 3,0 5,-2 5,-5 3,-6 0,-4'), 'c': (6, '4.5,-5 3,-6 1,-5 0,-2.5 1,0 3,0 5,-1.5'),
 'd': (7, '5,-5 3,-6 1,-5 0,-2 1,0 3,0 5,-2|5.5,-11 5,-1 6,0'), 'e': (6.5, '0,-3 3.5,-3.3 4.5,-5 3,-6 1,-5 0,-2.5 1,0 3,0 5,-1.5'), 'g': (7, '5,-5 3,-6 1,-5 0,-2.5 1,0 3,0 5,-2|5,-6 5,2 4,4 2,4 .5,3'),
 'h': (6.5, '.5,-11 0,0|0,-4 2,-6 4,-5.5 4,-1 5,0'), 'i': (3.5, '1,-6 1,-1 2,0|1,-9 1.3,-9'), 'j': (4, '2,-6 2,2 1,4 -1,3.5|2,-9 2.3,-9'), 'k': (6, '.5,-11 0,0|4.5,-6 .5,-3 4.5,0'),
 'l': (3.5, '1,-11 .5,-2 1.5,0 2.5,-.5'), 'm': (9, '0,-6 0,0|0,-4 1.5,-6 3.3,-5 3.3,0|3.3,-4 5,-6 6.7,-5 6.7,-1 7.7,0'), 'n': (6.5, '0,-6 0,0|0,-4 2,-6 4,-5.5 4,-1 5,0'),
 'o': (6.5, '2.5,-6 .5,-5 0,-2.5 1,0 3,0 4.7,-2 4.5,-5 2.5,-6'), 'p': (6.5, '0,-6 -.3,4|0,-4 2,-6 4.5,-5 4.7,-2 3,0 0,-1'), 'r': (5, '0,-6 0,0|0,-4 1.5,-6 3.7,-5.6'),
 's': (5.7, '4.2,-5 2.5,-6 .5,-5 1,-3.6 3.6,-2.6 4,-1 2.4,0 0,-.6'), 't': (4.7, '1.6,-10 1,-1 2.3,0 3.5,-.6|-.4,-6.6 3.6,-7'), 'u': (6.7, '0,-6 0,-1.5 1.5,0 3.4,-.5 4.5,-2|4.5,-6 4.5,-1 5.5,0'),
 'v': (5.8, '0,-6 2,0 4.6,-6'), 'y': (6.3, '0,-6 .4,-2.4 2,-1 4.5,-3|4.6,-6 4,2 2.5,4 .3,3'), 'z': (6, '0,-6 4.6,-6 0,0 4.8,0'),
 'F': (6.5, '.6,-11 0,0|.3,-11 6,-11.4|.3,-6 4.6,-6.3'), 'H': (8, '.4,-11 0,0|6.4,-11 6,0|.2,-5.5 6.2,-6'), 'K': (7, '.5,-11 0,0|5.8,-11 .5,-5 6.3,0'), 'P': (7, '.5,-11 0,0|.3,-11 4.5,-10.5 5.5,-8 4,-5.5 .3,-5'),
 'U': (8, '0,-11 0,-3 2,0 4.6,-.6 6,-3|6.2,-11 6,-1 7,0'), ',': (3.6, '1,-1 .4,2'), '!': (3.5, '1.4,-11 1,-3.5|.9,0 1.1,0'), '-': (5, '.4,-3.4 3.6,-3.6'), ':': (3.5, '1,-5 1.2,-5|1,0 1.2,0'), '.': (3.5, '1,0 1.2,0')}
EK = {'\u0301': '2,-8.2 4,-10.6', '\u0308': '1.2,-8.8 1.5,-8.8|3.8,-9 4.1,-9', '\u030b': '1.2,-8.2 2.6,-10.6|3.6,-8.2 5,-10.6'}
def gorbe(p):
    if len(p) < 3: q = p
    else:
        q = []; P = [p[0]] + p + [p[-1]]
        for a, b, c, d in zip(P, P[1:], P[2:], P[3:]):
            for k in range(6):
                t = k / 6; q.append(tuple(.5 * (2 * b[i] + (c[i] - a[i]) * t + (2 * a[i] - 5 * b[i] + 4 * c[i] - d[i]) * t * t + (3 * b[i] - a[i] - 3 * c[i] + d[i]) * t ** 3) for i in (0, 1)))
        q.append(p[-1])
    return q
def irat(szoveg, x, y, m=1.0, mag=5):
    """képpontok abban a sorrendben, ahogy a toll halad"""
    r = random.Random(mag + len(szoveg)); ki = []; x0 = x
    for k, c in enumerate(szoveg):
        if c == ' ': x += 4.6 * m; ki += [None] * 5; continue
        d = unicodedata.normalize('NFD', c); w, v = B[d[0]]; dy = math.sin(k * .55 + mag) * .5 - (x - x0) * .012 + r.uniform(-.25, .25); von = v.split('|')
        if len(d) > 1: von = [q for j, q in enumerate(von) if not (d[0] == 'i' and j)] + [('.4' if False else e) if d[0] not in 'U' or not e else ' '.join(f"{float(a.split(',')[0]) + .6},{float(a.split(',')[1]) - 5}" for a in e.split()) for e in EK[d[1]].split('|')]
        for q in von:
            pt = gorbe([(x + (float(a) - float(b) * .16) * m, y + dy + float(b) * m) for a, b in (z.split(',') for z in q.split())]); u = None
            for (ax, ay), (bx, by) in zip(pt, pt[1:]):
                n = max(1, int(max(abs(bx - ax), abs(by - ay)) * 2))
                for j in range(n + 1):
                    z = (round(ax + (bx - ax) * j / n), round(ay + (by - ay) * j / n))
                    if z != u: ki.append(z); u = z
            ki += [None]
        x += (w + .55 + r.uniform(-.2, .3)) * m
    return ki, x
W, H = 420, 236
def papir():
    im = Image.new('RGB', (W, H), C('ece2c8')); d = ImageDraw.Draw(im); r = random.Random(3)
    for _ in range(26):      # foltos, sokat fogott karton
        x, y = r.randrange(W), r.randrange(H); a, b = r.randrange(8, 40), r.randrange(4, 16); d.ellipse([x - a, y - b, x + a, y + b], C('e6dbbe'))
    d.rectangle([0, 0, W - 1, H - 1], outline=C('cbbd98')); d.line([(1, H - 2), (W - 2, H - 2)], C('d8cba8')); d.line([(W - 2, 1), (W - 2, H - 2)], C('d8cba8'))
    for q in ([(0, 0), (7, 0), (0, 5)], [(W - 1, H - 1), (W - 10, H - 1), (W - 1, H - 8)]): d.polygon(q, C('cbbd98')); d.line(q[1:], C('f6efdc'))
    return im
def hatul():
    im = papir(); d = ImageDraw.Draw(im); d.line([(226, 18), (226, 214)], C('b8a888'))
    for y in (130, 154, 178, 202): d.line([(244, y), (398, y)], C('b8a888'))
    # bélyeg: orgona
    x, y = 352, 16; d.rectangle([x, y, x + 48, y + 60], C('f6efdc'))
    for k in range(0, 49, 4): d.point([(x + k, y), (x + k, y + 60), (x + k + 1, y), (x + k + 1, y + 60)], C('d8cba8'))
    for k in range(0, 61, 4): d.point([(x, y + k), (x + 48, y + k), (x, y + k + 1), (x + 48, y + k + 1)], C('d8cba8'))
    d.rectangle([x + 4, y + 4, x + 44, y + 56], C('3e5e5a')); d.rectangle([x + 4, y + 4, x + 44, y + 18], C('466a64'))
    d.line([(x + 25, y + 54), (x + 24, y + 34)], C('6a4a34'), 2)
    for px, py, s in ((14, 40, -1), (34, 43, 1), (33, 32, 1)): d.polygon([(x + 24, y + py + 5), (x + px, y + py - 3), (x + px - 5 * s * -1, y + py + 3), (x + px, y + py + 7)], C('6e8e4e')); d.line([(x + 24, y + py + 5), (x + px, y + py + 1)], C('4e6e3e'))
    r = random.Random(8)
    for cx, cy, h, b in ((21, 34, 25, 7), (32, 30, 16, 5)):
        for k in range(h):
            f = b * math.sin(math.pi * min(1, (k + 2) / h * .62 + .06)) if k > 1 else 1.5
            for j in range(-round(f), round(f) + 1): im.putpixel((x + cx + j, y + cy - h + k + 4), C('8a5ea6' if j < f * .35 else '6a4486'))
        for _ in range(h): k = r.randrange(2, h); j = r.randrange(-b + 2, 3); q = x + cx + j, y + cy - h + k + 3; im.putpixel(q, C('c6a2d6')); im.putpixel((q[0] + 1, q[1]), C('c6a2d6'))
    ir(im, '27', x + 31, y + 47, 'f6efdc')
    # postabélyegző: körbefutó gyűrű, hullám a bélyegen át
    t = C('5a5666'); cx, cy = 312, 46
    for R in (28, 27, 21):
        for k in range(360):
            a = math.radians(k); q = round(cx + R * math.cos(a)), round(cy + R * math.sin(a) * .98)
            if (k * 7) % 23 > 2: im.putpixel(q, t)
    ir(im, '2027', cx - szel('2027') // 2, cy - 9, '5a5666'); ir(im, 'JAN 01', cx - szel('JAN 01') // 2, cy + 2, '5a5666')
    for n in range(5):
        for k in range(62):
            if (k + n * 3) % 17 > 1: im.putpixel((cx + 28 + k if cx + 28 + k < W - 2 else W - 3, 30 + n * 8 + round(2 * math.sin(k * .42))), t)
    return im
def elol():
    im = papir(); k = Image.open('art/utca/korut.png').convert('RGB').crop((1496, 3, 1896, 219)); im.paste(k, (10, 10)); d = ImageDraw.Draw(im); d.rectangle([9, 9, 410, 226], outline=C('cbbd98'))
    # felirat árnyékkal, kézzel festett betűkkel
    ki, _ = irat('Üdvözlet', 52, 214, 1.9, 2); k2, v = irat('Huntáziából', 188, 214, 2.2, 7)
    P = [(x + a, y + b) for q in (ki, k2) for z in q if z for x, y in [z] for a in (0, 1, 2) for b in (0, 1, 2)]
    for x, y in P:
        for a, b in ((1, 2), (2, 2), (3, 3), (-1, 0), (0, -1), (1, -1)): im.putpixel((x + a, y + b), C('3a1e2e'))
    for x, y in P: im.putpixel((x, y), C('f0b840'))
    for q in (ki, k2):
        for z in q:
            if z: im.putpixel(z, C('fbe08a'))
    return im
SOR = [('Köszi', 20, 34, 1.5, 1), ('anyunak, apunak, F-nek', 20, 54, 1.08, 1), ('és a nagyszüleimnek!', 20, 73, 1.08, 1),
       ('semmi, semmi de semmi', 20, 104, 1, 2), ('nem imprúvszol', 28, 122, 1, 2), ('amíg magyar a magyar,', 20, 140, 1, 2), ('és a balsors tépi szét,', 20, 158, 1, 2),
       ('meg arra várunk, hogy:', 20, 176, 1, 2), ('isten áldja, itt él-hal,', 20, 194, 1, 2), ('isten áldja őt', 28, 212, 1, 2), ('Huntázia', 262, 126, 1.2, 3), ('Parkplacc', 262, 150, 1.2, 3)]
def toll():
    im = Image.new('RGBA', (W, H), (0, 0, 0, 0)); n = 0; hol = []
    for k, (s, x, y, m, b) in enumerate(sorted(SOR, key=lambda q: q[4])):
        hol.append((n, s)); ki, v = irat(s, x, y, m, k + 1); assert v < (222 if x < 200 else 400), (s, v)
        for z in ki:
            n += 1
            if z:
                if im.getpixel(z)[3] == 0: im.putpixel(z, (n >> 8, n & 255, b, 255))
        n += 14
    print('toll', n, hol); return im
def ferden(im, fok=-2.6):
    """Ferdén az asztalon, 480x270-en: három egész képpontos csúsztatás, így egy képpont sem vész el és nem is kettőződik."""
    a = math.radians(fok); u, v = -math.tan(a / 2), math.sin(a); im = im.convert('RGBA'); p = im.load(); ki = Image.new('RGBA', (480, 270), (0, 0, 0, 0)); o = ki.load()
    for y in range(H):
        for x in range(W):
            if p[x, y][3]:
                X, Y = x - W // 2, y - H // 2; X += round(u * Y); Y += round(v * X); X += round(u * Y); o[X + 240, Y + 131] = p[x, y]
    return ki
if __name__ == '__main__':
    for n, k in (('hatul', hatul()), ('elol', elol()), ('toll', toll())): ferden(k).save(f'art/cim/koszono_{n}.png')
