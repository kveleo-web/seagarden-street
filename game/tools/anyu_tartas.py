"""Anyu a kanapén, ahogy a babák szaporodnak: egyre ziláltabb (Virág, 2026-12-28: „dishevelled”). Szöveg nem beszél róla.
1: kócos haj, félregombolt, kilógó aljú kardigán, papucs. 2: szétcsúszott, arcba lógó haj, fakó köntös a ruhája fölött, felemás zokni, egy papucs.
Az anyu_ul.png első képkockája az alap; a fej és a hát kézzel rajzolt. python3 tools/anyu_tartas.py"""
from PIL import Image
i = Image.open('art/haz/anyu_ul.png').convert('RGBA'); w = i.width // 3; f = i.crop((0, 0, w, 64))
H = lambda h: tuple(int(h[q:q + 2], 16) for q in (0, 2, 4)) + (255,)
SZ = {'a': 'b8a172', 'b': '8c7a52', 'c': 'd8c596', 'd': 'daa07c', 'e': 'e8b896', 'f': 'c08666', 'g': '9a644c', 'h': '527484', 'i': '6c8e9a', 'j': '3e5a6a', 'k': '2e4452', 'w': 'd2d7cc'}
KONTOS = {'h': 'a47c86', 'i': 'c49ea2', 'j': '7c5a66', 'k': '5c4250'}
R = {1: (14, 11, """....ab.....
..baabaab..
.baaaccaaa.
bbaacaaaaaa
.bbaaaaaddd
.bbaaaabdde
bbbaaafadde
bbbbaaffdde
.bbbbaffde.
bbbbbaagfd.
bb.bbaagg..
.b.bbaag...
.jiibwiw...
.jhhhhwi...
jjhhhhhwi..
jjhhhhhhi..
jjhhhhhwhi.
jjjhhhhhi..
jjjjhhhhj..
jjkjhhhkj.."""), 2: (13, 14, """......ab......
...baaaaab....
..baaccaaaa...
..baacaaaaab..
.bbaaaaaaddd..
.bbaaaabaddde.
..bbaaabaddde.
.bbbaaabafdde.
.bbbbaaabfdde.
..bbbaaabffde.
.bbabbaaaggf..
..bjbbaaagg...
..jiibbbaagg..
..jhhhibbawi..
.jjhhhhiiwwhi.
.jhhhhhhhiwhi.
.jhhhhhhhhihhi
.jjhhhhhhhihj.
.jjjhhhhhihhj.
.jkjjhhhhihkj.
.jhjhhhhhihj..
.jhjjhhhkihj..""")}
for n, (y0, fejs, r) in R.items():
    r = r.split('\n'); l = Image.new('RGBA', (w * 3, 64)); sz = {**SZ, **(KONTOS if n == 2 else {})}; x0 = 25 if n == 1 else 24
    for k, m in enumerate((0, 1, 0)):      # beszéd közben a fej alig emelkedik
        c = Image.new('RGBA', (w, 64)); also = y0 + len(r); c.paste(f.crop((0, also, w, 64)), (0, also)); p = c.load()
        if n == 2:      # a köntös ujja és szárnya
            cs = {H(SZ[q])[:3]: H(v) for q, v in KONTOS.items()}
            for x in range(w):
                for y in range(also, 64):
                    if p[x, y][:3] in cs and p[x, y][3]: p[x, y] = cs[p[x, y][:3]]
            for y in range(45, 56 ):      # leér a kanapé elé, az öve lóg
                for x in range(26, 34): p[x, y] = H(KONTOS['j' if x < 28 or y > 53 else 'h'])
            for y in range(41, 55): p[34, y] = H('c49ea2')
            for y in range(44, 57): p[35, y] = H('7c5a66')
        else:      # kilógó ingalj
            for x, y in ((30, 45), (31, 45), (32, 45), (33, 45), (31, 46), (32, 46), (33, 46), (32, 47)): p[x, y] = H('d2d7cc')
        for x in range(w):      # lábbeli: a cipő helyett
            for y in range(56 if n == 2 else 57, 64):
                if p[x, y][3] and p[x, y][:3] in (H('d2d7cc')[:3], H('b2bcb3')[:3]): p[x, y] = H({1: '9c4a52', 2: 'c8b45a' if x > 42 else '9c4a52'}[n]) if y > 58 else H('e8b896' if n == 1 else 'd2d7cc')
        for y, s in enumerate(r):
            for x, b in enumerate(s):
                if b != '.':
                    for d in ((0, m) if y < fejs else (0,)): p[x0 + x, y0 + y - d] = H(sz[b])
        l.paste(c, (k * w, 0))
    l.save(f'art/haz/anyu_lev{n}_ul.png')
