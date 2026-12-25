"""Javítókör a konyhán és a plázán (2026-12-25).
Konyha: a sakktáblás csipke helyett redőzött vitrázsfüggöny, csipkés szegéllyel; alatta átlátszik az esti ablak.
Pláza: a kockás arcú plakát helyett egy parfümös üveg a plakáton (tisztább, nem torz arc).
Az eredetiekből (*_alap.png) indul. Futtatás a game/ mappából."""
from PIL import Image
import math
H = lambda s: tuple(int(s[i:i+2], 16) for i in (0, 2, 4))

im = Image.open('art/fejezet1/otthon_konyha_alap.png').convert('RGB'); px = im.load()
EJ = H('1c2436')
for (x0, x1) in ((30, 74), (82, 126)):
    for y in range(75, 111):
        for x in range(x0 - 1, x1 + 2):
            k = (x - x0) % 5
            c = H('ece6d8') if k in (1, 2) else (H('d8d0c2') if k in (0, 3) else H('bcb3a8'))
            if y <= 76: c = H('d8d0c2') if k % 2 else H('bcb3a8')   # felül összehúzva a karnison
            # csipkés szegély: félkörívek, alattuk az esti ablak
            iv = (x - x0) % 6
            if y >= 107 and y - 107 > 3 - abs(iv - 2.5):
                c = EJ
            if y == 106 and (x - x0) % 3 == 1: c = H('bcb3a8')
            px[x, y] = c
im.save('art/fejezet1/otthon_konyha_rajz.png')

im = Image.open('art/fejezet1/jelen_hatter_alap.png').convert('RGB'); px = im.load()
x0, y0, x1, y1 = 233, 121, 257, 157
for y in range(y0, y1 + 1):
    for x in range(x0, x1 + 1):
        t = (y - y0) / (y1 - y0)
        px[x, y] = H('f0bba8') if t < 0.62 or (x + y) % 2 else H('d4997e')
cx = (x0 + x1) // 2
# üveg: vállas, sötét, címkével; arany kupak
for y in range(y0 + 12, y1 - 4):
    w = 6 if y > y0 + 15 else 4 + (y - y0 - 12)
    for x in range(cx - w, cx + w + 1):
        c = H('1e2234') if x > cx - w + 1 else H('30354c')
        if x == cx - w + 2 and y < y1 - 8: c = H('6c8e9a')    # üvegfény
        px[x, y] = c
for y in range(y0 + 22, y0 + 28):
    for x in range(cx - 4, cx + 5): px[x, y] = H('ece6d8')
for x in range(cx - 2, cx + 3): px[x, y0 + 24] = H('30354c')
for y in range(y0 + 6, y0 + 12):
    for x in range(cx - 2, cx + 3): px[x, y] = H('b8a172') if x < cx + 2 else H('8c7a52') if False else H('b8a172')
for x in range(cx - 2, cx + 3): px[x, y0 + 6] = H('d8c596')
im.save('art/fejezet1/jelen_hatter_rajz.png')
print('kész')
