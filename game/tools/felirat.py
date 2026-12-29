"""A címkép neoncégére és az időfeliratok (HÉTFŐ, 1988…) saját, egy vonalból hajlított betűkkel -> art/cim/. Futtatás a game/ mappából: python3 tools/felirat.py"""
import math
from PIL import Image
def iv(cx, cy, rx, ry, a, b, n=16): return [(cx + rx * math.cos(math.radians(a + (b - a) * i / n)), cy + ry * math.sin(math.radians(a + (b - a) * i / n))) for i in range(n + 1)]
# 10 széles, 24 magas rács; alacsony derék, nagy fej, mint a hetvenes évek cégtábláin
D = 15
B = {
 'S': (10, [[*iv(5, 5.5, 5, 5.5, -20, -180), *iv(5, 5.5, 5, 6, 180, 110), *iv(5, 17.5, 5, 6.5, -70, 160)]]),
 'E': (9, [[(9, 0), (3, 0), *iv(3, 3, 3, 3, -90, -180), *iv(3, 21, 3, 3, 180, 90), (9, 24)], [(0, D), (7, D)]]),
 'A': (11, [[(0, 24), (0, 8), *iv(5.5, 6, 5.5, 6, 180, 360), (11, 24)], [(0, D + 1), (11, D + 1)]]),
 'G': (11, [[*iv(5.5, 6, 5.5, 6, -15, -180), *iv(5.5, 18, 5.5, 6, 180, 0), (11, D), (6.5, D)]]),
 'R': (10, [[(0, 24), (0, 0), (5, 0), *iv(5, 7.5, 5, 7.5, -90, 90), (0, D)], [(5, D), (10, 24)]]),
 'D': (11, [[(0, 0), (4, 0), *iv(4, 7, 7, 7, -90, 0), *iv(4, 17, 7, 7, 0, 90), (0, 24), (0, 0)]]),
 'N': (11, [[(0, 24), (0, 0), (11, 24), (11, 0)]]),
 'H': (10, [[(0, 0), (0, 24)], [(10, 0), (10, 24)], [(0, D), (10, D)]]),
 'T': (10, [[(0, 0), (10, 0)], [(5, 0), (5, 24)]]),
 'F': (9, [[(9, 0), (3, 0), *iv(3, 3, 3, 3, -90, -180), (0, 24)], [(0, D), (7, D)]]),
 'O': (11, [[*iv(5.5, 6, 5.5, 6, 180, 360), *iv(5.5, 18, 5.5, 6, 0, 180), (0, 6)]]),
 'M': (13, [[(0, 24), (0, 0), (6.5, D), (13, 0), (13, 24)]]),
 'Y': (10, [[(0, 0), (5, D - 3), (10, 0)], [(5, D - 3), (5, 24)]]),
 'P': (10, [[(0, 24), (0, 0), (5, 0), *iv(5, 7.5, 5, 7.5, -90, 90), (0, D)]]),
 'K': (10, [[(0, 0), (0, 24)], [(10, 0), (0, D), (3, D - 3), (10, 24)]]),
 'U': (11, [[(0, 0), (0, 18), *iv(5.5, 18, 5.5, 6, 180, 0), (11, 0)]]),
 'B': (10, [[(0, 0), (4.5, 0), *iv(4.5, 7.5, 4.5, 7.5, -90, 90), (0, D)], [(4.5, D), *iv(5, 19.5, 5, 4.5, -90, 90), (0, 24), (0, 0)]]),
 'L': (9, [[(0, 0), (0, 21), *iv(3, 21, 3, 3, 180, 90), (9, 24)]]),
 'I': (0, [[(0, 0), (0, 24)]]),
 # kisbetűk az első hétfőhöz: gépies, egyforma szárak (Virág, 2026-12-29: „így nerdybb”)
 'e': (8, [[(0, 16), (8, 16), (8, 13), *iv(4, 13, 4, 4, 0, -180), *iv(4, 20, 4, 4, 180, 90), (7, 24)]]),
 'g': (8, [[(8, 9), (8, 27), *iv(4, 27, 4, 4, 0, 90), (1, 31)], [(8, 9), (4, 9), *iv(4, 13, 4, 4, -90, -180), *iv(4, 20, 4, 4, 180, 90), (8, 24)]]),
 'y': (8, [[(0, 9), (0, 20), *iv(4, 20, 4, 4, 180, 90), (8, 24)], [(8, 9), (8, 27), *iv(4, 27, 4, 4, 0, 90), (1, 31)]]),
 'h': (8, [[(0, 0), (0, 24)], [(0, 9), (4, 9), *iv(4, 13, 4, 4, -90, 0), (8, 24)]]),
 'n': (8, [[(0, 9), (0, 24)], [(0, 9), (4, 9), *iv(4, 13, 4, 4, -90, 0), (8, 24)]]),
 'r': (6, [[(0, 9), (0, 24)], [(0, 12), *iv(4, 13, 4, 4, -170, -60)]]),
 'm': (13, [[(0, 9), (0, 24)], [(0, 9), (3, 9), *iv(3, 12.5, 3.5, 3.5, -90, 0), (6.5, 24)], [(6.5, 12), *iv(10, 12.5, 3.5, 3.5, -180, 0), (13, 24)]]),
 't': (6, [[(2, 3), (2, 21), *iv(5, 21, 3, 3, 180, 90), (6, 24)], [(0, 9), (6, 9)]]),
 'f': (6, [[(6, 0), (5, 0), *iv(5, 3, 3, 3, -90, -180), (2, 24)], [(0, 9), (6, 9)]]),
 'o': (8, [[*iv(4, 13, 4, 4, 180, 360), *iv(4, 20, 4, 4, 0, 180), (0, 13)]]),
 'a': (8, [[(1, 9), (4, 9), *iv(4, 13, 4, 4, -90, 0), (8, 24)], [(8, 15), (4, 15), *iv(4, 19.5, 4, 4.5, -90, -270), (8, 24)]]),
 'd': (8, [[(8, 0), (8, 24), (4, 24), *iv(4, 20, 4, 4, 90, 180), *iv(4, 13, 4, 4, 180, 270), (8, 9)]]),
 '.': (0, [[(0, 23), (0, 24)]]),
 '>': (6, [[(0, 11), (6, 17), (0, 23)]]), '<': (6, [[(6, 11), (0, 17), (6, 23)]]),
 'X': (10, [[(0, 0), (10, 24)], [(10, 0), (0, 24)]]),
 '1': (4, [[(0, 5), (4, 0), (4, 24)]]),
 '9': (10, [[*iv(5, 7.5, 5, 7.5, 0, -360, 24), (10, 18), *iv(5, 18, 5, 6, 0, 130)]]),
 '8': (10, [iv(5, 6, 4.4, 6, 90, 450, 24), iv(5, 18, 5, 6, -90, 270, 24)]),
}
EK = {'é': ('e', [[(3, 5), (6, 1)]]), 'ő': ('o', [[(1, 5), (3, 1)], [(5, 5), (7, 1)]]), 'É': ('E', [[(4, -4), (7, -8)]]), 'Á': ('A', [[(5, -4), (8, -8)]]), 'Ő': ('O', [[(2.5, -4), (5, -8)], [(7, -4), (9.5, -8)]])}
def betu(c): return (B[EK[c][0]][0], B[EK[c][0]][1] + EK[c][1]) if c in EK else B[c]
E2 = [(0, 0), (1, 0), (0, 1), (1, 1)]; E4 = [(a, b) for a in range(-1, 3) for b in range(-1, 3) if not (a in (-1, 2) and b in (-1, 2))]
def vonal(px, a, b, ecset):      # szögletes ecset egész képpontokon: minden szár egyforma vastag
    n = int(max(abs(b[0] - a[0]), abs(b[1] - a[1])) * 3) + 1
    for i in range(n + 1):
        x, y = math.floor(a[0] + (b[0] - a[0]) * i / n + .5), math.floor(a[1] + (b[1] - a[1]) * i / n + .5)
        for dx, dy in ecset: px.add((x + dx, y + dy))
