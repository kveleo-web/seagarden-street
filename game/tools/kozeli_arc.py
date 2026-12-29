"""Egy arc minden közelképre (Virág, 2026-12-29; a mérce a szőke fiú a félhomályos plakáton): a bőr félárnyékban van, a szemöldök egy sötét sáv,
a szem egy vonal, az orr egy árnyéksík, a száj két sáv. Körvonal, szemfehérje, ránc nincs. Szemből: őr, nagyi. Oldalról: papa, Bluem a tükörben.
Futtatás a game/ mappából, az auto_kozel.py és a tini_tukor.py után (többször is futhat): python3 tools/kozeli_arc.py"""
import sys
from PIL import Image, ImageDraw
sys.argv = sys.argv[:1]
src = open('tools/auto_kozel.py').read(); exec(src[:src.index('def papa()')])
FEL = lambda c: tuple(int(v) for v in (c[0] * .80 + 4, c[1] * .74 + 4, c[2] * .82 + 12)) + (255,)      # félárnyék
BOR = [H(c) for c in 'daa17c c28866 9c664c ab7354 b47b5a cf9672 b87d5c e2a98a e8bca0 bd7564 b87860 daa680 c08a68 e6b890 d59879 cf9a76 c89470 9c6a4c d29a76 a4704e c48c69 ecc8ac c07a6a 9a644c c08666 daa07c 7a5446 f6d3a8'.split()]
SOT, SZEM = H('33232a'), H('46586c')
def homaly(im):      # csak a teljes fényű bőrszíneket cseréli, ezért ismételhető
    q = im.load(); m = {c: FEL(c) for c in BOR}
    for y in range(im.height):
        for x in range(im.width):
            if q[x, y] in m: q[x, y] = m[q[x, y]]
    return im, ImageDraw.Draw(im)
def rajzolok(d): return lambda P, c: d.polygon(sima(P), fill=H(c)), lambda P, c: d.polygon(P, fill=H(c))
v1, v2, v3, v4 = 'bc8672', '9e6c5a', '7c5048', '623c3a'      # fény, alap, árnyék, mély árnyék
def papa():
    im, d = homaly(Image.open('art/auto/papa_kozel.png').convert('RGBA')); F, S = rajzolok(d)
    F([(224, 88), (240, 84), (276, 86), (281, 108), (268, 134), (240, 150), (226, 146), (224, 126), (222, 104)], v2)
    F([(211, 80), (250, 72), (290, 74), (288, 90), (262, 92), (236, 95), (214, 95)], v3)      # a karima árnyéka
    F([(262, 112), (288, 100), (296, 112), (288, 130), (268, 148), (246, 155), (228, 155), (246, 146), (260, 132)], v3)
    F([(212, 95), (217, 98), (220, 110), (215, 118), (203, 117), (198, 114), (205, 105)], v1); S([(219, 100), (225, 112), (220, 119), (206, 120), (213, 115)], v3)      # orr
    S([(211, 87), (222, 85), (234, 88), (235, 91), (222, 89), (212, 91)], '5a5662')      # szemöldök
    S([(213, 96), (227, 96), (230, 98), (226, 99), (214, 98)], '33232a'); d.line([(215, 99), (218, 99)], fill=SZEM)
    F([(207, 121), (214, 120), (216, 128), (207, 131), (205, 126)], v1); S([(205, 130), (213, 130), (221, 133), (221, 134), (212, 132), (205, 132)], '4e2c30'); S([(206, 133), (213, 133), (216, 136), (209, 138)], '94584f')
    F([(210, 139), (220, 139), (226, 147), (220, 155), (212, 152), (208, 145)], v1)
    im.save('art/auto/papa_kozel.png')
def nagyi():
    im, d = homaly(Image.open('art/auto/nagyi_kozel.png').convert('RGBA')); F, S = rajzolok(d)
    F([(214, 72), (228, 63), (246, 62), (264, 65), (277, 75), (280, 90), (276, 106), (266, 119), (252, 126), (238, 125), (224, 118), (213, 105), (210, 90)], v2)
    F([(212, 80), (222, 70), (236, 68), (226, 84), (226, 104), (232, 116), (222, 114), (213, 104)], v1)      # a fény felőli arcfél
    F([(258, 64), (277, 74), (281, 90), (277, 106), (267, 119), (252, 126), (240, 125), (256, 116), (264, 102), (266, 84)], v3)
    S([(217, 78), (226, 75), (237, 78), (237, 80), (226, 78), (218, 81)], '6c6872'); S([(252, 79), (262, 76), (272, 79), (271, 81), (262, 78), (252, 81)], '56525e')
    S([(218, 89), (234, 89), (232, 91), (220, 91)], '33232a'); S([(254, 89), (269, 89), (267, 91), (256, 91)], '33232a'); d.line([(224, 92), (228, 92)], fill=SZEM); d.line([(259, 92), (263, 92)], fill=SZEM)
    S([(246, 82), (249, 82), (253, 104), (247, 108), (238, 108), (245, 103)], v3)
    S([(235, 115), (253, 114), (251, 116), (237, 117)], '4e2c30'); S([(238, 118), (250, 117), (247, 120), (241, 120)], '94584f'); S([(239, 123), (249, 122), (248, 123), (240, 124)], v3)
    for x, y in ((226, 88), (262, 87)): d.ellipse((x - 14, y - 12, x + 14, y + 12), outline=H('8c7060')); d.line([(x - 8, y - 4), (x - 5, y - 8)], fill=H('d8c0b0'))
    d.line([(240, 86), (244, 84), (248, 86)], fill=H('8c7060'))
    im.save('art/auto/nagyi_kozel.png')
    k, _ = homaly(Image.open('art/auto/nagyi_kinal.png').convert('RGBA')); k.save('art/auto/nagyi_kinal.png', optimize=True)      # ugyanaz a kéz
