"""Szabályos vetett árnyék (Virág, 2026-12-30: „az árnyékok legyenek matematikailag szabályosak az egész játékban, ne esetlegesek”).
A nap jobbról, elölről süt, mindig ugyanonnan: amíg a fény egyet esik, FERDE-nyit megy balra. Ugyanez a dőlés van a házfalak árnyékhatárán.
A földön a tárgy valódi körvonala fekszik el: a h magas pont árnyéka FERDE * h-val balra, LAPOS * h-val lejjebb van. A földet előbb végig fényben kell megfesteni."""
import numpy as np
from PIL import Image
FERDE, LAPOS = .42, .28
H = lambda s: tuple(int(s[i:i + 2], 16) for i in (0, 2, 4))
SZINEK = {H(a): H(b) for a, b in (('c8b08e', '8e7c80'), ('d4bc94', '8c7a72'), ('b49c74', '7c6e68'), ('9a8462', '6a5e5c'), ('7a8a4c', '54663c'), ('6a7a44', '4c5e44'), ('8c9a4c', '4c5e44'), ('8a9650', '5a7048'), ('a8a858', '66764a'), ('8c7e7c', '625c6c'), ('86807e', '5e5868'), ('827674', '5a5462'), ('6c6468', '504a5a'), ('c4ac84', '8a7a70'), ('b8a484', '7c6c68'))}
def maszk(szil, h, y0=198):
    """szil: 2D igaz/hamis tömb, ahol valami áll (y0 fölött). Vissza: 2D tömb, ahol a földön árnyék van."""
    w = szil.shape[1]; ki = np.zeros((h, w), bool); s = szil[:y0].astype(float)
    for y in range(y0, h):
        a, b = (y - y0) / LAPOS, (y - y0 + 1) / LAPOS; f = lambda v: max(0, round(y0 - v)); ya, yb = f(b), max(f(a), f(b) + 1)
        if y0 - a <= 0: break
        sor = s[ya:yb].mean(0) >= .5; x = np.minimum(np.arange(w) + round(FERDE * (a + b) / 2), w - 1); ki[y] = sor[x]
    for _ in range(2):      # magányos képpont ne maradjon
        p = np.pad(ki, 1, mode='edge').astype(int); n = sum(p[1 + i:h + 1 + i, 1 + j:w + 1 + j] for i in (-1, 0, 1) for j in (-1, 0, 1)); m = n >= 5; m[:y0] = False; ki = m
    return ki
def tiszta(m, kicsi=70):
    """nyugodt szélek, szétszórt pöttyök nélkül: kisimítja a cakkot, és eltünteti a kis magányos foltokat (árnyékot és fényt is)"""
    from scipy.ndimage import label, uniform_filter
    for _ in range(3): m = uniform_filter(m.astype(float), (3, 7), mode='nearest') > .5
    for igaz in (True, False):
        l, n = label(m == igaz); db = np.bincount(l.ravel()); m = np.where((db[l] < kicsi) & (l > 0), not igaz, m)
    return m
def rud(m, x, w, y, mag):
    """vékony oszlop árnyéka a saját talpától: x a bal széle, w a szélessége, y a talpa, mag a magassága"""
    for j in range(int(mag * LAPOS)):
        a, b = round(x - FERDE * (j + 1) / LAPOS), round(x - FERDE * j / LAPOS) + w
        if y + j < m.shape[0]: m[y + j, max(0, a):max(0, b)] = True
def vet(im, m, x0=0, x1=None):
    """a kép földjét az árnyékos színekre váltja, ahol az m igaz"""
    a = np.array(im); al = a[..., :3].copy(); x1 = x1 or a.shape[1]; t = np.zeros_like(m); t[:, x0:x1] = m[:, x0:x1]
    for q, z in SZINEK.items(): a[..., :3][t & (al == q).all(2)] = z
    return Image.fromarray(a).copy()
def fenybe(im, x0, x1, y0=198):
    """vissza: az árnyékos színekből megint napfényes föld lesz"""
    a = np.array(im); b = a[y0:, x0:x1, :3]; r = b.copy()
    for q, z in (('8e7c80', 'c8b08e'), ('4c5e44', '8c9a4c'), ('625c6c', '8c7e7c'), ('504a5a', '6c6468'), ('66764a', 'a8a858'), ('5a7048', '8a9650')): b[(r == H(q)).all(2)] = H(z)
    return Image.fromarray(a).copy()
