"""A kantin többi vendége: pixelenként rajzolt ülő figurák, Bluem-minőségben (Virág, 2026-12-24).
Két méret a távolság szerint (közép: kb. 3/4-es, hátsó sor: kb. 3/5-ös), szemből és háttal.
Minden figura egy összefüggő folt: a fej, a nyak és a vállak egyben vannak.
"""
import numpy as np
from scipy import ndimage

KOZEP_SZEMBEN = """
.....OOOOOO.....
....OHHHHHHO....
...OHHHHHHHHO...
...OHHSSSSHHO...
...OHSESSESHO...
...OHSSSSSSHO...
...OHSSSmSSHO...
....OSSSSSSO....
.....OOSSOO.....
...OOTTTTTTOO...
..OTTTTTTTTTTO..
.OTTTTTTTTTTTTO.
.OTtTTTTTTTTtTO.
.OTtTTTTTTTTtTO.
.OTtTTTTTTTTtTO.
.OTtTTTTTTTTtTO.
.OTtTTTTTTTTtTO.
.OTtTTTTTTTTtTO.
.OTtTTTTTTTTtTO.
.OOOOOOOOOOOOOO.
"""
KOZEP_HATTAL = """
.....OOOOOO.....
....OHHHHHHO....
...OHHHHHHHHO...
...OHHHHHHHHO...
...OHHHHHHHHO...
...OHHHHHHHHO...
...OHHHHHHHHO...
....OHHHHHHO....
.....OSSSSO.....
...OOTTTTTTOO...
..OTTTTTTTTTTO..
.OTTTTTTTTTTTTO.
.OTtTTTTTTTTtTO.
.OTtTTTTTTTTtTO.
.OTtTTTTTTTTtTO.
.OTtTTTTTTTTtTO.
.OTtTTTTTTTTtTO.
.OTtTTTTTTTTtTO.
.OTtTTTTTTTTtTO.
.OOOOOOOOOOOOOO.
"""
KIS_SZEMBEN = """
....OOOO....
...OHHHHO...
..OHHHHHHO..
..OHESSEHO..
..OHSSSSHO..
...OSmSSO...
....OSSO....
..OOTTTTOO..
.OTTTTTTTTO.
.OTtTTTTtTO.
.OTtTTTTtTO.
.OTtTTTTtTO.
.OTtTTTTtTO.
.OOOOOOOOOO.
"""
KIS_HATTAL = """
....OOOO....
...OHHHHO...
..OHHHHHHO..
..OHHHHHHO..
..OHHHHHHO..
...OHHHHO...
....OSSO....
..OOTTTTOO..
.OTTTTTTTTO.
.OTtTTTTtTO.
.OTtTTTTtTO.
.OTtTTTTtTO.
.OTtTTTTtTO.
.OOOOOOOOOO.
"""

KIS_ALLO_HATTAL = """
....OOOO....
...OHHHHO...
..OHHHHHHO..
..OHHHHHHO..
..OHHHHHHO..
...OHHHHO...
....OSSO....
..OOTTTTOO..
.OTTTTTTTTO.
.OTtTTTTtTO.
.OTtTTTTtTO.
.OTtTTTTtTO.
.OTtTTTTtTO.
.OSTTTTTTSO.
.OOTTTTTTOO.
..OTTTTTTO..
..OLLLLLLO..
..OLLLOLLO..
..OLLLOLLO..
..OLLLOLLO..
..OLLLOLLO..
..OLLLOLLO..
..OLLLOLLO..
..OLLLOLLO..
..OKKKOKKKO.
..OOOOOOOOO.
"""

def _g(t):
    r = t.strip("\n").split("\n")
    assert len({len(x) for x in r}) == 1, [len(x) for x in r]
    return r

SABLON = {("kozep", True): _g(KOZEP_SZEMBEN), ("kozep", False): _g(KOZEP_HATTAL),
          ("kis", True): _g(KIS_SZEMBEN), ("kis", False): _g(KIS_HATTAL),
          ("kis_allo", False): _g(KIS_ALLO_HATTAL)}
NYAK_SOR = {"kozep": 8, "kis": 6, "kis_allo": 6}

def C(h):
    return np.array([int(h[i:i + 2], 16) for i in (0, 2, 4)], np.uint8)

def figura(meret, szemben, haj, bor, felso, hosszu_haj=False, nadrag="3a4250"):
    """RGBA tömb. haj, bor, felso: hex színek. Ellenfényben: az ablak mögöttük (szemből)
    vagy előttük (háttal) van, ezért a testük árnyékos, a körvonaluk tetején meleg fény fut."""
    g = [list(r) for r in SABLON[(meret, szemben)]]
    h, w = len(g), len(g[0])
    ny = NYAK_SOR[meret]
    if hosszu_haj:                     # a haj a vállra (szemből) vagy a hátra (háttal) omlik
        for y in range(ny - 1, ny + 5):
            for x in range(w):
                if szemben and x in (w // 2 - 5, w // 2 - 4, w // 2 + 3, w // 2 + 4) and g[y][x] != ".":
                    g[y][x] = "H"
                if not szemben and w // 2 - 2 <= x <= w // 2 + 1 and g[y][x] != ".":
                    g[y][x] = "H"
    sotet = lambda c, k: (c.astype(float) * k).astype(np.uint8)
    H_, S_, T_ = sotet(C(haj), 0.8), sotet(C(bor), 0.72 if szemben else 0.85), sotet(C(felso), 0.72)
    col = {"H": H_, "S": S_, "T": T_, "t": sotet(T_, 0.78), "L": sotet(C(nadrag), 0.8), "K": C("1a1a20"),
           "E": C("141418"), "m": sotet(C(bor), 0.55)}
    a = np.zeros((h, w, 4), np.uint8)
    for y in range(h):
        for x in range(w):
            c = g[y][x]
            if c == ".":
                continue
            if c == "O":
                base = H_ if y <= ny else T_
                a[y, x, :3] = (base.astype(float) * 0.74).astype(np.uint8)
            else:
                a[y, x, :3] = col[c]
            a[y, x, 3] = 255
    # meleg fénykontúr a fej és a vállak tetején (minden oszlop legfelső belső pixele)
    for x in range(w):
        ys_ = [y for y in range(h) if g[y][x] not in ".O"]
        if ys_:
            y0 = ys_[0]
            a[y0, x, :3] = np.clip(a[y0, x, :3].astype(float) * 1.35 + np.array([40, 26, 6]), 0, 255).astype(np.uint8)
    for y in range(h):                                     # és a vállak szélén
        for x in range(w):
            if g[y][x] == "T" and y > NYAK_SOR[meret] and (x == 0 or g[y][x - 1] == "O"):
                a[y, x, :3] = np.clip(a[y, x, :3].astype(float) * 1.25 + np.array([30, 18, 4]), 0, 255).astype(np.uint8)
    assert ndimage.label(a[..., 3] > 0)[1] == 1, "szétesett figura"
    return a
