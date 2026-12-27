"""Anyu a kanapén, ahogy a babák szaporodnak: egyre görnyedtebb háttal, lejjebb ejtett fejjel (Virág, 2026-12-28). Szöveg nem beszél róla.
Az anyu_ul.png első képkockája a láb, a kéz és a kabát alja; a fej és a hát kézzel rajzolt. python3 tools/anyu_tartas.py"""
from PIL import Image
i = Image.open('art/haz/anyu_ul.png').convert('RGBA'); w = i.width // 3; f = i.crop((0, 0, w, 64))
SZ = {'a': 'b8a172', 'b': '8c7a52', 'c': 'd8c596', 'd': 'daa07c', 'e': 'e8b896', 'f': 'c08666', 'g': '9a644c', 'h': '527484', 'i': '6c8e9a', 'j': '3e5a6a', 'k': '2e4452'}
R = {1: (16, """.....aaa
...bccccc
..bbaaaaac
..bbaaaddd
..bbaaaddde
..bbaafddde
..bbaafddde
..bbaaffde
..bbaagfd
..bbaffg
.jiiiif
.jhhhhii
jjhhhhhi
jjhhhhhii
jjhhhhhhi
jjjhhhhhi
jjjjhhhhj
jjkjhhhkj"""), 2: (18, """......aaaa
....bcccccc
...bbaaaaaac
...bbaaaaaddd
...bbbaaaadddd
...bbbaaaffddde
...bbbaaagffde
..jbbbbaaggfg
.jiibbbaagg
.jhhhibbafi
jjhhhhiibhi
jjhhhhhhhhhi
jjhhhhhhhhhi
jjjhhhhhhhhj
jjjjhhhhhhj
jjkjjhhhhkj
.jhjhhhhhjj
.jhjjhhhkj""")}
for n, (y0, r) in R.items():
    r = r.split('\n'); l = Image.new('RGBA', (w * 3, 64))
    for k, m in enumerate((0, 1, 0)):      # beszéd közben a fej alig emelkedik
        c = Image.new('RGBA', (w, 64)); also = y0 + len(r); c.paste(f.crop((0, also, w, 64)), (0, also))
        for y, s in enumerate(r):
            for x, b in enumerate(s):
                if b != '.':
                    for d in ((0, m) if y < 9 else (0,)): c.putpixel((25 + x, y0 + y - d), tuple(int(SZ[b][q:q + 2], 16) for q in (0, 2, 4)) + (255,))
        l.paste(c, (k * w, 0))
    l.save(f'art/haz/anyu_lev{n}_ul.png')
