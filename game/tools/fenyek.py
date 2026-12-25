"""Fények és hangulat a háttereken (2026-12-25), a két kísérleti ág ötlete alapján:
mélyebb, festőibb paletta, a fényforrások körül meleg fényfoltok. Éles pixelekkel:
a fényerő finom lépcsőkben változik, a lépcsők között 4×4-es rendezett dither (festői, de pixelpontos),
így nincs elmosás, és a rajz körvonalai megmaradnak. A világos falakat kevésbé világítja, hogy ne égjenek ki.
Bemenet: *_rajz.png (a javító scriptek kimenete), kimenet: a játék háttere.
Futtatás a game/ mappából, a javító scriptek után: python3 tools/fenyek.py"""
from PIL import Image
import math

LEPCSO = 10  # ennyi lépcsőre kvantálja a fényerőt
BAYER = [[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]
import colorsys

TELIT, MELY = 1.18, 1.12

def vilagit(nev, amb, fenyek, ablakok=()):
    im = Image.open(f'art/fejezet1/{nev}_rajz.png').convert('RGB'); px = im.load()
    W, H = im.size
    for y in range(H):
        for x in range(W):
            r, g, b = px[x, y]
            # hangolás: kicsit telítettebb, mélyebb árnyékok
            h, l, sat = colorsys.rgb_to_hls(r / 255, g / 255, b / 255)
            sat = min(1, sat * TELIT); l = l ** MELY
            r, g, b = [int(v * 255) for v in colorsys.hls_to_rgb(h, l, sat)]
            vil = 1 - 0.55 * l
            th = (BAYER[y % 4][x % 4] + 0.5) / 16
            lr, lg, lb = amb
            for (fx, fy, rx, ry, szin, ero) in fenyek:
                d = math.hypot((x - fx) / rx, (y - fy) / ry)
                if d < 1:
                    v = (1 - d) ** 1.6 * LEPCSO; k = (int(v) + (1 if v - int(v) > th else 0)) / LEPCSO * ero * vil
                    lr += szin[0] * k; lg += szin[1] * k; lb += szin[2] * k
            for (x0, y0, x1, y1) in ablakok:   # az ablak/kirakat maga világít: nem sötétül
                if x0 <= x < x1 and y0 <= y < y1:
                    lr, lg, lb = max(lr, 1), max(lg, 1), max(lb, 1)
            px[x, y] = (min(255, int(r * lr)), min(255, int(g * lg)), min(255, int(b * lb)))
    im.save(f'art/fejezet1/{nev}.png')

MELEG = (0.50, 0.34, 0.12)
NAPPAL = (0.22, 0.18, 0.10)
# konyha, este: hűvös félhomály, a függőlámpa meleg foltja az asztalon
# a konyhát már a konyha_fest.py festi
# vilagit('otthon_konyha', (0.64, 0.64, 0.80), [(290, 30, 230, 220, MELEG, 1.3)])
# ovi, őszi délelőtt: az ablakokon át beeső meleg fény
vilagit('ovi_terem', (0.84, 0.82, 0.86), [(160, 230, 220, 70, NAPPAL, 1.2)])
# FLIDA: a bolt fénye, a polcok felé erősebb
vilagit('flida_bolt', (0.86, 0.85, 0.90), [(330, 60, 260, 200, (0.22, 0.18, 0.12), 1.0)])
# pláza, ma: sötétebb folyosó, a BOMIDO belseje világít, fény ömlik ki a padlóra
vilagit('jelen_hatter', (0.58, 0.60, 0.74), [(245, 262, 200, 50, MELEG, 1.1)], [(96, 80, 395, 236)])
print('kész')
