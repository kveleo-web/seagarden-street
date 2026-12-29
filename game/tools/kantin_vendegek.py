"""A kantin hátsó asztalainál ülő öt ember: a háttérből (kantin_uj.png) kikerültek, külön lapon ülnek, három tartásban.
Kimenet: art/kantin/vendegek.png (5 sor, 3 oszlop, 64-es cella). A háttér tisztítása csak egyszer fut le. Futtatás a game/ mappából."""
import json, os, subprocess
from PIL import Image
H = lambda s: tuple(int(s[i:i + 2], 16) for i in (0, 2, 4))
P = 'art/kantin/kantin_uj.png'; im = Image.open(P).convert('RGB'); px = im.load()
if px[22, 175] in (H('4c7490'), H('2f5677')):      # még benne ülnek
    DOB = [(17, 38), (62, 82), (109, 131), (153, 174), (304, 326)]
    bent = lambda x: any(a <= x < b for a, b in DOB)
    LEV = {H(c) for c in 'a85a1e c25e36 802c1e 5c2018 3a1610 52363a 2e1f2c 45303e'.split()}
    for a, b in DOB:
        for x in range(a, b):
            fent = next((px[x, y] for y in range(150, 90, -1) if px[x, y] not in LEV and px[x, y] != H('263248')), H('2f5677'))      # a ház fala függőlegesen fut tovább
            if 69 < x < 74: fent = H('263248')      # ablakosztás
            for y in range(151, 173):
                if y < 166: px[x, y] = fent
                else: px[x, y] = H('263248') if 69 < x < 74 else H('1f3a5a')
            for y in range(173, 206):
                k = px[92, y]
                if not (y >= 188 and px[x, y] == H('263248')): px[x, y] = k
        for x in range(a, b):      # a bokor széle ne legyen vonalzós
            if not 69 < x < 74 and (x * 7 + a) % 5 < 3: px[x, 165] = H('1f3a5a')
    for y in range(147, 169):      # a jobb oldali fa törzse
        for x in range(319, 323): px[x, y] = H('3a1f2c' if x == 319 else '2e1f2c')
    for x0, x1 in ((33, 66), (125, 158), (321, 350)):      # az asztal széle, ahol a kezük volt
        for x in range(x0, x1):
            for y, c in ((181, 'aec6c0'), (182, 'aec6c0'), (183, '5b8a94')): px[x, y] = px[(x0 + x1) // 2, y]
    im.save(P)
NEV = ['vendeg_%s_ul' % c for c in 'abcde']
subprocess.run(['node', 'tools/figurak.js', '/tmp/kv.json'], env={**os.environ, 'CSAK': ','.join(NEV)}, check=True)
d = json.load(open('/tmp/kv.json')); ki = Image.new('RGBA', (64 * 3, 64 * 5)); q = ki.load(); KOD = H('2f5677')
for j, n in enumerate(NEV):
    for k in range(3):
        for p, c in d[n][k].items():
            x, y = map(int, p.split(',')); c = H(c); q[k * 64 + x, j * 64 + y] = tuple(round(a + (b - a) * .3) for a, b in zip(c, KOD)) + (255,)      # hátrébb ülnek: egy réteg pára
ki.save('art/kantin/vendegek.png')
