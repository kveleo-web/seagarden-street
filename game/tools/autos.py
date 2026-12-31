"""Terrence saját autós játéka a laptopján (Virág, 2026-12-30) és Bluem hangpróbája: képek.
python3 tools/autos.py   -> art/lakas/autos.png (a rajzok egy lapon), autos_eg.png, laptop.png, hullam.png"""
import subprocess, numpy as np
from PIL import Image, ImageDraw
g = np.random.default_rng(4); H = lambda s: tuple(int(s[i:i + 2], 16) for i in (0, 2, 4)) + (255,)
lap = Image.new('RGBA', (512, 256)); L = ImageDraw.Draw(lap)
def t(x, y, w, h, c, d=L): d.rectangle((x, y, x + w - 1, y + h - 1), fill=H(c))
def lomb(ox, oy, w, h, foltok, sz):      # szabálytalan levélcsomók; a fény balról, a látóhatár felől jön
    m = np.zeros((h, w), int); Y, X = np.mgrid[0:h, 0:w]
    for i, (x, y, r, k) in enumerate(foltok):
        a = np.arctan2(Y - y, X - x); s = r * (1 + .16 * np.sin(a * 5 + i * 1.7) + .1 * np.sin(a * 9 + i * 2.9)); d = np.hypot((X - x), (Y - y) * k); be = d < s
        m[be] = 1; m[be & (np.hypot(X - x + r * .22, (Y - y) * k + r * .26) < s * .72)] = 2; m[be & (np.hypot(X - x + r * .42, (Y - y) * k + r * .42) < s * .34)] = 3
    for y, x in zip(*np.nonzero(m)): lap.putpixel((ox + x, oy + y), H(sz[m[y, x] - 1]))
