"""A címkép átszáguldó motorosa (Virág, 2026-12-29): hosszú villás, magas kormányú motor árnyképe, hátradőlő alakkal -> art/cim/chopper.png,
és ugyanő egy nővel a háta mögött, aki hangosan mond valamit, aztán hátravetett fejjel nevet (chopper_no.png, 3 kocka),
és a hangja: ketyegő, egyenetlen kéthengeres, balról jobbra -> hang/chopper.ogg. Futtatás a game/ mappából: python3 tools/chopper.py"""
import math, subprocess, wave, numpy as np
from PIL import Image, ImageDraw
W, H = 92, 60; F = (13, 12, 20, 255); E = (92, 96, 122, 255)
def rajz(no=None):
    im = Image.new('RGBA', (W + 8, H)); d0 = ImageDraw.Draw(im)
    class d:      # bal oldalt 8 képpont hely a nő hajának
        polygon = staticmethod(lambda q, fill: d0.polygon([(x + 8, y) for x, y in q], fill=fill))
        line = staticmethod(lambda q, fill, width: d0.line([(x + 8, y) for x, y in q], fill=fill, width=width))
        ellipse = staticmethod(lambda q, fill: d0.ellipse((q[0] + 8, q[1], q[2] + 8, q[3]), fill=fill))
    def v(p, w=1): d.line(p, fill=F, width=w)
    def kor(x, y, r, b):
        for j in range(-r, r + 1):
            for i in range(-r, r + 1):
                q = math.hypot(i, j)
                if b <= q <= r + .3: im.putpixel((x + i + 8, y + j), F)
    kor(17, 47, 11, 7); kor(76, 48, 10, 8)
    d.ellipse((14, 44, 20, 50), fill=F); d.ellipse((74, 46, 78, 50), fill=F)
    v([(56, 25), (75, 47)], 2); v([(58, 24), (78, 47)], 1)                          # hosszú villa
    d.polygon([(6, 40), (8, 36), (14, 33), (22, 34), (28, 37), (28, 41), (22, 38), (14, 37), (9, 41)], fill=F)   # sárvédő
    d.polygon([(18, 45), (28, 40), (52, 42), (54, 46), (50, 50), (24, 50)], fill=F)       # blokk, váz
    d.polygon([(30, 41), (34, 32), (39, 32), (39, 41)], fill=F); d.polygon([(41, 41), (43, 32), (48, 33), (48, 42)], fill=F)   # két henger
    d.polygon([(38, 32), (41, 27), (52, 25), (58, 27), (55, 32), (48, 34)], fill=F)      # tank
    d.polygon([(16, 34), (22, 30), (36, 32), (38, 36), (24, 37)], fill=F)                  # ülés
    v([(4, 50), (32, 49), (44, 46)], 2)                                                       # kipufogó
    v([(55, 27), (59, 13)], 2); v([(59, 13), (54, 11)], 2); d.ellipse((59, 23, 64, 29), fill=F)   # magas kormány, lámpa
    # a motoros: hátradől, karja a kormányon, lába előre
    d.polygon([(21, 32), (19, 24), (20, 16), (24, 12), (30, 12), (33, 16), (33, 24), (33, 32)], fill=F)
    d.polygon([(27, 12), (31, 13), (45, 11), (57, 9), (60, 13), (46, 16), (32, 19)], fill=F)
    d.polygon([(24, 33), (25, 27), (34, 26), (47, 30), (48, 34), (36, 35)], fill=F); d.polygon([(44, 30), (48, 31), (58, 41), (62, 44), (61, 47), (54, 46)], fill=F)
    d.polygon([(25, 12), (25, 8), (31, 8), (31, 13)], fill=F); d.ellipse((23, 0, 33, 10), fill=F)
    if no is None: [d.polygon(q, fill=F) for q in ([(25, 3), (18, 5), (9, 4), (17, 8), (25, 8)], [(25, 7), (17, 10), (7, 10), (16, 13), (25, 12)], [(25, 10), (19, 14), (12, 16), (21, 17), (26, 14)])]
    else:      # mögötte ülő nő: átöleli, a sárvédőn ül; szűk dzseki, térd fölött csizma, lobogó copf
        d.polygon([(6, 33), (6, 28), (9, 24), (8, 20), (9, 17), (13, 16), (15, 18), (16, 21), (14, 25), (15, 29), (18, 34)], fill=F)      # törzs, karcsú derékkal
        d.polygon([(11, 17), (15, 18), (18, 24), (30, 26), (30, 28), (17, 28), (12, 22)], fill=F)      # karja a pasi derekán
        if no == 1: d.polygon([(9, 18), (12, 20), (6, 26), (-1, 23), (-4, 24), (-4, 22), (0, 20), (5, 22)], fill=F)      # a másikkal mutogat
        d.polygon([(6, 32), (18, 31), (31, 35), (32, 39), (28, 40), (10, 37)], fill=F); d.polygon([(27, 36), (32, 37), (33, 47), (38, 50), (38, 52), (29, 52)], fill=F)      # comb, csizma
        if no == 2:      # hátravetett fejjel nevet, a haja a háta mögé lóg
            d.polygon([(9, 18), (8, 13), (12, 12), (14, 17)], fill=F); d.polygon([(4, 12), (4, 7), (7, 4), (12, 4), (15, 6), (16, 9), (13, 13), (8, 14)], fill=F)
            d.polygon([(13, 5), (15, 3), (16, 7)], fill=F); d.polygon([(6, 5), (1, 9), (-2, 17), (-7, 22), (1, 21), (5, 15), (8, 12)], fill=F)
        else:
            d.polygon([(9, 18), (9, 12), (14, 12), (14, 17)], fill=F); d.polygon([(7, 10), (7, 5), (10, 2), (14, 2), (17, 5), (17, 7), (18, 8), (17, 9), (16, 12), (13, 14), (9, 13)], fill=F)
            d.polygon([(10, 2), (3, 2), (-6, 5 - no), (0, 6), (-7, 9 + no), (1, 10), (-4, 13), (4, 13), (9, 10)], fill=F)
    p = im.load()      # a lámpák felőli él: egy képpont a felső széleken
    for x in range(W + 8):
        for y in range(1, H):
            if p[x, y] == F and p[x, y - 1][3] == 0 and y < 46 and ((x - 8) % 11 < 8): p[x, y] = E
    return im.crop((8, 0, W + 8, H)) if no is None else im