def or_():
    im = Image.open('art/auto/hatar_or_kozel.png').convert('RGBA'); a = im.getchannel('A'); d = ImageDraw.Draw(im); F, S = rajzolok(d)
    S([(84, 96), (118, 96), (117, 108), (101, 118), (86, 108)], v4)      # nyak
    F([(73, 68), (78, 68), (80, 86), (75, 86), (71, 78)], v2); F([(123, 68), (128, 68), (130, 78), (126, 86), (121, 86)], v4)
    S([(76, 60), (125, 60), (126, 80), (122, 92), (112, 101), (102, 104), (91, 101), (81, 92), (76, 80)], v2)
    S([(77, 74), (84, 76), (86, 92), (94, 102), (88, 99), (81, 92), (77, 82)], v1); S([(112, 66), (125, 62), (126, 80), (122, 92), (112, 101), (104, 104), (111, 92), (114, 80)], v3)
    S([(76, 58), (125, 58), (125, 68), (112, 70), (90, 70), (76, 68)], v4)      # az ellenző árnyéka
    S([(82, 69), (96, 71), (96, 73), (82, 72)], '2a2024'); S([(106, 71), (120, 69), (120, 72), (106, 73)], '2a2024')
    S([(84, 76), (95, 76), (93, 78), (86, 78)], '33232a'); S([(107, 76), (118, 76), (116, 78), (109, 78)], '33232a'); d.line([(88, 78), (90, 78)], fill=SZEM); d.line([(111, 78), (113, 78)], fill=SZEM)
    S([(101, 72), (104, 72), (107, 87), (102, 90), (95, 89), (101, 85)], v3)
    S([(86, 95), (90, 92), (101, 90), (112, 92), (116, 95), (108, 95), (101, 94), (93, 95)], '3a3434'); S([(94, 97), (109, 97), (108, 98), (95, 98)], '4e2c30'); S([(97, 99), (106, 99), (104, 100), (99, 100)], '94584f')
    im.putalpha(a); im.save('art/auto/hatar_or_kozel.png')
def tukor():
    im = Image.open('art/haz/tini_tukor.png').convert('RGBA'); q = im.load()
    for y in range(im.height):      # a fal és a tükörbeli szoba ugyanabban a lila félhomályban, mint a szoba (szoba_nagy.py)
        for x in range(im.width):
            c = q[x, y]
            if c in ((150, 131, 100, 255), (138, 120, 94, 255)) or c[:3] in ((142, 106, 92), (154, 120, 106), (126, 110, 82)): q[x, y] = (int(c[0] * .55 + 8), int(c[1] * .5 + 6), int(c[2] * .74 + 16), 255)
            elif x > 315 and 26 <= y < 119 and c[:3] in ((74, 164, 170), (232, 228, 216), (216, 168, 136), (220, 188, 116), (242, 193, 78)): q[x, y] = (int(c[0] * .5 + 10), int(c[1] * .45 + 8), int(c[2] * .62 + 26), 255)      # a plakát
    im, d = homaly(im); F, S = rajzolok(d)
    F([(206, 92), (240, 96), (244, 116), (234, 136), (214, 150), (202, 146), (200, 130), (204, 108)], v2)
    F([(244, 98), (262, 100), (260, 116), (250, 134), (236, 147), (212, 159), (230, 144), (241, 128)], v3)
    S([(203, 97), (212, 95), (223, 98), (222, 101), (212, 98), (204, 100)], '5e4634')      # szemöldök
    S([(201, 106), (214, 106), (218, 108), (213, 109), (202, 108)], '33232a'); d.line([(203, 109), (206, 109)], fill=SZEM)
    F([(203, 104), (206, 110), (207, 122), (200, 129), (194, 126), (193, 121), (199, 112)], v1); S([(207, 112), (211, 122), (205, 129), (196, 129), (203, 124)], v3)
    S([(198, 139), (204, 138), (210, 140), (210, 141), (203, 141), (197, 141)], '6a3a3c'); S([(198, 142), (207, 142), (205, 145), (199, 145)], 'a8645a'); F([(201, 148), (212, 148), (216, 154), (208, 159), (202, 155)], v1)
    F([(212, 113), (224, 110), (236, 116), (228, 121), (216, 120)], 'ab7463')      # arccsont
    im.save('art/haz/tini_tukor.png')
def visszapillanto():      # apu tekintete: szemöldök, vonalnyi szem, orrnyereg; nem rajzfilmszem
    im = Image.open('art/auto/szelvedo.png').convert('RGBA'); d = ImageDraw.Draw(im); T = lambda x, y, w, h, c: d.rectangle((x, y, x + w - 1, y + h - 1), fill=H(c))
    T(224, 41, 34, 9, v3); T(224, 41, 34, 1, v4); T(226, 47, 9, 3, v2); T(247, 47, 9, 3, v3); T(239, 43, 4, 7, v2); T(243, 43, 2, 7, v4)
    T(228, 42, 9, 1, '3a2a28'); T(227, 43, 4, 1, '3a2a28'); T(246, 42, 9, 1, '3a2a28'); T(252, 43, 4, 1, '3a2a28')
    T(229, 45, 7, 1, '33232a'); T(247, 45, 7, 1, '33232a'); T(232, 46, 2, 1, '46586c'); T(249, 46, 2, 1, '46586c')
    im.convert('RGB').save('art/auto/szelvedo.png')
if __name__ == '__main__': papa(); nagyi(); or_(); tukor(); visszapillanto()
