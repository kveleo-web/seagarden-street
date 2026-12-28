# Bluem keretezett rajzai a szülői ház falán (Virág, 2026-12-28): egész állatok a kertben, kiszínezett háttérrel, és a családtagok.
# Az alakok a játék saját rajzaiból jönnek. Nagyban készül (art/dupla/), a kis kép ennek a fele.
# haz_rajzok: 32×26-os kockák: cirmos, Argosz, Gömbi, Krampusz, nagyi, papa, apu, anyu.
# haz_krampi_fal: a kérésre készült rajz a falon (64×40); krampi_rajz: ugyanaz közelről, zsírkrétával (112×64).
from PIL import Image, ImageDraw
from collections import Counter
def nyit(f): return Image.open(f).convert('RGBA')
def kert(w, h, m=1):
    im = Image.new('RGBA', (w, h), '#9cb4bc'); d = ImageDraw.Draw(im)
    a, b = int(h * .38), int(h * .60)
    d.rectangle([0, a, w, b], fill='#d8d2c0')
    for x in range(3 * m, w, 5 * m): d.rectangle([x, a, x + m - 1, b], fill='#aca696')
    d.rectangle([0, b, w, h], fill='#6c8a54'); d.rectangle([0, int(h * .88), w, h], fill='#587644')
    for i in range(w // (6 * m)):
        x, y = (i * 11 + 4) * m % w, b + (2 + i * 5 % max(3, (h - b) // m - 3)) * m
        d.rectangle([x, y, x + 2 * m - 1, y + m - 1], fill='#84a266')
    return im
def szoba(w, h, fal, csik):
    im = Image.new('RGBA', (w, h), fal); d = ImageDraw.Draw(im)
    for x in range(2, w, 6): d.rectangle([x, 0, x + 1, h], fill=csik)
    return im
def keret(kep):
    w, h = kep.size; im = Image.new('RGBA', (w + 6, h + 6), '#7a5234'); d = ImageDraw.Draw(im)
    d.rectangle([0, 0, w + 5, 0], fill='#a87a4c'); d.rectangle([0, 0, 0, h + 5], fill='#a87a4c')
    d.rectangle([0, h + 5, w + 5, h + 5], fill='#4a3022'); d.rectangle([w + 5, 0, w + 5, h + 5], fill='#4a3022')
    d.rectangle([2, 2, w + 3, h + 3], fill='#4a3022'); im.paste(kep, (3, 3)); return im
def fele(im):
    w, h = im.size[0] // 2, im.size[1] // 2; ki = Image.new('RGBA', (w, h)); p = im.load()
    for y in range(h):
        for x in range(w):
            c = Counter(p[2 * x + a, 2 * y + b] for b in (0, 1) for a in (0, 1)).most_common(1)[0]
            ki.putpixel((x, y), c[0] if c[1] > 1 else p[2 * x, 2 * y])
    return ki
def ment(im, n): im.save('art/dupla/%s.png' % n); fele(im).save('art/haz/%s.png' % n)
al, kr = nyit('art/haz/haz_allatok.png'), nyit('art/haz/haz_krampusz.png')
def allat(lap, i, hely, dx=1):
    f = lap.crop((i * (32 if lap is al else 24), 0, (i + 1) * (32 if lap is al else 24), 24)); f = f.crop(f.getbbox())
    hely.alpha_composite(f, ((hely.size[0] - f.size[0]) // 2 + dx, hely.size[1] - f.size[1] - 1)); return keret(hely)
def ember(n, hely):
    f = nyit('art/haz/%s_ul.png' % n).crop((0, 0, 64, 64)); b = f.getbbox(); f = f.crop((b[0], b[1], b[2], b[1] + 18))
    f = f.crop(f.getbbox()); hely.alpha_composite(f, ((hely.size[0] - f.size[0]) // 2, 2)); return keret(hely)
M = (26, 20)
kesz = [allat(al, 0, kert(*M)), allat(al, 13, kert(*M)), allat(al, 4, szoba(26, 20, '#8a5a6c', '#7a4c60')), allat(kr, 0, kert(*M)),
    ember('nagyi_nyar', szoba(26, 20, '#8ea070', '#7e9062')), ember('papa_nyar', kert(*M)), ember('apu_nyar', szoba(26, 20, '#c4a868', '#b0945a')), ember('anyu', kert(*M))]
lap = Image.new('RGBA', (32 * 8, 26))
for i, k in enumerate(kesz): lap.paste(k, (32 * i, 0))
ment(lap, 'haz_rajzok')
b = kert(58, 34); f = kr.crop((0, 0, 24, 24)); b.alpha_composite(f, (17, 8)); ment(keret(b), 'haz_krampi_fal')
# közelről: krétavonások, a sarkokban kimaradt papír
n = kert(112, 64, 2); n.alpha_composite(nyit('art/dupla/haz_krampusz.png').crop((0, 0, 48, 48)), (32, 12)); p = n.load()
for y in range(64):
    for x in range(112):
        r, g, bb, a = p[x, y]; h = ((x + y) // 2 * 7 + (x - y) // 9 * 5) % 13
        if h in (0, 5): p[x, y] = tuple(int(c + (236 - c) * .08) for c in (r, g, bb)) + (255,)
n.save('art/haz/krampi_rajz.png')
