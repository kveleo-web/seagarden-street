"""Durva fekete körvonal helyett színes körvonal (selout).

Minden körvonal-pixel (#1d1922) a mellette lévő anyag színének egy sötétebb
árnyalatát kapja, így a figura és a tárgy széle a saját színéből sötétül, nem
egy egyforma fekete vonal fut körbe. Többször is futtatható: ha már nincs
körvonalszín a képen, nem változtat semmit.

Futtatás a game/ mappából:  python3 tools/lagyit.py [kép.png ...]
Paraméter nélkül az art/ összes PNG-jén végigmegy.
"""
import glob
import sys
from collections import Counter

from PIL import Image

KORVONAL = (29, 25, 34)
SZOMSZED4 = [(1, 0), (-1, 0), (0, 1), (0, -1)]
SZOMSZED8 = SZOMSZED4 + [(1, 1), (1, -1), (-1, 1), (-1, -1)]


def sotetit(c):
    r, g, b = c
    # kb. 45%-kal sötétebb, enyhén hidegebb, hogy ne legyen sáros barna
    return (int(r * 0.52), int(g * 0.52 + 2), int(b * 0.56 + 6))


def lagyit(ut):
    im = Image.open(ut).convert('RGBA')
    w, h = im.size
    px = im.load()
    teendo = {(x, y) for y in range(h) for x in range(w)
              if px[x, y][3] > 0 and px[x, y][:3] == KORVONAL}
    if not teendo:
        return 0
    db = len(teendo)
    # rétegenként haladunk kifelé az anyagtól; amit nem ér el semmi, az a végén is színt kap
    for kor, szomszed in enumerate((SZOMSZED4, SZOMSZED8, SZOMSZED8, SZOMSZED8, SZOMSZED8, SZOMSZED8)):
        uj = {}
        for (x, y) in teendo:
            szinek = Counter()
            for dx, dy in szomszed:
                nx, ny = x + dx, y + dy
                if 0 <= nx < w and 0 <= ny < h and (nx, ny) not in teendo:
                    p = px[nx, ny]
                    if p[3] > 0:
                        szinek[p[:3]] += 1
            if szinek:
                # a legsötétebb gyakori szomszéd: a forma árnyékos oldala adja a szélt
                jelolt = sorted(szinek.items(), key=lambda kv: (-kv[1], sum(kv[0])))[:2]
                alap = min((c for c, _ in jelolt), key=sum)
                # az első kör az anyag mellett sötétít, a többi a már sötétített szélt viszi tovább
                uj[(x, y)] = sotetit(alap) if kor == 0 else alap
        for (x, y), c in uj.items():
            px[x, y] = c + (px[x, y][3],)
        teendo -= set(uj)
        if not teendo:
            break
    for (x, y) in teendo:
        px[x, y] = (48, 44, 56, px[x, y][3])
    im.save(ut)
    return db


if __name__ == '__main__':
    utak = sys.argv[1:] or sorted(glob.glob('art/**/*.png', recursive=True))
    for ut in utak:
        n = lagyit(ut)
        if n:
            print(f'{ut}: {n} körvonal-pixel átszínezve')