def rajz(s, m, r, koz, x0=0, y0=0, szo=8):
    """betűnként egy képpont-halmaz"""
    o, x = [], x0
    for c in s:
        if c == ' ': x += szo * m; continue
        w, v = betu(c); px = set(); x = round(x)
        for l in v:
            for a, b in zip(l, l[1:]): vonal(px, (x + a[0] * m, y0 + a[1] * m), (x + b[0] * m, y0 + b[1] * m), r)
        o.append((x, w * m, px)); x += w * m + koz
    return o, x - koz
H = lambda s: tuple(int(s[i:i + 2], 16) for i in (0, 2, 4))
BAYER = [[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]
if __name__ == '__main__':
    # cégér: 0. sor kialudt cső, 1. sor égő cső, 2. sor fényudvar (dither); betűk helye: hely.txt
    m = 1.42; W, HH, P = 300, 76, 20
    cso, w = rajz('SEA GARDEN', m, E4, 12, P, P, 9); mag, _ = rajz('SEA GARDEN', m, E2, 12, P, P, 9)
    im = Image.new('RGBA', (W, HH * 3)); q = im.load(); hely = []
    for (x, bw, a), (_, _, b) in zip(cso, mag):
        for (i, j) in a:
            q[i, j] = H('3c2c40') + (255,) if (i, j) not in b else H('6a4c5c') + (255,)
            q[i, j + HH] = H('ff5a6e') + (255,) if (i, j) not in b else H('ffe6d2') + (255,)
        hely.append([int(x), int(x + bw)])
    # a fényudvar minden képpontja a legközelebbi betű sávjához tartozik, így a szélén sehol nincs levágva
    a = [p for _, _, x in cso for p in x]
    for j in range(HH):
        for i in range(int(w) + P):
            g = max(0, 1 - min(math.hypot(i - e, j - f) for e, f in a) / 19) ** 1.7
            if g * 16 > BAYER[j % 4][i % 4] + .6: q[i, j + 2 * HH] = H('e0405e') + (int(40 + 90 * g),)
    im.crop((0, 0, int(w) + P, HH * 3)).save('art/cim/ceger.png'); print(int(w) + P, hely)
    # az első hétfő a világos kijelző előtt jelenik meg (Virág, 2026-12-29): sötét sávon áll
    for nev, s in {'elso_hu': 'random hétfő.  > egy <', 'elso_en': 'a Monday.  > one <'}.items():
        l, w = rajz(s, 1, E2, 6, 20, 2, 9); im = Image.new('RGBA', (int(w) + 16, 36), (18, 15, 28, 236)); q = im.load()
        for _, _, a in l:
            for i, j in a: q[i, j] = H('efe6d0') + (255,)
        im.save(f'art/cim/{nev}.png')
    for nev, s in {'hetfo_hu': 'HÉTFŐ', 'hetfo_en': 'MONDAY', '1988': '1988', 'masnap_hu': 'MÁSNAP', 'masnap_en': 'NEXT DAY', 'nyar_hu': 'NYÁR', 'nyar_en': 'SUMMER', 'pentek_hu': 'PÉNTEK', 'pentek_en': 'FRIDAY', 'berlin': 'BERLIN'}.items():
        if not s: continue
        l, w = rajz(s, 1, E2, 7, 2, 11, 6); im = Image.new('RGBA', (int(w) + 5, 40)); q = im.load()
        for _, _, a in l:
            for i, j in a: q[i + 1, j + 1] = (10, 8, 16, 190)
        for _, _, a in l:
            for i, j in a: q[i, j] = H('efe6d0') + (255,)
        im.save(f'art/cim/{nev}.png')
