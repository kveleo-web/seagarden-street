"""Használt, konkrét apróságok a legüresebb jelenetekbe (Virág, 2026-12-29: „aprólékosabb részletek az elhanyagoltabb jeleneteknél”).
A kész háttérre rajzol, tömör színnel, ezért többször is futtatható: python3 tools/reszletek.py (a game mappából)
hivas.png: a fülkék folyosója; utca.png: a berlini utca (tools/berlin.py után kell újra futtatni)."""
from PIL import Image, ImageDraw
def h(c): return tuple(int(c[i:i + 2], 16) for i in (0, 2, 4))
class R:
    def __init__(s, f): s.f = f; s.im = Image.open(f).convert('RGB'); s.d = ImageDraw.Draw(s.im)
    def r(s, x, y, w, g, c): s.d.rectangle((x, y, x + w - 1, y + g - 1), h(c))
    def p(s, q, c): s.d.polygon(q, h(c))
    def v(s, q, c, w=1): s.d.line(q, h(c), w)
    def rajz(s, x, y, sorok, szin):      # betűtérkép: egy betű egy képpont
        for j, l in enumerate(sorok):
            for i, b in enumerate(l):
                if b in szin: s.im.putpixel((x + i, y + j), h(szin[b]))
    def ment(s): s.im.save(s.f)
# --- a fülkék folyosója
k = R('art/hivas/hivas.png')
# betűjelek a fülkék fölött, mert a naptárban így kell lefoglalni őket
for x, b in ((56, ['.##.', '#..#', '####', '#..#', '#..#']), (176, ['###.', '#..#', '###.', '#..#', '###.']), (296, ['.###', '#...', '#...', '#...', '.###'])):
    k.r(x - 2, 65, 8, 9, '14323e'); k.rajz(x, 67, b, {'#': 'ece6d8'})
