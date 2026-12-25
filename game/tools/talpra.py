"""Talpra állítja a figuralapokat (2026-12-25).
Minden képkockát úgy told le, hogy a legalsó festett sora a talpsoron legyen:
felnőttnél (64 px) a 60., gyereknél (48 px) a 45. sor. Így a séta egyik képkockáján
sem emelkedik el a talp a padlótól. A Pixelwright-export után futtasd.
Futtatás a game/ mappából: python3 tools/talpra.py"""
from PIL import Image

LAPOK = ['anyu', 'ovono', 'vevo_a', 'vevo_b', 'or', 'bluem_felnott',
         'bluem_ovis', 'ovis_a', 'ovis_b', 'ovis_c']

def talpra(nev):
    p = f'art/fejezet1/{nev}.png'
    im = Image.open(p).convert('RGBA')
    h = im.size[1]
    talp = 60 if h == 64 else 45
    out = Image.new('RGBA', im.size)
    for i in range(im.size[0] // h):
        k = im.crop((i * h, 0, i * h + h, h))
        bb = k.getchannel('A').getbbox()
        out.paste(k, (i * h, talp - (bb[3] - 1)))
    out.save(p)

if __name__ == '__main__':
    for n in LAPOK:
        talpra(n)
    print('kész')
