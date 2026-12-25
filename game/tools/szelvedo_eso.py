"""Esőcseppek a szélvédőre: a tiszta képből (art/auto/szelvedo.png) készül a szelvedo_eso.png.
Egy csepp fejjel lefelé mutatja a mögötte lévő képet, alul világosabb él, felül sötétebb. Csak meglévő színek.
Futtatás a game/ mappából: python3 tools/szelvedo_eso.py"""
import random
from PIL import Image
random.seed(1988)
im = Image.open('art/auto/szelvedo.png').convert('RGB'); px = im.load()
out = im.copy(); op = out.load()
H = lambda s: tuple(int(s[i:i+2], 16) for i in (0, 2, 4))
FENY, EL, SOT = H('b2b2bc'), H('4c7490'), H('141a2a')
def uveg(x, y):   # az üveg trapéza
    return 34 <= y <= 176 and 86 - (y - 28) * 0.21 < x < 394 + (y - 28) * 0.21
def szabad(x, y): # ami az üveg előtt van, az nem vizes: napellenzők, tükör, illatosító, zsebkendő
    return not (y <= 50 and (94 <= x <= 200 or 280 <= x <= 386)) and not (208 <= x <= 272 and y <= 56) and not (230 <= x <= 250 and y <= 80) and not (172 <= x <= 196 and y >= 172)
hely = []
for _ in range(900):
    r = random.choice([1, 1, 1, 2, 2, 3])
    x, y = random.randint(50, 430), random.randint(40, 178)
    if not (uveg(x - r - 1, y - r) and uveg(x + r + 1, y + r + 1) and szabad(x, y)): continue
    if any(abs(x - a) < r + s + 3 and abs(y - b) < r + s + 4 for a, b, s in hely): continue
    hely.append((x, y, r))
    if len(hely) > 210: break
for x, y, r in hely:
    for dy in range(-r, r + 2):
        w = r if abs(dy) < r else max(r - 1, 0)
        for dx in range(-w, w + 1):
            sy = max(40, min(178, y - dy * 5)); sx = max(56, min(424, x - dx * 4))
            op[x + dx, y + dy] = px[sx, sy]
        if dy == -r:
            for dx in range(-w, w + 1): op[x + dx, y + dy] = SOT
    for dx in range(-max(r - 1, 0), max(r - 1, 0) + 1): op[x + dx, y + r + 1] = EL
    if r > 1: op[x - 1, y - r + 1] = FENY
# néhány lefutó csík
for _ in range(14):
    x, y = random.randint(90, 390), random.randint(44, 110)
    for i in range(random.randint(14, 46)):
        if uveg(x, y + i) and szabad(x, y + i): op[x, y + i] = EL if i % 5 else SOT
        if random.random() < 0.12: x += random.choice([-1, 1])
out.save('art/auto/szelvedo_eso.png')
