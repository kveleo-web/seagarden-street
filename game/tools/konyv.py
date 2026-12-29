"""A „Mentális test” nyitott lapjai (art/kozben/konyv_1a … 3b.png), ferdén, 960x540-es rácson, svájci tördeléssel (Virág, 2026-12-29). A betűket a konyv.gd írja rá ugyanerre a rácsra.
Egy oldal: külső margó 36, számhasáb 56, köz 12, szöveghasáb 236. Futtatás a game/ mappából: python3 tools/konyv.py"""
import math, random
from PIL import Image, ImageDraw
from felirat import H, B, iv, vonal
W, HH = 800, 472; KX, KY = 480, 266
def ferden(im):
    a = math.radians(-2.6); u, v = -math.tan(a / 2), math.sin(a); p = im.load(); ki = Image.new('RGBA', (960, 540), (0, 0, 0, 0)); o = ki.load()
    for y in range(HH):
        for x in range(W):
            if p[x, y][3]:
                X, Y = x - W // 2, y - HH // 2; X += round(u * Y); Y += round(v * X); X += round(u * Y); X += KX; Y += KY
                if 0 <= X < 960 and 0 <= Y < 540: o[X, Y] = p[x, y]
    return ki
P, P2, P3, T, V, K, S = 'e4d6b0', 'd2c096', 'bca677', '2a2624', 'b43a2c', '2c3c6c', 'd8a03a'
B['3'] = (10, [[(0, 0), (10, 0), (4, 10), *iv(4, 17, 6, 7, -90, 150)]]); B['6'] = (10, [[*iv(5, 6, 5, 6, -20, -180), (0, 17), *iv(5, 17, 5, 7, 180, -180, 28)]]); B['0'] = B['O']
def lapok(bal, jobb, fej, mag):
    im = Image.new('RGBA', (W, HH)); d = ImageDraw.Draw(im); r = random.Random(mag); t = lambda x, y, w, h, c: d.rectangle((x, y, x + w - 1, y + h - 1), fill=H(c) + (255,))
    t(18, 16, 764, 444, '7e2a22'); t(18, 457, 764, 3, '561a18'); t(18, 16, 764, 1, 'a04032')
    for i in range(6): t(24 + i, 455 - i, 752 - 2 * i, 1, P3 if i % 2 else P2); t(23 - i // 2, 20 + i, 1, 432 - i, P3 if i % 2 else P2); t(776 + i // 2, 20 + i, 1, 432 - i, P3 if i % 2 else P2)
    t(24, 20, 752, 430, P); t(24, 449, 752, 1, P2)
    for w, c in ((22, 'dccca4'), (13, 'cfbe92'), (6, 'b8a678'), (2, '8a7852')): t(400 - w, 20, w, 430, c); t(400, 20, max(1, w - 5), 430, c)
    for i in range(16):      # megsárgult szélek
        x, w = r.randrange(24, 700), r.randrange(10, 40); y = r.choice((20, 446)); t(x, y, w, r.randrange(1, 4), 'd8c89c')
    for _ in range(9): t(r.choice((r.randrange(40, 340), r.randrange(440, 740))), r.randrange(330, 440), 2, 1, 'cdb988')
    e = lambda x, y, q, c: d.ellipse((x - q, y - q, x + q, y + q), fill=H(c) + (255,)); pg = lambda L, c: d.polygon(L, fill=H(c) + (255,))
    if mag < 7:
        for x in (60, 436): t(x, 56, 304, 1, T)      # élőfej alatti vonal
    X, Y = 128, 100      # az ábra a szöveghasábban, 236x236-os négyzeten
    if bal == 1:
        e(X + 118, Y + 118, 118, V); e(X + 118, Y + 118, 112, P); e(X + 82, Y + 86, 28, K); e(X + 150, Y + 74, 18, S); e(X + 158, Y + 150, 37, T); e(X + 88, Y + 160, 11, V); t(X + 195, Y + 148, 41, 4, T)
    if bal == 2:
        t(X, Y, 236, 236, K); t(X + 12, Y + 12, 212, 212, P); t(X + 150, Y + 12, 3, 92, K); t(X + 12, Y + 104, 141, 3, K); t(X + 36, Y + 36, 70, 46, K); t(X + 40, Y + 40, 62, 38, P); t(X + 48, Y + 48, 28, 18, K); t(X + 51, Y + 51, 22, 12, S); pg([(X + 224, Y + 224), (X + 130, Y + 224), (X + 224, Y + 130)], V); t(X + 40, Y + 190, 14, 6, T); t(X + 60, Y + 192, 14, 6, T)
    if bal == 3:
        t(X, Y + 235, 236, 1, T); e(X + 180, Y + 56, 56, S); pg([(X + 60, Y + 234), (X + 84, Y + 234), (X + 72, Y + 176)], V); e(X + 72, Y + 168, 7, V); t(X, Y, 96, 12, K); t(X, Y + 24, 48, 12, K); t(X, Y + 48, 24, 12, K)
    if fej:      # fejezetnyitó: nagy vékony szám a szöveghasáb tetején
        q = set(); x = 504
        for c in fej:
            w, vv = B[c]
            for L in vv:
                for a, b in zip(L, L[1:]): vonal(q, (x + a[0] * 5, 100 + a[1] * 5), (x + b[0] * 5, 100 + b[1] * 5), [(i, j) for i in range(8) for j in range(8)])
            x += w * 5 + 26
        for a in q: im.putpixel(a, H(V) + (255,))
        t(504, 330, 236, 1, T)
    def pecset(cx, cy):      # ovális gumibélyegző: kopott, egyenetlen nyomás
        for q in (0, 5):
            for i in range(900):
                a = i / 900 * 2 * math.pi; x, y = round(cx + (74 - q) * math.cos(a)), round(cy + (34 - q) * math.sin(a))
                if r.random() > .16 + .3 * (math.sin(a * 2 + 1) > .75): im.putpixel((x, y), H('5a5f9c' if r.random() > .3 else '8486a8') + (255,))
    if mag == 1: pecset(612, 406)
    if mag == 6: pecset(612, 406)
    if mag == 2:      # szivar égette lyuk, hamu
        e(352, 400, 6, '6a4a2c'); e(352, 400, 4, '1c1210'); t(340, 412, 5, 1, 'a89c84'); t(330, 408, 3, 1, 'b8ac90'); t(346, 418, 2, 1, 'a89c84')
    if mag == 4: d.arc((250, 356, 326, 432), 20, 330, fill=H('b98a86') + (255,), width=2); e(300, 440, 2, 'b98a86'); e(309, 434, 1, 'b98a86')      # borospohár talpa
    if mag == 6:      # préselt pipacs
        s_ = [(300, 330), (296, 360), (301, 392), (298, 428)]; d.line(s_, fill=H('7c7a4a') + (255,), width=2); pg([(298, 392), (282, 384), (276, 390), (290, 396)], '7c7a4a')
        for P_ in ([(300, 330), (276, 322), (272, 304), (288, 296), (300, 310)], [(300, 330), (324, 320), (328, 302), (310, 294), (300, 310)], [(286, 298), (300, 290), (314, 298), (300, 318)]): pg(P_, 'a8443c')
        pg([(300, 330), (276, 322), (274, 312), (296, 322)], 'c2685a'); pg([(300, 330), (322, 320), (326, 308), (304, 322)], '8a342e'); e(300, 316, 4, '3a2a2c')
    if mag == 5: d.ellipse((620, 356, 700, 436), outline=H('cbb283') + (255,), width=3); t(630, 352, 26, 6, P)      # kávé
    if mag in (1, 3, 5) and mag != 5: pg([(752, 20), (776, 20), (776, 44)], P); d.polygon([(753, 20), (776, 20), (776, 43)], fill=(0, 0, 0, 0)); pg([(752, 20), (752, 44), (776, 44)], P3)
    if mag == 2: t(676, 4, 44, 60, 'c86a5a'); t(676, 4, 2, 60, 'e08a78'); t(684, 24, 28, 2, 'f0dcc0'); t(684, 30, 20, 2, 'f0dcc0'); t(684, 40, 28, 14, '9c4a40'); t(688, 44, 12, 6, 'f0dcc0')      # villamosjegy könyvjelzőnek
    return ferden(im)
if __name__ == '__main__':
    for i, (n, b, j, f) in enumerate((('1a', 1, 0, ''), ('1b', 0, 0, '3'), ('2a', 2, 0, ''), ('2b', 0, 0, '6'), ('3a', 3, 0, ''), ('3b', 0, 0, '10'))): lapok(b, j, f, i + 1).save(f'art/kozben/konyv_{n}.png', optimize=True)
    for i in range(3): lapok(0, 0, '', 7 + i).save(f'art/kozben/konyv_ures{i + 1}.png', optimize=True)      # üres lapok a végén: ide ír Bluem
