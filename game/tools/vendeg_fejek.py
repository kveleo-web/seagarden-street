"""Az étkező hátteréből kivágja a hátsó asztaloknál ülők fejét és vállát, hogy az ablak előtt elhaladó autó mögöttük maradjon.
Futtatás a game/ mappából: python3 tools/vendeg_fejek.py"""
from PIL import Image
im = Image.open('art/kantin/kantin_uj.png').convert('RGBA'); o = Image.new('RGBA', (350, 21))
h = lambda s: tuple(int(s[i:i + 2], 16) for i in (0, 2, 4))
KINT = {h(c) for c in '2f5677 1f3a5a 4c7490 7d8fa6 263248 a85a1e c25e36 802c1e 5c2018 3a1610 52363a'.split()}
BOKOR = {h(c) for c in '1f3a5a a85a1e c25e36 263248 2f5677'.split()}
for x0, x1 in ((18, 30), (69, 81), (109, 123), (160, 174), (195, 207), (304, 320)):
    for y in range(152, 173):
        for x in range(x0, x1):
            c = im.getpixel((x, y))
            if c[:3] not in (KINT if y < 167 else BOKOR): o.putpixel((x, y - 152), c)
o.save('art/kantin/vendeg_fejek.png')
