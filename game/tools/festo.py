"""Közös festőkészlet a háttereknek (2026-12-25).
Az antigravity-ág hangulatából tanulva, de éles pixelekkel: minden pixelnek anyaga és saját tónusa van,
a végső színt a jelenet fénye adja. A fényt lépcsőzetesen, 4×4-es rendezett ditherrel számolja, és az
anyag rámpájából választ színt. A rámpa sötét-hűvöstől világos-melegig tart, ezért ahol fény ér, ott
melegebb, az árnyék hűvösebb. Nincs elmosás, és a körvonalak fix színek."""
from PIL import Image
import math, random

BAYER = [[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]
def hx(s): return tuple(int(s[i:i + 2], 16) for i in (0, 2, 4))


class Festo:
    def __init__(s, W=480, H=270, mag=7):
        s.W, s.H = W, H
        s.mat = [[None] * W for _ in range(H)]
        s.ton = [[0.0] * W for _ in range(H)]
        s.rampak = {}
        s.fix = {}          # anyag -> True: nem fény adja (vonal, világító felület)
        s.fenyek = []
        s.amb = 0.4
        random.seed(mag)

    def anyag(s, nev, szinek, fix=False):
        s.rampak[nev] = [hx(c) for c in szinek.split()]
        s.fix[nev] = fix

    # ---- alapformák ----
    def pont(s, x, y, m, t=0.8):
        x, y = int(x), int(y)
        if 0 <= x < s.W and 0 <= y < s.H:
            s.mat[y][x] = m; s.ton[y][x] = t

    def teglalap(s, x0, y0, x1, y1, m, t=0.8):
        for y in range(max(0, int(y0)), min(s.H, int(y1))):
            for x in range(max(0, int(x0)), min(s.W, int(x1))):
                s.mat[y][x] = m; s.ton[y][x] = t

    def doboz(s, x0, y0, x1, y1, m, t=0.8, vonal='vonal', el=0.16):
        """Kiemelt doboz: bal-felső él világosabb, jobb-alsó sötétebb, körülötte vonal."""
        s.teglalap(x0, y0, x1, y1, m, t)
        for x in range(int(x0), int(x1)):
            s.pont(x, y0, m, t + el); s.pont(x, y1 - 1, m, t - el)
        for y in range(int(y0), int(y1)):
            s.pont(x0, y, m, t + el * 0.6); s.pont(x1 - 1, y, m, t - el)
        if vonal: s.keret(x0 - 1, y0 - 1, x1 + 1, y1 + 1, vonal)

    def keret(s, x0, y0, x1, y1, m, t=0.5):
        for x in range(int(x0), int(x1)):
            s.pont(x, y0, m, t); s.pont(x, y1 - 1, m, t)
        for y in range(int(y0), int(y1)):
            s.pont(x0, y, m, t); s.pont(x1 - 1, y, m, t)

    def vonal(s, x0, y0, x1, y1, m, t=0.5):
        n = int(max(abs(x1 - x0), abs(y1 - y0))) or 1
        for i in range(n + 1):
            s.pont(round(x0 + (x1 - x0) * i / n), round(y0 + (y1 - y0) * i / n), m, t)

    def ellipszis(s, cx, cy, rx, ry, m, t=0.8, arnyek=0.0):
        for y in range(int(cy - ry) - 1, int(cy + ry) + 2):
            for x in range(int(cx - rx) - 1, int(cx + rx) + 2):
                dx, dy = (x + 0.5 - cx) / rx, (y + 0.5 - cy) / ry
                if dx * dx + dy * dy <= 1:
                    s.pont(x, y, m, t - arnyek * (dx * 0.5 + dy * 0.5))

    def sokszog(s, pts, m, t=0.8):
        ys = [p[1] for p in pts]; xs = [p[0] for p in pts]
        for y in range(int(min(ys)), int(max(ys)) + 1):
            for x in range(int(min(xs)), int(max(xs)) + 1):
                px, py = x + 0.5, y + 0.5; ben = False; j = len(pts) - 1
                for i in range(len(pts)):
                    xi, yi = pts[i]; xj, yj = pts[j]
                    if (yi > py) != (yj > py) and px < (xj - xi) * (py - yi) / (yj - yi + 1e-9) + xi: ben = not ben
                    j = i
                if ben: s.pont(x, y, m, t)

    def korvonal(s, nevek, m='vonal'):
        """Az adott anyagú foltok köré 1 px-es vonal, ahol más anyag vagy üres hely van."""
        uj = []
        for y in range(s.H):
            for x in range(s.W):
                if s.mat[y][x] in nevek:
                    for qx, qy in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
                        if 0 <= qx < s.W and 0 <= qy < s.H and s.mat[qy][qx] not in nevek and s.mat[qy][qx] != m:
                            uj.append((qx, qy))
        for x, y in uj: s.pont(x, y, m, 0.5)

    def zaj(s, x0, y0, x1, y1, m, mennyi=0.06, folt=5, db=40):
        """Foltos fal: lágy, nagy foltok a tónusban (a dither teszi pixelessé)."""
        for _ in range(db):
            cx, cy = random.uniform(x0, x1), random.uniform(y0, y1)
            r = random.uniform(folt * 0.5, folt * 2); d = random.choice((-1, 1)) * mennyi
            for y in range(int(cy - r), int(cy + r)):
                for x in range(int(cx - r * 1.6), int(cx + r * 1.6)):
                    if x0 <= x < x1 and y0 <= y < y1 and 0 <= x < s.W and 0 <= y < s.H and s.mat[y][x] == m:
                        k = 1 - math.hypot((x - cx) / 1.6, y - cy) / r
                        if k > 0: s.ton[y][x] += d * k

    # ---- fény ----
    def feny(s, x, y, rx, ry, ero, kup=None):
        s.fenyek.append((x, y, rx, ry, ero, kup))

    def L(s, x, y):
        v = s.amb
        for fx, fy, rx, ry, ero, kup in s.fenyek:
            d = math.hypot((x - fx) / rx, (y - fy) / ry)
            if d < 1: v += ero * (1 - d) ** 1.6
            if kup and y > fy:     # lefelé nyíló fénykúp
                w = kup[0] + (y - fy) * kup[1]
                dd = abs(x - fx) / w
                if dd < 1: v += kup[2] * (1 - dd) ** 0.8 * max(0, 1 - (y - fy) / kup[3])
        return v

    def kep(s):
        im = Image.new('RGB', (s.W, s.H)); px = im.load()
        for y in range(s.H):
            for x in range(s.W):
                m = s.mat[y][x]
                if m is None: continue
                r = s.rampak[m]; n = len(r)
                v = s.ton[y][x] if s.fix[m] else s.ton[y][x] * s.L(x, y)
                f = v * (n - 1)
                lo = math.floor(f); fr = f - lo
                # sík foltok, és csak a lépcsők határán dither (ne legyen minden felület szemcsés)
                if fr < 0.3: i = lo
                elif fr > 0.7: i = lo + 1
                else: i = lo + (1 if (fr - 0.3) / 0.4 > (BAYER[y % 4][x % 4] + 0.5) / 16 else 0)
                px[x, y] = r[max(0, min(n - 1, i))]
        return im
