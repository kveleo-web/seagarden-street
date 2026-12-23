#!/usr/bin/env python3
"""Rajzolási sorrend az átcsúszásokhoz.

Egy rajzból két segédképet készít, hogy az átmenetben a rajz a formái mentén rajzolódjon ki:
  *_sorrend.png  szürkeárnyalatos: melyik pixel mikor jelenik meg (0 = elsőként, 255 = utoljára).
                 Először a körvonalak, aztán a foltok, mindegyik a saját széléről befelé.
  *_folt.png     a rajz egyszerűsítve: minden folt a saját mediánszínével, a körvonalak a rajz színével.
                 Az átmenetben a formák előbb laposan jelennek meg, és csak utána kapják meg a részleteiket.

Használat: rajzolasi_sorrend.py <rajz.png> <kimenet-előtag> <irany: kor|fentrol|szet>
A rajzot nem módosítja.
"""
import sys
import numpy as np
from PIL import Image, ImageFilter
from scipy import ndimage

src, out, irany = sys.argv[1], sys.argv[2], sys.argv[3]
im = Image.open(src).convert("RGB")
W, H = im.size
rgb = np.asarray(im).astype(np.int32)

# 1) foltok: simítás (a dither ne szabdalja szét), aztán színcsökkentés, aztán összefüggő tartományok
smooth = im.filter(ImageFilter.MedianFilter(5))
q = np.asarray(smooth.quantize(colors=20, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE))
labels = np.zeros((H, W), np.int32)
n = 0
for c in np.unique(q):
    lab, k = ndimage.label(q == c)
    labels[lab > 0] = lab[lab > 0] + n
    n += k

# apró foltok beolvasztása a legnagyobb szomszédba
sizes = np.bincount(labels.ravel(), minlength=n + 1)
small = sizes[labels] < 24
if small.any():
    _, (iy, ix) = ndimage.distance_transform_edt(small, return_indices=True)
    labels = labels[iy, ix]

# 2) körvonal: ahol két folt találkozik
edge = np.zeros((H, W), bool)
edge[:, 1:] |= labels[:, 1:] != labels[:, :-1]
edge[1:, :] |= labels[1:, :] != labels[:-1, :]

# 3) sorrend
ids = np.unique(labels)
rng = np.random.default_rng(7)
yy, xx = np.mgrid[0:H, 0:W]
def alap(y, x):
    if irany == "kor":
        return np.hypot(x - W / 2, y - H / 2) / np.hypot(W / 2, H / 2)
    if irany == "fentrol":
        return y / H
    return np.zeros_like(y, dtype=float)  # szét: csak a véletlen dönt

order = np.zeros((H, W))
flat = np.zeros_like(rgb)
com = ndimage.center_of_mass(np.ones((H, W)), labels, ids)
for i, (cy, cx) in zip(ids, com):
    m = labels == i
    start = 0.6 * float(alap(np.array(cy), np.array(cx))) + 0.2 * rng.random()
    d = ndimage.distance_transform_edt(m)
    d = d / max(d[m].max(), 1.0)
    order[m] = start + 0.15 * d[m]
    flat[m] = np.median(rgb[m], axis=0)
# a körvonal előbb jön, mint a foltok
order[edge] = 0.6 * alap(yy[edge], xx[edge]) + 0.05 * rng.random(edge.sum()) - 0.05
flat[edge] = rgb[edge]
order = (order - order.min()) / (order.max() - order.min())

Image.fromarray((order * 255).round().astype(np.uint8), "L").save(out + "_sorrend.png")
Image.fromarray(flat.astype(np.uint8), "RGB").save(out + "_folt.png")
print(f"{src}: {len(ids)} folt, körvonal {edge.mean():.1%}")