# falióra a két fülke közt; pár perccel mást mutat, mint a másik az emeleten
k.p([(146, 58), (154, 58), (158, 62), (158, 70), (154, 74), (146, 74), (142, 70), (142, 62)], '14161f'); k.p([(147, 60), (153, 60), (156, 63), (156, 69), (153, 72), (147, 72), (144, 69), (144, 63)], 'd9d3c4')
k.v([(150, 66), (150, 62)], '2a2c3a'); k.v([(150, 66), (153, 68)], '2a2c3a'); k.r(150, 60, 1, 1, '6a6c78'); k.r(150, 72, 1, 1, '6a6c78'); k.r(144, 66, 1, 1, '6a6c78'); k.r(156, 66, 1, 1, '6a6c78'); k.r(145, 63, 2, 1, 'fbf6e8')
# cetlik az első fülke üvegén (a fa miatt), a kávégépen és a harmadik kilincsénél
k.r(99, 90, 16, 13, 'f2e4bc'); k.r(99, 90, 16, 1, 'fffaf0'); k.r(105, 88, 4, 3, 'c8b47c'); [k.r(101, 93 + i * 3, w, 1, '7a6e5c') for i, w in enumerate((11, 8, 10))]
k.r(13, 137, 7, 6, 'f0c85a'); k.r(13, 137, 7, 1, 'fbe08c'); k.r(14, 139, 5, 1, '8a6a2a'); k.r(14, 141, 3, 1, '8a6a2a')
# lefolyt kávé a szekrényen és a szőnyegen, egészen a harmadik fülkéig
k.r(33, 157, 2, 7, '27727c'); k.r(34, 164, 1, 5, '27727c')
for x, y, w in ((44, 206, 4), (47, 208, 2), (63, 211, 3), (88, 208, 2), (121, 212, 4), (125, 211, 2), (160, 209, 2), (197, 213, 3), (238, 210, 2), (262, 212, 4), (285, 208, 2)): k.r(x, y, w, 1, '33264a'); k.r(x + 1, y + 1, max(1, w - 2), 1, '33264a')
# konnektor és szék a két fülke közt: valaki otthagyta töltőn a telefonját, a sálja a támlán
k.r(265, 150, 8, 7, '3e4c62'); k.r(266, 151, 6, 5, '9aa2b2'); k.r(268, 153, 1, 1, '2a2c3a'); k.r(270, 153, 1, 1, '2a2c3a'); k.r(267, 151, 1, 1, 'c8ced8')
k.v([(269, 156), (269, 162), (266, 167), (266, 173), (263, 176)], 'd8d4ca')
k.r(276, 154, 3, 24, '3a2620'); k.r(276, 154, 1, 24, '6e4a34'); k.r(258, 176, 21, 4, '8a5a3a'); k.r(258, 176, 21, 1, 'b47c50'); k.r(258, 179, 21, 1, '5a3828')
k.r(259, 180, 2, 21, '4a3026'); k.r(259, 180, 1, 21, '6e4a34'); k.r(276, 180, 3, 21, '3a2620'); k.r(276, 180, 1, 21, '5a3c2c'); k.r(261, 189, 15, 1, '4a3026')
k.p([(273, 153), (280, 153), (281, 158), (280, 172), (276, 173), (275, 160)], 'a8384a'); k.p([(273, 153), (277, 153), (277, 171), (276, 173), (275, 160)], 'c65a62'); k.r(276, 164, 4, 1, 'e8a08c'); k.r(276, 168, 4, 1, 'e8a08c'); [k.r(276 + i * 2, 173, 1, 2, 'c65a62') for i in range(3)]
k.r(260, 174, 8, 2, '161824'); k.r(260, 174, 8, 1, '3a3e50')
# a radiátoron kesztyű szárad, mellette csöpög egy esernyő
k.p([(414, 153), (420, 153), (421, 162), (419, 165), (415, 165), (413, 161)], '3a5a4a'); k.r(414, 154, 2, 9, '5a8068'); k.r(412, 158, 2, 4, '3a5a4a'); k.r(414, 153, 7, 2, '7aa080')
k.v([(447, 156), (447, 154), (449, 152), (451, 152), (452, 154)], '8a5a3a'); k.p([(446, 157), (449, 157), (453, 178), (449, 196), (446, 196), (442, 178)], '7a2e4a'); k.p([(447, 157), (449, 157), (449, 194), (447, 194), (445, 178)], 'a8486a'); k.v([(451, 164), (451, 184)], '54203a'); k.r(446, 172, 6, 1, 'd07a8c'); k.r(447, 196, 1, 3, 'b2b2bc')
k.p([(436, 200), (442, 198), (455, 198), (461, 201), (455, 204), (441, 204)], '5a5480'); k.r(442, 200, 12, 1, '8a88b0')
# az ablakpárkányon sorban a tegnapi poharak, az egyikben kiskanál
for i, x in enumerate((397, 405)): k.r(x, 140, 5, 6, 'd0c8ba'); k.r(x, 140, 2, 6, 'ece6d8'); k.r(x, 140, 5, 1, '6a4636')
k.v([(408, 139), (411, 135)], 'b2b2bc')
# a karácsonyfáról kigurult egy gömb, a harmadik fülke előtt a szőnyeg ki van taposva
k.r(300, 203, 58, 1, '5a4a7c'); k.r(308, 205, 44, 1, '54457a'); k.r(318, 207, 26, 1, '4e4070')
# szellőző és egy leesett álmennyezeti lap helye
k.r(142, 9, 24, 10, '121421'); [k.r(144, 11 + i * 2, 20, 1, '343c54') for i in range(4)]
k.p([(266, 3), (287, 3), (287, 20), (266, 20)], '0c0e18'); k.v([(268, 4), (274, 12), (283, 9), (286, 18)], '3a4258'); k.v([(269, 15), (278, 18)], '5a2e2e'); k.r(266, 20, 22, 1, '3a4258')
k.ment()
# --- a berlini utca
k = R('art/berlin/utca.png')
HO, HOA, SOT = 'e4ecf4', 'b4c0dc', '1c2036'
# hóval lepett bicikli a lámpának támasztva
def kerek(x, y):
    k.d.ellipse((x - 9, y - 9, x + 9, y + 9), outline=h(SOT)); k.d.ellipse((x - 8, y - 8, x + 8, y + 8), outline=h('3a4264')); [k.v([(x - a, y - b), (x + a, y + b)], '3a4264') for a, b in ((7, 0), (0, 7), (5, 5), (5, -5))]; k.r(x - 5, y - 10, 11, 2, HO)
