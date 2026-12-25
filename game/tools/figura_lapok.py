"""A tools/figurak.js kimenetéből (18 figura, 24 képkocka) kivágja a játék figuralapjait és megírja a SpriteFrames-fájlokat.
Futtatás a game/ mappából: node tools/figurak.js /tmp/figurak.json && python3 tools/figura_lapok.py /tmp/figurak.json
Ellenőrzi, hogy minden figura minden képkockán egyetlen összefüggő folt, és hogy séta közben a talpon lévő láb nem csúszik."""
import json, sys
from PIL import Image
NEV = ['anyu', 'ovono', 'or', 'bluem_felnott', 'vevo_a', 'vevo_b', 'neni', 'bluem_ovis', 'ovis_a', 'ovis_b', 'ovis_c', None,
       'apu_nyar', 'papa_nyar', 'nagyi_nyar', 'anyu_nyar', 'kollega', 'elado']
adat = json.load(open(sys.argv[1]))
lapok = []
for k in adat:
    im = Image.new('RGBA', (384, 192)); px = im.load()
    for q, c in k.items():
        x, y = map(int, q.split(','))
        px[x, y] = tuple(int(c[i:i + 2], 16) for i in (0, 2, 4)) + (255,)
    lapok.append(im)
def cella(k, i, m=64):
    x, y = i % 6 * 64, i // 6 * 64
    return lapok[k].crop((x, y, x + m, y + m))
def darabok(im):
    px = im.load(); van = {(x, y) for x in range(im.width) for y in range(im.height) if px[x, y][3]}; n = 0
    while van:
        n += 1; sor = [van.pop()]
        while sor:
            x, y = sor.pop()
            for q in [(x + a, y + b) for a in (-1, 0, 1) for b in (-1, 0, 1)]:
                if q in van: van.discard(q); sor.append(q)
    return n
def csuszas(i, m, kor):
    """a talpon lévő láb legnagyobb elmozdulása a talajhoz képest (képpont), amíg teljes talpon áll"""
    sor = 45 if m == 48 else 60; r = []
    for k in range(4, 8):
        px = cella(k, i, m).load(); xs = [x for x in range(m) if px[x, sor][3]]
        r.append(min(xs) + k * kor / 16)
    return max(r) - min(r)
def tres(nev, m):
    s = '[gd_resource type="SpriteFrames" load_steps=26 format=3]\n\n[ext_resource type="Texture2D" path="res://art/fejezet1/%s.png" id="1_sheet"]\n\n' % nev
    for k in range(24):
        s += '[sub_resource type="AtlasTexture" id="A_%d"]\natlas = ExtResource("1_sheet")\nregion = Rect2(%d, 0, %d, %d)\n\n' % (k, k * m, m, m)
    def anim(n, kk, ido, loop):
        return '{\n"frames": [' + ', '.join('{\n"duration": %.1f,\n"texture": SubResource("A_%d")\n}' % (d, k) for k, d in zip(kk, ido)) + '],\n"loop": %s,\n"name": &"%s",\n"speed": 100.0\n}' % (loop, n)
    return s + '[resource]\nanimations = [' + ', '.join([anim('idle', [16, 17], [130] * 2, 'true'), anim('nyul', range(18, 24), [20, 20, 30, 40, 40, 40], 'false'), anim('walk', range(16), [8.3] * 16, 'true')]) + ']\n'
hiba, csusz = [], []
for i, nev in enumerate(NEV):
    if nev is None: continue
    m = 48 if 7 <= i <= 10 else 64
    ki = Image.new('RGBA', (m * 24, m))
    for k in range(24):
        c = cella(k, i, m); ki.paste(c, (k * m, 0)); d = darabok(c)
        if d != 1: hiba.append((nev, k, d))
    ki.save(f'art/fejezet1/{nev}.png')
    open(f'art/fejezet1/{nev}.tres', 'w').write(tres(nev, m))
    csusz.append(round(csuszas(i, m, 32 if m == 64 else 64 / 3), 1))
for k in range(3):
    c = cella(k, 11); c.save(f'art/kantin/bluem_ul_{k}.png')
    if darabok(c) != 1: hiba.append(('ul', k, darabok(c)))
print('leváló részek:', hiba or 'nincs')
print('talpcsúszás (képpont):', csusz)
