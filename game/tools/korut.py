"""Körút este, esőben -> art/utca/korut.png (1920x270). Bérházak, boltok, járda, sínek; elöl az úttest. Futtatás a game/ mappából."""
import os, random, sys, unicodedata
from PIL import Image
r = random.Random(19); W, HH = 1920, 270; im = Image.new('RGB', (W, HH)); p = im.load(); os.makedirs('art/utca', exist_ok=True)
H = lambda s: tuple(int(s[i:i + 2], 16) for i in (0, 2, 4)) if isinstance(s, str) else s; B = [[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]
def t(x, y, w, h, c):
    c = H(c)
    for j in range(max(0, int(y)), min(HH, int(y + h))):
        for i in range(max(0, int(x)), min(W, int(x + w))): p[i, j] = c
def d(x, y, w, h, a, b, f):      # pöttyös átmenet
    a, b = H(a), H(b)
    for j in range(max(0, y), min(HH, y + h)):
        for i in range(max(0, x), min(W, x + w)): p[i, j] = b if f(i, j) * 16 > B[j % 4][i % 4] + .5 else a
src = open('tools/aluljaro.py').read(); FONT = eval(src[src.index('FONT = ') + 7:src.index('\n', src.index('FONT = '))]); FONT.update({'Q': '75573'})
def ir(s, x, y, c, m=1):
    for ch in unicodedata.normalize('NFD', s):
        if ch in '\u0301\u0308\u030b':      # ékezet az előző betű fölé (Virág, 2026-12-28)
            u = x - 4 * m
            if ch == '\u0308': t(u, y - m - 1, m, m, c); t(u + 2 * m, y - m - 1, m, m, c)
            else:
                for q in ([u + m] if ch == '\u0301' else [u - (m == 1) + m // 2 - 1, u + 2 * m - (m == 2)]):
                    if m == 1: t(q, y - 2, 1, 1, c); t(q + 1, y - 3, 1, 1, c)
                    else: t(q, y - 3, 2, 2, c); t(q + 1, y - 4, 2, 2, c)
            continue
        for j, b in enumerate(FONT[ch]):
            for i in range(3):
                if int(b, 8) >> (2 - i) & 1: t(x + i * m, y + j * m, m, m, c)
        x += 4 * m
# ég: nagy, lapos, szabálytalan felhőfoltok, alulról a város fénye
d(0, 0, W, 130, '1c1e34', '3a3048', lambda i, j: j / 120)
for _ in range(34):
    x, y, w = r.randrange(W), r.randrange(0, 60), r.randrange(50, 170); c = r.choice(['26283e', '2e2a42', '433650'])
    for k in range(r.randrange(3, 7)): t(x + r.randrange(-14, 14) + k * 5, y + k * 3, w - k * r.randrange(8, 22), 3, c)
# házak: [x, szélesség, tető, fal árnyékban, fal, fény, párkány]
HAZ = [(0, 236, 0, '3a3044', '4c3e50', '66525c', '7e6a6a'), (236, 208, 22, '2e3a48', '3e4e5a', '56686e', '768886'), (444, 262, 0, '4a3238', '64424a', '80585a', 'a07a70'), (706, 190, 34, '3a3a34', '504e44', '6c685a', '8e8874'),
       (896, 276, 0, '33304a', '46405e', '5e5674', '7e7490'), (1172, 214, 14, '46382c', '604c3a', '7e664c', 'a48a68'), (1386, 250, 0, '2c3c3e', '3c5050', '546c66', '78908a'), (1636, 284, 8, '402c3c', '583c4c', '745260', '96727a')]
ABL = ['f6c878', 'f0b05a', 'fae0a4', 'e09a4a']; SOT = '1a1c2c'
for h, (x, w, y0, a, b, c, pk) in enumerate(HAZ):
    d(x, y0, w, 178 - y0, a, b, lambda i, j: (j - y0) / 170 + ((i * 7 + j // 5 * 13) % 11) / 40)
    if y0: t(x - 2, y0, w + 4, 3, pk); t(x, y0 + 3, w, 2, a); [t(x + 20 + k * 60, y0 - 10, 8, 10, a) for k in range(w // 60)]
    t(x, 0 if not y0 else y0, 2, 178, a)
    for e in range(3 if y0 < 20 else 2):      # emeletek
        yy = 92 - e * 40
        if yy < y0 + 6: continue
        t(x, yy + 30, w, 2, c); t(x, yy + 32, w, 1, a)
        n = w // 34; g = (w - n * 16) / (n + 1)
        for k in range(n):
            X = int(x + g + k * (16 + g)) + r.choice((0, 0, 1)); eg = r.random(); Y = yy + (0 if h % 2 else 1)
            t(X - 2, Y - 2, 20, 28, c); t(X - 3, Y - 4, 22, 2, pk); t(X - 2, Y + 25, 20, 2, pk)
            if h % 3 == 0: t(X + 5, Y - 7, 6, 3, pk)
            elif h % 3 == 1: t(X - 1, Y - 6, 18, 2, c)
            if eg < .4:
                f = r.choice(ABL); t(X, Y, 16, 24, f); s = r.randrange(6)
                if s < 2: t(X, Y, 5 + s, 24, r.choice(['c87a5a', '9a5a6a', 'd8c8a8'])); t(X + 13, Y, 3, 24, 'c89a6a')      # függöny
                elif s == 2: t(X + 4, Y + 3, 8, 3, 'fff4d0'); t(X + 7, Y, 1, 3, '6a4a3a')      # lámpa
                elif s == 3: t(X + 9, Y + 9, 5, 15, '6a4048'); t(X + 10, Y + 5, 4, 5, '6a4048')      # valaki áll
                elif s == 4: t(X + 2, Y + 15, 5, 9, '4a6a48'); t(X + 1, Y + 12, 3, 5, '5a7a4a'); t(X + 5, Y + 11, 3, 6, '5a7a4a')      # növény
                else: t(X, Y + 12, 16, 12, 'b87a48'); t(X + 2, Y + 8, 4, 4, '8a3a4a'); t(X + 7, Y + 7, 3, 5, '3a5a6a')
            else: t(X, Y, 16, 24, SOT); t(X + 1, Y + 1, 5, 9, '2c3248'); (t(X, Y, 16, r.randrange(6, 22), '4a4654') if eg > .8 else 0)      # redőny
            t(X + 7, Y, 1, 24, c); t(X, Y + 8, 16, 1, c)
            if e == 0 and k % 3 == h % 3: t(X - 5, Y + 14, 26, 1, '14141e'); [t(X - 5 + q * 3, Y + 14, 1, 12, '14141e') for q in range(9)]; t(X - 6, Y + 26, 28, 3, pk); t(X - 4, Y + 29, 3, 3, c); t(X + 17, Y + 29, 3, 3, c)
    for _ in range(3):      # lehullott vakolat, téglával
        X, Y = x + r.randrange(10, w - 24), r.randrange(max(24, y0 + 8), 120); q = im.getpixel((X, Y))
        for k in range(8):
            for i in range(X + abs(k - 3) + r.randrange(3), X + 15 - abs(k - 4) + r.randrange(4)):
                if p[i, Y + k] in (H(a), H(b)): p[i, Y + k] = H('7a4a40') if (i + k // 3 * 3) % 6 and k % 3 else H('5a3630')
    t(x, 126, w, 4, pk); t(x, 130, w, 2, a); t(x, 132, w, 46, a)
def bolt(x, w, nev, tc, bc, fal, m=2):      # kirakat: cégér, üveg, ajtó
    t(x, 134, w, 44, '1a1822'); t(x, 130, w, 16, tc); t(x, 145, w, 1, '14141e'); ir(nev, x + (w - (len(nev) * 4 - 1) * m) // 2, 135, bc, m); t(x + 3, 148, w - 24, 25, fal); t(x + w - 18, 148, 14, 30, fal); t(x + w - 18, 148, 1, 30, '14141e'); t(x + w - 7, 163, 2, 3, 'd8c8a8')
bolt(16, 104, 'NON-STOP', '9c2438', 'fff0b8', 'fae0a4')
for i in range(22): t(20 + i % 11 * 7, 152 + i // 11 * 11, 5, 8, r.choice(['c23446', '4aa4aa', '5a7a4a', 'e08a2a', '7a5ab0', 'f4ecd8']))
bolt(136, 88, 'ZÁLOG', '2c2a34', 'd8b04a', '4a4654'); [t(142 + i * 10, 158 + i % 2 * 3, 5, 5, 'd8b04a') for i in range(5)]; [t(139, 148 + k * 4, 64, 1, '2c2a34') for k in range(6)]
bolt(262, 120, 'GYROS', 'e8e0cc', '9c2438', 'f6b85a'); t(276, 150, 12, 20, 'a85a30'); t(278, 153, 8, 14, 'c87a40'); t(281, 148, 2, 25, '6a6a74'); t(306, 153, 10, 20, 'f4f0e8'); t(308, 149, 6, 5, 'b87a5a'); t(324, 158, 34, 3, 'fff4d0')
t(392, 134, 46, 44, '241c28'); t(396, 138, 38, 40, '4a3026'); t(414, 138, 2, 40, '241c28'); t(400, 144, 11, 14, '6a4632'); t(419, 144, 11, 14, '6a4632'); t(410, 158, 2, 4, 'd8b04a')      # kapu
bolt(470, 96, 'KÖNYV', '2c4a3c', 'e8dcb8', 'e8b874'); [t(476 + i * 4, 156 + r.randrange(4), 3, 16, r.choice(['7a2652', '26606e', 'b8763a', '3e5e44', 'd8c8a8'])) for i in range(16)]
t(590, 134, 104, 44, '3a3a44'); [t(592, 136 + k * 4, 100, 1, '50505c') for k in range(11)]; t(612, 143, 52, 28, 'f0e8d0'); ir('KIADÓ', 619, 149, '9c2438', 2); ir('SÜRGŐS', 626, 163, '4a2e1e')      # lehúzott redőny
ir('KATI', 668, 164, 'c85690', 1); ir('VOLT', 672, 170, 'c85690', 1)
bolt(720, 76, 'CIPÉSZ', '5a3a24', 'f0d8a0', '6e5a40'); t(728, 162, 9, 5, '2c1c18'); t(742, 162, 9, 5, '7a2430'); t(757, 160, 5, 8, '2c1c18')
t(812, 134, 70, 44, 'dfe8e0'); t(812, 130, 70, 16, '2a6a4a'); ir('PATIKA', 824, 135, 'f4fff0', 2); t(816, 149, 62, 24, 'eaf4ea'); [t(820 + i * 8, 158, 5, 11, r.choice(['a8c8c0', 'e0a0a8', 'f0e0b0'])) for i in range(7)]; t(885, 128, 5, 15, '3ac078'); t(880, 133, 15, 5, '3ac078')      # kereszt: a jelenet egyetlen neonja
bolt(916, 110, 'MASSZÁZS', '4a2048', 'f0a8c4', '8a3a5a'); t(920, 148, 84, 25, '7a3050'); [t(920 + i * 6, 148, 3, 25, '8a3a5a') for i in range(14)]
bolt(1046, 108, 'HASZNÁLT', '26404e', 'e8dcb8', 'c8b088'); [t(1054 + i * 12, 151, 9, 19, r.choice(['6a4048', '3a5a6a', '8a7a4a', '5a4a6a'])) for i in range(6)]
t(1186, 134, 52, 44, '241c28'); t(1190, 138, 44, 40, '3a2a34'); t(1211, 138, 2, 40, '241c28'); t(1196, 142, 32, 8, 'e09a4a')
bolt(1254, 118, 'LÁNGOS', 'b82c3a', 'fff0b8', 'f6b85a'); [t(1262 + i * 17, 162, 12, 6, 'e0a05a') for i in range(5)]
bolt(1402, 96, 'TELEFON', '26304e', '94d2c8', 'c4e4dc'); [t(1408 + i * 9, 154, 5, 9, '1e1a28') for i in range(7)]; [t(1409 + i * 9, 155, 3, 6, r.choice(['c85690', '4aa4aa', 'f2c14e'])) for i in range(7)]
t(1516, 134, 104, 44, '2c3034'); [t(1518, 136 + k * 4, 100, 1, '444a50') for k in range(11)]; ir('SEMMI', 1530, 146, '94d2c8', 2); ir('NEM', 1574, 146, '94d2c8', 2); ir('IMPRÚVSZOL', 1531, 163, 'f0a8c4', 2)      # falfirka
bolt(1660, 98, 'RÓZSA', '5a7a4a', 'f4ecd8', 'e8d8a0'); [(t(1666 + i * 9, 164, 5, 8, '56744c'), t(1665 + i * 9, 158 + i % 3 * 2, 7, 5, r.choice(['c23446', 'f2c14e', 'f0a8c4', 'f4ecd8', 'a88ad8']))) for i in range(8)]
bolt(1784, 116, 'PRESSZÓ', '4a2e1e', 'f0c878', 'e09a4a'); t(1792, 160, 26, 2, '4a2e1e'); t(1800, 152, 8, 8, '6a4048'); t(1830, 154, 12, 18, '4a3040'); t(1833, 149, 6, 6, '4a3040')
# járda, kockakő szegély, úttest, sínek
d(0, 178, W, 34, '2a2c3a', '4a4650', lambda i, j: .55 + .25 * ((i * 5 // 90) % 3 - 1) - (j - 178) / 60); t(0, 178, W, 1, '1e1e2a'); [t(x + k // 3, 178 + k, 1, 1, '24242f') for x in range(0, W, 32) for k in range(34)]; t(0, 194, W, 1, '24242f')
t(0, 212, W, 4, '6e6a72'); [t(x, 212, 1, 4, '4a4850') for x in range(0, W, 26)]; t(0, 216, W, 2, '16161f'); d(0, 218, W, 52, '1c1e2a', '282a38', lambda i, j: .3 + ((i // 7 * 3 + j // 2 * 5) % 9) / 14)
for y in (228, 246): t(0, y, W, 2, '7c8094'); t(0, y + 2, W, 1, '101018')
# tükröződés: a kirakatok fénye a vizes kövön, függőleges, megszakadó csíkok
for i in range(0, W):
    c = p[i, 156]; 
    if sum(c) > 380:
        for j in range(180, 268):
            if (j * 3 + i // 3 * 7) % 11 < 5 - (j - 180) // 26 and not 212 <= j < 216: q = p[i, j]; k = .34 - (j - 180) / 340; p[i, j] = tuple(int(q[z] + (c[z] - q[z]) * k) for z in range(3))
# lámpák, kukák, bicikli, fák
for x in (232, 640, 1040, 1390): t(x, 60, 3, 124, '14141e'); t(x - 2, 178, 7, 6, '14141e'); t(x - 16, 58, 20, 3, '14141e'); t(x - 17, 61, 11, 3, 'ffeab0')
for x in (404, 1168): t(x, 166, 10, 16, '3e5e44'); t(x - 1, 164, 12, 3, '56744c')
for x, y in ((1744, 40),):      # megálló: oszlop, tábla, pad, üvegtető
    t(1640, 118, 3, 88, '3a3c46'); t(1634, 104, 15, 15, 'f2c14e'); t(1636, 106, 11, 11, '1e1a28'); ir('4', 1638, 107, 'f2c14e', 1); ir('6', 1643, 112, 'f2c14e', 1)
    t(1700, 126, 128, 4, '4a5262'); t(1700, 126, 128, 1, '7c8094'); [t(q, 130, 2, 74, '4a5262') for q in (1704, 1822)]
    t(1730, 188, 64, 3, '8a5a3a'); t(1730, 191, 64, 1, '5a3630'); t(1736, 192, 2, 12, '3a3c46'); t(1786, 192, 2, 12, '3a3c46')
im.save('tools/forras/keptar/korut_regi.png')      # erre fest rá a huntazia.py, az menti a játék képét
im.save('art/utca/korut.png'); im.crop((0, 0, 960, 270)).resize((1440, 405), 0).save(sys.argv[1]) if len(sys.argv) > 1 else 0
