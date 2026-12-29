"""Egy rajzon belül egyforma lépcsőzés (Virág, 2026-12-29: „egész terjedelemben ellenőrizd”): végigjárja az összes képet 32×32-es ablakokban,
és kiírja azokat, amelyeken az egyik rész két képpontos kockákból áll, a többi meg egyesekből. Futtatás a game/ mappából: python3 tools/lepcso_mero.py [mappa…]"""
import sys, glob, numpy as np
from PIL import Image
from concurrent.futures import ProcessPoolExecutor
A = 32
def durva(b):      # 1: minden él páros rácson (2x), 0: van egyes, None: túl kevés él
    ki = []
    for x in (np.abs(np.diff(b, axis=1)).max(-1) > 24, (np.abs(np.diff(b, axis=0)).max(-1) > 24).T):
        s = x.sum(0); n = s.sum()
        if (s > 0).sum() < 5 or n < 40: return None
        ki.append(max(s[0::2].sum(), s[1::2].sum()) / n)
    return min(ki)
def egy(f):
    try: im = Image.open(f).convert('RGBA')
    except Exception: return
    a = np.asarray(im).astype(int); a = a * (a[..., 3:] > 0); r = []; n = 0
    for y in range(0, a.shape[0] - A // 2, A // 2):
        for x in range(0, a.shape[1] - A // 2, A // 2):
            d = durva(a[y:y + A, x:x + A])
            if d is not None: n += 1; r += [(x, y)] if d > .97 else []
    if n > 5 and .015 < len(r) / n < .9: return len(r) / n, f, n, r[:6]
if __name__ == '__main__':
    F = [f for m in (sys.argv[1:] or ['art']) for f in glob.glob(m + '/**/*.png', recursive=True)]
    with ProcessPoolExecutor() as e: t = [q for q in e.map(egy, F) if q]
    for q in sorted(t, key=lambda q: -q[0]): print(f'{q[0]:.0%} {q[1]} ({q[2]} ablak) {q[3]}')
    print(len(F), 'kép,', len(t), 'vegyes')
