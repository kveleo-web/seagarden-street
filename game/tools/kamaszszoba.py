"""A kamaszszoba poszterei és a bécsi karácsonyi álom -> art/haz/kamasz_poszter.png, art/haz/becs_alom.png. Az együttesek kitaláltak.
Futtatás a game/ mappából: python3 tools/kamaszszoba.py"""
import random, math
from PIL import Image
r = random.Random(12)
H = lambda s: tuple(int(s[i:i + 2], 16) for i in (0, 2, 4)) + (255,)
F = {'O': '757', 'N': '755', 'L': '117', 'Y': '525', '4': '557', 'U': '557', 'T': '722', 'H': '575', 'E': '737', 'M': '775', 'A': '757', 'D': '356', 'W': '577', 'S': '727'}
G = {'O': [7,5,5,5,7], 'N': [6,5,5,5,5], 'L': [4,4,4,4,7], 'Y': [5,5,7,2,2], '4': [5,5,7,1,1], 'U': [5,5,5,5,7], 'T': [7,2,2,2,2], 'H': [5,5,7,5,5], 'E': [7,4,6,4,7], 'M': [5,7,7,5,5], 'A': [7,5,7,5,5], 'D': [6,5,5,5,6], 'W': [5,5,7,7,5], 'S': [7,4,7,1,7]}
def ir(p, s, x, y, c):
    for ch in s:
        if ch == ' ': x += 2; continue
        for j, b in enumerate(G[ch]):
            for i in range(3):
                if b >> (2 - i) & 1: p[x + i, y + j] = c
        x += 4
def t(p, x, y, w, h, c):
    for j in range(h):
        for i in range(w):
            if 0 <= x + i < im.width and 0 <= y + j < im.height: p[x + i, y + j] = H(c) if isinstance(c, str) else c
def ell(p, cx, cy, rx, ry, c):
    for j in range(int(cy - ry), int(cy + ry) + 1):
        for i in range(int(cx - rx), int(cx + rx) + 1):
            if ((i - cx) / rx) ** 2 + ((j - cy) / ry) ** 2 <= 1: p[i, j] = H(c)
def lap(p, x, y, w, h, felso, also):      # papír, lepattogó sarok, cellux
    for j in range(h):
        for i in range(w): p[x + i, y + j] = H(felso if j / h + (.12 if (i + j) % 2 else 0) < .6 else also)
    for a, b in ((x - 1, y), (x + w - 2, y), (x - 1, y + h - 1), (x + w - 2, y + h - 1)): t(p, a, b, 3, 1, 'efe6d0')
def fej(p, x, y, bor, haj, hossz, kozep=True):
    t(p, x, y + 1, 5, 5, bor); t(p, x + 1, y + 6, 3, 1, bor); t(p, x, y, 5, 2, haj); t(p, x - 1, y + 1, 1, hossz, haj); t(p, x + 5, y + 1, 1, hossz, haj)
    if kozep: p[x + 1, y + 2] = H(haj); p[x + 3, y + 2] = H(haj)      # középen elválasztott, szembe lógó
    p[x + 1, y + 3] = p[x + 3, y + 3] = H('2a2028')
im = Image.new('RGBA', (240, 135)); p = im.load()
# ONLY 4 YOU: öten vannak
lap(p, 139, 14, 48, 47, '4aa4aa', 'c85690')
for i in range(7): t(p, 141 + i * 6, 16 + i * 2, 5, 1, '94d2c8')
ALAK = [(142, 27, 'daa07c', 'dcbc74', 'fffbe6', 5), (151, 24, 'aa6c40', '2a1d18', 'f6b85a', 3), (160, 21, 'e8b896', 'f4e2a8', 'fffbe6', 6), (169, 24, 'daa07c', '40291f', '7a5ab0', 5), (177, 27, 'e8b896', 'b86a3a', 'fffbe6', 4)]
for x, y, bor, haj, ing, l in ALAK:
    t(p, x - 1, y + 7, 8 if x < 177 else 7, 53 - y - 7, ing); t(p, x + 2, y + 7, 2, 7, bor); t(p, x - 1, y + 9, 1, 40 - y, 'b2b2bc'); fej(p, x, y, bor, haj, l)
