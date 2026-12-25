"""A hal papírján a kenyér helyére hasábburgonyát, a kibontott hús helyére keret nélküli, letört bundájú húst tesz.
Futtatás a game/ mappából, egyszer: python3 tools/hal_foltok.py <a Pixelwright hal_foltok rajza>"""
import sys
from PIL import Image
P = 'art/intermezzo/hal_papiron.png'
im = Image.open(P).convert('RGB')
px = im.load()
kod = lambda c: '%02x%02x%02x' % c
# a kenyér lekerül: alatta a papír és a hajtása
for y in range(156, 218):
    for x in range(88, 164):
        if kod(px[x, y]) in ('a46c3e', 'd8c596', 'b8a172', 'ecdeb8'):
            px[x, y] = (0xc3, 0xca, 0xc0) if x < 89 + (y - 152) * 0.24 else (0xff, 0xfb, 0xe6)
# a barna keret helyén bunda
for y in range(88, 150):
    for x in range(144, 266):
        if kod(px[x, y]) == '8a5632':
            px[x, y] = (0xe0, 0x8a, 0x2a) if x < 225 else (0xa8, 0x5a, 0x1e)
f = Image.open(sys.argv[1]).convert('RGBA')
im.paste(f, (0, 0), f)
im.save(P)
