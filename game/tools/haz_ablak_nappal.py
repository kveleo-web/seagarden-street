# A földszinti ablak nappal: a metszet éjszakai üvegére kerülő kis kép, kicsiben és nagyban (haz.gd, szombat). Futtatás: python3 tools/haz_ablak_nappal.py
from PIL import Image
EJ = {1: {'32354b'}, 2: {'26283e', '1e2032', '30324c', '22233a'}}
h = lambda s: tuple(int(s[i:i + 2], 16) for i in (0, 2, 4)) + (255,)
for forras, cel, k in [('art/haz/haz_metszet.png', 'art/haz/haz_ablak_nappal.png', 1), ('art/dupla/haz_metszet.png', 'art/dupla/haz_ablak_nappal.png', 2)]:
    a = Image.open(forras).convert('RGBA').crop([v * k for v in (224, 206, 258, 234)])
    o = Image.new('RGBA', a.size)
    for y in range(a.height):
        for x in range(a.width):
            p = a.getpixel((x, y))
            szin = '%02x%02x%02x' % p[:3]
            # a csillagok is üvegen vannak: magányos világos pont, körülötte éjszaka
            korul = [a.getpixel((x + i, y + j))[:3] for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1)) if 0 <= x + i < a.width and 0 <= y + j < a.height]
            if szin not in EJ[k] and not (y < a.height * .6 and sum('%02x%02x%02x' % c in EJ[k] for c in korul) >= 3):
                continue
            u, v = x / k, y / k
            domb = 15.5 + abs(u - 22) * .16 + (.5 if int(u) % 5 < 2 else 0)
            felho = (5 <= v < 8 and 9 + (v < 6) * 3 <= u < 19 - (v >= 7) * 2) or (9 <= v < 11 and 20 <= u < 28 - (v >= 10) * 3)
            o.putpixel((x, y), h('dfe4e0' if felho else '9db8cc' if v < 9 else 'b4cbd4' if v < domb else '7d9a58' if v < domb + 3 else '5f8048'))
    o.save(cel)
