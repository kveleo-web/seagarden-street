"""A tools/figurak.js kimenetéből megírja a játék figuralapjait és SpriteFrames-fájljait.
Futtatás a game/ mappából: node tools/figurak.js /tmp/f.json && python3 tools/figura_lapok.py /tmp/f.json
Ellenőrzi, hogy minden képkocka egyetlen összefüggő folt, hogy a talp mindig a helyén van, és hogy séta közben nem csúszik."""
import json, sys
from PIL import Image
adat = json.load(open(sys.argv[1])); hiba, csusz = [], {}
for nev, kk in adat.items():
    if nev.endswith('_oriasi'): continue      # tools/szorny_kozel.py
    nagy = nev.endswith('_nagy') or nev in ('bluem_nyar_ul', 'bluem_polo_ul'); kid = 'ovis' in nev or nev == 'bluem_strand'
    m, sor, kor = (160, 150, 48 * 1.36) if nev.endswith('_arny') else (160, 150, 48 * 1.6) if nev.endswith('_kozel') else (96, 90, 32 if nev.startswith('bluem') else 48) if nagy else (48, 45, 64 / 3) if kid else (64, 60, 32)
    n = len(kk); alap = n if nev.endswith(('_ul', '_arny')) or nev in ('ul', 'ul_f') else n - 6      # a végén a nyúlás hat köztes kockája
    ki = Image.new('RGBA', (m * n, m)); px = ki.load(); lab = []
    for k, q in enumerate(kk):
        van = set()
        for p, c in q.items():
            x, y = map(int, p.split(',')); px[k * m + x, y] = tuple(int(c[i:i + 2], 16) for i in (0, 2, 4)) + (255,); van.add((x, y))
        maszik = nev == 'bluem_ovis' and k >= 24 or nev.endswith('_kozel')      # közelről a láb nincs a képen
        if max(y for _, y in van) != sor and not maszik: hiba.append((nev, k, 'talp', max(y for _, y in van)))
        if min(min(x, y) for x, y in van) == 0 or max(x for x, _ in van) == m - 1: hiba.append((nev, k, 'levágva'))
        if 4 <= k < 7 and not nev.endswith(('ul', '_kozel')): lab.append(min(x for x, y in van if y == sor) + k * kor / 16)
        db = 0
        while van:
            db += 1; s = [van.pop()]
            while s:
                x, y = s.pop()
                for r in [(x + a, y + b) for a in (-1, 0, 1) for b in (-1, 0, 1)]:
                    if r in van: van.discard(r); s.append(r)
        if db != 1: hiba.append((nev, k, 'darab', db))
    if nev.endswith('_ul'):
        ki.save(f'art/haz/{nev}.png')
        continue
    if nev in ('ul', 'ul_f'):
        for k in range(n): ki.crop((k * m, 0, k * m + m, m)).save(f'art/kantin/bluem_{nev}_{k}.png')
        continue
    if lab: csusz[nev] = round(max(lab) - min(lab), 1)
    ki.save(f'art/fejezet1/{nev}.png')
    s = f'[gd_resource type="SpriteFrames" load_steps={n + 2} format=3]\n\n[ext_resource type="Texture2D" path="res://art/fejezet1/{nev}.png" id="1_sheet"]\n\n'
    for k in range(n): s += f'[sub_resource type="AtlasTexture" id="A_{k}"]\natlas = ExtResource("1_sheet")\nregion = Rect2({k * m}, 0, {m}, {m})\n\n'
    def anim(a, r, ido, loop): return '{\n"frames": [' + ', '.join('{\n"duration": %.1f,\n"texture": SubResource("A_%d")\n}' % (d, k) for k, d in zip(r, ido)) + '],\n"loop": %s,\n"name": &"%s",\n"speed": 100.0\n}' % (loop, a)
    if nev.endswith('_arny'):      # séta, majd összehúzódik
        open(f'art/fejezet1/{nev}.tres', 'w').write(s + '[resource]\nanimations = [' + ', '.join([anim('emberre', range(16, 28), [9] * 12, 'false'), anim('idle', [16, 16], [130] * 2, 'true'), anim('walk', range(16), [8.3] * 16, 'true')]) + ']\n')
        continue
    L = [anim('idle', [16, 17], [130] * 2, 'true')]
    if alap == 27: L = [anim('idle', [16, 17, 16, 17, 16, 24, 25, 26, 25, 26, 25, 24], [130, 130, 130, 130, 90, 14, 110, 130, 130, 130, 80, 14], 'true')]      # olykor a másik lábára áll
    if nev == 'bluem_ovis': L = [L[0], anim('kinez', [32, 33], [160, 120], 'true'), anim('maszo', range(24, 32), [10] * 8, 'true')]
    elif nev == 'anyu_nagy': L.append(anim('mos', range(24, 28), [22] * 4, 'true'))
    L += [anim('nyul', [q for k in range(6) for q in (alap + k, 18 + k)], [4, 4, 4, 4, 4, 4, 4, 5, 6, 8, 12, 40], 'false'), anim('walk', range(16), [8.3] * 16, 'true')]
    open(f'art/fejezet1/{nev}.tres', 'w').write(s + '[resource]\nanimations = [' + ', '.join(L) + ']\n')
print('hiba:', hiba or 'nincs'); print('talpcsúszás:', csusz)
