"""A kamasz Bluem arca a tükörben -> art/haz/tini_tukor.png (pattanások nélkül, azokat a szobam.gd rakja rá). Futtatás a game/ mappából."""
import sys, math, random
from PIL import Image, ImageDraw
W, H = 480, 270; im = Image.new('RGBA', (W, H), (42, 30, 34, 255)); d = ImageDraw.Draw(im)
def sima(P, zart=True, n=14):
    o = []; m = len(P)
    for i in range(m if zart else m - 1):
        a, b, c, e = [P[k % m] if zart else P[max(0, min(m - 1, k))] for k in (i - 1, i, i + 1, i + 2)]
        for q in range(n):
            t = q / n; o.append(tuple(.5 * (2 * b[k] + (c[k] - a[k]) * t + (2 * a[k] - 5 * b[k] + 4 * c[k] - e[k]) * t * t + (3 * b[k] - a[k] - 3 * c[k] + e[k]) * t ** 3) for k in (0, 1)))
    return o
F = lambda P, c: d.polygon(sima(P), fill='#' + c)
V = lambda P, c, w=1: d.line(sima(P, False), fill='#' + c, width=w)
# fal és keret
r = random.Random(3)
for y in range(H):
    for x in range(W): im.putpixel((x, y), (184, 161, 114, 255) )
for y in range(10, 270, 34):
    for x in range(8 + (y // 34 % 2) * 26, 480, 52): d.rectangle((x, y, x + 4, y + 4), fill='#b0866e'); d.rectangle((x + 1, y + 1, x + 3, y + 3), fill='#bc9280'); d.line((x + 2, y + 5, x - 2, y + 10), fill='#a08e62')
d.rounded_rectangle((117, 3, 363, 290), 10, fill='#6e4426'); d.rounded_rectangle((117, 3, 361, 290), 10, fill='#8a5632'); d.rounded_rectangle((120, 6, 358, 290), 8, fill='#a46c3e'); d.rectangle((128, 14, 351, 270), fill='#4a2e1e'); d.rectangle((130, 16, 351, 270), fill='#5a5272')
# a szoba a tükörben: ablak, poszter széle
d.rectangle((130, 16, 182, 270), fill='#6a6080'); d.rectangle((136, 30, 170, 110), fill='#c85690'); d.rectangle((142, 34, 170, 104), fill='#26304e'); d.rectangle((155, 34, 157, 104), fill='#c8c0d0')
d.rectangle((316, 26, 351, 118), fill='#4aa4aa'); d.rectangle((324, 58, 340, 104), fill='#e8e4d8'); d.rectangle((327, 40, 338, 58), fill='#d8a888'); d.rectangle((325, 36, 340, 43), fill='#dcbc74'); d.rectangle((316, 104, 351, 118), fill='#f2c14e')
# arc nélkül, mint mindenki (Virág, 2026-12-29): félig elfordul, közel hajol, a keze az arcánál. Tömeg: egy főszín, egy árnyék, egy fénysík
# haj hátul, a vállra omlik
F([(262, 70), (284, 96), (290, 140), (298, 186), (292, 226), (276, 236), (262, 214), (250, 170), (246, 110)], '5a4a34')
F([(214, 140), (208, 168), (202, 196), (212, 210), (226, 190), (230, 150)], '5a4a34')
# nyak, az áll árnyéka végig rajta
F([(222, 144), (224, 176), (212, 200), (238, 222), (268, 200), (256, 174), (258, 130)], 'c08a68'); F([(222, 146), (224, 170), (236, 178), (250, 166), (259, 176), (260, 130), (240, 150)], '9c6a4c')
# ing: hátsó váll árnyékban, elülső váll fényben
F([(150, 300), (156, 244), (172, 218), (200, 206), (218, 192), (232, 214), (244, 224), (262, 194), (290, 204), (318, 218), (334, 250), (340, 300)], '802c3a')
F([(262, 194), (290, 204), (318, 218), (336, 249), (346, 300), (262, 300), (268, 250), (250, 224)], '64202e'); F([(158, 240), (174, 218), (200, 206), (212, 200), (200, 218), (176, 230), (164, 250)], '96404a')
F([(212, 192), (222, 188), (232, 208), (242, 224), (234, 232), (216, 214)], '96404a'); F([(266, 190), (258, 192), (250, 212), (242, 224), (252, 230), (272, 206)], '74283a')
# fej: elöl fénysík, oldalt árnyéksík
F([(206, 82), (203, 100), (203, 120), (207, 138), (215, 151), (224, 157), (236, 155), (254, 143), (264, 124), (266, 92), (250, 62), (220, 60)], 'daa680')
F([(246, 74), (250, 104), (246, 128), (236, 146), (224, 157), (236, 156), (254, 144), (265, 124), (267, 90)], 'c08a68')
# haj: egy nagy, belőtt tömeg, oldalra csúszott hajgumival
F([(276, 62), (296, 50), (314, 62), (318, 90), (306, 122), (296, 128), (292, 100), (280, 84)], '6e5c3c')
F([(200, 104), (193, 82), (198, 56), (220, 36), (252, 34), (276, 50), (286, 82), (282, 118), (272, 134), (266, 116), (264, 98), (252, 92), (240, 99), (226, 94), (212, 103)], '7e6a46')
F([(250, 34), (276, 50), (286, 82), (282, 118), (272, 134), (266, 116), (264, 98), (268, 76), (262, 52)], '5f4f36'); F([(202, 78), (206, 58), (224, 45), (240, 44), (226, 58), (214, 76), (208, 88)], '96825a')
F([(276, 60), (288, 54), (293, 70), (282, 80)], 'b8547e')
# fölemelt kar, a kéz az arcánál
F([(136, 300), (148, 250), (166, 206), (180, 176), (198, 180), (200, 200), (194, 240), (188, 300)], '8a3442'); F([(180, 178), (198, 180), (200, 200), (194, 240), (188, 300), (176, 300), (182, 240), (188, 204)], '702636')
F([(182, 180), (182, 164), (189, 151), (199, 142), (208, 137), (211, 141), (206, 148), (208, 156), (205, 167), (198, 182)], 'daa680'); F([(198, 182), (205, 167), (208, 156), (204, 152), (198, 162), (190, 180)], 'c08a68')
d.rectangle((352, 14, 358, 270), fill='#a46c3e'); d.rectangle((359, 14, 361, 270), fill='#8a5632'); d.rectangle((362, 0, 363, 270), fill='#6e4426')
for i in range(5): d.line((132, 60 + i, 132 + 30, 30 + i), fill='#7a7292')
im.save('art/haz/tini_tukor.png')
if len(sys.argv) > 1: im.convert('RGB').resize((1440, 810), 0).save(sys.argv[1])
