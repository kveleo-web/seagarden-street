"""A határőr szarvas alakja közelről, az oldalablakhoz: art/auto/szorny_kozel.png, 8×9 kocka, 400×191 (0-15 séta, 16-55 emberré válik, 56-71 őrként sétál).
Futtatás a game/ mappából: node tools/figurak.js /tmp/f.json && python3 tools/szorny_kozel.py /tmp/f.json"""
import json, sys
from PIL import Image, ImageDraw
W, H = 400, 191
# az őr feje oldalról: a szemközti arckép (hatar_or_kozel) színeivel; (0, 0) az ellenző hegye és a sapka teteje
FEJ = [
    ('9a644c', [(-49, 36), (-34, 48), (-25, 57), (-20, 68), (-49, 68)]),
    ('5e4038', [(-40, 48), (-28, 58), (-21, 61), (-20, 68), (-34, 64)]),
    ('daa07c', [(-50, 17), (-19, 16), (-16, 27), (-18, 32), (-15, 37), (-11, 42), (-13, 45), (-17, 46), (-15, 49), (-17, 52), (-15, 56), (-19, 61), (-28, 61), (-39, 54), (-44, 44)]),
    ('c08666', [(-50, 24), (-36, 26), (-33, 40), (-28, 50), (-26, 61), (-30, 61), (-39, 54), (-46, 44)]),
    ('e8b896', [(-19, 28), (-18, 34), (-14, 40), (-13, 43), (-16, 43), (-20, 36), (-21, 30)]),
    ('3a3a3c', [(-56, 18), (-43, 18), (-42, 28), (-45, 38), (-49, 45), (-54, 38)]),
    ('c08666', [(-44, 31), (-38, 30), (-37, 36), (-40, 42), (-44, 40)]), ('9a644c', [(-42, 33), (-39, 33), (-40, 39), (-42, 37)]),
    ('3a3a3c', [(-28, 29), (-20, 28), (-19, 30), (-28, 31)]), ('b2bcb3', [(-25, 33), (-20, 33), (-20, 35), (-25, 35)]), ('2e4452', [(-22, 32), (-20, 32), (-20, 35), (-22, 35)]),
    ('3a3a3c', [(-28, 50), (-20, 45), (-13, 46), (-14, 49), (-22, 49)]), ('5e4038', [(-21, 51), (-16, 51), (-16, 51), (-21, 51)]),
    ('2a2a2c', [(-58, 14), (-64, 7), (-57, 0), (-38, -4), (-19, 0), (-13, 6), (-17, 14)]),
    ('3a3a3c', [(-40, -1), (-24, 0), (-17, 5), (-21, 9), (-30, 4)]),
    ('16121a', [(-57, 13), (-37, 15), (-16, 12), (-16, 20), (-36, 22), (-56, 21)]), ('16121a', [(-30, 20), (-15, 18), (-3, 25), (-6, 28), (-20, 25)]),
    ('a87820', [(-20, 6), (-15, 6), (-15, 13), (-18, 14), (-20, 11)]),
]
# Emberként ugyanakkora, mint a szemközti arckép (Virág, 2026-12-27: „szemből és oldalról tök más arányú”): 1.3-szoros, a sapka teteje helyben marad.
NAGY, KOZEP = 1.3, (111, 48)
SOT = {'daa07c': '10131f', 'c08666': '0b0c15', '9a644c': '0b0c15', 'e8b896': '2c3653', '3a3a3c': '0d0f19', '3a3a3c': '0d0f19', '2a2a2c': '0d0f19', '16121a': '07080f', 'a87820': '2c3653'}
rgba = lambda c: tuple(int(c[j:j + 2], 16) for j in (0, 2, 4)) + (255,)

def sima(Q):
    o, n = [], len(Q)
    for i in range(n):
        a, b, c, d = (Q[(i + j) % n] for j in (-1, 0, 1, 2))
        for j in range(5):
            t = j / 5; o.append(tuple(.5 * (2 * b[m] + (c[m] - a[m]) * t + (2 * a[m] - 5 * b[m] + 4 * c[m] - d[m]) * t * t + (3 * b[m] - a[m] - 3 * c[m] + d[m]) * t ** 3) for m in (0, 1)))
    return o

def nagyit(q, m):
    P = {tuple(map(int, p.split(','))): c for p, c in q.items()}; r = {}
    for y in range(H):
        for x in range(W):
            c = P.get((int((x - KOZEP[0]) / m + KOZEP[0] + .5), int((y - KOZEP[1]) / m + KOZEP[1] + .5)))
            if c: r[f'{x},{y}'] = c
    return r

def fej(q, sotet=False):
    """a fej fölötte marad a gallérnak: a ruha a nyak elé kerül"""
    P = {tuple(map(int, p.split(','))): c for p, c in q.items()}; te = min(y for _, y in P)
    he = max(x for x, y in P if y < te + 26 * NAGY); al = Image.new('RGBA', (W, H)); d = ImageDraw.Draw(al)
    for c, Q in FEJ: d.polygon([(he + x * NAGY, te + (4 + y) * NAGY) for x, y in (sima(Q) if len(Q) > 4 else Q)], fill=rgba(SOT.get(c, '07080f') if sotet else c))
    r = {}
    for (x, y), c in P.items():
        if y >= te + 56 * NAGY and int(c[:2], 16) < 0x78: r[x, y] = c      # a gallértól lefelé a ruha marad
    a = al.load()
    for y in range(H):
        for x in range(W):
            if a[x, y][3] and (x, y) not in r: r[x, y] = '%02x%02x%02x' % a[x, y][:3]
    return {f'{x},{y}': c for (x, y), c in r.items()}

k = json.load(open(sys.argv[1]))['or_arny_oriasi']
t = [tuple(map(int, p.split(','))) for p in nagyit(k[56], NAGY)]; CEL = (max(x for x, y in t if y < min(b for _, b in t) + 34), min(b for _, b in t))
ki = Image.new('RGBA', (W * 8, H * 9)); px = ki.load()
for i, q in enumerate(k):
    e = min(1, max(0, (i - 26) / 28)); e = e * e * (3 - 2 * e)
    if e: q = nagyit(q, 1 + (NAGY - 1) * e)
    if 40 <= i < 56:      # odaigazodik, ahol emberként állni fog, hogy a megvilágításkor semmi ne ugorjon
        t = [tuple(map(int, p.split(','))) for p in q]; te = min(y for _, y in t); he = max(x for x, y in t if y < te + 34)
        f = min(1, (i - 39) / 14); dx, dy = round((CEL[0] - he) * f), round((CEL[1] - te) * f)
        q = {f'{x + dx},{y + dy}': c for (x, y), c in zip(t, q.values()) if 0 < y + dy < H}
        if dy < 0:
            for (x, y), c in zip(t, list(q.values())):
                if y == H - 1:
                    for g in range(H + dy, H): q[f'{x + dx},{g}'] = c
    if i >= 54: q = fej(q, i < 56)
    for p, c in q.items():
        x, y = map(int, p.split(',')); px[i % 8 * W + x, i // 8 * H + y] = tuple(int(c[j:j + 2], 16) for j in (0, 2, 4)) + (255,)
    xs = [int(p.split(',')[0]) for p in q]; assert min(xs) > 0 and max(xs) < W - 1, (i, min(xs), max(xs))
ki.save('art/auto/szorny_kozel.png')