rajz().save('art/cim/chopper.png')
lap = Image.new('RGBA', ((W + 8) * 3, H)); [lap.paste(rajz(k), (k * (W + 8), 0)) for k in range(3)]; lap.save('art/cim/chopper_no.png')
R = 32000; n = int(5.2 * R); t = np.arange(n) / R; rng = np.random.default_rng(5); x = np.zeros(n); k = .05
while k < 5.0:
    q = np.arange(int(.09 * R)) / R; ut = (np.sin(2 * np.pi * 58 * q) + .7 * np.sin(2 * np.pi * 121 * q + 1) + .5 * rng.normal(size=len(q)) * np.exp(-q * 90)) * np.exp(-q * 42)
    for e, g in ((0, 1), (.034, .8)):      # két henger, egyenetlenül
        i = int((k + e) * R); m = min(len(q), n - i); x[i:i + m] += ut[:m] * g if m > 0 else 0
    k += .088 + rng.normal() * .003 + (.008 if k > 2.8 else 0)
kozel = 1 / (1 + ((t - 2.6) / .55) ** 2); x = np.tanh(x * 1.5) * (.03 + kozel) * np.minimum(1, (5.2 - t) * 2) * np.minimum(1, t * 3)
p = 1 / (1 + np.exp(-(t - 2.6) * 2.6)) * .8 + .1; b = np.stack([x * np.cos(p * np.pi / 2), x * np.sin(p * np.pi / 2)], 1); b = b / abs(b).max() * .8
with wave.open('/tmp/chopper.wav', 'w') as w: w.setparams((2, 2, R, n, 'NONE', '')); w.writeframes((b * 32767).astype('<i2').tobytes())
subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', '/tmp/chopper.wav', '-af', 'lowpass=f=3200', '-c:a', 'libvorbis', '-q:a', '4', 'hang/chopper.ogg'], check=True)
