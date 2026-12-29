"""A család hátulról a kocsiban, a GPT-lap nyelvén (Virág, 2026-12-29: „szülőknek is ilyen stílusú tarkót”): kétszeres képpont, lapos foltok, egy fő szín, egy árnyék, egy kevés fény.
Papa és nagyi színei a közelképeikéi (tools/gpt_kozel.py). A visszapillantóban apu szeme is ilyen.
Futtatás a game/ mappából: python3 tools/auto_tarko.py && python3 tools/szelvedo_eso.py -> art/auto/alakok.png, szelvedo.png"""
from PIL import Image
H = lambda c: tuple(int(c[i:i + 2], 16) for i in (0, 2, 4)) + (255,)
im = Image.new('RGBA', (240, 135)); p = im.load()
def tomb(c, sorok, csak=None):      # (y, bal, jobb) kulcssorok, köztük egyenletesen; csak: ezekre a színekre fest
    m = csak and {H(q) for q in csak}
    for (y0, a0, b0), (y1, a1, b1) in zip(sorok, sorok[1:]):
        for y in range(y0, y1 + (y1 == sorok[-1][0])):
            t = (y - y0) / max(1, y1 - y0)
            for x in range(round(a0 + (a1 - a0) * t), round(b0 + (b1 - b0) * t) + 1):
                if 0 <= x < 240 and 0 <= y < 135 and (not m or p[x, y] in m): p[x, y] = H(c)
def teg(x, y, w, h, c): tomb(c, [(y, x, x + w - 1), (y + h - 1, x, x + w - 1)])
BOR, BORA, NYAK = 'cb9678', 'ab765c', '945f4b'

# --- apu: rövid barna haj, kék pulóver ---
KEK, KEKA, KEKF = '46587e', '35435f', '5a6e96'
tomb(KEK, [(76, 58, 78), (79, 54, 83), (82, 49, 88), (86, 45, 92), (91, 43, 94), (100, 43, 95)])
tomb(KEKA, [(76, 74, 78), (79, 74, 83), (82, 75, 88), (86, 77, 92), (91, 78, 94), (100, 78, 95)])
tomb(NYAK, [(68, 61, 75), (77, 61, 75)]); tomb(BORA, [(68, 61, 67), (77, 61, 67)])
tomb(KEKF, [(76, 59, 77), (78, 59, 77)]); tomb(KEKA, [(78, 61, 75), (78, 61, 75)])
teg(56, 59, 3, 7, BOR); teg(57, 61, 1, 4, BORA); teg(77, 59, 3, 7, BORA); teg(77, 61, 1, 4, NYAK)
HAJ, HAJA, HAJF = '5a4334', '43312a', '6f5442'
tomb(HAJ, [(48, 64, 72), (50, 61, 75), (53, 59, 77), (58, 58, 78), (65, 59, 77), (70, 61, 75), (72, 63, 73)])
tomb(HAJA, [(48, 70, 72), (50, 71, 75), (53, 72, 77), (58, 72, 78), (65, 71, 77), (70, 69, 75), (72, 68, 73)])
tomb(HAJF, [(51, 63, 68), (52, 62, 66)]); teg(61, 53, 3, 1, HAJF)

# --- anyu: szőke, hullámos haj a válláig, kékeszöld pulóver ---
ZK, ZKA, ZKF = '47707e', '355663', '5b8693'
tomb(ZK, [(80, 160, 186), (83, 154, 191), (87, 150, 195), (92, 148, 197), (100, 148, 197)])
tomb(ZKA, [(80, 181, 186), (83, 182, 191), (87, 183, 195), (92, 184, 197), (100, 184, 197)])
SZ, SZA, SZF = 'bd9c60', '9a7b44', 'd6b87c'
tomb(SZ, [(46, 168, 178), (48, 164, 182), (51, 161, 185), (56, 159, 186), (62, 159, 187), (67, 157, 187), (72, 157, 188), (77, 157, 189), (80, 158, 188), (82, 160, 186)])
tomb(SZA, [(47, 178, 180), (51, 179, 185), (56, 179, 186), (62, 178, 187), (67, 179, 187), (72, 178, 188), (77, 179, 189), (80, 178, 188), (82, 178, 186)])
tomb(SZA, [(66, 168, 168), (74, 168, 168), (75, 167, 167), (81, 167, 167)]); teg(163, 83, 6, 1, SZ); teg(178, 83, 5, 1, SZA); teg(171, 83, 5, 2, SZ)
tomb(SZF, [(49, 167, 174), (50, 165, 172), (52, 163, 168), (54, 162, 165)]); tomb(SZF, [(68, 160, 162), (74, 161, 163)])

# --- az első ülések: barna, varrással ---
UL, ULA, ULF = '7c4a28', '613820', '96602f'
for x, w in ((43, 56), (145, 52)):
    b, j = x, x + w
    tomb(UL, [(92, b + 5, j - 5), (94, b + 2, j - 2), (98, b, j), (114, b - 1, j + 1), (134, b - 3 if x > 99 else b, j + 2 if x < 99 else j)])
    tomb(ULF, [(92, b + 5, j - 5), (93, b + 3, j - 3)]); tomb(ULA, [(100, b + 6, j - 6), (100, b + 6, j - 6)])
    for q in range(b + 12, j - 8, 9): tomb(ULA, [(103, q, q), (134, q, q)])
    tomb(ULA, [(94, j - 5, j - 2), (98, j - 5, j), (114, j - 4, j + 1), (134, j - 4, j + 2 if x < 99 else j)])

