"""A sarki néni: a vevo_b figura őszen, szilvakék kabátban, sötét szoknyaszínnel. Futtatás a game/ mappából."""
from PIL import Image
H = lambda s: tuple(int(s[i:i+2], 16) for i in (0, 2, 4))
M = {'1e1520': '5d6070', '2e1f2c': '7c8094', '45303e': '4a4e62', '644656': 'b2b2bc',      # haj
     '142a28': '221e30', '1c3832': '302a44', '26483e': '403858', '34584a': '52486c', '4a6c5a': '675d86'}  # kabát
NADRAG = {'1e1520': '1e1520', '2e1f2c': '221e30', '45303e': '302a44', '644656': '403858'}
im = Image.open('art/fejezet1/vevo_b.png').convert('RGBA'); px = im.load()
for y in range(im.height):
    for x in range(im.width):
        p = px[x, y]
        if not p[3]: continue
        k = '%02x%02x%02x' % p[:3]
        c = (NADRAG if y > 24 and k in NADRAG else M).get(k)
        if c: px[x, y] = H(c) + (p[3],)
im.save('art/fejezet1/neni.png')
t = open('art/fejezet1/vevo_b.tres').read().replace('vevo_b.png', 'neni.png')
open('art/fejezet1/neni.tres', 'w').write(t)
