"""A Huntázia Parkplacc szövege a világ falain (Virág, 2026-12-28: „több helyen köszönjön vissza”, gagyi, de okés utóvilág).
Hivatalos tábla, firka, koncertplakát, cetli: mindig valami hétköznapi felületen, magyarázat nélkül. Az eredetiből dolgozik: python3 tools/huntazia.py"""
import re, unicodedata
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
    # cetli a kapun
    d.rectangle([410, 146, 424, 162], C('ecdeb8')); [d.line([(412, y), (412 + w, y)], C('5a4938')) for y, w in ((149, 9), (152, 10), (155, 7), (158, 10))]
    return im
if __name__ == '__main__':
    alul().save('art/vonat/aluljaro.png'); utca().save('art/utca/korut.png')
