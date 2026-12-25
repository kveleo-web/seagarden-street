"""Nagyi keze a vastag szendviccsel: a Pixelwrightban rajzolt kéz (nagyi_kez) és szendvics (szendvics_vastag) egy képen.
Futtatás a game/ mappából: python3 tools/szendvics.py <kez.png> <szendvics.png>
Kimenet: art/auto/nagyi_kez.png és a megharapott nagyi_kez_harapott.png (a zsírpapír a harapás mögött megmarad)."""
import sys
from PIL import Image, ImageDraw
kez, sz = (Image.open(p).convert('RGBA') for p in sys.argv[1:3])
BOR = {'9a644c', 'c08666', 'daa07c', 'e8b896'}
hx = lambda c: '%02x%02x%02x' % c[:3]
mk = {(x, y) for x in range(200) for y in range(160) if kez.getpixel((x, y))[3] and (hx(kez.getpixel((x, y))) in BOR and x > 70 and not (x < 80 and y < 100) or x > 138)}
papir = Image.new('L', sz.size); ImageDraw.Draw(papir).polygon([(14, 66), (24, 60), (40, 58), (60, 113), (34, 107), (18, 90)], fill=1)
for nev, harap in (('nagyi_kez', []), ('nagyi_kez_harapott', [(20, 27, 13), (23, 46, 13), (19, 62, 11), (40, 16, 11), (24, 78, 9)])):
    k = sz.copy()
    for hx_, hy, r in harap:
        for y in range(hy - r, hy + r + 1):
            for x in range(max(0, hx_ - r), hx_ + r + 1):
                if y >= 0 and (x - hx_) ** 2 + (y - hy) ** 2 <= r * r and y < 88:
                    k.putpixel((x, y), (210, 215, 204, 255) if papir.getpixel((x, y)) else (0, 0, 0, 0))
    # a kéz árnyéka csak a szendvicsre esik
    for x, y in mk:
        q = (x - 4, y + 3)
        if q not in mk and k.getpixel(q)[3]:
            c = k.getpixel(q); k.putpixel(q, tuple(int(a * b) for a, b in zip(c[:3], (.68, .6, .66))) + (255,))
    for q in mk: k.putpixel(q, kez.getpixel(q))
    k.save(f'art/auto/{nev}.png')
