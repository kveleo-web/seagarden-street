"""Foci a tévében (Virág, 2026-12-30): nyolc kocka a műsorlap végére (haz_teve.png, 40–47), saját rajz, kitalált csapatok (piros és fehér).
40–45: támadás a jobb szélen, 46–47: gól, háttérben integető lelátó.   python3 tools/tv_foci.py"""
from PIL import Image, ImageDraw
W, H = 88, 66
def lelato(d, y, k, karok):
    d.rectangle((0, 0, W, y), fill='#3c4458')
    for s in range(3):
        for i in range(24):
            x = i * 4 - 2 + (s % 2) * 2; yy = 2 + s * 6; c = ['#c84848', '#e8e0d0', '#5a6488', '#d0a878', '#7a4a58'][(i * 7 + s * 3) % 5]
            fel = karok and (i + s + k) % 3 != 0
            d.rectangle((x, yy + (0 if fel else 1), x + 1, yy + 1), fill='#d8a888'); d.rectangle((x - (1 if fel else 0), yy + 2, x + 2, yy + 4), fill=c)
    d.rectangle((0, y - 3, W, y), fill='#e8e4d8')
    for x in range(-(k * 3) % 22 - 22, W, 22): d.rectangle((x, y - 3, x + 9, y), fill='#c83c3c' if (x // 22) % 2 else '#34508c')      # palánk, felirat nélkül
def gyep(d, y, tol):
    d.rectangle((0, y, W, H), fill='#4a9448')
    for i in range(-1, 6): x = i * 24 - tol % 24; d.polygon([(x, H), (x + 12, H), (x + 18, y), (x + 9, y)], fill='#56a24e')
def jatekos(d, x, y, mez, nad, f, zok):
    d.rectangle((x - 4, y, x + 3, y), fill='#3a7840')      # árnyék
    l = [(-2, 1), (-3, 2), (-1, 0), (-2, 2)][f % 4]
    for q in l: d.rectangle((x + q, y - 4, x + q, y - 1), fill='#d8a080'); d.rectangle((x + q, y - 1, x + q + 1, y - 1), fill=zok)
    d.rectangle((x - 2, y - 6, x + 1, y - 4), fill=nad); d.rectangle((x - 2, y - 11, x + 1, y - 6), fill=mez); d.rectangle((x - 3 if f % 2 else x + 2, y - 10, x - 3 if f % 2 else x + 2, y - 7), fill='#d8a080')
    d.rectangle((x - 1, y - 14, x + 1, y - 12), fill='#d8a080'); d.rectangle((x - 1, y - 15, x + 1, y - 14), fill='#4a3028')
P, Q = ('#d03838', '#f0ece0', '#d03838'), ('#f0ece0', '#2c3860', '#f0ece0')
kep = []
for k in range(6):
    im = Image.new('RGB', (W, H)); d = ImageDraw.Draw(im); lelato(d, 22, k, False); gyep(d, 23, k * 4)
    d.line((0, 27, W, 27), fill='#d8e8d0')
    x = 34 + k; jatekos(d, x, 50, *P[:2], k, P[2]); b = [6, 8, 10, 9, 7, 6][k]; d.rectangle((x + b, 47, x + b + 1, 48), fill='#fffdf0')
    jatekos(d, x - 16 + k, 45, *Q[:2], k + 1, Q[2]); jatekos(d, 74 - k * 2, 40, *Q[:2], k + 2, Q[2]); jatekos(d, 60 - k, 60, *P[:2], k + 3, P[2]); jatekos(d, 12 - k, 60, *Q[:2], k, Q[2])
    kep.append(im)
for k in range(2):      # a kapu szemből; a labda a hálóban, előtte a két piros
    im = Image.new('RGB', (W, H)); d = ImageDraw.Draw(im); lelato(d, 22, k * 2, True); gyep(d, 23, 0)
    d.rectangle((20, 16, 68, 42), fill='#5c8468')
    for x in range(20, 69, 4): d.line((x, 16, x, 42), fill='#a8c0a8')
    for y in range(16, 43, 4): d.line((20, y, 68, y), fill='#a8c0a8')
    d.rectangle((18, 14, 19, 43), fill='#f8f6ec'); d.rectangle((69, 14, 70, 43), fill='#f8f6ec'); d.rectangle((18, 13, 70, 14), fill='#f8f6ec')
    d.rectangle((58, 22 + k, 60, 24 + k), fill='#fffdf0'); d.rectangle((56, 20 + k, 62, 20 + k), fill='#d8e4d0')
    d.rectangle((26, 40, 34, 42), fill='#3a7840'); d.rectangle((26, 38, 32, 40), fill='#d8b848'); d.rectangle((33, 38, 35, 40), fill='#d8a080'); d.rectangle((22, 39, 25, 40), fill='#2c3040')      # a kapus elvágódott
    for x, y, q in ((44, 58, 0), (54, 60, 1)):
        jatekos(d, x, y - (k ^ q), *P[:2], 0, P[2]); y -= k ^ q
        for s in (-1, 1): d.rectangle((x - 4 if s < 0 else x + 3, y - 15, x - 4 if s < 0 else x + 3, y - 10), fill='#d8a080')
    kep.append(im)
for ut, m in (('art/dupla/haz_teve.png', 2), ('art/haz/haz_teve.png', 1)):
    a = Image.open(ut).convert('RGBA').crop((0, 0, 40 * 44 * m, 33 * m)); o = Image.new('RGBA', (48 * 44 * m, 33 * m)); o.paste(a, (0, 0))
    for i, im in enumerate(kep):
        im = im.convert('RGBA'); o.paste(im if m == 2 else im.resize((44, 33), 0), ((40 + i) * 44 * m, 0))
    o.save(ut)
