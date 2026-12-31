"""A ház és a padlásszoba közeli nézetének figurái: a tools/figurak.js kétszeres léptékben rajzolja meg őket (nem felnagyított kép).
A kockák sorrendje ugyanaz, mint a kis lapokon, így a jelenet csak a lapot cseréli (scripts/dupla.gd). Kimenet: art/dupla/.
Futtatás a game/ mappából: python3 tools/figura_dupla.py"""
import json, os, subprocess
from PIL import Image
NEVEK = 'terianyu or bluem_39 bluem_ovis bluem_kamasz bluem_top bluem_tini bluem_felnott bluem_30 bluem_37 anyu anyu_nyar apu_nyar papa_nyar nagyi_nyar nagyi_keret apu_oreg terrence bluem_ovis_ul bluem_kamasz_ul bluem_30_ul bluem_37_ul bluem_samli_ul anyu_ul apu_nyar_ul papa_nyar_ul nagyi_nyar_ul anyu_oreg_ul apu_oreg_ul'.split()
subprocess.run(['node', 'tools/figurak.js', '/tmp/fd.json'], env={**os.environ, 'DUPLA': '1', 'CSAK': ','.join(NEVEK)}, check=True)
os.makedirs('art/dupla', exist_ok=True); hiba = []
adat = json.load(open('/tmp/fd.json')); print('hiányzik:', [n for n in NEVEK if n not in adat])
for nev, kk in adat.items():
    m, sor = (96, 91) if 'ovis' in nev else (128, 121)
    ki = Image.new('RGBA', (m * len(kk), m)); px = ki.load()
    for k, q in enumerate(kk):
        van = set()
        for p, c in q.items():
            x, y = map(int, p.split(',')); px[k * m + x, y] = tuple(int(c[i:i + 2], 16) for i in (0, 2, 4)) + (255,); van.add((x, y))
        if min(min(v) for v in van) == 0 or max(x for x, _ in van) == m - 1: hiba.append((nev, k, 'levágva'))
        db = 0
        while van:
            db += 1; s = [van.pop()]
            while s:
                x, y = s.pop()
                for r in [(x + a, y + b) for a in (-1, 0, 1) for b in (-1, 0, 1)]:
                    if r in van: van.discard(r); s.append(r)
        if db != 1: hiba.append((nev, k, 'darab', db))
    ki.save(f'art/dupla/{nev}.png')
print('hiba:', hiba or 'nincs')
# az elképzelt felnőtt árnyéka (scripts/szobam.gd): háromszoros, egyszínű, a képernyőn 1:1
im = Image.open('art/dupla/bluem_felnott.png').crop((0, 0, 128 * 16, 128)).getchannel('A').resize((192 * 16, 192), Image.BICUBIC).point(lambda a: 255 if a > 127 else 0)
ar = Image.new('RGBA', im.size, (0, 0, 0, 0)); ar.paste((255, 255, 255, 255), mask=im); ar.save('art/dupla/arny_felnott.png')
