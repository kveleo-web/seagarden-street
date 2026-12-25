"""A tools/figurak_nagy.js kimenetéből lapot és SpriteFrames-fájlt ír. Ellenőrzi, hogy minden képkocka egyetlen
összefüggő folt, és hogy séta közben a talpon lévő láb nem csúszik."""
import json, sys
from PIL import Image
M = 96; KOR = {'anyu': 48, 'bluem': 32}
adat = json.load(open(sys.argv[1])); hiba = []
for nev, kk in adat.items():
    n = len(kk); ki = Image.new('RGBA', (M * n, M)); px = ki.load(); lab = []
    for k, q in enumerate(kk):
        van = set()
        for s, c in q.items():
            x, y = map(int, s.split(',')); van.add((x, y)); px[k * M + x, y] = tuple(int(c[i:i + 2], 16) for i in (0, 2, 4)) + (255,)
        if 4 <= k < 8: lab.append(min(x for x, y in van if y == 89) + k * KOR[nev] / 16)
        db = 0
        while van:
            db += 1; sor = [van.pop()]
            while sor:
                x, y = sor.pop()
                for r in [(x + a, y + b) for a in (-1, 0, 1) for b in (-1, 0, 1)]:
                    if r in van: van.discard(r); sor.append(r)
        if db != 1: hiba.append((nev, k, db))
    ki.save(f'art/fejezet1/{nev}_nagy.png')
    s = f'[gd_resource type="SpriteFrames" load_steps={n + 2} format=3]\n\n[ext_resource type="Texture2D" path="res://art/fejezet1/{nev}_nagy.png" id="1_sheet"]\n\n'
    for k in range(n): s += f'[sub_resource type="AtlasTexture" id="A_{k}"]\natlas = ExtResource("1_sheet")\nregion = Rect2({k * M}, 0, {M}, {M})\n\n'
    def anim(a, r, ido, loop): return '{\n"frames": [' + ', '.join('{\n"duration": %.1f,\n"texture": SubResource("A_%d")\n}' % (d, k) for k, d in zip(r, ido)) + '],\n"loop": %s,\n"name": &"%s",\n"speed": 100.0\n}' % (loop, a)
    L = [anim('idle', [16, 17], [130] * 2, 'true')]
    if n > 24: L.append(anim('mos', range(24, 28), [22] * 4, 'true'))
    L += [anim('nyul', range(18, 24), [20, 20, 30, 40, 40, 40], 'false'), anim('walk', range(16), [8.3] * 16, 'true')]
    open(f'art/fejezet1/{nev}_nagy.tres', 'w').write(s + '[resource]\nanimations = [' + ', '.join(L) + ']\n')
    print(nev, 'talpcsúszás', round(max(lab) - min(lab), 1))
print('leváló részek:', hiba or 'nincs')
