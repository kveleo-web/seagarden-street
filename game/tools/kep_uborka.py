#!/usr/bin/env python3
"""Az uborkasaláta-közeli pixelartként (Virág kérése, 2026-12-24: „guszta, cuki, de sötét cute pixelart”).
Virág rajzának témája és kompozíciója: felülnézet, terrazzo asztal, narancs tálca két kis csillanással (Virág: „marad”),
bézs tál, benne uborka, retek, lilahagyma, kapor, bors.
Stílus: kevesebb, nagyobb, lédúsabb szelet; vastag, kerek formák; telt, mély zöldek; fényes ecetcsillanások;
sötétebb, hangulatos környezet. Fény balról felülről. Minden forma körvonalas, 3-4 tónus, kevés dither.
Kimenet: art/atcsuszas_pa/uborka.png (480×270). Virág rajza változatlan.
"""
import os
import numpy as np
from PIL import Image
from scipy import ndimage

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
W, H = 480, 270
rng = np.random.default_rng(11)
yy, xx = np.mgrid[0:H, 0:W]
BAYER = (np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) + 0.5) / 16.0
BY = np.tile(BAYER, (H // 4 + 1, W // 4 + 1))[:H, :W]
img = np.zeros((H, W, 3), np.uint8)

def C(h):
    return np.array([int(h[i:i + 2], 16) for i in (0, 2, 4)], np.uint8)

def ell(cx, cy, rx, ry, ang=0.0):
    c, s = np.cos(ang), np.sin(ang)
    x, y = xx - cx, yy - cy
    return ((x * c + y * s) / rx) ** 2 + ((-x * s + y * c) / ry) ** 2 < 1

def tol(m, dy, dx):
    o = np.zeros_like(m)
    o[max(dy, 0):H + min(dy, 0), max(dx, 0):W + min(dx, 0)] = m[max(-dy, 0):H + min(-dy, 0), max(-dx, 0):W + min(-dx, 0)]
    return o

def forma(cx, cy, r, ang, lapit, fazis, k=1.0):
    """szabálytalan szelet-körvonal: kicsit csálé, nem szabályos kör; lapit < 1: ferdén áll"""
    c, s_ = np.cos(ang), np.sin(ang)
    x, y = xx - cx, yy - cy
    u, v = x * c + y * s_, (-x * s_ + y * c) / lapit
    t = np.arctan2(v, u)
    rr = r * (1 + 0.09 * np.sin(t + fazis[0]) + 0.08 * np.sin(2 * t + fazis[1]) + 0.05 * np.sin(3 * t + fazis[2]))
    return np.hypot(u, v) < rr * k

def tonus(m, cols, v, dith=0.0):
    n = len(cols)
    t = np.clip(v, 0, 0.999) * n
    i = t.astype(int)
    if dith:
        f = t - i
        up = (f > 1 - dith) & (BY < (f - (1 - dith)) / dith) & (i < n - 1)
        i = np.where(up, i + 1, i)
    for k, c in enumerate(cols):
        img[m & (i == k)] = C(c)

def fenyv(cx, cy, r):
    return np.clip(0.5 + (-(xx - cx) * 0.6 - (yy - cy) * 0.8) / (1.6 * r), 0, 1)

def arnyek(m, k=0.6, d=3):
    sh = tol(m, d, d) & ~m
    img[sh] = (img[sh].astype(float) * k).astype(np.uint8)

def kontur(m, col):
    img[ndimage.binary_dilation(m) & ~m] = C(col)

def kontur2(m, cx, cy, sotet, vilagos):
    """puha körvonal: az árnyékos oldalon a forma saját, egy fokkal sötétebb színe, a fényes oldalon világosabb"""
    o = ndimage.binary_dilation(m) & ~m
    arny = ((xx - cx) * 0.6 + (yy - cy) * 0.8) > 0
    img[o & arny] = C(sotet)                              # a fényes oldalon nincs kontúr (Virág: diszkrétebb)

def csillan(x, y, nagy=True):
    """fényes ecet-csillanás: kerek fehér folt + kis pötty"""
    x, y = int(x), int(y)
    if nagy:                                             # kerek, nagy fényfolt, mint egy csepp ecet
        img[y:y + 3, x + 1:x + 5] = C("ffffff"); img[y + 1:y + 3, x:x + 6] = C("ffffff")
        img[y + 3, x + 1:x + 4] = C("f0fcd8")
        img[y + 5, x + 6:x + 8] = C("ffffff")
    else:
        img[y, x:x + 2] = C("ffffff")

# --- asztal: sötétebb terrazzo
asz = np.ones((H, W), bool)
tonus(asz, ["7e857d", "8a9188", "959b91"], 0.5 + 0.3 * np.sin(xx * 0.018 + yy * 0.02), 0.15)
for _ in range(500):
    x, y = int(rng.integers(0, W)), int(rng.integers(0, H))
    img[y:y + int(rng.integers(1, 3)), x:x + int(rng.integers(1, 3))] = C(rng.choice(["666c64", "a8ada2", "746a60"]))

# --- tálca: mély narancs, vastag peremmel
T0, T1 = 80, 418
talca = (xx >= T0) & (xx < T1)
arnyek(talca, 0.55, 5)
tonus(talca, ["a83c22", "c04a2a", "d65a34", "e26c40"], 1 - (xx - T0) / (T1 - T0) * 0.95, 0.12)
img[(xx >= T0) & (xx < T0 + 6)] = C("e88454")
img[(xx >= T1 - 6) & (xx < T1)] = C("8e3218")
img[(xx == T0) | (xx == T1 - 1)] = C("8a3018")
img[xx == T0 + 6] = C("b84a2a")
def csillag(cx, cy):
    for d in range(-3, 4):
        k = "ffffff" if abs(d) < 2 else "f8c8a8"
        img[cy, cx + d] = C(k); img[cy + d, cx] = C(k)
csillag(151, 17); csillag(381, 44)

# --- tál
BX, BY0, BR = 254, 140, 138
tal = ell(BX, BY0, BR, BR)
arnyek(tal, 0.5, 7)
kontur(tal, "7a6634")
tonus(tal, ["a08848", "bea464", "d6c080", "ead89c"], fenyv(BX, BY0, BR) * 0.95)
belso = ell(BX, BY0, BR - 11, BR - 11)
img[ndimage.binary_dilation(belso) & ~belso] = C("8a7440")
tonus(belso, ["7e6a38", "988248", "b49c5c"], 1 - fenyv(BX, BY0, BR - 11))
img[tal & ~belso & (fenyv(BX, BY0, BR) > 0.86) & ~ndimage.binary_erosion(tal, iterations=2)] = C("fff4d0")

# --- öntet: mély, fényes zöld
sal = ell(BX, BY0 + 2, BR - 17, BR - 17)
tonus(sal, ["2a5a1c", "3a7424", "4a8a2e"], fenyv(BX, BY0, BR) * 0.8 + 0.1, 0.1)
img[ndimage.binary_dilation(sal) & ~sal & belso] = C("26501a")
for _ in range(40):                                      # olajcseppek
    a = rng.uniform(0, 2 * np.pi); d = rng.uniform(0, 115)
    x, y = int(BX + np.cos(a) * d), int(BY0 + np.sin(a) * d)
    img[y, x] = C("c8e070")

# héj- és hússzínek: frissebb, sötétebb és sápadtabb szeletek is (mint Virágnál)
HEJ = [["2e6e22", "3a8228", "4a9830", "64b03c"], ["285e1e", "327424", "3e8a2a", "56a034"]]
HUS = [["9ccc50", "b4dc64", "cce97e", "e2f5a8"], ["a8d060", "c0e078", "d6ee98", "eaf8c0"],
       ["8cc044", "a4d256", "bee470", "d8f09a"]]

def mutat(cx, cy, ang, lapit, u, v):
    return (cx + u * np.cos(ang) - v * lapit * np.sin(ang), cy + u * np.sin(ang) + v * lapit * np.cos(ang))

def uborka(cx, cy, r, ang, lapit=1.0):
    fz = rng.uniform(0, 2 * np.pi, 3)
    m = forma(cx, cy, r, ang, lapit, fz)
    arnyek(m, 0.5, 3)
    kontur2(m, cx, cy, "2a6420", None)
    tonus(m, HEJ[int(rng.integers(2))], fenyv(cx, cy, r))                          # vastag héj
    hej = max(3, r * 0.13) if lapit > 0.75 else 3
    hus = forma(cx, cy - (1 if lapit < 0.75 else 0), r, ang, lapit, fz, (r - hej) / r)
    tonus(hus, HUS[int(rng.integers(3))], fenyv(cx, cy, r) * 0.9 + 0.08)
    img[ndimage.binary_dilation(hus) & ~hus & m] = C("d8f094")                     # lédús perem a héj alatt
    if lapit < 0.75:                                                               # ferde szelet: csak egy fénycsík
        csillan(cx - r * 0.4, cy - r * 0.3 * lapit, False)
        return
    # magház: három áttetsző, csepp alakú cikk, bennük magsor (nagy szeleten jól látszik)
    for k in range(3):
        a = ang + k * 2 * np.pi / 3 + rng.uniform(0.2, 0.6)
        ux, uy = np.cos(a), np.sin(a)
        mx, my = mutat(cx, cy, 0, lapit, ux * r * 0.3, uy * r * 0.3)
        cikk = ell(mx, my, r * 0.24, r * 0.12, a) & hus
        if r < 26:
            cikk[:] = False
        img[cikk] = (img[cikk].astype(int) * 3 // 4 + C("f4fcd8").astype(int) // 4).astype(np.uint8)
        img[ndimage.binary_dilation(cikk) & ~cikk & hus & tol(cikk, -1, -1)] = C("b8dc7a")
        for t in (0.16, 0.3, 0.44):
            sx, sy = mutat(cx, cy, 0, lapit, ux * r * t, uy * r * t)
            sx, sy = int(round(sx)), int(round(sy))
            if hus[sy, sx] and (r >= 26 or t < 0.3):
                img[sy, sx] = C("fafee8"); img[sy + 1, sx] = C("98bc58")
                if r > 30:
                    img[sy, sx + 1] = C("fafee8")
    csillan(cx - r * 0.55, cy - r * 0.58 * lapit)
    csillan(cx + r * 0.2, cy - r * 0.7 * lapit, False)

def retek(cx, cy, r):
    fz = rng.uniform(0, 2 * np.pi, 3)
    ang = rng.uniform(0, np.pi)
    m = forma(cx, cy, r, ang, 0.92, fz)
    arnyek(m, 0.5, 3)
    kontur2(m, cx, cy, "a01e32", None)
    tonus(m, ["a82034", "c82e42", "e04858", "f2707e"], fenyv(cx, cy, r))
    hus = forma(cx, cy, r, ang, 0.92, fz, (r - 3) / r)
    tonus(hus, ["f4b8c0", "fad6da", "fff4f4"], 1 - np.hypot(xx - cx, yy - cy) / r)
    for k in range(6):
        a = k * np.pi / 3 + 0.3
        for t in (0.35, 0.55):
            img[int(cy + np.sin(a) * r * t), int(cx + np.cos(a) * r * t)] = C("f4a8b2")
    csillan(cx - r * 0.5, cy - r * 0.55, r > 12)

def hagyma(cx, cy, r, ang, ivhossz=1.3):
    """lilahagyma-karika darabja: vastag, áttetsző ív; kint bíbor héjszél, bent halványlila hús, fényes csík"""
    x, y = xx - cx, yy - cy
    d = np.hypot(x, y / 0.85)
    t = np.arctan2(y / 0.85, x)
    dt = np.angle(np.exp(1j * (t - ang)))
    vas = 5.5 + 0.8 * np.cos(dt * 2)                     # középen vastagabb, a végeken vékonyodik
    m = (np.abs(dt) < ivhossz / 2) & (d > r - vas * (1 - 0.6 * (np.abs(dt) / (ivhossz / 2)) ** 2)) & (d < r)
    if not m.any():
        return
    arnyek(m, 0.55, 2)
    tonus(m, ["c890b8", "dcb0d0", "eed6e6"], np.clip((r - d) / 5.5, 0, 1) * 0.6 + fenyv(cx, cy, r) * 0.4)
    kint = m & ~tol(m, 1, 0) | (m & (d > r - 1.3))
    img[kint] = C("8a2a66")                              # bíbor héjszél kívül
    img[m & (d > r - 2.3) & (d <= r - 1.3)] = C("b04a88")
    belso_el = ndimage.binary_dilation(m) & ~m & (d < r - 2)
    img[belso_el] = (img[belso_el].astype(int) * 4 // 5).astype(np.uint8)
    for k in (-0.25, 0.0, 0.2):                          # fényes csík a hús közepén
        a2 = ang + k * ivhossz
        qx, qy = int(round(cx + np.cos(a2) * (r - 3))), int(round(cy + np.sin(a2) * (r - 3) * 0.85))
        if m[qy, qx]:
            img[qy, qx] = C("ffffff")

def kapor(x, y, hossz, ang):
    """kaporág: vékony szár, kétoldalt villásan elágazó, tűszerű levélkék; a hegyek világosabbak, alattuk árnyék"""
    pont = []
    def tu(px, py, a, n):
        for s_ in range(1, n + 1):
            qx, qy = int(round(px + np.cos(a) * s_)), int(round(py + np.sin(a) * s_))
            pont.append((qx, qy, "3e8e2e" if s_ < n else "8ed05a"))
    for i in range(hossz):
        ang += rng.uniform(-0.12, 0.12)
        x += np.cos(ang); y += np.sin(ang)
        pont.append((int(round(x)), int(round(y)), "1f5a1c"))
        if i % 4 == 2 and i < hossz - 2:                 # oldalág, rajta 2-3 tű
            for sgn in (1, -1):
                a2 = ang + sgn * 0.75
                bx, by = x + np.cos(a2) * 3, y + np.sin(a2) * 3
                tu(x, y, a2, 3)
                tu(bx, by, a2 + sgn * 0.5, 2)
                tu(bx, by, a2 - sgn * 0.4, 2)
    tu(x, y, ang + 0.4, 3); tu(x, y, ang - 0.4, 3)       # villás hegy
    for qx, qy, _ in pont:                               # vetett árnyék
        if 0 <= qy + 1 < H and 0 <= qx + 1 < W:
            img[qy + 1, qx + 1] = (img[qy + 1, qx + 1].astype(int) * 3 // 4).astype(np.uint8)
    for qx, qy, col in pont:
        if 0 <= qy < H and 0 <= qx < W:
            img[qy, qx] = C(col)

# halom, mint Virág rajzán: alul sűrű, esetleges réteg kisebb-közepes szeletekből (láncokban egymásra tapadva,
# néhány ferdén, retek is közte, véletlen sorrendben), rajta pár nagy, hangsúlyos szelet középtájt,
# és ezek szélére még rácsúszik néhány kisebb, hogy a nagyok se üljenek tisztán felül
belul = ell(BX, BY0, BR - 22, BR - 22)
fedes = np.zeros((H, W), bool)
also_reteg = []
proba = 0
while proba < 600:
    proba += 1
    szabad = belul & ~fedes
    if szabad.sum() < belul.sum() * 0.3:
        break
    ys, xs = np.nonzero(szabad)
    k = int(rng.integers(len(ys)))
    x, y = xs[k] - BX, ys[k] - BY0
    irany = rng.uniform(0, 2 * np.pi)
    for _ in range(int(rng.integers(2, 5))):
        r = rng.uniform(16, 28)
        if np.hypot(x, y) + r * 0.55 < BR - 18:
            fajta = "retek" if rng.random() < 0.1 else "uborka"
            if fajta == "retek":
                r = rng.uniform(11, 15)
            also_reteg.append((fajta, x, y, r, rng.uniform(0, np.pi), 1.0 if rng.random() < 0.7 else rng.uniform(0.45, 0.65)))
            fedes |= ell(BX + x, BY0 + y, r * 0.75, r * 0.75)
        irany += rng.uniform(-1.1, 1.1)
        x, y = x + np.cos(irany) * r * 0.65, y + np.sin(irany) * r * 0.65
for j in rng.permutation(len(also_reteg)):
    fajta, dx, dy, r, a, lap = also_reteg[j]
    if fajta == "retek":
        retek(BX + dx, BY0 + dy, r)
    else:
        uborka(BX + dx, BY0 + dy, r, a, lap)
# az alsó réteg mélyebben van: egy fokkal sötétebb, így a felső szeletek kiemelkednek
mely = belul | ell(BX, BY0, BR - 17, BR - 17)
img[mely] = (img[mely].astype(float) * 0.84).astype(np.uint8)
NAGYOK = [(16, -8, 52, 0.5), (-54, 50, 40, 1.9), (-50, -52, 36, 2.7), (70, 62, 30, 0.2)]
for (dx, dy, r, a) in NAGYOK:
    uborka(BX + dx, BY0 + dy, r, a)
for (dx, dy, r, a) in NAGYOK:                           # szélükre csúszó kisebbek
    for _ in range(1):
        t = rng.uniform(0, 2 * np.pi)
        x, y = dx + np.cos(t) * r * 1.1, dy + np.sin(t) * r * 1.1
        if np.hypot(x, y) + 14 < BR - 18:
            if rng.random() < 0.3:
                retek(BX + x, BY0 + y, rng.uniform(11, 14))
            else:
                uborka(BX + x, BY0 + y, rng.uniform(15, 22), rng.uniform(0, np.pi), 1.0 if rng.random() < 0.6 else 0.55)
for (dx, dy, r) in [(-12, -58, 17), (60, -40, 15), (-92, 4, 15), (20, 62, 16), (-6, 104, 14)]:
    retek(BX + dx, BY0 + dy, r)                         # retek a felső rétegben, jól látszik
for (dx, dy, r, a, iv) in [(-14, 22, 19, 0.5, 2.0), (78, -14, 16, 2.4, 1.7), (-84, -30, 17, 4.0, 1.9),
                           (24, 84, 17, 1.4, 1.6), (-40, 96, 15, 5.2, 1.8)]:
    hagyma(BX + dx, BY0 + dy, r, a, iv)
for (dx, dy, n, a) in [(-30, -20, 26, 0.3), (40, 20, 24, 2.6), (-70, 40, 20, 5.6), (30, -60, 22, 1.9),
                       (-10, 70, 20, 4.4), (80, 40, 18, 3.6)]:
    kapor(BX + dx, BY0 + dy, n, a)
for _ in range(9):
    a = rng.uniform(0, 2 * np.pi); d = rng.uniform(0, 100)
    x, y = int(BX + np.cos(a) * d), int(BY0 + np.sin(a) * d)
    img[y:y + 2, x:x + 2] = C("140c08"); img[y, x] = C("4a3428")

# --- hangulat: sötétebb sarkok, lépcsőzetes ditherrel
d = np.hypot((xx - BX) / (W * 0.55), (yy - BY0) / (H * 0.75))
for lim, a in ((1.0, 0.16), (1.15, 0.18)):
    m = (d > lim) & (BY < 0.5 + (d - lim) * 2.5)
    img[m] = (img[m].astype(float) * (1 - a)).astype(np.uint8)

os.makedirs(os.path.join(ROOT, "art", "atcsuszas_pa"), exist_ok=True)
Image.fromarray(img).save(os.path.join(ROOT, "art", "atcsuszas_pa", "uborka.png"))
print("kész")
