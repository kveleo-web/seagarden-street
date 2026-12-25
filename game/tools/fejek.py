"""Fejrészletek a sablonfigurákra, hogy ne legyen mind egyforma (1. fejezet, 2026-12-25).
óvónő: konty; őr: tányérsapka ellenzővel; vevo_a: kalap; ovis_b: két copf.
Képkockánként a haj helyét keresi meg, így a részlet együtt mozog a fejjel, és nem válik le.
Futtatás a game/ mappából, az atszinez.py után: python3 tools/fejek.py"""
from PIL import Image

def hx(s): return tuple(int(s[i:i+2], 16) for i in (0, 2, 4))
OL = hx('1d1922')

def haj_doboz(px, x0, fw, h, hajszin):
    top = None
    for y in range(h):
        if any(px[x, y][3] for x in range(x0, x0 + fw)):
            top = y; break
    if top is None: return None
    pts = [(x, y) for y in range(top, min(top + 14, h)) for x in range(x0, x0 + fw) if px[x, y][3] and px[x, y][:3] in hajszin]
    if not pts: return None
    return min(p[0] for p in pts), max(p[0] for p in pts), min(p[1] for p in pts), max(p[1] for p in pts)

def folt(px, pts, szin, x0, fw, h):
    """kitölt, és körvonalat húz köré ott, ahol átlátszó a kép"""
    s = set(pts)
    for (x, y) in pts:
        if x0 <= x < x0 + fw and 0 <= y < h: px[x, y] = szin(x, y) + (255,)
    for (x, y) in pts:
        for dx, dy in ((1,0),(-1,0),(0,1),(0,-1)):
            q = (x + dx, y + dy)
            if q not in s and x0 <= q[0] < x0 + fw and 0 <= q[1] < h and px[q][3] == 0:
                px[q] = OL + (255,)

def fut(nev, fw, hajszin, rajz, forras=None):
    im = Image.open(f'art/fejezet1/{forras or nev}.png').convert('RGBA'); px = im.load()
    hs = {hx(c) for c in hajszin}
    for f in range(im.width // fw):
        x0 = f * fw
        d = haj_doboz(px, x0, fw, im.height, hs)
        if d: rajz(px, x0, fw, im.height, *d)
    im.save(f'art/fejezet1/{nev}.png')

def konty(px, x0, fw, h, minx, maxx, miny, maxy):
    # kerek konty a tarkón: 4×4, levágott sarkokkal, egy fénypont
    cx, cy = minx - 2, miny + 2
    pts = [(x, y) for x in range(cx - 1, cx + 3) for y in range(cy - 1, cy + 3) if not (x in (cx - 1, cx + 2) and y in (cy - 1, cy + 2))]
    folt(px, pts, lambda x, y: hx('5a4938') if (x, y) == (cx, cy) else hx('43362a'), x0, fw, h)

def sapka(px, x0, fw, h, minx, maxx, miny, maxy):
    pts = [(x, y) for x in range(minx, maxx + 2) for y in range(miny - 2, miny + 2) if not (y == miny - 2 and x in (minx, maxx + 1))]
    folt(px, pts, lambda x, y: hx('2e3a54') if y == miny - 2 else hx('22283e'), x0, fw, h)
    folt(px, [(x, miny + 2) for x in range(maxx - 1, maxx + 4)], lambda x, y: hx('141618'), x0, fw, h)
    if 0 <= miny - 1 < h: px[maxx - 2, miny - 1] = hx('c9a65a') + (255,)   # jelvény

def kalap(px, x0, fw, h, minx, maxx, miny, maxy):
    pts = [(x, y) for x in range(minx + 1, maxx) for y in range(miny - 3, miny + 1)]
    pts += [(x, miny + 1) for x in range(minx - 2, maxx + 3)]
    folt(px, pts, lambda x, y: hx('7a5a44') if y == miny + 1 else (hx('5a4034') if y < miny - 1 else hx('3a2a26')), x0, fw, h)

def copf(px, x0, fw, h, minx, maxx, miny, maxy):
    # copf a tarkón, lefelé ívelve
    pts = [(minx - 1, miny + 3), (minx - 2, miny + 3), (minx - 1, miny + 4), (minx - 2, miny + 4), (minx - 3, miny + 4), (minx - 2, miny + 5), (minx - 3, miny + 5), (minx - 3, miny + 6)]
    folt(px, pts, lambda x, y: hx('43362a') if y == miny + 3 else hx('2c241e'), x0, fw, h)
    px[minx, miny + 4] = hx('c23446') + (255,)   # hajgumi

fut('ovono', 64, ['2c241e', '43362a', '5a4938', '6e5a46'], konty)
fut('or', 64, ['43362a', '5a4938', '2c241e'], sapka, 'or_alap')   # az or.png nem átszínezésből jön, ezért az alapból indul
fut('vevo_a', 64, ['6e6a66', '8e8a84', 'aeaaa2', 'c8c4bc'], kalap)
fut('ovis_b', 48, ['43362a', '2c241e', '5a4938', '1c1816'], copf)
print('kész')
