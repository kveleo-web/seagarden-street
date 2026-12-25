"""A Pixelwright `figurak_uj` lapjából (12 figura 64x64-es cellákban, 19 képkocka) kivágja a játék figuralapjait.
Futtatás a game/ mappából:  python3 tools/figura_lapok.py letoltott_lap.png
Ellenőrzi is, hogy minden figura minden képkockán egyetlen összefüggő folt: semmi sem válik le a testről."""
import sys
from PIL import Image
NEV = ['anyu', 'ovono', 'or', 'bluem_felnott', 'vevo_a', 'vevo_b', 'neni', 'bluem_ovis', 'ovis_a', 'ovis_b', 'ovis_c']
lap = Image.open(sys.argv[1]).convert('RGBA'); osz = lap.width // 256
def cella(k, i, m=64):
    x, y = k % osz * 256 + i % 4 * 64, k // osz * 192 + i // 4 * 64
    return lap.crop((x, y, x + m, y + m))
def darabok(im):
    px = im.load(); van = {(x, y) for x in range(im.width) for y in range(im.height) if px[x, y][3]}; n = 0
    while van:
        n += 1; sor = [van.pop()]
        while sor:
            x, y = sor.pop()
            for q in [(x + a, y + b) for a in (-1, 0, 1) for b in (-1, 0, 1)]:
                if q in van: van.discard(q); sor.append(q)
    return n
hiba = []
for i, nev in enumerate(NEV):
    m, db = (48 if i > 6 else 64), (13 if i > 6 or i == 2 else 19)
    ki = Image.new('RGBA', (m * db, m))
    for k in range(db):
        c = cella(k, i, m); ki.paste(c, (k * m, 0)); d = darabok(c)
        if d != 1: hiba.append((nev, k, d))
    ki.save(f'art/fejezet1/{nev}.png')
for k in range(3):
    c = cella(k, 11); c.save(f'art/kantin/bluem_ul_{k}.png')
    if darabok(c) != 1: hiba.append(('ul', k, darabok(c)))
print('leváló részek:', hiba or 'nincs')
