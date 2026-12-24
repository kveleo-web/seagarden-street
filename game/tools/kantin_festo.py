#!/usr/bin/env python3
"""A kantinjelenet (1. fejezet nyitánya) háttere és asztala, pixelenként rajzolva.

Virág kérése (2026-12-24): minden tárgy és alak Bluem-minőségű legyen, vagyis éles pixelek,
körvonal, anyagonként néhány árnyalat, elmosás és szórt dither nélkül. Fény balról felülről (az ablak felől).
Egy normális multis étkező őszi délben: ablakfal őszi fákkal, mennyezeti lámpák, csempe, pult jobbra,
a többi asztalnál vendégek (kantin_alakok.py). Bluem az elülső asztalnál egyedül ül, mellette egy üres szék.
Kimenet: art/kantin/hatter.png, art/kantin/asztal.png (átlátszó, Bluem elé kerül).
Rögzített véletlenmag: minden futás ugyanazt adja.
"""
import os
import sys
import numpy as np
from PIL import Image
from scipy import ndimage

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, "tools"))
from kantin_alakok import figura

OUT = os.path.join(ROOT, "art", "kantin")
os.makedirs(OUT, exist_ok=True)
W, H = 480, 270
rng = np.random.default_rng(1988)
yy, xx = np.mgrid[0:H, 0:W]

def C(h):
    return np.array([int(h[i:i + 2], 16) for i in (0, 2, 4)], np.uint8)

def box(x0, y0, x1, y1):
    return (xx >= x0) & (xx < x1) & (yy >= y0) & (yy < y1)

def kor(cx, cy, rx, ry=None):
    ry = rx if ry is None else ry
    return (xx - cx) ** 2 / rx ** 2 + (yy - cy) ** 2 / ry ** 2 < 1

def targy(dst, m, fill, outline=None, light=None, dark=None, hi_top=True):
    """Kitöltött tárgy körvonallal; a felső-bal szélén fény, az alsó-jobbon árnyék (1 pixel)."""
    if not m.any():
        return
    dst[m] = C(fill)
    if light:
        up = m & ~np.roll(m, 1, 0) if hi_top else np.zeros_like(m)
        lf = m & ~np.roll(m, 1, 1)
        dst[up | lf] = C(light)
    if dark:
        dn = m & ~np.roll(m, -1, 0)
        rt = m & ~np.roll(m, -1, 1)
        dst[dn | rt] = C(dark)
    if outline:
        o = ndimage.binary_dilation(m) & ~m
        dst[o] = C(outline)

def arnyalt(dst, m, cx, cy, r, light, mid, dark, outline):
    """Gömbszerű árnyalás három tónusban (lomb, tál), fény balról felülről, körvonallal."""
    v = (-(xx - cx) * 0.6 - (yy - cy) * 0.8) / r
    dst[m] = C(mid)
    dst[m & (v > 0.35)] = C(light)
    dst[m & (v < -0.35)] = C(dark)
    dst[ndimage.binary_dilation(m) & ~m] = C(outline)

