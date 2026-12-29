"""A határőr szarvas alakja közelről, az oldalablakhoz (scripts/hatul.gd). Sosem fordul oldalra: a szörny árnya szemből álló őrré olvad (Virág, 2026-12-28).
art/auto/szorny_kozel.png: 10×15 kocka, 320×191 (0-47 séta, 48-149 összehúzódik); or_szembol.png: az őr ugyanebben a cellában;
or_alak.png: két távolságkép egymás mellett (az utolsó kocka és az őr körvonala), a köztes alakot ezekből számolja a para_mogott.gdshader.
Futtatás a game/ mappából: CSAK=or_arny_oriasi node tools/figurak.js /tmp/f.json && python3 tools/szorny_kozel.py /tmp/f.json"""
import json, sys
from PIL import Image
import numpy as np
W, H = 400, 191
BAL, SZ, OSZLOP, TUK = 50, 320, 10, 259      # a kivágás bal széle és szélessége; a tükrözött cellában itt a test közepe (ORKOZEP)
# Emberként ugyanakkora, mint a szemközti arckép (Virág, 2026-12-27: „szemből és oldalról tök más arányú”): 1.3-szoros, a sapka teteje helyben marad.
NAGY, KOZEP = 1.3, (111, 48)

def nagyit(q, m):
    P = {tuple(map(int, p.split(','))): c for p, c in q.items()}; r = {}
    for y in range(H):
        for x in range(W):
            c = P.get((int((x - KOZEP[0]) / m + KOZEP[0] + .5), int((y - KOZEP[1]) / m + KOZEP[1] + .5)))
            if c: r[f'{x},{y}'] = c
    return r

def kozep(P):
    te = min(y for _, y in P); s = [x for x, y in P if te + 12 < y < te + 50]
    return (min(s) + max(s)) / 2, te

def kockas(kep):      # ugyanaz a kétszeres képpont, mint az arcoké (Virág, 2026-12-29: ne legyen elkerekített)
    a = np.asarray(kep); h, w = a.shape[0] // 2 + a.shape[0] % 2, a.shape[1] // 2; o = np.zeros((h * 2, w * 2, 4), np.uint8)
    for y in range(h):
        for x in range(w):
            q = [tuple(int(v) for v in c) for c in a[y * 2:y * 2 + 2, x * 2:x * 2 + 2].reshape(-1, 4) if c[3] > 128]
            if len(q) * 2 >= a[y * 2:y * 2 + 2, x * 2:x * 2 + 2].size // 4:
                e = [c for c in q if c[0] > 130]; o[y * 2:y * 2 + 2, x * 2:x * 2 + 2] = max(e or q, key=q.count)      # a szeme fénye megmarad
    return Image.fromarray(o[:a.shape[0]])

k = json.load(open(sys.argv[1]))['or_arny_oriasi']; N = len(k)
# az őr szemből, a cellában ott, ahol állni fog
elol = Image.open('art/auto/hatar_or_kozel.png').convert('RGBA'); or_ = Image.new('RGBA', (SZ, H)); or_.paste(elol, (135 - 240 + TUK, 29))
P = [(SZ - 1 - x + BAL, y) for y in range(H) for x in range(SZ) if or_.getpixel((x, y))[3] > 128]; CEL = kozep(P)
ki = Image.new('RGBA', (SZ * OSZLOP, H * -(-N // OSZLOP)))
for n, q in enumerate(k):
    i = n / 3
    e = min(1, max(0, (i - 26) / 22)); e = e * e * (3 - 2 * e)
    if e: q = nagyit(q, 1 + (NAGY - 1) * e)
    if i > 36:      # odaigazodik, ahol emberként állni fog
        t = [tuple(map(int, p.split(','))) for p in q]; kx, te = kozep(t); f = min(1, (i - 36) / 12); f = f * f * (3 - 2 * f)
        dx, dy = round((CEL[0] - kx) * f), round((CEL[1] - te) * f); r = {}
        for (x, y), c in zip(t, q.values()):
            for g in (range(max(0, y + dy), H) if y == H - 1 else [y + dy]):
                if 0 <= g < H: r[f'{x + dx},{g}'] = c
        q = r
    kep = Image.new('RGBA', (SZ, H)); px = kep.load(); xs = []
    for p, c in q.items():
        x, y = map(int, p.split(',')); x -= BAL; xs.append(x); px[x, y] = tuple(int(c[j:j + 2], 16) for j in (0, 2, 4)) + (255,)
    assert min(xs) > 0 and max(xs) < SZ - 1, (n, min(xs), max(xs))
    kep = kockas(kep); ki.paste(kep, (n % OSZLOP * SZ, n // OSZLOP * H))
ki.save('art/auto/szorny_kozel.png', optimize=True); or_.save('art/auto/or_szembol.png')

def tavolsag(a):
    """előjeles távolság a körvonaltól, 0.5 a körvonal, 40 képpontig"""
    def ki_(b):
        d = np.where(b, 0, 1e6)
        for ax in (0, 1):
            m = d.shape[ax]; i = np.arange(m); q = (i[:, None] - i[None, :]) ** 2
            d = np.stack([(d + (q[j][:, None] if ax == 0 else q[j][None, :])).min(ax) for j in range(m)], ax)
        return np.sqrt(d)
    return np.clip(.5 + (ki_(~a) - ki_(a)) / 80, 0, 1)
al = np.concatenate([tavolsag(np.asarray(kep)[:, ::-1, 3] > 128), tavolsag(np.asarray(or_)[..., 3] > 128)], 1)
Image.fromarray(np.round(al * 255).astype(np.uint8), 'L').save('art/auto/or_alak.png')
