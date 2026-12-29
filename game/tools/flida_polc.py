"""FLIDA: a polcok hátrébb húzódnak, hogy az emberek legyenek elöl (önkritika, 2026-12-29).
A polcok közt mély árnyék, a termékek nagyobb, nyugodtabb színfoltok, a fejlécben rendes felirat az üres fehér téglalap helyett.
Egyszer fut, a mentett eredetiből: python3 tools/flida_polc.py <eredetik mappája>"""
import sys
from collections import Counter
from PIL import Image

POLC = [(254, 339, "HAAR"), (350, 435, "DUFT"), (446, 531, "HAUT")]      # szélek és a cégér szava
DESZKA = [149, 167, 185, 203]
BETU = {"H": "101 101 111 101 101", "A": "010 101 111 101 101", "R": "110 101 110 101 101", "D": "110 101 101 101 110",
        "U": "101 101 101 101 111", "F": "111 100 110 100 100", "T": "111 010 010 010 010"}

def kev(a, b, u):
    return tuple(round(x + (y - x) * u) for x, y in zip(a[:3], b[:3])) + (255,)

def fest(nev, honnan):
    im = Image.open(f"{honnan}/{nev}").convert("RGBA")
    p = im.load()
    vil = "fenyes" in nev
    arny = [(92, 58, 58), (120, 80, 68), (146, 102, 78)] if vil else [(66, 42, 46), (86, 58, 52), (106, 74, 60)]
    for x0, x1, szo in POLC:
        szin = Counter(p[x, y] for x in range(x0 + 2, x1 - 2) for y in range(130, 204) if p[x, y][3] and min(p[x, y][:3]) > 140 or sum(p[x, y][:3]) > 560)
        hat = {c for c, n in szin.most_common(6) if n > 60 and c[0] - c[2] > 30}
        fej = Counter(p[x, y] for x in range(x0, x1) for y in range(120, 129) if p[x, y][3]).most_common(1)
        if not fej:
            continue
        fej = fej[0][0]
        for y in range(121, 128):      # a fejléc
            for x in range(x0 + 1, x1 - 1):
                if p[x, y][3] and p[x, y] != fej and sum(p[x, y][:3]) > 520:
                    p[x, y] = fej
        bx = (x0 + x1) // 2 - len(szo) * 3
        for i, b in enumerate(szo):
            for r, sor in enumerate(BETU[b].split()):
                for k, c in enumerate(sor):
                    if c == "1":
                        p[bx + i * 6 + k, 122 + r] = (255, 238, 206, 255)
        elozo = 129
        for d in DESZKA:
            termek = {(x, y) for x in range(x0 + 2, x1 - 2) for y in range(elozo + 1, d) if p[x, y] not in hat}
            cimke = {(x, y) for x in range(x0 + 2, x1 - 2) for y in range(elozo + 1, d)      # világos címke: fölötte is, alatta is áru van
                     if p[x, y] in hat and any((x, y - k) in termek for k in range(1, 6)) and any((x, y + k) in termek for k in range(1, 6))}
            for y in range(elozo + 1, d):
                m = y - elozo - 1
                a = arny[0] if m < 5 else arny[1] if m < 10 else arny[2]
                for x in range(x0 + 2, x1 - 2):
                    c = p[x, y]
                    if not c[3]:
                        continue
                    if (x, y) in cimke:
                        p[x, y] = kev(c, a, 0.42)
                    elif c in hat:
                        p[x, y] = a + (255,)
                    elif sum(c[:3]) > 640:
                        p[x, y] = kev(c, a, 0.5)
                    else:
                        p[x, y] = kev(c, arny[1], 0.3 if vil else 0.24)
            elozo = d
    im.save(f"art/fejezet1/{nev}")

for n in ("flida_este.png", "flida_fenyes.png"):
    fest(n, sys.argv[1])
