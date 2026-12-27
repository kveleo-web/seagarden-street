#!/usr/bin/env python3
# Terrence régi blogja a mentett lapok közt (lakas.gd): a szöveg a szovegek.gd-ből kerül rá. Futtatás a game mappából.
import random
from PIL import Image
random.seed(11)
c = lambda h: tuple(int(h[i:i + 2], 16) for i in (0, 2, 4)) + (255,)
W, H = 320, 206
i = Image.new('RGBA', (W, H), c('1e1520')); p = i.load()
def t(x, y, w, h, q):
    for b in range(y, y + h):
        for a in range(x, x + w): p[a, b] = c(q)
t(1, 1, W - 2, H - 2, 'bdb8ae'); t(1, 1, W - 2, 1, 'ece8dc'); t(3, 3, W - 6, 11, '26406a')
t(4, 16, 11, 9, 'ece8dc'); t(17, 16, 11, 9, 'ece8dc'); t(32, 16, W - 38, 9, 'f8f5ea')
t(3, 28, W - 6, H - 31, '141a2c')
for _ in range(120):      # csempézett csillagos háttér, ahogy akkor szokás volt
    x, y = random.randrange(40), random.randrange(40); q = random.choice(['26406a', '26406a', '4c7490', '94bcd8'])
    for a in range(3 + x, W - 3, 40):
        for b in range(28 + y, H - 3, 40):
            if _ < 16: p[a, b] = c(q)
t(16, 36, 288, 24, '26406a'); t(16, 59, 288, 1, 'f6b85a')
for x in range(16, 304):      # éjszakai háztetők a fejlécben
    h = [6, 9, 5, 11, 7, 8, 12, 6][(x // 13) % 8]
    for y in range(59 - h, 59): p[x, y] = c('141a2c')
    if (x // 2) % 5 == 1 and (x // 13) % 3 == 0 and h > 7: p[x, 59 - h + 3] = c('f6b85a')
t(16, 62, 212, 138, '222c46'); t(232, 62, 72, 138, '1b2338')
for k in range(7): t(238, 84 + k * 9, [44, 38, 50, 30, 46, 36, 41][k], 3, '3e5474')      # régi hónapok
i.save('art/fejezet3/blog_lap.png')