kerek(153, 194); kerek(178, 194)
k.v([(153, 194), (160, 182), (174, 182), (166, 194), (153, 194)], 'a8384a'); k.v([(166, 194), (160, 180)], 'a8384a'); k.v([(178, 194), (173, 178)], 'a8384a'); k.v([(172, 177), (177, 176)], '6a7090'); k.r(156, 178, 9, 2, '2a2c44'); k.r(156, 176, 9, 2, HO)
k.p([(175, 180), (184, 180), (183, 186), (176, 186)], '7a5a3e'); k.r(175, 178, 10, 2, HO); k.r(177, 182, 1, 4, 'a88458'); k.r(180, 182, 1, 4, 'a88458')
# hirdetőoszlop saját plakátokkal, a tetején hóval
k.r(218, 128, 34, 74, '3a3f62'); k.r(218, 128, 6, 74, '565c86'); k.r(246, 128, 6, 74, '2a2e4c'); k.r(215, 124, 40, 5, '2a2e4c'); k.p([(215, 124), (221, 119), (249, 119), (255, 124)], HOA); k.p([(217, 123), (222, 119), (243, 119), (247, 123)], HO); k.r(216, 199, 38, 4, '22253e'); k.r(214, 202, 42, 3, HO)
k.r(220, 133, 17, 26, 'e0c890'); k.p([(222, 156), (228, 140), (234, 156)], 'b04a4a'); k.r(222, 135, 13, 2, '5a3a3a'); k.r(237, 131, 13, 20, '2f6a72'); k.r(239, 134, 9, 1, 'cfe4da'); k.d.ellipse((240, 138, 246, 144), h('f0c85a')); k.r(239, 147, 7, 1, 'cfe4da')
k.r(221, 162, 13, 18, 'cfd4e4'); [k.r(223, 165 + i * 3, w, 1, '4a5078') for i, w in enumerate((9, 7, 9, 5))]; k.r(236, 154, 14, 28, 'c8743c'); k.p([(238, 178), (240, 166), (245, 160), (247, 170), (248, 178)], '5a2e2a'); k.r(238, 157, 10, 2, 'f8e4b4'); k.p([(228, 180), (234, 180), (234, 174)], '8e96b8')
# bódé: IMBISS, az egyetlen meleg pont a téren
x = 278
k.r(x, 150, 66, 50, '5a2e34'); k.r(x, 150, 66, 2, '7c444a'); k.r(x, 150, 2, 50, '7c444a'); k.r(x + 4, 160, 46, 21, 'e8a850'); k.r(x + 4, 160, 46, 4, 'b8743a'); k.r(x + 4, 164, 46, 1, 'd08c44')
k.r(x + 4, 178, 46, 3, 'b8763c'); k.r(x + 4, 164, 1, 17, 'b8743a')
# étlap a hátsó falon, polc két bögrével, kampón merőkanál
k.r(x + 6, 164, 9, 9, '3a3040'); k.r(x + 7, 165, 5, 1, 'f0e4c8'); k.r(x + 7, 167, 6, 1, 'c8b8a0'); k.r(x + 7, 169, 4, 1, 'c8b8a0'); k.r(x + 7, 171, 6, 1, 'e07a5a'); k.r(x + 38, 169, 11, 1, '8a5230'); k.r(x + 39, 166, 3, 3, 'ece6d8'); k.r(x + 43, 166, 3, 3, '5c8a98'); k.r(x + 47, 165, 1, 4, '7c8094')
# az eladó: fehér sapka, piros kötény, egy karja a sütőlap felé
k.p([(x + 24, 181), (x + 23, 174), (x + 25, 171), (x + 32, 171), (x + 34, 174), (x + 33, 181)], 'd8d0c4'); k.r(x + 31, 173, 3, 8, 'b4aaa4'); k.r(x + 25, 174, 6, 7, 'a8384a'); k.r(x + 25, 174, 1, 7, 'c65a62'); k.r(x + 26, 171, 4, 3, 'a8384a')
k.r(x + 26, 165, 5, 6, 'cc8a68'); k.r(x + 30, 166, 1, 5, 'a8644c'); k.r(x + 27, 171, 3, 1, 'a8644c'); k.r(x + 25, 162, 7, 3, 'f4eee2'); k.r(x + 30, 163, 2, 2, 'cfc6bc'); k.r(x + 25, 165, 2, 2, '4a3022')
k.p([(x + 33, 174), (x + 38, 177), (x + 37, 179), (x + 32, 177)], 'b4aaa4'); k.r(x + 38, 177, 2, 2, 'cc8a68')
# sütőlap, rajta kolbász; a pulton papírtálca (currywurst), ketchup, mustár
k.r(x + 37, 179, 12, 2, '34323e'); [k.r(x + 38 + i * 4, 178, 3, 1, '9a4a2c') for i in range(3)]; k.r(x + 40, 177, 2, 2, 'cc8a68')
k.r(x + 7, 176, 3, 5, 'c23446'); k.r(x + 8, 175, 1, 1, 'f0e4d0'); k.r(x + 7, 176, 1, 4, 'e0605e'); k.r(x + 11, 176, 3, 5, 'e8bc3c'); k.r(x + 12, 175, 1, 1, 'f0e4d0'); k.r(x + 11, 176, 1, 4, 'fae07c')
k.r(x + 3, 181, 48, 3, '9a5a3c'); k.r(x + 3, 181, 48, 1, 'd89a64'); k.r(x + 53, 160, 11, 40, '42222a'); k.r(x + 61, 180, 1, 3, 'b2b2bc'); k.r(x + 7, 187, 40, 11, '6e3a3e'); k.r(x + 9, 189, 14, 7, 'd8ccb4'); [k.r(x + 11, 190 + i * 2, w, 1, '6a4a40') for i, w in enumerate((10, 7, 9))]
for i in range(11): k.p([(x - 3 + i * 5, 153), (x + 2 + i * 5, 153), (x + 1 + i * 5, 161), (x - 4 + i * 5, 161)], 'e4d8c4' if i % 2 else 'b03a44')
k.r(x - 4, 148, 74, 5, HOA); k.p([(x - 4, 150), (x, 146), (x + 64, 146), (x + 70, 150)], HO)
k.rajz(x + 9, 137, ['#.#...#.##..#..##..##', '#.##.##.#.#.#.#...#..', '#.#.#.#.##..#..#...#.', '#.#...#.#.#.#...#...#', '#.#...#.##..#.##..##.'], {'#': 'f0b45c'}); k.r(x + 7, 143, 26, 2, '3a2028')
k.r(x - 2, 200, 70, 2, '8494b8')
# pad, az egyik végéről lesöpörték a havat
k.r(436, 187, 44, 3, '6a4a3c'); k.r(436, 180, 44, 3, '6a4a3c'); k.r(436, 187, 44, 1, '8e6850'); k.r(438, 190, 3, 13, SOT); k.r(474, 190, 3, 13, SOT); k.r(438, 178, 2, 12, SOT); k.r(475, 178, 2, 12, SOT); k.p([(436, 187), (438, 183), (450, 182), (459, 184), (463, 187)], HO); k.r(436, 178, 44, 2, HO); k.r(467, 184, 5, 3, 'ece6d8'); k.r(467, 184, 5, 1, '6a4636')
# szemetes, tele
k.r(524, 184, 13, 19, '3a4a44'); k.r(524, 184, 3, 19, '566a60'); k.r(523, 182, 15, 3, '2a3632'); k.p([(526, 182), (529, 177), (532, 180), (535, 176), (537, 182)], 'd8ccb4'); k.r(531, 178, 3, 3, 'b03a44')
# taposott ösvény a hotel ajtajától a metróig
for i in range(46): xx = 96 + i * 11 + (i * 7) % 5; yy = 224 + (i * 5) % 7; k.r(xx, yy, 5, 2, '9caccc'); k.r(xx + 1, yy + 2, 4, 1, 'c0cce4')
k.ment()
