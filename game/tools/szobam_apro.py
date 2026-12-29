"""A kamaszszoba és a bécsi álom apró tárgyai a szoba finom rácsán (Virág, 2026-12-29: a takaró is ugyanúgy lépcsőzzön, mint a többi rajz).
-> art/haz/paplan.png (92×50, két kocka: sötétben, zseblámpával), art/haz/aprok.png (36×24-es kockák). Futtatás a game/ mappából."""
import math
from PIL import Image
h = lambda s: tuple(int(s[i:i + 2], 16) for i in (0, 2, 4)) + (255,)
W, H = 92, 50; lap = Image.new('RGBA', (W * 2, H)); BAY = [[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]
# a domborulat: a feje bal oldalt, a térde középen, a lába jobbra elfogy
PT = [(0, 40), (5, 31), (11, 20), (18, 11), (26, 5), (34, 3), (42, 5), (49, 10), (55, 12), (62, 10), (68, 12), (75, 19), (82, 27), (88, 35), (91, 42)]
def teto(x):
    for (a, b), (c, d) in zip(PT, PT[1:]):
        if a <= x <= c: u = (x - a) / (c - a); u = (1 - math.cos(u * math.pi)) / 2 * .5 + u * .5; return b + (d - b) * u
SOT, KOZ, VIL, EL = map(h, ('5d193d', '8a2140', 'ae2b3d', 'd04a58')); L = list(map(h, ('8a2140', 'b83440', 'd8603c', 'f09a4c', 'fcd07c')))
for k in (0, 1):
    p = lap.load()
    for x in range(W):
        t = teto(x); dt = teto(min(91, x + 2)) - teto(max(0, x - 2))
        for y in range(H):
            if y < t or (y > 46 + 1.5 * math.sin(x * .21)): continue
            m = y - t; f = .62 - dt * .11 - m * .017      # balról-fentről kap fényt
            for rx, ry, hx, hy in ((30, 14, 25, 44), (46, 16, 50, 40), (66, 18, 70, 42), (14, 26, 12, 42)):      # ráncok
                if ry <= y <= hy:
                    e = rx + (hx - rx) * (y - ry) / (hy - ry) + math.sin(y * .3) * 1.2; f -= .2 if 0 <= x - e < 1.6 else 0; f += .13 if -2 <= x - e < 0 else 0
            c = EL if m < 1.2 and dt < 1.5 else VIL if f > .56 else KOZ if f > .26 else SOT
            # a kockás minta a domborulatot követi
            gx = (x + int(m * .16)) % 16; gy = (m - 9) % 17; sor = int((m - 9) // 17)
            if m > 9 and 3 <= gx < 13 and 0 <= gy < 11 and x + 13 - gx < 86 and y < 42 and x > 9:
                vil = ((x + int(m * .16)) // 16 + sor) % 2 == 0; c = h('d8c0a8' if f > .4 else '9a86a0') if vil else h('5a1430' if f > .3 else '3e0f2c')
                if vil and 6 <= gx < 10 and 4 <= gy < 7: c = h('a8386e')
            if k:      # bent ég a zseblámpa: a szövet átereszti, legyezőben fogy
                d = math.hypot((x - 38) / 34, (y - 26) / 22); g = 1 - d
                if g > 0:
                    q = min(4, max(0, g * 5.4)); q = int(q) + (1 if (q % 1) * 16 > BAY[y % 4][x % 4] + .5 else 0); q = min(4, q)
                    c = L[q] if c not in (h('5a1430'), h('3e0f2c')) else L[max(0, q - 2)]
            p[x + k * W, y] = c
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