BAYER = (np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) + 0.5) / 16.0
BY = np.tile(BAYER, (H // 4 + 1, W // 4 + 1))[:H, :W]

def atmenet(dst, m, cols, t):
    """Rendezett dither-átmenet több szín között (mint Virág szélvédőjén). t: 0..1 tömb."""
    n = len(cols) - 1
    v = np.clip(t, 0, 1) * n
    i = np.minimum(v.astype(int), n - 1)
    f = v - i
    pick = np.where(f > BY, i + 1, i)
    for k, c in enumerate(cols):
        dst[m & (pick == k)] = C(c)

def keverd(dst, m, hexcol, a):
    dst[m] = (dst[m].astype(float) * (1 - a) + C(hexcol).astype(float) * a).astype(np.uint8)

def feny(dst, m, k):
    """Meleg napfény: világosít, de a szín telítettsége megmarad (nem fakít ki)."""
    v = dst[m].astype(float)
    dst[m] = np.clip(v * (1 + 0.32 * k) + np.array([34, 20, -4]) * k, 0, 255).astype(np.uint8)

img = np.zeros((H, W, 3), np.uint8)

# --- kint: borús ég, fű, őszi fák
atmenet(img, box(0, 0, W, 140), ["b9cdd0", "d3e0dc", "e9eadc", "f3e6c4"], (yy - 40) / 92.0)   # borús ég, a láthatáron megtörő nap
atmenet(img, box(0, 120, W, 140), ["b2bf9f", "9aa88a", "7f8f6f"], (yy - 120) / 20.0)
img[box(0, 120, W, 121)] = C("7f8f6f")
TONUS = {"b8643a": ("d08050", "b8643a", "8e4a2a", "5e3020"), "d9a35a": ("ecc27a", "d9a35a", "b07e3c", "6e4c26"),
         "c98a3c": ("e0a65a", "c98a3c", "9c6a2a", "5e3e1c"), "8a8f58": ("a6ab70", "8a8f58", "6a6e42", "40442a")}
SZINEK = ["c98a3c", "b8643a", "d9a35a", "8a8f58", "c98a3c", "d9a35a", "b8643a", "c98a3c"]
# Ablakonként egy fa, az ablakosztások közé, hogy egyik se lógjon át a másikon vagy a keret mögé.
# A korona egyetlen összefüggő forma, és ráül a törzsre (Virág: ne essenek szét a fák).
PANES = [(-40, 28)] + [(32 + 70 * k, 98 + 70 * k) for k in range(7)]
for i, (p0, p1) in enumerate(PANES):
    tx = int((max(p0, 0) + min(p1, W)) / 2) + int(rng.integers(-4, 5)) if p0 >= 0 else 12
    ty = int(rng.integers(106, 114))
    lmp = TONUS[SZINEK[i]]
    crown = kor(tx + 1, ty - 4, 9, 7)                     # alapforma a törzs tetején
    for _ in range(3):                                     # hozzánövő dudorok, mindig átfedéssel
        cx, cy, r = tx + 1 + int(rng.integers(-8, 9)), ty - int(rng.integers(8, 15)), int(rng.integers(6, 9))
        crown |= kor(cx, cy, r)
    crown &= (xx > p0 + 3) & (xx < p1 - 3)
    trunk = box(tx - 1, ty - 4, tx + 3, 132)
    assert ndimage.label(crown)[1] == 1, "szétesett lombkorona"
    assert (crown & trunk).any(), "a korona nem ül a törzsön"
    targy(img, trunk, "6b4a35", outline="3f2b20", light="8a6448")
    ys, xs = np.nonzero(crown)
    v = (-(xx - xs.mean()) * 0.6 - (yy - ys.mean()) * 0.8) / 13.0
    atmenet(img, crown, [lmp[2], lmp[1], lmp[1], lmp[0]], (v + 0.9) / 1.8)   # dither-árnyalás, mint Virágnál
    img[ndimage.binary_dilation(crown) & ~crown] = C(lmp[3])
    for _ in range(5):                                     # lehullott levelek a fűben
        lx, ly = tx + int(rng.integers(-14, 15)), int(rng.integers(124, 137))
        if p0 + 3 < lx < p1 - 3:
            img[ly, lx] = C(lmp[int(rng.integers(0, 3))])
    for _ in range(8):                                     # levélcsomók: apró fény-árnyék párok a koronán belül
        k = int(rng.integers(len(xs)))
        px, py = xs[k], ys[k]
        if crown[py - 1:py + 3, px - 1:px + 2].all():
            img[py, px] = C(lmp[0]); img[py + 1, px] = C(lmp[2])

# --- terem: mennyezet, lámpák, ablakkeret, parapet, padló
atmenet(img, box(0, 0, W, 36), ["3f5a5e", "567273", "7a908c"], yy / 36.0)
for (y0, y1, w, step, off) in [(8, 13, 40, 96, 20), (22, 28, 50, 120, 0)]:
    for x0 in range(off, W + 60, step):
        targy(img, box(x0, y0, x0 + w, y1), "c9d6cf", outline="2f4448", dark="a9bab4")
targy(img, box(0, 36, W, 42), "3f5a5e", dark="2a3e42")
for x0 in range(30, W, 70):
    targy(img, box(x0 - 2, 42, x0 + 2, 138), "3f5a5e", outline="24363a", light="7f9a8f")
targy(img, box(0, 138, W, 146), "4f6a6a", light="a8b8a0", dark="2f4448")
img[box(0, 146, W, 150)] = C("2f4448")
atmenet(img, box(0, 150, W, H), ["8fa6a2", "7a9290", "647e7e", "56706f"], (yy - 150) / 120.0)
for x0 in range(32, W, 70):                                # az ablakok tükröződése a fényes padlón
    tuk = box(x0 + 4, 150, x0 + 64, 176)
    keverd(img, tuk & (BY < 1 - (yy - 150) / 26.0) & (BY < 0.55), "d3e0dc", 0.25)
FENY = np.zeros((H, W), bool)                              # az ablakok fénye a padlón (a végén vetül rá mindenre)
for x0 in range(30, W + 70, 70):
    for y in range(150, H):
        t = (y - 150) / 120.0
        a = x0 + 8 + t * 50 + (y - 150) * 0.5             # a fény jobbra-előre esik, a keretek árnyékával
        b = x0 + 58 + t * 62 + (y - 150) * 0.5
        FENY[y, int(a):int(b)] = True
_sp = np.random.default_rng(7).random((H, W))
img[(yy >= 150) & (_sp < 0.035)] = (img[(yy >= 150) & (_sp < 0.035)].astype(float) * 0.86).astype(np.uint8)
vx, vy = 240, 60
for k in range(-14, 15):                                   # csempe: perspektivikus fugák
    x_b = 240 + k * 46
    for y in range(150, H):
        x = int(round(vx + (x_b - vx) * (y - vy) / (H - vy)))
        if 0 <= x < W:
            img[y, x] = (img[y, x].astype(float) * 0.9).astype(np.uint8)
for y in (156, 165, 177, 193, 214, 241):
    img[y] = (img[y].astype(float) * 0.9).astype(np.uint8)

# --- pult jobbra hátul
targy(img, box(394, 122, W, 150), "aab5b0", outline="5f7774", dark="8d9a96")
targy(img, box(392, 116, W, 122), "e9ece6", outline="5f7774", dark="c9d3cb")
targy(img, box(398, 98, W, 101), "c9d3cb", outline="5f7774")           # üveg-védő
for x0 in range(400, W, 6):
    img[101:116, x0] = C("c9d3cb") if x0 % 36 == 4 else img[101:116, x0]
for x0, col in zip(range(404, W, 22), ["c79a4a", "9ccb52", "b8643a", "e3d39a"]):
    targy(img, box(x0, 111, x0 + 14, 116), "aab5b0", outline="5f7774")   # GN-edény
    img[box(x0 + 1, 111, x0 + 13, 113)] = C(col)

# --- középtávon asztalok, rajtuk tálcák; vendégek (kantin_alakok.py)
HAJ = ["3a2a22", "6b4a2e", "c9b07a", "1f1f24", "8a5a3c", "b8643a", "9a9a92"]
BOR = ["e0a87a", "c98b62", "8a5a3c", "f0c8a0", "6b4a35"]
FELSO = ["3e4f6b", "7a3b3b", "c79a4a", "4b6b52", "5a4a6e", "2f3a40", "d9d4c4", "8a6a8a", "35575a"]

def ra(fig, x0, y0, ymax=None):
    h, w = fig.shape[:2]
    for y in range(h):
        Y = y0 + y
        if ymax is not None and Y >= ymax:
            break
        for x in range(w):
            X = x0 + x
            if fig[y, x, 3] and 0 <= X < W and 0 <= Y < H:
                img[Y, X] = fig[y, x, :3]

def asztal(gx, ty, n, sc, ulok):
    meret = "kis" if sc < 1 else "kozep"
    lep, fw = (13, 12) if meret == "kis" else (17, 16)
    hw = int(9 * n * sc + 6)
    th = 3 if meret == "kis" else 4
    for k in range(n):                                     # túloldalt, szemben: az asztal takarja az alját
        if ulok[k]:
            px = int(gx + (k - (n - 1) / 2) * lep) - fw // 2
            f = figura(meret, True, rng.choice(HAJ), rng.choice(BOR), rng.choice(FELSO), rng.random() < 0.45)
            ra(f, px, ty - (11 if meret == "kis" else 16), ymax=ty)
    for lx in (gx - hw + 2, gx + hw - 4):
        targy(img, box(lx, ty + th + 2, lx + 2, ty + int(16 * sc)), "5f7774", outline="3f5050")
    targy(img, box(gx - hw, ty, gx + hw, ty + th), "c9d3cb", outline="5f7774", light="e9ece6")
    targy(img, box(gx - hw, ty + th, gx + hw, ty + th + 2), "8e9a92", dark="5e6b66")
    for k in range(n):                                     # tálcák a szemben ülők előtt
        if ulok[k]:
            px = int(gx + (k - (n - 1) / 2) * lep)
            img[box(px - 4, ty + 1, px + 4, ty + th)] = C(rng.choice(["e8734a", "e8734a", "5f8a8a"]))
            img[box(px - 2, ty + 1, px + 2, ty + 2)] = C("eef2ea")             # tányér
            if rng.random() < 0.6:                                             # pohár
                gx2 = px + 5
                img[box(gx2, ty - 3, gx2 + 2, ty + 1)] = C("a9c8c8")
                img[ty - 3, gx2] = C("eef2ea")
    for k in range(n):                                     # innenső oldalon, háttal, fél hellyel eltolva
        if ulok[n + k]:
            px = int(gx + (k - (n - 1) / 2) * lep + (lep // 2 if k < n - 1 else -lep // 2)) - fw // 2
            f = figura(meret, False, rng.choice(HAJ), rng.choice(BOR), rng.choice(FELSO), rng.random() < 0.45)
            y0 = ty - (2 if meret == "kis" else 3)
            ra(f, px, y0)
            tl = y0 + (9 if meret == "kis" else 12)        # a szék támlája
            targy(img, box(px + 2, tl, px + fw - 2, tl + (7 if meret == "kis" else 9)), "6f8582", outline="3f5050", light="8d9a96")

asztal(60, 160, 3, 0.75, [1, 1, 0, 1, 0, 1])
asztal(190, 158, 2, 0.75, [1, 0, 1, 1])
asztal(320, 160, 3, 0.75, [1, 1, 1, 0, 1, 1])
asztal(30, 188, 2, 1.0, [1, 1, 0, 1])
asztal(448, 188, 2, 1.0, [1, 0, 1, 1])
# ellenfény: a belső tér sötét és hűvös, csak az ablak és a fénycsíkok világítanak
uveg = box(0, 42, W, 138)
for x0 in range(30, W, 70):
    uveg &= ~box(x0 - 3, 42, x0 + 3, 138)
uveg &= ~box(392, 96, W, 154)
keverd(img, ~uveg, "1f3438", 0.34)
fade = np.clip(1.05 - (yy - 150) / 170.0, 0, 1)
fm = FENY & (yy >= 146) & (BY < fade)
feny(img, fm, 1.0)
feny(img, FENY & (yy >= 146) & ~fm & (BY < fade + 0.25), 0.45)
d = np.hypot((xx - W / 2) / (W / 2), (yy - H * 0.55) / (H * 0.62))
for lim, a in ((0.95, 0.14), (1.12, 0.14), (1.3, 0.16)):
    keverd(img, (d > lim) & (BY < 0.5 + (d - lim) * 2), "14262a", a)
Image.fromarray(img).save(os.path.join(OUT, "hatter.png"))
np.save(os.path.join(OUT, "_feny.npy"), FENY)

# --- elöl: Bluem asztala (átlátszó réteg)
A = np.zeros((H, W, 3), np.uint8)
M = np.zeros((H, W), bool)
def a_targy(m, *args, **kw):
    global M
    before = A.copy()
    targy(A, m, *args, **kw)
    M |= m | (np.any(A != before, -1))

top0, top1 = 204, 232
LEJT = 6 / (top1 - top0)
lapm = np.zeros((H, W), bool)
for y in range(top0, top1):
    t = (y - top0) / (top1 - top0)
    lapm[y, int(138 - 6 * t):int(302 + 6 * t)] = True
for lx in (136, 300):                                      # lábak
    a_targy(box(lx, top1 + 6, lx + 4, H), "4f5e5c", outline="2f3a3a", light="6a7a77")
a_targy(lapm, "c3cbc1", outline="5e6b66", light="dfe4dc")
sp = rng.random((H, W))
A[lapm & (sp < 0.07) & ~ndimage.binary_erosion(~lapm)] = C("a6b0a7")     # terrazzo-pötty, mint az uborkaképen
A[lapm & (sp > 0.992)] = C("8e9a92")
a_targy(box(131, top1, 309, top1 + 5), "8e9a92", outline="5e6b66", dark="74807a")
# üres szék Bluem mellett (az asztal mögött)
cx = 262
a_targy(box(cx - 7, 185, cx + 7, top0), "6f8582", outline="3f5050", light="8d9a96", dark="5f7774")
# narancs tálca: ugyanúgy szűkül hátrafelé, mint az asztal
bx = 213
t0, t1 = 207, 220
trm = np.zeros((H, W), bool)
for y in range(t0, t1):
    hw = 16 + LEJT * (y - t0)
    trm[y, int(round(bx - hw)):int(round(bx + hw))] = True
a_targy(trm, "e8734a", outline="8a3a22", light="f29a72", dark="d0603c")
hw = 16 + LEJT * (t1 - t0)
a_targy(box(int(round(bx - hw)), t1, int(round(bx + hw)), t1 + 2), "b3502f", outline="8a3a22")
# a tál: lapos ellipszis perem, elülső oldalfal és talp, benne a saláta kupacban
cy = 212.0
wall = (kor(bx, cy + 3, 10.5, 3.4) & (yy > cy)) | kor(bx, cy + 5.5, 6.5, 1.6)
rim = kor(bx, cy, 11.5, 3.6)
bowl = wall | rim
A[bowl] = C("c9b77a")
A[wall & (xx > bx + 4)] = C("ad9c62")
A[wall & (xx < bx - 5)] = C("ddd09a")
A[rim] = C("e3d39a")
A[rim & ~ndimage.binary_erosion(rim) & (yy < cy)] = C("f2e8bc")
inner = kor(bx, cy - 0.3, 10, 2.6) | kor(bx, cy - 1.2, 7.5, 2.8)
arnyalt(A, inner, bx - 1, cy - 2, 8, "cfe68a", "9ccb52", "6e9a3a", "4e7a2e")
A[inner & (sp > 0.9)] = C("e6a3a0")                        # retek
A[ndimage.binary_dilation(bowl) & ~bowl & ~inner] = C("8a7a4a")
M |= bowl | inner | ndimage.binary_dilation(bowl)
# pohár víz a tálca mellett
gx0, gy0 = 236, 203
pohar = box(gx0, gy0, gx0 + 5, gy0 + 9)
A[pohar] = C("b9d6d6"); M |= pohar
A[box(gx0 + 1, gy0 + 3, gx0 + 4, gy0 + 8)] = C("7fc0bc")          # a víz
A[box(gx0 + 1, gy0 + 3, gx0 + 4, gy0 + 4)] = C("c8eee6")          # a víz felszíne
A[box(gx0, gy0 + 1, gx0 + 1, gy0 + 8)] = C("eef6f2")              # fényél
A[box(gx0 + 4, gy0, gx0 + 5, gy0 + 9)] = C("8aa6a8")
o = ndimage.binary_dilation(pohar) & ~pohar
A[o] = C("4f6a6c"); M |= o
A[box(gx0 + 1, gy0 + 9, gx0 + 8, gy0 + 10)] = C("8e9a92")         # árnyék
keverd(A, M, "1f3438", 0.30)
FENY_A = np.zeros((H, W), bool)                             # egy fénycsík éppen Bluem asztalára esik
for y in range(top0, H):
    a = 176 + (y - top0) * 0.5
    FENY_A[y, int(a):int(a + 66)] = True
fm = FENY_A & M & lapm
feny(A, FENY_A & M & (yy < top1 + 5), 0.6)
RGBA = np.dstack([A, (M * 255).astype(np.uint8)])
Image.fromarray(RGBA, "RGBA").save(os.path.join(OUT, "asztal.png"))
print("kész")
