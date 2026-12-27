"""A Huntázia Parkplacc szövege a világ falain (Virág, 2026-12-28: „több helyen köszönjön vissza”, gagyi, de okés utóvilág).
Hivatalos tábla, firka, koncertplakát, cetli: mindig valami hétköznapi felületen, magyarázat nélkül. Az eredetiből dolgozik: python3 tools/huntazia.py"""
import re, math, unicodedata
from PIL import Image, ImageDraw
F = 'tools/forras/keptar/'; C = lambda h: tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))
G = {k: v.split('/') for k, v in re.findall(r'"(.)": "([#./]+)"', open('scripts/betuk.gd').read())}
EK = {'\u0301': [(2, -2), (3, -3)], '\u0308': [(1, -2), (3, -2)], '\u030b': [(1, -2), (2, -3), (3, -2), (4, -3)]}
def szel(s): return sum(len(G[c][0]) + 1 if c in G else 3 for c in unicodedata.normalize('NFD', s) if c not in EK) - 1
def ir(im, s, x, y, c):
    p = im.load(); elozo = x
    for b in unicodedata.normalize('NFD', s):
        if b in EK: pk = [(elozo + a, y + d) for a, d in EK[b]]
        elif b in G: pk = [(x + a, y + d) for d, q in enumerate(G[b]) for a, k in enumerate(q) if k == '#']; elozo = x; x += len(G[b][0]) + 1
        else: x += 3; continue
        for a, d in pk:
            p[a, d] = C(c)
def alul():
    im = Image.open(F + 'aluljaro_regi.png').convert('RGBA'); a = im.getchannel('A'); im = im.convert('RGB'); d = ImageDraw.Draw(im)
    # koncertplakát a rózsaszín helyén: egy együttes, amelyet mindenhol hirdetnek
    for x in (130, 1222):
        d.rectangle([x, 84, x + 35, 133], C('e08a2a')); d.rectangle([x, 84, x + 35, 85], C('f6b85a')); d.rectangle([x + 34, 86, x + 35, 133], C('a85a1e'))
        for k in range(5): d.line([(x + 17, 104), (x - 0 + k * 9, 86)], C('f6b85a'))
        d.ellipse([x + 9, 90, x + 26, 107], C('2e2230')); d.ellipse([x + 11, 92, x + 24, 105], C('e08a2a')); d.rectangle([x + 13, 96, x + 22, 104], C('2e2230')); d.point([(x + 15, 99), (x + 20, 99)], C('f6b85a')); d.rectangle([x + 9, 96, x + 11, 101], C('2e2230')); d.rectangle([x + 24, 96, x + 26, 101], C('2e2230'))
        ir(im, 'HUNT', x + 6, 109, '2e2230'); ir(im, 'ÁZIA', x + 7, 122, '2e2230')
        d.polygon([(x, 133), (x + 5, 133), (x, 128)], C('4e7a6e')); d.polygon([(x + 28, 84), (x + 35, 84), (x + 35, 90)], C('4e7a6e')); d.line([(x + 28, 84), (x + 35, 90)], C('ecdeb8'))
    im.putalpha(a); return im
