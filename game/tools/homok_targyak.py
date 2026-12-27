"""A homokvár tárgylapja: a kéz és apu ásója kikerült, a kis lapát ferdén is egész, a vizes homok sötétebb (Virág, 2026-12-27).
Futtatás a game/ mappából, egyszer; a régi lapból dolgozik."""
from PIL import Image
f = 'art/intermezzo/homok_targyak.png'
i = Image.open(f).convert('RGBA'); p = i.load(); W = i.width
for y in range(130):
    for x in range(140, W):
        q = p[x, y]
        lapat = x < 200 and q[3] and q[0] > 130 and q[1] < 110 and q[2] < 115 and q[0] - q[1] > 80
        if not lapat: p[x, y] = (0, 0, 0, 0)
SAV = ['fffbe6', 'ecdeb8', 'ecdeb8', 'd8c596', 'c98a52', 'a5693f', 'a5693f', '7a4a2e']
for n in range(48):                      # a nyél: 2:1 lépcsőben, felül világos, alul barna
    x = 188 + n; y0 = 46 + n // 2 + (1 if n in (0, 47) else 0)
    for k, c in enumerate(SAV):
        if n in (0, 47) and k > 5: continue
        if y0 + k < 130: p[x, y0 + k] = tuple(int(c[a:a + 2], 16) for a in (0, 2, 4)) + (255,)
for y in range(90):                      # teli vödör vizes homokkal
    for x in range(70):
        q = p[70 + x, y]
        homok = q[3] and y < 34 and q[1] > 140 and q[0] - q[1] < 60
        p[270 + x, y] = tuple(int(a * .55 + b * .45) - 22 for a, b in zip(q[:3], (0x6e, 0x64, 0x50))) + (255,) if homok else q
i.save(f)
