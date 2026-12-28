#!/usr/bin/env python3
# Nagyi kekszesdoboza a gombokkal, Käthe levele és a föl nem adott boríték (hazateres.gd, level_olvas.gd).
# A betű: La Belle Aurore (OFL, Virág választotta, 2026-12-27), képpontra vágva. Futtatás a game mappából.
import math, random
from PIL import Image, ImageDraw, ImageFont
random.seed(4)
BAY = [[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]
F = lambda n, b='la-belle-aurore': ImageFont.truetype('tools/forras/betu/%s.ttf' % b, n)
c = lambda h: tuple(int(h[i:i + 2], 16) for i in (0, 2, 4)) + (255,)
SOROK = ['Baden, den 4. März 1945', 'Mein lieber Karl,', 'der Flieder treibt schon, als wäre', 'nichts gewesen. Abends stelle ich zwei',
         'Tassen hin und räume eine wieder weg.', 'Wenn dieses ganze Durcheinander', 'vorbei ist, komm zurück zu mir.', 'Ich warte am Bahnhof, auch wenn du',
         'nicht schreibst, mit welchem Zug.', 'Deine Käthe']

def papir(w, h, hajtas):
    i = Image.new('RGBA', (w, h)); p = i.load()
    for y in range(h):
        bal = round(1.2 + 1.2 * math.sin(y / 23) + (random.random() > .93)); jobb = w - 1 - round(1.2 + 1.1 * math.sin(y / 17 + 2))
        for x in range(bal, jobb + 1):
            f = 0.62 + 0.3 * math.sin(x / 71 + y / 90) - 0.5 * (y / h) * (x / w)
            for q in hajtas:
                f += -0.5 * max(0, 1 - abs(y - q) / 5) if y > q else 0.25 * max(0, 1 - abs(y - q) / 3)
            t = (BAY[y % 4][x % 4] + .5) / 16
            n = 2 if f > .5 + t * .4 else 1 if f > .05 + t * .35 else 0
            p[x, y] = c(['c8b48c', 'dccaa2', 'ecdfc0'][n])
        if bal <= jobb: p[jobb, y] = c('b09a72')
    for q in hajtas:
        for x in range(3, w - 3):
            if random.random() > .12: p[x, q] = c('b8a27a')
    return i

def ir(i, s, x, y, n, szin, b='la-belle-aurore'):
    m = Image.new('1', i.size, 0); d = ImageDraw.Draw(m); d.fontmode = '1'; d.text((x, y), s, font=F(n, b), fill=1)
    i.paste(szin, (0, 0), m)

l = papir(300, 214, [71, 142])
T = Image.new('RGBA', l.size)
for k, s in enumerate(SOROK):
    w = F(17).getlength(s); assert w < 276, (s, w)
    ir(T, s, round(280 - w) if k in (0, 9) else 14, 3 + k * 20, 17, c('2c3560'))
# Nem minden olvasható: elázott folt, a hajtásnál kikopott tinta, megfakult sorvégek. A neve, Baden és a „komm zurück” megmarad.
q = l.load(); t = T.load()
zaj = lambda x, y: math.sin(x / 9 + math.sin(y / 7) * 2) * .5 + math.sin(y / 11 + x / 23) * .5
FOLT = [(222, 84, 58, 25), (60, 164, 52, 17)]
for y in range(214):
    for x in range(300):
        d = (BAY[y % 4][x % 4] + .5) / 16
        nedv = max(1 - math.hypot((x - a) / rx, (y - b) / ry) + zaj(x, y) * .16 for a, b, rx, ry in FOLT)
        if q[x, y][3] and nedv > 0:
            if nedv < .07: q[x, y] = c('b09a72')
            elif d < .5 * nedv + .2: q[x, y] = c('c8b48c')
        kop = max(0, 1 - min(abs(y - 71), abs(y - 142)) / 9) * (.75 + .5 * zaj(x * 1.4, y))
        fak = max(0, (x - 236) / 60) * .7 if 100 < y < 190 else 0
        if t[x, y][3]:
            if nedv > .1:      # a tinta szétfolyt
                t[x, y] = (0, 0, 0, 0)
                if d < .55 and q[x, y][3]: q[x, min(213, y + 1)] = c('9a92a0'); q[x, y] = c('9a92a0')
                if d < .3: q[min(299, x + 2), min(213, y + 2)] = c('b4a898')
            elif d < kop * 1.1: t[x, y] = (0, 0, 0, 0)
            elif d < fak + .1: t[x, y] = c('9088a0')
            elif fak + kop > .25: t[x, y] = c('585c80')
l.alpha_composite(T)
# préselt orgonaág a levél alján: nagypapa kedvenc virága (Virág, 2026-12-27)
q = l.load(); R = random.Random(9)
szar = [(118 - k, 207 - round(3 * math.sin(k / 26))) for k in range(62)]
for x, y in szar: q[x, y] = c('6e5a3a'); q[x, y + 1] = c('9a8458')
for k, (x0, y0, f) in enumerate([(108, 200, -1), (98, 209, 1)]):      # két szív alakú, megbarnult levél
    for y in range(-6, 7):
        for x in range(-8, 9):
            if (abs(x) / 8.0) ** 1.5 + (abs(y + .12 * x) / (5.6 - .28 * x if x > -6 else 4.0)) ** 2 < .8 and 0 < y0 + y < 212:
                q[x0 + x, y0 + y] = c('5c6240' if y * f > 1 else '7c7e52' if x % 5 else '6a6c46')
vir = []
for k in range(46):
    u = R.random(); x = round(84 - u * 44); w = 9.5 * math.sin(math.pi * min(1, (1 - u) * .8 + .16)) + 1
    vir.append((x, round(204 + R.uniform(-w, w) * .62 - 2 * math.sin(u * 2))))
for x, y in sorted(vir, key=lambda v: v[1]):
    a = R.choice([('5e4a72', '8a72a0', 'b49cc0'), ('4c3c60', '7a6292', 'a88cb8'), ('6e5a78', '9a84a4', 'c4b0c8')])
    for dx, dy, n in [(0, 1, 0), (1, 0, 0), (-1, 0, 1), (0, -1, 2), (0, 0, 1)]:
        if y + dy < 212: q[x + dx, y + dy] = c(a[n])
l.save('art/haz/kathe_level.png')

b = papir(196, 116, []); p = b.load()
for s, x, y in [('Karl', 14, 8), ('Fräulein', 38, 40), ('Käthe', 82, 58), ('Baden', 98, 84)]: ir(b, s, x, y, 13, c('3a2c2a'), 'petit-formal-script')      # papa kezeírása
for x in range(98, 142): p[x, 103] = c('3a2c2a')
for y in range(34):          # bélyeg, pecsét nincs rajta
    for x in range(28):
        sz = x in (0, 27) or y in (0, 33)
        if sz and (x + y) % 3 == 0: continue
        q = 'ecdfc0' if x < 2 or x > 25 or y < 2 or y > 31 else '8a3a44'
        if q == '8a3a44':
            r = math.hypot((x - 13.5) / 7, (y - 13) / 8)
            q = 'd8a08a' if r < 1 and x < 15 else 'b86a62' if r < 1 else ('d8a08a' if 24 < y < 29 and 6 < x < 21 and x % 3 else q)
        p[160 + x, 8 + y] = c(q)
b.save('art/haz/kathe_boritek.png')

# a doboz felülről
D = Image.new('RGBA', (210, 200)); p = D.load(); cx, cy = 104, 98
for y in range(200):
    for x in range(210):
        r = math.hypot(x - cx, (y - cy) * 1.06); a = math.atan2(y - cy, x - cx); f = math.cos(a + 2.3); t = (BAY[y % 4][x % 4] + .5) / 16 - .5
        if r < 96:
            if r > 92: q = '16244a'
            elif r > 86: q = ['26406a', '3e6cae', '94bcd8'][0 if f + t * .5 < -.2 else 1 if f + t * .5 < .72 else 2]
            elif r > 83: q = '1c2c50'
            else:
                g = f * (r / 83) + t * .6
                q = '6a6472' if g < -.55 else '4c4658' if g < .1 else '35304a'
            p[x, y] = c(q)
def kor(x0, y0, r, s, lyuk=0, orsó=False):
    for y in range(-r - 2, r + 3):
        for x in range(-r - 2, r + 3):
            if math.hypot(x - 1.5, y - 2) < r + .4 and math.hypot(x, y) >= r + .2 and D.getpixel((x0 + x, y0 + y))[3]: p[x0 + x, y0 + y] = c('221e30')
    for y in range(-r, r + 1):
        for x in range(-r, r + 1):
            m = math.hypot(x, y)
            if m > r + .2: continue
            f = (-x - y) / (r * 1.5)
            k = 2 if f > .5 else 0 if f < -.45 else 1
            if orsó:
                k = 0 if int(m) % 3 == 0 else k
                if m < r * .36: p[x0 + x, y0 + y] = c('d8b888' if m > r * .16 else '3a2c2a'); continue
            elif r > 5 and abs(m - r + 2) < .6: k = 0
            p[x0 + x, y0 + y] = c(s[k])
    if lyuk:
        for dx in (-1, 1):
            for dy in ((-1, 1) if lyuk == 4 else (0,)): p[x0 + dx * (2 if r > 6 else 1), y0 + dy * (2 if r > 6 else 1)] = c('221e30')
P = [['7a1f33', 'c23446', 'e8707a'], ['26406a', '4c7490', '94bcd8'], ['8a5a24', 'd89a3e', 'f6c878'], ['8a8078', 'd0c8b8', 'f8f5ea'], ['2f4a34', '4f7a4c', '8ab070'], ['3a2c3a', '5e4a5c', '8c7488'], ['6a3e26', '9a6a42', 'c89a66']]
hely = []
def fer(x, y, r):
    if math.hypot(x - cx, (y - cy) * 1.06) > 80 - r: return False
    if any(math.hypot(x - a, y - b) < r + q - 1.5 for a, b, q in hely): return False
    hely.append((x, y, r)); return True
for x, y, r, s in [(56, 58, 15, 0), (88, 40, 13, 1), (150, 62, 14, 4), (52, 132, 14, 2)]: hely.append((x, y, r)); kor(x, y, r, P[s], orsó=True)
hely.append((112, 104, 34))
for k in range(900):
    r = random.choice([3, 4, 4, 5, 6, 7]); x, y = random.randint(24, 184), random.randint(18, 180)
    if fer(x, y, r): kor(x, y, r, random.choice(P), 4 if r > 5 else 2)
L = papir(74, 44, [21]); ir(L, 'Karl', 14, 4, 18, c('2c3560')); q = L.load()      # összehajtva, szalaggal átkötve
for y in range(44):
    for x in range(52, 57): q[x, y] = c('7a1f33' if x == 56 else 'e8707a' if x == 52 else 'c23446')
D.save('art/haz/kathe_doboz_ures.png')      # ahonnan már elvitték
ar = Image.new('RGBA', (74, 44), c('221e30')); ar.putalpha(L.split()[3]); L = L.rotate(9, Image.NEAREST, expand=True); ar = ar.rotate(9, Image.NEAREST, expand=True)
D.paste(ar, (74, 80), ar); D.paste(L, (71, 76), L)
D.save('art/haz/kathe_doboz.png')

# ugyanaz a doboz négy évvel később: valaki masnira kötötte a szalagot
m = Image.new('RGBA', D.size); d = ImageDraw.Draw(m)
for pts, q in [([(127, 98), (118, 90), (112, 91), (111, 97), (116, 101)], 'c23446'), ([(127, 98), (135, 88), (142, 87), (144, 93), (138, 99)], 'c23446'), ([(126, 99), (120, 108), (115, 113), (119, 114), (124, 107)], 'a82a3c'), ([(129, 99), (137, 105), (143, 112), (139, 113), (132, 107)], 'a82a3c'),
               ([(124, 97), (119, 93), (115, 94), (115, 96), (118, 98)], '7a1f33'), ([(130, 96), (136, 91), (140, 91), (140, 93), (136, 96)], '7a1f33')]: d.polygon(pts, c(q))
d.line([(126, 96), (118, 90), (113, 91)], c('e8707a')); d.line([(129, 95), (135, 88), (141, 87)], c('e8707a')); d.rectangle((125, 95, 129, 100), c('c23446')); d.line([(125, 95), (129, 95)], c('e8707a'))
D.alpha_composite(m); D.save('art/haz/kathe_doboz_masni.png')

# az orgonaág bekeretezve (lakas.gd): ezt adta oda anyu
W, H = 150, 104
o = Image.new('RGBA', (W, H), c('6e4a30')); d = ImageDraw.Draw(o)
d.line([(0, 0), (W, 0)], c('9a6a42')); d.line([(0, 0), (0, H)], c('8a5f3e')); d.rectangle((0, H - 2, W, H), c('4a3020')); d.rectangle((6, 6, W - 7, H - 7), c('3a261a'))
o.paste(papir(W - 14, H - 14, []), (7, 7)); q = o.load()
ut = lambda k: (118 - k, 60 - round(5 * math.sin(k / 44)))
for k in range(90):
    x, y = ut(k)
    for j, s in enumerate(('9a8458', '6e5a3a', '4c3c28') if k < 40 else ('6e5a3a', '4c3c28')): q[x, y + j] = c(s)
for x0, y0, f in [(104, 47, -1), (90, 71, 1)]:
    for y in range(-11, 12):
        for x in range(-15, 16):
            if (abs(x) / 14.5) ** 1.5 + (abs(y + .12 * x) / (10.4 - .3 * x if x > -10 else 7.4)) ** 2 < .8:
                er = abs(y - .12 * x) < .6 or (x + abs(y) * 1.2) % 7 < .9
                q[x0 + x, y0 + y] = c('4c5236' if er else '5c6240' if y * f > 2 else '7c7e52')
R = random.Random(9); vir = []
while len(vir) < 58:
    u = R.random(); w = 15.5 * math.sin(math.pi * min(1, (1 - u) * .8 + .16)) + 1.5; a, b_ = ut(26 + u * 62)
    v = (round(a), round(b_ + R.uniform(-w, w) * .8))
    if all(math.hypot(v[0] - e, v[1] - f) > 3.2 for e, f in vir): vir.append(v)
    elif R.random() < .02: vir.append(v)
for x, y in sorted(vir, key=lambda v: v[1]):
    a = R.choice([('5e4a72', '8a72a0', 'b49cc0'), ('4c3c60', '7a6292', 'a88cb8'), ('6e5a78', '9a84a4', 'c4b0c8')])
    for dx, dy, n in [(-1, 2, 0), (0, 2, 0), (1, 2, 0), (2, 1, 0), (2, 0, 0), (-2, 0, 1), (-1, 0, 1), (1, 0, 1), (0, 1, 1), (1, 1, 1), (-1, 1, 1), (0, -1, 1), (0, -2, 2), (-1, -1, 2), (1, -1, 2)]: q[x + dx, y + dy] = c(a[n])
    q[x, y] = c('f0d890')
o.save('art/haz/kathe_orgona.png')