def utca():
    im = Image.open(F + 'korut_regi.png').convert('RGB'); d = ImageDraw.Draw(im)
    # parkolótábla a lámpaoszlopon, nyíllal
    for x, nyil in ((234, 1), (1391, -1)):
        d.rectangle([x - 27, 98, x + 27, 122], C('131624')); d.rectangle([x - 26, 99, x + 26, 121], C('c4ccd0')); d.rectangle([x - 25, 100, x + 25, 120], C('24589a'))
        ir(im, 'HUNTÁZIA', x - 23, 111, 'e6e8ec'); d.rectangle([x - 23, 101, x - 16, 107], C('e6e8ec')); d.rectangle([x - 21, 102, x - 21, 106], C('24589a')); d.rectangle([x - 20, 102, x - 18, 104], C('24589a')); d.point([(x - 19, 103)], C('e6e8ec'))
        a = x + 6; d.line([(a, 104), (a + 14, 104)], C('e6e8ec')); e = a + 14 if nyil > 0 else a
        for k in range(1, 4): d.line([(e - nyil * k, 104 - k), (e - nyil * k, 104 + k)], C('e6e8ec'))
        for a, b in ((x - 25, 119), (x - 24, 120), (x + 22, 120), (x + 25, 101)): d.point([(a, b)], C('8a5632'))
    # zászló az erkélyen: esőtől nehéz, alul rojtos
    X, Y = 541, 104
    d.line([(X - 1, 94), (X - 1, 124)], C('8a8296'))
    for k in range(17):
        for j in range(25 - (k * 5 % 4) - k // 5):
            u = j + k // 3
            if j > 17 and (k * 7 + j) % 5 == 0: continue
            c = ('8e3a44', 'a8a4a2', '4a6a4e')[min(2, k // 6)]; c = c if (k + j // 9) % 5 else {'8e3a44': '6a2a34', 'a8a4a2': '86828a', '4a6a4e': '38523e'}[c]
            im.putpixel((X + k, 95 + u), C(c))
    # „FOGVA TART A LÉ” (Virág kedvenc sora; a lé pénz, nem üdítő): lekopott, falra festett gyorskölcsön-reklám, a megálló fölött
    X, Y = 1660, 13; f = Image.new('RGBA', im.size); g = ImageDraw.Draw(f); s = 'FOGVA TART A LÉ';
    e = Image.new('RGB', (szel(s) + 2, 14)); ir(e, s, 0, 4, 'ffffff'); e = e.resize((e.width * 2, 28), 0).convert('L'); g.rectangle([X, Y, X + 222, Y + 31], C('b8863a') + (255,)); g.rectangle([X + 2, Y + 2, X + 220, Y + 29], outline=C('d8b468') + (255,))
    f.paste(Image.new('RGBA', e.size, C('5e2430') + (255,)), (X + 9, Y + 1), e); [f.paste(Image.new('RGBA', e.size, C('f0dca6') + (255,)), (X + q, Y), e) for q in (7, 8)]
    bx = X + 184; K = lambda h: C(h) + (255,)      # a lé: pénz. Két bankjegy és egy oszlop érme
    for dx, dy, c, v, so in ((6, 5, '4e7a5a', '86a878', '2e4e3c'), (0, 9, '6a9468', 'b0c690', '3a5e46')):
        g.rectangle([bx + dx, Y + dy, bx + dx + 23, Y + dy + 11], K(so)); g.rectangle([bx + dx + 1, Y + dy + 1, bx + dx + 22, Y + dy + 10], K(c)); g.rectangle([bx + dx + 3, Y + dy + 3, bx + dx + 20, Y + dy + 8], outline=K(v)); g.ellipse([bx + dx + 9, Y + dy + 3, bx + dx + 14, Y + dy + 8], K(v)); g.rectangle([bx + dx + 11, Y + dy + 5, bx + dx + 12, Y + dy + 6], K(so))
    for q, n in ((22, 4), (12, 2)):
        for k in range(n): g.rectangle([bx + q, Y + 25 - k * 3, bx + q + 9, Y + 27 - k * 3], K('8a4e1e')); g.rectangle([bx + q, Y + 25 - k * 3, bx + q + 9, Y + 26 - k * 3], K('e8b040')); g.rectangle([bx + q + 1, Y + 25 - k * 3, bx + q + 4, Y + 25 - k * 3], K('fae08a'))
    for x in range(X, X + 223):      # kopás: ahol lepergett, kilátszik a fal, és az éjszaka rajta ül
        for y in range(Y, Y + 40):
            r, gg, b, a = f.getpixel((x, y)); kop = math.sin(x * .13 + y * .31) + math.sin(x * .047 - y * .22) + math.sin(x * .29) * .5
            if not a or (kop > 1.75 if (r, gg, b) != C('f0dca6') else kop > 2.2) or (kop > 1.4 and (x + y) % 2 and (r, gg, b) != C('f0dca6')): continue
            w = im.getpixel((x, y)); t = .8; im.putpixel((x, y), tuple(int(p * t + q * (1 - t)) for p, q in zip((r, gg, b), w)))
    # cetli a kapun
    d.rectangle([410, 146, 424, 162], C('ecdeb8')); [d.line([(412, y), (412 + w, y)], C('5a4938')) for y, w in ((149, 9), (152, 10), (155, 7), (158, 10))]
    return im
if __name__ == '__main__':
    alul().save('art/vonat/aluljaro.png'); utca().save('art/utca/korut.png')