t(p, 156, 33, 3, 8, 'fffbe6'); t(p, 155, 31, 3, 3, 'e8b896')      # a középső a szívére teszi a kezét
t(p, 139, 53, 48, 8, 'f2c14e'); ir(p, 'ONLY 4 YOU', 145, 55, H('9c2438'))
# THE MEADOWS: heten egy család, derékig érő haj, bársonymellény, gitár, naplemente
lap(p, 47, 4, 33, 33, 'f6b85a', 'e07a4a'); ell(p, 70, 11, 4, 4, 'fff0b8'); t(p, 47, 26, 33, 4, '56744c')
for i, (x, m, haj, r_) in enumerate([(48, 17, 'dcbc74', '7a2652'), (52, 13, '6e5c3c', '3e5e44'), (56, 9, '40291f', '4a2e1e'), (61, 7, 'b8924a', '802c1c'), (66, 11, 'dcbc74', '4a3a78'), (70, 15, '9c4224', '3e5e44'), (74, 19, 'f4e2a8', '7a2652')]):
    t(p, x, m + 4, 5, 29 - m - 3, r_); t(p, x + 1, m, 3, 4, 'e8b896'); t(p, x, m - 1, 5, 2, haj); t(p, x, m, 1, 12, haj); t(p, x + 4, m, 1, 12, haj); p[x + 1, m + 2] = p[x + 3, m + 2] = H('2a2028')
ell(p, 63, 22, 3, 2, 'c8843c'); t(p, 66, 19, 5, 1, '4a2e1e'); p[63, 22] = H('2a1d18')
t(p, 47, 30, 33, 7, '802c1c'); ir(p, 'MEADOWS', 50, 31, H('f6eeb0'))
# a legszőkébb külön is, szívecskékkel, az ágy fölött
lap(p, 51, 62, 27, 31, 'f0a8c4', 'c85690'); fx, fy = 58, 67
t(p, fx - 2, fy, 15, 21, 'f4e2a8'); t(p, fx, fy + 3, 11, 13, 'e8b896'); t(p, fx, fy + 3, 4, 3, 'f4e2a8'); t(p, fx + 7, fy + 3, 4, 3, 'f4e2a8'); t(p, fx - 2, fy + 17, 15, 9, 'fffbe6'); t(p, fx + 3, fy + 16, 5, 5, 'daa07c')
for a in (2, 7): t(p, fx + a, fy + 7, 2, 2, '286e82')
t(p, fx + 4, fy + 12, 4, 1, 'b04a4a')
for x, y in ((53, 64), (73, 66), (72, 84), (53, 82)): t(p, x, y, 2, 1, 'c23446'); t(p, x + 2, y - 1, 1, 2, 'c23446'); p[x + 1, y + 1] = H('c23446')
p[63, 81] = p[64, 81] = p[66, 81] = H('c23446')      # rúzsnyom
# magazinból kivágott csík az ajtó fölött, és matricák a magnón
for i, c in enumerate(['7a5ab0', '4aa4aa', 'f2c14e', 'c85690']):
    t(p, 197 + i * 7, 9 + (i % 2) * 2, 6, 9, c); t(p, 198 + i * 7, 11 + (i % 2) * 2, 4, 4, 'e8b896'); t(p, 198 + i * 7, 10 + (i % 2) * 2, 4, 2, ['dcbc74', '40291f', 'b86a3a', 'f4e2a8'][i])
for x, y, c in ((143, 72, 'c85690'), (164, 82, 'f2c14e'), (145, 82, '4aa4aa')): t(p, x, y, 2, 2, c)
szoba = Image.open('art/haz/szobam.png').convert('RGBA')
NAP = {}
for y in range(20, 70):
    for x in range(84, 132):
        c = szoba.getpixel((240 + x, y)) if szoba.getpixel((240 + x, y))[3] else szoba.getpixel((x, y))
        if c[2] > c[0] + 4 and sum(c[:3]) < 330: p[x, y] = H('9cc4d4' if y < 44 else 'c4dcdc' if y < 52 else '8aa886')
        elif 88 < x < 128 and 23 < y < 68 and c[:3] in ((255, 251, 239), (255, 240, 184), (248, 184, 90), (246, 184, 90), (255, 246, 196)): p[x, y] = H('9cc4d4' if y < 44 else 'e8dcc8')
im.save('art/haz/kamasz_poszter.png')

