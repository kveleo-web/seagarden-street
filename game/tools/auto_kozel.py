"""Nagyi keze és a szendvics az autós kínáláshoz: lowres, plakátszerű (Virág, 2026-12-29). Kétszeres képpont, tárgyanként egy-két lapos szín.
Öt méretben, mindegyik eleve akkorára rajzolva: közeledéskor a szendvics nő, nem az egész alak. Az arcokat a gpt_kozel.py rakja be.
Futtatás a game/ mappából: python3 tools/auto_kozel.py -> art/auto/nagyi_kinal.png"""
from PIL import Image, ImageDraw
H = lambda s, a=255: tuple(int(s[i:i + 2], 16) for i in (0, 2, 4)) + (a,)
def sima(P, n=8):
    o = []; m = len(P)
    for i in range(m):
        a, b, c, e = [P[k % m] for k in (i - 1, i, i + 1, i + 2)]
        for q in range(n):
            t = q / n; o.append(tuple(.5 * (2 * b[k] + (c[k] - a[k]) * t + (2 * a[k] - 5 * b[k] + 4 * c[k] - e[k]) * t * t + (3 * b[k] - a[k] - 3 * c[k] + e[k]) * t ** 3) for k in (0, 1)))
    return o
V, K, S = 'cb9678', 'ab765c', '945f4b'      # bőr: a lap színei
CW, CH, N = 250, 118, [0.78, 0.9, 1.04, 1.2, 1.4]      # fele akkora rács, a végén kétszeresre nagyítva

def kinal(k, ketkez, harapott, tanyer=True):
    """Hátulról előre: a tenyér és az ujjak a tányér alatt, a tányér, a szendvics, végül a peremre simuló hüvelykujj. A mandzsettától a kar.gd viszi tovább a kart."""
    ki = Image.new('RGBA', (CW, CH)); d = ImageDraw.Draw(ki)
    t = lambda x, y, jobb: ((324 - x if jobb else x) * k / 2, y * k / 2)
    def F(P, c, jobb=0, gomb=1): Q = [t(x, y, jobb) for x, y in P]; d.polygon(sima(Q) if gomb else Q, fill=H(c))
    def E(x, y, a, b, c, dd=None): (dd or d).ellipse([(x - a) * k / 2, (y - b) * k / 2, (x + a) * k / 2, (y + b) * k / 2], fill=H(c) if c else (0, 0, 0, 0))
    KEZEK = (0, 1) if ketkez else (0,)
    for j in KEZEK:      # csukló, tenyér, négy ujj a tányér alatt
        F([(30, 112), (46, 104), (56, 88), (74, 84), (112, 100), (132, 104), (134, 112), (122, 120), (96, 124), (70, 126), (52, 130), (38, 134)], K if j else V, j)
        F([(44, 126), (70, 116), (100, 116), (130, 110), (122, 120), (96, 124), (70, 126), (52, 130), (40, 134)], S if j else K, j)
        F([(100, 104), (128, 110), (128, 112), (100, 107)], S, j, 0)
    if tanyer:
        E(162, 78, 92, 33, '8f8c8c'); E(162, 74, 92, 33, 'd6d1c4'); E(162, 73, 72, 24, 'b9b5ae')      # a tányér alja, pereme, mélye
        im = Image.new('RGBA', (CW, CH)); b = ImageDraw.Draw(im); K2 = [(96, 66), (104, 54), (130, 47), (170, 46), (208, 50), (226, 61), (222, 76), (204, 85), (164, 89), (124, 86), (102, 78)]
        L = lambda P, c: b.polygon(sima([(x * k / 2, y * k / 2) for x, y in P]), fill=H(c))
        L([(x, y + 7) for x, y in K2], '7c4a28'); L(K2, 'b0763f'); L([(162 + (x - 162) * .89, 66 + (y - 67) * .82) for x, y in K2], 'ead6a6')
        for x, y in ((126, 64), (196, 62), (162, 76)): E(x, y, 21, 10, 'a8434e', b); E(x - 3, y - 2, 15, 6, 'bd5a5e', b)
        for x, y in ((160, 57), (190, 75)): E(x, y, 16, 8, 'f0ead8', b); E(x, y, 7, 3.6, 'e0a040', b)
        E(130, 78, 10, 4.5, '7f9050', b)
        if harapott:
            for x, y, a, c in ((150, 96, 16, 17), (166, 90, 17, 19), (182, 96, 16, 17)): b.ellipse([(x - a) * k / 2, (y - c) * k / 2, (x + a) * k / 2, (y + c) * k / 2], fill=H('f3e6c2'))      # a harapás friss belső széle
            for x, y, a, c in ((150, 96, 12, 13), (166, 90, 13, 15), (182, 96, 12, 13)): E(x, y, a, c, None, b)
        if harapott:
            q = im.load(); r = ki.load()
            for y in range(CH):
                for x in range(CW):
                    if q[x, y][:3] == H('f3e6c2')[:3] and y > 84 * k / 2: q[x, y] = (0, 0, 0, 0)
        ki.alpha_composite(im); d = ImageDraw.Draw(ki)
    for j in KEZEK:      # hüvelykujj a peremen
        F([(50, 108), (52, 90), (62, 74), (78, 64), (92, 63), (95, 69), (84, 76), (76, 88), (72, 104)], K if j else V, j); F([(72, 104), (76, 88), (84, 76), (95, 69), (90, 77), (82, 86), (78, 100)], S if j else K, j)
    for j in KEZEK:      # mandzsetta
        F([(18, 118), (34, 104), (48, 120), (44, 138), (28, 146)], 'b0aa98' if j else 'd0c8b4', j, 0)
    return ki.resize((CW * 2, CH * 2), 0)
if __name__ == '__main__':
    lap = Image.new('RGBA', (CW * 8, CH * 2 * len(N)))
    for j, k in enumerate(N):
        for i, (a, b) in enumerate(((1, 0), (1, 1), (0, 0), (0, 1))): lap.paste(kinal(k, a, b), (i * CW * 2, j * CH * 2))
    lap.save('art/auto/nagyi_kinal.png', optimize=True)
