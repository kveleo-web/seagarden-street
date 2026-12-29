"""A könyvbe ragasztott képek (Virág, 2026-12-29): a játék saját jeleneteiből kivágva, a könyv rácsán, nagyítás nélkül; fehér szélű, megfakult papírképek.
-> art/kozben/konyv_kep.png: 160×160-as kockák. Futtatás a game/ mappából: python3 tools/konyv_kepek.py"""
from PIL import Image
def be(f, ki=1): i = Image.open(f).convert('RGBA'); return i.resize((i.width // ki, i.height // ki), 0)
def babak():
    b = be('art/dupla/haz_babak.png'); o = be('art/dupla/haz_metszet.png').crop((520, 255, 650, 345)); n = b.width // 16; r = o.copy()
    for i, (k, x, y) in enumerate(((0, 2, 46), (4, 30, 49), (6, 58, 45), (8, 85, 48), (14, 106, 46), (2, 16, 4), (12, 48, 2), (10, 78, 5))): 
        d = b.crop((k * n, 0, k * n + n, 40)); r.paste(d, (x, y), d)
    return r
K = [be('art/auto/nagyi_kozel.png', 2).crop((58, 0, 176, 92)), be('art/fejezet1/ovi_kint.png').crop((104, 74, 196, 210)), be('art/snitt/teszter.png').crop((0, 0, 124, 84)),
     be('art/fejezet1/otthon_konyha_rajz.png').crop((208, 30, 356, 142 + 72)).crop((0, 74, 148, 184)), be('art/dupla/haz_metszet.png').crop((398, 78, 496, 214)), babak(), be('art/haz/krampi_rajz.png')]
o = Image.new('RGBA', (160 * len(K), 160))
for i, k in enumerate(K):
    w, h = k.size; p = Image.new('RGBA', (w + 12, h + 12), (236, 230, 214, 255)); q = k.load()
    for y in range(h):
        for x in range(w):      # megfakult: kevesebb kontraszt, melegebb
            r, g, b, a = q[x, y]
            if not a: q[x, y] = (201, 188, 160, 255); continue
            if i != 6: l = .3 * r + .59 * g + .11 * b; q[x, y] = tuple(int(min(255, (l + (c - l) * .78) * .84 + e)) for c, e in ((r, 30), (g, 24), (b, 14))) + (255,)
    p.paste(k, (6, 6), k); z = p.load()
    for x in range(w + 12): z[x, h + 11] = (196, 186, 164, 255)
    for y in range(h + 12): z[w + 11, y] = (208, 198, 176, 255)
    for x in range(3): z[w + 11 - x, 0] = z[w + 11, x] = (0, 0, 0, 0)      # sarkai kopottak
    for x in range(28):      # ragasztócsík
        for y in range(9): X = w // 2 - 8 + x + (y % 3 == 0) * (1 if x in (0, 27) else 0); z[min(w + 11, X), y] = tuple(int(c * .45 + d * .55) for c, d in zip(z[min(w + 11, X), y][:3], (222, 206, 150))) + (255,)
    o.paste(p, (i * 160, 0))
    print(i, p.size)
o.save('art/kozben/konyv_kep.png', optimize=True)
