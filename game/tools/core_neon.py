"""A főcím alatti folyóírásos cső: „Core Memories” (Virág, 2026-12-29: ne dineres, hanem mint a régi budapesti neonok; a „csemege” felirat zöldje). Egy vékony üvegcső, kézírás, halvány, hidegzöld fény.
-> art/cim/core.png: 0. sor kialudt cső és tartók, 1. sor égő, 2. sor fényudvar. Futtatás a game/ mappából: python3 tools/core_neon.py"""
import math
from PIL import Image
L = {'C': (13, [(10, 14), (8, 18), (3, 15), (0, 8), (2, 1), (6, 0), (10, 2), (13, 5)]),
 'o': (9, [(6, 8.6), (3, 8.6), (.6, 4.5), (2.5, .2), (6, .8), (7.2, 5), (5.5, 8.8), (7, 7.6), (9, 8)]),
 'r': (9, [(0, 8), (1.5, 10), (2.5, 8.6), (5.5, 8.2), (5, 3), (5.5, .2), (7.5, .4), (9, 3)]),
 'e': (9, [(0, 3), (4, 4.6), (6, 7.4), (4, 9), (1.4, 6), (1.4, 2), (4, 0), (7, 1.4), (9, 3.4)]),
 'M': (23, [(-2, 1.5), (0, 0), (2, 3), (4.5, 15), (6, 18), (7.4, 14), (8, 3), (9, 3), (14, 16), (16, 18), (16.6, 13), (16.6, 4), (18, .2), (20.5, .8), (23, 3.4)]),
 'm': (17, [(0, 3.4), (1.6, 8), (2.8, 9), (3.4, 7), (3.2, 0), (4.4, 5), (7, 9), (8.4, 7.4), (8.2, 0), (9.4, 5), (12, 9), (13.4, 7), (13.2, 1.6), (14.4, 0), (17, 3)]),
 'i': (7, [(0, 3), (2.6, 9), (2.8, 2.4), (4, 0), (7, 3)]),
 's': (8, [(0, 3), (3.6, 9.4), (4.4, 6.4), (6, 2.8), (4, 0), (.8, 1)])}
K = 1.22      # nagyítás a rajzoláskor, nem utólag
def sima(p, n=14):      # Catmull–Rom: egyetlen hajlított cső
    q = [p[0]] + p + [p[-1]]; o = []
    for a, b, c, d in zip(q, q[1:], q[2:], q[3:]):
        for k in range(n):
            t = k / n; o.append(tuple(.5 * (2 * b[i] + (c[i] - a[i]) * t + (2 * a[i] - 5 * b[i] + 4 * c[i] - d[i]) * t * t + (3 * b[i] - a[i] - 3 * c[i] + d[i]) * t ** 3) for i in (0, 1)))
    return o + [p[-1]]
P, B = 14, 36
x = P; vonalak = []
for szo in ('Core', 'Memories'):
    ut = []
    for c in szo:
        w, p = L[c]; ut += [(x + a * K, b * K) for a, b in p]; x += w * K
        if c == 'i': vonalak.append([(x - w * K + 4, 15.4), (x - w * K + 5, 16.4)])
    vonalak.append(ut); x += 7
def kep(v):
    px = []
    for a, b in sima(v):
        q = (math.floor(a + .24 * b + .5), math.floor(B - b + .5))
        if not px or px[-1] != q: px.append(q)
    i = 1
    while i < len(px) - 1:      # nincs lépcsősarok: mindenütt egy képpont vastag
        a, b = px[i - 1], px[i + 1]
        if abs(a[0] - b[0]) == 1 and abs(a[1] - b[1]) == 1 and (px[i][0] in (a[0], b[0])): px.pop(i)
        else: i += 1
    return px
cso = {q for v in vonalak for q in kep(v)}
W, H = int(x) + 14, 48; im = Image.new('RGBA', (W, H * 3)); o = im.load(); h = lambda s: tuple(int(s[i:i + 2], 16) for i in (0, 2, 4))
# a betűk bádogteste: vastagabb a csőnél, és jobbra-lefelé látszik az oldala (Virág műhelyfotója)
test = {(a + i, b + j) for a, b in cso for i in (-1, 0, 1) for j in (-1, 0, 1)}
for n in (3, 2, 1):
    for a, b in test: o[a + n // 2, b + n] = h('14131d') + (255,)
for a, b in test: o[a, b] = h('2c3a40') + (255,)
for a, b in test:
    if (a, b - 1) not in test: o[a, b] = h('46585c') + (255,)
BAY = [[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]
for (a, b) in cso:
    o[a, b] = h('6c8280') + (255,); o[a, b + H] = h('d8ffe6') + (255,)
for j in range(H):
    for i in range(W):
        g = max(0, 1 - min(math.hypot(i - a, j - b) for a, b in cso) / 10) ** 1.6
        if g * 16 > BAY[j % 4][i % 4] + .8: o[i, j + 2 * H] = h('3fc98e') + (int(30 + 90 * g),)
im.save('art/cim/core.png'); print(W, H)
