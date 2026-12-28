"""A ház kis metszetéről leveszi a rasztert: ahol két-három szín sakktáblásan váltakozik, a környék többségi színe marad (Virág, 2026-12-28).
A tárgyak, tapétaminták, csillagok maradnak, mert ott nincs sakktábla. Egyszer futott; az eredetik: tools/forras/keptar/. python3 tools/haz_simit.py"""
import os, shutil
from collections import Counter
from PIL import Image
for n in ('haz_metszet',):
    er = f'tools/forras/keptar/{n}_raszteres.png'
    if not os.path.exists(er): shutil.copy(f'art/haz/{n}.png', er)
    im = Image.open(er).convert('RGBA'); w, h = im.size; p = im.load(); o = im.copy(); q = o.load()
    def el(x, y):      # sakktáblás-e: a pont más, mint a négy szomszédja, vagy a pont szomszédai egymással egyeznek és tőle eltérnek
        c = p[x, y]; s = [p[x + a, y + b] for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1)) if 0 <= x + a < w and 0 <= y + b < h]; return sum(t != c for t in s) >= 3
    E = [[el(x, y) and p[x, y][3] > 0 for x in range(w)] for y in range(h)]
    # összegtábla
    T = [[0] * (w + 1) for _ in range(h + 1)]
    for y in range(h):
        for x in range(w): T[y + 1][x + 1] = E[y][x] + T[y][x + 1] + T[y + 1][x] - T[y][x]
    db = 0
    for y in range(h):
        for x in range(w):
            if n == 'haz_metszet' and y > 118: continue
            f = x // 480 * 480; x0, x1, y0, y1 = max(f, x - 4), min(f + 480, x + 5), max(0, y - 2), min(h, y + 3)
            if (T[y1][x1] - T[y0][x1] - T[y1][x0] + T[y0][x0]) / ((x1 - x0) * (y1 - y0)) > .12:
                k = Counter(p[a, b] for a in range(x0, x1) for b in range(y0, y1)); (c, m), *m2 = k.most_common(3)
                ketto = {c, m2[0][0]} if m2 else {c}
                if p[x, y] in ketto and p[x, y] != c and E[y][x]: q[x, y] = c; db += 1
    o.save(f'art/haz/{n}.png'); print(n, db)