# --- nagyi: szürke, göndör haj, fehér gallér, lila virágos ruha ---
LI, LIA, VI = '735e7f', '5d4b6e', 'b85a8e'
tomb(LI, [(78, 0, 30), (82, 0, 35), (87, 0, 39), (94, 0, 42), (104, 0, 43), (118, 0, 45), (134, 0, 49)])
tomb(LIA, [(80, 25, 32), (87, 29, 39), (94, 31, 42), (104, 32, 43), (118, 33, 45), (134, 34, 49)])
for x, y in ((8, 89), (19, 96), (6, 105), (27, 106), (14, 116), (37, 112), (28, 122), (8, 127), (41, 126)):
    for u, v in ((0, -1), (-1, 0), (1, 0), (0, 1)): p[x + u, y + v] = H(VI)
tomb(NYAK, [(68, 9, 27), (77, 8, 26)]); tomb(BORA, [(66, 20, 30), (72, 20, 28), (75, 20, 26)])
GA, GAA = 'd0c8b4', 'b0aa98'
tomb(GA, [(75, 0, 29), (78, 0, 31), (81, 0, 30), (83, 0, 25)]); tomb(GAA, [(75, 20, 29), (78, 21, 31), (81, 20, 30), (83, 18, 25)])
SU, SUA, SUF = '85859a', '6c6b80', 'a09fb0'
tomb(BOR, [(56, 27, 31), (62, 28, 31), (68, 26, 30)])      # az arca széle
tomb(SU, [(38, 9, 18), (40, 4, 23), (43, 0, 27), (47, 0, 30), (52, 0, 32), (57, 0, 30), (62, 0, 26), (68, 0, 25), (71, 0, 22), (73, 1, 17)])
tomb(SUA, [(43, 23, 27), (47, 24, 30), (52, 24, 32), (57, 23, 30), (62, 21, 26), (68, 19, 25), (71, 14, 22), (73, 10, 17)])
teg(25, 58, 4, 6, BOR); teg(26, 60, 2, 3, BORA)
for x, y, w in ((11, 40, 8), (9, 41, 6), (3, 46, 9), (1, 47, 6), (14, 51, 8), (12, 52, 5), (2, 58, 8), (1, 59, 4), (12, 63, 6), (27, 49, 3)): teg(x, y, w, 1, SUF)
for x, y, w in ((5, 53, 8), (10, 57, 9), (3, 65, 8)): teg(x, y, w, 1, SUA)

# --- papa: kalap, ősz tarkó, zöld pulóver ---
ZO, ZOA = '687142', '4d5632'
tomb(ZO, [(77, 212, 239), (81, 205, 239), (86, 201, 239), (94, 198, 239), (108, 196, 239), (122, 193, 239), (134, 191, 239)])
tomb(ZOA, [(80, 230, 239), (86, 228, 239), (94, 226, 239), (134, 225, 239)]); tomb(ZOA, [(98, 210, 210), (106, 212, 212), (118, 212, 212)])
tomb(NYAK, [(68, 213, 236), (79, 214, 239)]); tomb(BORA, [(68, 213, 219), (79, 214, 219)])
tomb(ZO, [(76, 211, 239), (80, 211, 239)]); tomb(ZOA, [(79, 213, 239), (79, 213, 239)])
tomb(BOR, [(58, 209, 215), (64, 209, 215), (69, 212, 215)])
OS, OSA = '9a9ca8', '7f808e'
tomb(OS, [(58, 215, 239), (67, 215, 239), (71, 217, 239)]); tomb(OSA, [(58, 228, 239), (67, 228, 239), (71, 226, 239)])
teg(212, 60, 4, 6, BOR); teg(213, 62, 2, 3, BORA)
KA, KAA, KAS = '8b5229', '6a3d21', '3c2824'
tomb(KA, [(39, 218, 232), (41, 215, 236), (45, 213, 239), (51, 212, 239)]); tomb(KAA, [(39, 226, 232), (41, 227, 236), (45, 228, 239), (51, 228, 239)])
teg(211, 51, 29, 3, KAS); tomb(KA, [(54, 203, 239), (56, 200, 239), (57, 200, 239)]); tomb(KAA, [(57, 201, 239), (59, 207, 239)])

# Bluem térde alul középen
FA, FAA = '46587e', '35435f'
for x in (98, 122): tomb(FA, [(125, x + 7, x + 14), (127, x + 3, x + 18), (131, x, x + 20), (134, x, x + 21)]); tomb(FAA, [(125, x + 13, x + 14), (127, x + 14, x + 18), (131, x + 15, x + 20), (134, x + 15, x + 21)])
im.resize((480, 270), 0).save('art/auto/alakok.png', optimize=True)

sz = Image.open('art/auto/szelvedo.png').convert('RGBA'); q = sz.load()
def T(x, y, w, h, c):
    for a in range(x, x + w):
        for b in range(y, y + h): q[a, b] = H(c)
T(224, 40, 34, 10, BORA); T(224, 40, 34, 1, HAJA); T(226, 42, 12, 8, 'b98468'); T(238, 44, 6, 6, 'b98468'); T(244, 42, 2, 8, NYAK)
T(227, 42, 10, 2, HAJA); T(246, 42, 10, 2, HAJA); T(230, 46, 6, 2, '3a2622'); T(248, 46, 6, 2, '3a2622')
sz.convert('RGB').save('art/auto/szelvedo.png')
