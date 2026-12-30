"""A kamaszszoba és a bécsi álom apró tárgyai a szoba finom rácsán (Virág, 2026-12-29: a takaró is ugyanúgy lépcsőzzön, mint a többi rajz).
-> art/haz/paplan.png (122×70, két kocka: sötétben, zseblámpával), art/haz/aprok.png (36×24-es kockák). Futtatás a game/ mappából."""
import math
from PIL import Image
h = lambda s: tuple(int(s[i:i + 2], 16) for i in (0, 2, 4)) + (255,)
# A takaró, amikor Bluem alatta van (Virág, 2026-12-30: „csak kerüljön valami, azaz én, a takaró alá”): ugyanaz a rajz a szoba lapjáról, csak kidomborodik.
# A kockák mérete, a szegély és a párna változatlan; a kockák a púppal együtt följebb csúsznak.
W, H, X0, Y0 = 122, 70, 46, 162; lap = Image.new('RGBA', (W * 2, H)); BAY = [[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]
sz = Image.open('art/dupla/szobam.png').convert('RGBA').crop((480 + X0, Y0, 480 + X0 + W, Y0 + H)).load()
PT = [(0, 0), (8, 3), (18, 17), (29, 25), (38, 26), (47, 22), (57, 13), (66, 11), (75, 13), (84, 10), (95, 4), (106, 0), (121, 0)]      # feje, háta, dereka, térde, lába
def pup(x):
    for (a, b), (c, d) in zip(PT, PT[1:]):
        if a <= x <= c: u = (x - a) / (c - a); u = (1 - math.cos(u * math.pi)) / 2 * .5 + u * .5; return b + (d - b) * u
sot = lambda c, m: tuple(round(v * m) for v in c[:3]) + (255,)
for x in range(W):
    p = lap.load(); hh = pup(x); dt = pup(min(W - 1, x + 3)) - pup(max(0, x - 3)); fent = next((y for y in range(24, H) if sz[x, y][3] and sum(sz[x, y][:3]) and y >= 32 - 1), None)
    if x < 2 or x > 119 or hh < .6: continue
    top = 32 if 8 <= x <= 113 else 34; r = lambda v: int(round(v))      # a takaró felső széle a lapon (y = 194), a kockáké 202, a varrásé 217, a szegélyé 224
    P = [(top - r(hh), top), (40 - r(hh * .6), 40), (53 - r(hh * .6), 53), (55 - r(hh * .32), 55), (62, 62), (68, 68)]
    for y in range(P[0][0], 68):
        for (a, sa), (b, sb) in zip(P, P[1:]):
            if a <= y < b: q = sa + (y - a) * (sb - sa) / (b - a); break
        q = int(q); c = sz[x, q]
        if not c[3] or (x < 9 and hh < 3): continue
        if y - P[0][0] < 2: c = sz[x if 8 <= x <= 112 else 60, 33]      # a világos él a púp tetején is végigfut
        elif q < 40 and 8 <= x <= 112: c = sz[x, 38]
        m = 1
        le = y - P[0][0]      # a fénytől elforduló oldal sötétebb; az árnyék széle a púppal együtt dől
        if dt < -1.5 and 2 <= le < min(20, 14 + (x - 47) * .3) and x > 44 + le * .35: m = .8
        for rx, ry, hx, hy in ((62, 22, 57, 44), (80, 24, 76, 40), (24, 16, 15, 44)):      # ahol a test alatt megtörik az anyag
            if ry <= y <= hy and abs(x - (rx + (hx - rx) * (y - ry) / (hy - ry))) < 1: m *= .8
        c = sot(c, m); p[x, y] = c
        d = 1 - math.hypot((x - 36) / 40, (y - 32) / 30); g = d * 3.4      # bent ég a zseblámpa: a szövet átereszti
        n = 0 if g <= 0 else min(3, int(g) + (1 if (g % 1) * 16 > BAY[y % 4][x % 4] + .5 else 0)); F_ = (255, 196, 104)
        p[x + W, y] = tuple(round(a + (b - a) * (0, .22, .42, .6)[n]) for a, b in zip(c[:3], F_)) + (255,)
lap.save('art/haz/paplan.png')
SZ = {'r': 'c23446', 'R': 'dc5868', 'd': '9c2438', 'D': '6e1a30', 'b': '4a2e1e', 'g': '5a8a4c', 'w': 'fffbe8', 'v': 'd8cdb8', 'm': 'a8386e', 'k': '26406a', 'o': 'e0a05a', 'O': 'f6c884', 'y': 'fffbef', 'B': 'a86a34',
      'a': '8fb0cc', 'A': 'c4dcea', 's': '6a7086', 'S': '4e5468', 'l': 'ffdc8a', 'n': '6e4426', 'N': '4a2c1a', 'z': '3e7a5a', 'Z': '5a9a74', 'e': 'd09a34', 'E': 'ecc060', 'x': '1e1a28', 'j': '8a6a24', 'p': '8a88b0', 'P': 'b0aed0', 'q': '6a688c', 'c': 'f4ecd8', 'f': 'fff0b8', 'i': 'b87a2a'}
T = [      # alma, füzet, csillag, bögre, hógömb, vonat (piros, zöld, sárga), csengő, galamb áll, galamb fel, galamb le, villamoskocsi
 '....bg..|....bgg.|.rrrbrr.|rRRrrrrr|rRwrrrrd|rRrrrrrd|rrrrrrdd|.rrrrdd.|..dddd..',
 '.wwwwwwwww.wwwwwwwww.|wvvvvvvvwwwvvvvvvvvw|wwwwwwwwwvwwwwwwwwww|wvvvvvvwwvwvvvvvwwww|mmmmmmmmmmmmmmmmmmmm|.dddddddddddddddddd.',
 '........O........|........O........|.......OOo.......|.......OOo.......|......OOOoo......|OOOOOOOyyooooooo.|..OOOOOyyoooooB..|....OOOOoooBB....|.....OOOoooB.....|.....OOoooooB....|....OOo...ooB....|...OOo.....ooB...|...O.........B...',
 'cccccccc..|vccccccv..|rRrrrrddrr|rRrrrrdd.r|rRrwwrdd.r|rRrwwrddrr|rRrrrrdd..|rrrrrddd..|.ddddDD...',
 '.....AAAAAA.....|...AAyyAAAAAA...|..AyyAAAAAAAAa..|.AyAAAAAAAAAAAa.|.AyAssssssAAAAa.|.AAAssssssSAAAa.|.AAAsxsslsSAAAa.|.AAAssssssSAAaa.|.aAAsxssxsSAAa..|..aAssssssSAaa..|...yyyyyyyyyy...|..nnnnnnnnnnnn..|.nBnnnnnnnnnNNn.|.NNNNNNNNNNNNNN.',
 '.......xx.|......xxxx|rrrr...xx.|rlrr...xx.|rlrrRRRRRR|rrrrrrrrrd|rrrrrrrrdd|dddddddddd|.xx....xx.|.xx....xx.',
 '..........|..........|..........|ZZZZZZZZZZ|zllzzllzzz|zllzzllzzz|zzzzzzzzzz|SSSSSSSSSS|.xx....xx.|.xx....xx.',
 '..........|..........|..........|EEEEEEEEEE|ellreellre|ellreellre|eeeeeeeeei|iiiiiiiiii|.xx....xx.|.xx....xx.',
 '......jj......|.....eeee.....|...EEeeeeee...|..EfEeeeeeei..|.EfEeeeeeeeii.|.EEeeeeeeeeii.|.eeeeeeeeeiii.|jjjjjjjjjjjjjj|.jjjjjjjjjjjj.',
 '....pp..|....pxi.|..Pppp..|qPPppp..|qqppp...|..i.i...',
 'P.......|PP......|.PP.pp..|.PPPpxi.|qqpppp..|..qpp...',
 '....pp..|....pxi.|qqpppp..|..PPpp..|.PP.....|.P......',
 '..SSSSSSSSSSSSSSSSSSSSSSSSSSSSSS..|.EEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEE.|EfffeffffeffffeffffeffffeffffeffE|efffeffffeffffeffffeffffeffffeffe|efffeffffeffffeffffeffffeffffeffe|eeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee|cccccccccccccccccccccccccccccccccc|eeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee|eeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeei|iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii|...xxxxxx.............xxxxxx.....|....xxxx...............xxxx......']
o = Image.new('RGBA', (36 * len(T), 24)); q = o.load()
for i, s in enumerate(T):
    for y, r in enumerate(s.split('|')):
        for x, c in enumerate(r):
            if c != '.': q[i * 36 + x, y] = h(SZ[c])
o.save('art/haz/aprok.png'); print([(len(s.split('|')[0]), len(s.split('|'))) for s in T])
