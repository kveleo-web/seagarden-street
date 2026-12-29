"""A kinti fény a kocsiban (Virág, 2026-12-29): a határállomás hideg lámpái és az előttük álló autó féklámpája a sziluettek szélén, lapos, lépcsős foltban.
A képek csak maszkok (fehér); a színt és az erőt a szelvedo.gd és a hatul.gd adja, aszerint, ami kint történik.
Futtatás a game/ mappából, az auto_tarko.py és a kocsi_kozel.py után: python3 tools/auto_feny.py -> art/auto/feny_kek.png, feny_piros.png, papa_kek.png, papa_piros.png, nagyi_kek.png, nagyi_piros.png"""
import numpy as np
from PIL import Image
def tol(m, dx, dy):
    o = np.zeros_like(m); h, w = m.shape; o[max(0, dy):h + min(0, dy), max(0, dx):w + min(0, dx)] = m[max(0, -dy):h + min(0, -dy), max(0, -dx):w + min(0, -dx)]; return o
def el(m, dx, dy, n):      # a (dx, dy) felől jövő fény n képpontnyi sávja
    k = m.copy()
    for i in range(1, n + 1): k &= tol(m, -dx * i, -dy * i)
    return m & ~k
def ment(nev, eros, gyenge):
    a = np.where(eros, 255, np.where(gyenge, 120, 0)).astype(np.uint8); o = np.full(a.shape + (4,), 255, np.uint8); o[..., 3] = a
    Image.fromarray(o).resize((480, 270), 0).save(f'art/auto/{nev}.png', optimize=True)
def szel(m): return tol(m, 0, 0)
m = np.asarray(Image.open('art/auto/alakok.png').resize((240, 135), 0))[..., 3] > 128
m = np.pad(m, 6, mode='edge'); Y, X = np.mgrid[-6:141, -6:246]; V = lambda a: a[6:-6, 6:-6]
befele = lambda n: (el(m, 1, 0, n) & (X < 120)) | (el(m, -1, 0, n) & (X >= 120)); fole = lambda n: el(m, 0, -1, n)
f = (Y < 100)
ment('feny_kek', V((befele(1) | fole(1)) & f), V((befele(3) | fole(2)) & f & (Y < 92)))
p = (Y > 70) & (abs(X - 120) < 92)
ment('feny_piros', V((befele(1) | (fole(1) & (Y > 88))) & p & (Y > 76)), V((befele(4) | (fole(3) & (Y > 88))) & p & (Y > 76)))
bg = np.asarray(Image.open('tools/forras/kocsi_belul.png').convert('RGB')).astype(int)
for n in ('papa', 'nagyi'):
    k = np.asarray(Image.open(f'art/auto/{n}_kozel.png').convert('RGB').resize((240, 135), 0)).astype(int); m = np.abs(k - bg).sum(-1) > 0
    m[:, :80] = False; m[:, 160:] = False      # a sorompó és az ablak nem ő
    m = np.pad(m, 6, mode='edge'); fent = Y < (118 if n == 'papa' else 70)
    ment(n + '_kek', V((el(m, 1, 0, 1) | el(m, 0, -1, 1)) & fent), V((el(m, 1, 0, 3) | el(m, 0, -1, 2)) & fent))      # az ablak mögötte és mellette
    ment(n + '_piros', V(el(m, -1, 0, 1) & (Y > 30) & (Y < (135 if n == 'papa' else 70))), V(el(m, -1, 0, 3) & (Y > 30) & (Y < (135 if n == 'papa' else 70))))      # az autó eleje balra van
