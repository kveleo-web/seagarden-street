"""A halasbódé árnyékai (art/intermezzo/halasbode.png): a nap itt a képen van, a víz fölött, ezért minden tőle elfelé, felénk vet árnyékot, legyezőben.
Egy pont árnyéka ott van, ahol a napból rajta át húzott egyenes a talajt éri. Újra futtatható: előbb kiveszi a régi árnyékot. Futtatás a game/ mappából."""
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage
H = lambda s: tuple(int(s[i:i + 2], 16) for i in (0, 2, 4)); F = 'art/intermezzo/halasbode.png'
NAPX, NAPY, HORIZONT = 166, 92, 165
a = np.array(Image.open(F).convert('RGB')); HOMOK, ARNY = H('b8a172'), H('8c7a52')
cimke, n = ndimage.label((a == ARNY).all(2)); nagy = np.isin(cimke, 1 + np.flatnonzero(np.bincount(cimke.ravel())[1:] > 60)); nagy[:200] = False; a[nagy] = HOMOK
def vet(x, talp, teto):
    k = (teto - NAPY) - (talp - HORIZONT); s = (NAPY - HORIZONT) * -1 / k if k > 0 else 9; s = min(s, 9); return NAPX + (x - NAPX) * s, HORIZONT + (talp - HORIZONT) * s
m = Image.new('1', (480, 270)); d = ImageDraw.Draw(m)
for b, j, teto, lb, lj in ((80, 140, 171, 106, 114), (190, 250, 171, 216, 224)):      # asztalok: lap és láb
    d.polygon([vet(b, 202, teto), vet(j, 202, teto), vet(j, 207, teto), vet(b, 207, teto)], fill=1)
    d.polygon([(lb, 206), (lj, 206), vet(lj, 206, teto), vet(lb, 206, teto)], fill=1)
d.polygon([(317, 207), (480, 207), vet(480, 207, 110), vet(317, 207, 110)], fill=1)      # a bódé
d.polygon([(247, 213), (258, 213), vet(257, 213, 203), vet(248, 213, 203)], fill=1)      # a vödör
m = np.array(m); fold = np.zeros_like(m)
for c in ('b8a172', 'd8c596', 'ecdeb8', '6e6450', 'a88a62', 'fffbe6'): fold |= (a == H(c)).all(2)
fold[:204] = False; a[m & fold] = ARNY
Image.fromarray(a).save(F, optimize=True)