# Bécs álomban: meleg fényű karácsonyi vásár, hó, templomtorony. 480 széles, végig lehet sétálni rajta.
W, HH = 480, 135; im = Image.new('RGBA', (W, HH)); p = im.load(); B = [[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]
EG = ['1c2142', '2a2f5c', '45407a', '6e5488']
for y in range(HH):
    for x in range(W): k = min(2.99, y / 88 * 3); p[x, y] = H(EG[int(k) + (1 if k % 1 * 16 > B[y % 4][x % 4] else 0)])
for _ in range(60): p[r.randrange(W), r.randrange(55)] = H('c8c4e8')
def haz(x, w, m, c, ab, teto):
    t(p, x, m, w, 108 - m, c); t(p, x, m, 2, 108 - m, teto); t(p, x - 1, m, w + 2, 2, 'e4e0f0'); 
    for i in range(6): t(p, x + 2 + i, m - i - 1, w - 4 - 2 * i, 1, teto if i else 'cfcbe6')
    for y in range(m + 7, 84, 13):
        for a in range(x + 5, x + w - 6, 10):
            vil = r.random() < .62; t(p, a - 1, y - 1, 7, 9, ab); t(p, a, y, 5, 7, ('f6b85a' if r.random() < .7 else 'ffdc8a') if vil else '2a2f5c'); t(p, a + 2, y, 1, 7, ab); t(p, a - 1, y + 8, 7, 1, 'e4e0f0')
hx = 0
for w, m, c in [(46, 44, '7a5a78'), (38, 34, '8c6c6a'), (52, 48, '5c5480')]: haz(hx, w, m, c, 'cdb8b0', '3c3560'); hx += w
# a dóm: csúcsos torony, cikcakkos cseréptető
for y in range(4, 108):
    k = min(11, (y - 4) * .22); t(p, int(176 - k), y, int(2 * k) + 1, 1, '3a3562' if y % 9 else '5a5284'); t(p, int(176 + k * .4), y, max(1, int(k * .5)), 1, '56507e')
for y in range(52, 108):
    for x in range(188, 250):
        if y > 52 + max(0, 200 - x) * 1.2: z = (abs((x + y) % 12 - 6) + y) % 9; p[x, y] = H(['5a4a78', 'a87a4a', '3e6a6a'][z // 3]) if y < 78 else H('46406e')
for a in range(194, 246, 13): t(p, a, 84, 6, 16, 'ffdc8a'); t(p, a + 1, 82, 4, 2, 'ffdc8a'); t(p, a + 3, 84, 1, 16, '3a3562'); t(p, a, 90, 6, 1, 'c85690')
hx = 250
for w, m, c in [(44, 40, '86687c'), (54, 50, '5c5480'), (40, 32, '8c6c6a'), (48, 46, '7a5a78'), (46, 38, '665a86')]: haz(hx, w, m, c, 'cdb8b0', '3c3560'); hx += w
t(p, 0, 108, W, 27, 'c2c4e4')
for y in range(108, 135):
    for x in range(W):
        n = math.sin(x * .05 + y * .3) + math.sin(x * .021 - y * .17)
        p[x, y] = H('e6e4f4') if n > .5 else H('a6a6d2') if n < -.9 or (y < 111 and (x + y) % 2) else H('c8c8e8')
# bódék
for i, x in enumerate((26, 88, 292, 352, 410)):
    s = ['9c2438', '3e6a4a'][i % 2]; t(p, x, 78, 46, 32, '4a2e1e'); t(p, x + 3, 84, 40, 13, 'f6b85a'); t(p, x + 3, 84, 40, 3, 'ffe6a0'); t(p, x, 97, 46, 3, 'a46c3e')
    for a in range(0, 46, 5): t(p, x + a, 100, 4, 10, '6e4426')
    for a in range(-2, 48, 6): t(p, x + a, 74, 3, 6, s); t(p, x + a + 3, 74, 3, 6, 'f6eeb0')
    t(p, x - 2, 71, 50, 3, 'fffbff'); t(p, x + 6, 69, 30, 2, 'e4e0f0')
    for a in range(x + 5, x + 42, 7):
        c = r.choice(['c23446', 'f2c14e', '8a5632', 'fffbe6']); t(p, a, 92, 4, 5, c); p[a + 1, 91] = H(c); t(p, a + 1, 86, 2, 3, r.choice(['c23446', 'fffbe6', 'e08a2a']))
im.save('art/haz/becs_alom.png')
# a fenyő külön, hogy égjen
w, h = 64, 100; f = Image.new('RGBA', (w, h)); p = f.load(); t(p, 29, 90, 6, 10, '4a2e1e')
for y in range(10, 93):
    k = 3 + ((y - 10) % 17) * .62 + (y - 10) * .24
    for x in range(int(32 - k), int(32 + k) + 1):
        if 0 <= x < w and not ((y - 10) % 17 > 14 and x % 3 == 0): p[x, y] = H('fffbff') if (y - 10) % 17 > 12 and x % 5 < 2 and x > 32 - k + 2 else H('1e4a42' if x < 32 - k * .2 else '2e6450' if x < 32 + k * .5 else '4a8060')
f.save('art/haz/becs_fenyo.png')
a = Image.open('art/haz/szobam.png').convert('RGBA'); b = a.crop((0, 0, 240, 135)); b.alpha_composite(a.crop((240, 0, 480, 135))); b.alpha_composite(Image.open('art/haz/kamasz_poszter.png'))
im.alpha_composite(f, (238, 12)); import sys
if len(sys.argv) > 1: o = Image.new('RGB', (1440, 1230)); o.paste(b.convert('RGB').resize((1440, 810), 0)); o.paste(im.convert('RGB').resize((1440, 405), 0), (0, 820)); o.save(sys.argv[1])
