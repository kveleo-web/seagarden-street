"""Kiveszi a körvonalat: a formákat csak a színfoltok és a fény választja el egymástól.

A lagyit.py után fut. Felismeri az általa rajzolt szélszíneket (egy másik képszín
sotetit()-je), és a szélső képpontokat a mellettük lévő anyag színére festi, így a
figura mérete nem változik. Ahol két testrész ugyanabból az anyagból ér össze
(karon a ruha, láb a láb előtt), egy leheletnyi árnyék marad, hogy ne folyjanak össze.

Futtatás a game/ mappából:  python3 tools/kontur_nelkul.py kép.png [...]
"""
import sys
from collections import Counter

from PIL import Image

from lagyit import SZOMSZED4, SZOMSZED8, sotetit

POTLEK = (48, 44, 56)
ARNYEK = 0.86


def kivesz(ut):
    im = Image.open(ut).convert('RGBA')
    w, h = im.size
    px = im.load()
    szinek = {c[:3] for _, c in im.getcolors(1 << 24) if c[3] > 0}
    szel = {sotetit(c) for c in szinek} & szinek
    szel.add(POTLEK)
    teendo = {(x, y) for y in range(h) for x in range(w)
              if px[x, y][3] > 0 and px[x, y][:3] in szel}
    db = len(teendo)

    def belso(x, y):
        return all(0 <= x + dx < w and 0 <= y + dy < h and px[x + dx, y + dy][3] > 0
                   for dx, dy in SZOMSZED8)

    benn = {p for p in teendo if belso(*p)}
    for kor in range(8):
        uj = {}
        for (x, y) in teendo:
            sz = Counter()
            for dx, dy in SZOMSZED4 if kor == 0 else SZOMSZED8:
                n = (x + dx, y + dy)
                if 0 <= n[0] < w and 0 <= n[1] < h and n not in teendo and px[n][3] > 0:
                    sz[px[n][:3]] += 1
            if sz:
                uj[(x, y)] = min(sz.items(), key=lambda kv: (-kv[1], sum(kv[0])))[0]
        for p, c in uj.items():
            if p in benn:
                c = tuple(int(v * ARNYEK) for v in c)
            px[p] = c + (px[p][3],)
        teendo -= set(uj)
        if not teendo or not uj:
            break
    im.save(ut)
    return db


if __name__ == '__main__':
    for ut in sys.argv[1:]:
        print(f'{ut}: {kivesz(ut)} körvonal-pixel kivéve')