SOT = ('22233f', '3a3558', '6f4a62')
# jegenye: (0, 0, 40, 128)
t(18, 96, 4, 32, '1c1a2e'); lomb(0, 0, 40, 112, [(20 + 3 * np.sin(i * 1.3), 104 - i * 9.4, 13 - abs(i - 3) * .9, .75) for i in range(11)], SOT)
# akác: (40, 0, 96, 104)
for i in range(46): t(86 + int(5 * np.sin(i / 14)), 103 - i, 6 - i // 14, 1, '1c1a2e')
for i in range(20): t(88 + i, 66 - i, 3, 1, '1c1a2e'); t(84 - i, 62 - i // 2, 3, 1, '1c1a2e')
lomb(40, 0, 96, 104, [(26, 46, 17, 1.35), (70, 40, 18, 1.4), (46, 28, 21, 1.25), (64, 18, 14, 1.2), (30, 28, 13, 1.2), (82, 54, 10, 1.4)], SOT)
# az autó hátulról, három állásban: (136, 0) 72x48 darabonként
for k, d in enumerate((-1, 0, 1)):
    o = Image.new('RGBA', (72, 48)); D = ImageDraw.Draw(o); a = lambda x, y, w, h, c: t(x, y, w, h, c, D)
    a(9, 38, 11, 9, '14131f'); a(52, 38, 11, 9, '14131f'); a(11, 40, 3, 6, '2b2940'); a(54, 40, 3, 6, '2b2940')
    for i in range(14): a(20 - i // 2, 6 + i, 32 + i // 2 * 2, 1, '2f6e74')      # tető és oszlopok
    a(20, 5, 32, 2, '58a59c'); a(22, 4, 28, 1, '58a59c')
    for i in range(10): a(22 - i // 2, 9 + i, 28 + i // 2 * 2, 1, '1b2038')      # hátsó ablak
    for i in range(9): a(24 + i // 2, 9 + i, 6, 1, '3b4668')      # a fény csíkja az üvegen
    a(28, 13, 5, 6, '11142a'); a(39, 13, 5, 6, '11142a')      # két fejtámla
    a(9, 19, 54, 19, '2f6e74'); a(8, 21, 56, 15, '2f6e74'); a(9, 19, 54, 2, '58a59c'); a(8, 33, 56, 5, '1f4a56'); a(8, 21, 2, 12, '58a59c')
    a(10, 23, 9, 7, 'c8323c'); a(53, 23, 9, 7, 'c8323c'); a(12, 24, 4, 3, 'ff8a6a'); a(55, 24, 4, 3, 'ff8a6a'); a(19, 23, 3, 7, 'e0a24a'); a(50, 23, 3, 7, 'e0a24a')
    a(28, 26, 16, 6, 'e6dfcf'); a(30, 28, 3, 2, '2b2940'); a(34, 28, 4, 2, '2b2940'); a(39, 28, 3, 2, '2b2940'); a(10, 35, 52, 2, '8c93a8'); a(44, 38, 6, 2, '3a3a4e')
    a(20, 2, 32, 2, '4a4152'); a(22, 0, 3, 3, '4a4152'); a(47, 0, 3, 3, '4a4152')      # csomagtartó
    if d:      # kanyarban a kasztni kidől: a sorok eltolva, a kerék marad
        p = Image.new('RGBA', (72, 48))
        for y in range(48): p.paste(o.crop((0, y, 72, y + 1)), (d * ((38 - y) // 13 if y < 38 else 0), y))
        o = p
    lap.paste(o, (136 + k * 72, 0), o)
# traktor hátulról, sárga villogóval: (352, 0, 72, 72)
t(364, 40, 12, 32, '15131f'); t(400, 40, 12, 32, '15131f'); t(366, 44, 4, 24, '332f40'); t(402, 44, 4, 24, '332f40'); t(372, 10, 32, 4, 'b0483a'); t(374, 14, 28, 24, '252a48'); t(378, 16, 7, 18, '46507a')
t(372, 14, 3, 26, '7e2f34'); t(401, 14, 3, 26, '7e2f34'); t(370, 38, 36, 18, 'b0483a'); t(370, 38, 36, 3, 'd8705a'); t(374, 56, 28, 6, '4a4152'); t(380, 60, 16, 5, '8c93a8'); t(371, 45, 5, 4, 'ff8a6a'); t(400, 45, 5, 4, 'ff8a6a'); t(385, 42, 7, 10, '15131f')
# panelház: (0, 128, 96, 112), a hiányzó tárgy helyén álló kocka: (96, 128, 64, 64)
t(0, 134, 96, 106, '4d4560'); t(0, 134, 70, 106, '5d5270'); t(0, 132, 96, 3, '7a6a84'); t(70, 134, 26, 106, '3a3450'); t(30, 128, 14, 5, '3a3450'); t(60, 116 + 12, 1, 5, '3a3450')
for y in range(7):
    for x in range(5):
        eg = g.random() < .28; t(6 + x * 13, 141 + y * 14, 8, 8, 'f0b45c' if eg else '2a2846'); t(6 + x * 13, 141 + y * 14, 8, 1, '8a7a94' if not eg else 'ffd890')
        if not eg and g.random() < .4: t(6 + x * 13, 145 + y * 14, 4, 4, '3c3a60')
for y in range(4):
    for x in range(4): t(96 + x * 16, 128 + y * 16, 16, 16, 'd8449c' if (x + y) % 2 else '16141f')
# buszmegálló, benne zsiráf vár: (160, 128, 96, 112)
t(166, 160, 60, 4, '6a7090'); t(166, 158, 60, 2, '9aa0b8'); t(168, 164, 3, 76, '3c4058'); t(220, 164, 3, 76, '3c4058'); t(171, 172, 49, 46, '34406a'); t(176, 176, 6, 38, '4a5a88'); t(174, 222, 44, 4, '6a4a3c')
Z, Zs, Zf = 'dc9c54', 'a86a40', '7a4632'
t(232, 188, 5, 52, Z); t(246, 188, 5, 52, Zs); t(230, 176, 23, 20, Z); t(230, 190, 23, 6, Zs); t(229, 140, 7, 40, Z); t(234, 144, 2, 34, Zs); t(224, 134, 13, 8, Z); t(222, 137, 4, 5, 'eec08a'); t(231, 129, 2, 5, Zf); t(235, 129, 2, 5, Zf); t(228, 136, 2, 2, '1c1a2e'); t(236, 135, 4, 2, Zs)
for x, y, w, h in ((231, 146, 3, 4), (230, 154, 4, 4), (232, 162, 3, 5), (232, 179, 6, 5), (241, 178, 7, 6), (237, 187, 5, 4), (247, 186, 5, 5)): t(x, y, w, h, Zf)
t(232, 236, 5, 4, Zf); t(246, 236, 5, 4, Zf)
# kilométerkő-karó: (256, 128, 10, 32); kátyú nincs lapon, azt a játék rajzolja; víztorony messziről: (272, 128, 28, 52)
t(258, 130, 6, 30, 'ddd6cc'); t(258, 130, 2, 30, 'fff4e0'); t(258, 134, 6, 6, 'c8323c')
t(273, 134, 26, 13, '4a4466'); t(275, 131, 22, 3, '6f5a72'); t(273, 134, 5, 13, '8a6478'); t(275, 147, 22, 2, '3a3558'); t(277, 149, 18, 2, '3a3558')
for i in range(29): w = 8 if i > 2 else 14 - i * 2; t(286 - w // 2, 151 + i, w, 1, '4a4466'); t(286 - w // 2, 151 + i, 2, 1, '7a5c74')
# a kút: tető, két oszlop, két üveghengeres kútfej (a hengerbe a játék rajzolja a folyadékot): (304, 128, 120, 100)
t(304, 128, 120, 3, 'b8a8b8'); t(304, 131, 120, 15, '2b2940'); t(304, 146, 120, 3, '4a4466'); t(312, 149, 4, 79, '6a7090'); t(312, 149, 1, 79, '9aa0b8'); t(412, 149, 4, 79, '4a5072'); t(412, 149, 1, 79, '7a80a0')
for x in (331, 375):
    t(x, 166, 22, 60, 'c8c0bc'); t(x, 166, 3, 60, 'f4ece0'); t(x + 18, 166, 4, 60, '8a8094'); t(x + 2, 170, 18, 30, '1c1a2e'); t(x + 4, 206, 12, 8, '2b2940'); t(x + 5, 208, 7, 2, 'ffc46a'); t(x + 1, 162, 20, 4, '8a8094')
    for i in range(20): t(x + 22 + (2 if 3 < i < 16 else 1 if i in (2, 3, 16, 17) else 0), 184 + i, 2, 1, '14131f')
t(320, 226, 90, 3, '7a7088'); t(320, 229 - 1, 90, 1, '5a5270')
# a játék címe, ferde, nagy pixelbetűkkel: (0, 0) a címlapon
B = {'C': ('####', '#...', '#...', '#...', '####'), 'Y': ('#..#', '#..#', '####', '...#', '####'), 'B': ('###.', '#..#', '###.', '#..#', '####'), 'E': ('####', '#...', '###.', '#...', '####'), 'H': ('#..#', '#..#', '####', '#..#', '#..#'), 'A': ('####', '#..#', '####', '#..#', '#..#'), 'L': ('#...', '#...', '#...', '#...', '####'), 'K': ('#..#', '#.#.', '##..', '#.#.', '#..#'), 'U': ('#..#', '#..#', '#..#', '#..#', '####'), 'M': ('#...#', '##.##', '#.#.#', '#...#', '#...#'), 'O': ('####', '#..#', '#..#', '#..#', '####'), 'R': ('###.', '#..#', '###.', '#.#.', '#..#'), 'G': ('####', '#...', '#.##', '#..#', '####'), 'T': ('#####', '..#..', '..#..', '..#..', '..#..')}
cim = Image.new('RGBA', (250, 66)); C = ImageDraw.Draw(cim)
def szo(s, x0, y0, n, szin, arny):
    for reteg, (dx, dy) in enumerate(((3, 3), (0, 0))):
        x = x0
        for c in s:
            for j, sor in enumerate(B[c]):
                for i, q in enumerate(sor):
                    if q == '#':
                        for k in range(n): t(x + i * n + dx + (4 - j) * n // 3 + (n - 1 - k) // 3, y0 + j * n + k + dy, n, 1, arny if not reteg else szin[min(len(szin) - 1, (j * n + k) * len(szin) // (5 * n))], C)
            x += (len(B[c][0]) + 1) * n
szo('CYBERCHEM', 2, 2, 5, ('d8fff0', '58e0b8', '4a9cc8', '6a4aa8'), '1c1630'); szo('RALLY', 126, 35, 4, ('ffe9a8', 'ffc864', 'f0904c', 'd8504c'), '2a1a34')
for i, w in enumerate((104, 84, 60)): t(116 - w, 38 + i * 6, w, 3, ('58e0b8', '4a9cc8', '6a4aa8')[i], C)
cim.save('art/lakas/autos_cim.png', optimize=True); lap.save('art/lakas/autos.png', optimize=True)
# ég: lapos, szabálytalan szélű felhőfoltok (puszta minta); 512 széles, körbeér
W = 512; eg = Image.new('RGB', (W, 96)); sav = ['2a2348', '3a2a58', '5a3566', '8a4468', 'c45c5c', 'ec8c50', 'ffc46a']; x = np.arange(W) / W * 2 * np.pi; px = np.array(eg)
for y in range(96):
    for k in range(len(sav)):
        r = (y / 96) ** 1.25 * len(sav); kov = r + .22 * np.sin(x * 3 + k * 2.1) + .16 * np.sin(x * 7 + k * 1.3) >= k
        px[y][kov] = H(sav[k])[:3]
for k, (cx, cy, w, h, c) in enumerate(((60, 26, 120, 6, '231d3e'), (210, 40, 150, 5, '3f2a52'), (380, 22, 170, 7, '231d3e'), (300, 60, 110, 4, '7a3c5c'), (470, 50, 100, 4, '3f2a52'), (120, 68, 90, 3, 'a84e58'))):
    for i in range(w): u = i / w; q = np.sin(np.pi * u); fel = int(h * q * (.7 + .4 * np.sin(u * 17 + k))); al = int(h * .5 * q * (.6 + .4 * np.sin(u * 11 + k * 2))); px[max(0, cy - fel):cy + al + 1, (cx + i - w // 2) % W] = H(c)[:3]
Image.fromarray(px).save('art/lakas/autos_eg.png', optimize=True)
# a hangok valódi hullámformái, egymás alatt: 56x16 képpont darabonként (hangproba.gd HANGOK sorrendje)
import re; nev = re.findall(r'\["(\w+)", "', open('scripts/hangproba.gd').read()); ki = Image.new('RGBA', (56, 16 * len(nev))); K = ImageDraw.Draw(ki)
import os
for i, n in enumerate(nev):
    f = next(f'hang/{n}.{e}' for e in ('ogg', 'wav') if os.path.exists(f'hang/{n}.{e}')); a = np.frombuffer(subprocess.run(['ffmpeg', '-v', 'error', '-i', f, '-t', '6', '-ac', '1', '-ar', '8000', '-f', 's16le', '-'], capture_output=True).stdout, '<i2') / 32768
    m = np.array([np.sqrt((q ** 2).mean()) for q in np.array_split(a, 56)]); m = np.round((m / m.max()) ** .7 * 7).astype(int)
    for j, v in enumerate(m): K.rectangle((j, i * 16 + 8 - v, j, i * 16 + 7 + max(v, 1)), fill=(255, 255, 255, 255))
ki.save('art/lakas/hullam.png', optimize=True); print(len(nev), 'hang')
# a játék motorhangja: két másodperces, körbeérő zúgás
import wave; SR = 22050; T = np.arange(2 * SR) / SR; m = sum(np.sin(2 * np.pi * 45 * k * T + k * k) / k ** 1.1 * (1 + .3 * np.sin(2 * np.pi * (k % 5 + 1) * T)) for k in range(1, 16)); m = np.tanh(m * .8); m = m / abs(m).max() * .5
w = wave.open('hang/autos_motor.wav', 'w'); w.setparams((1, 2, SR, len(m), 'NONE', '')); w.writeframes((m * 32767).astype('<i2').tobytes()); w.close()
