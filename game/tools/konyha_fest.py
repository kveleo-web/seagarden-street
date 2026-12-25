"""Az otthoni konyha újrafestve, 1988 ősze, este (2026-12-25).
Esős, sötétkék ablak, a függőlámpa meleg fénye az asztalon, a sarkokban hűvös félhomály. Kopott, foltos fal,
csempe, zománcos tűzhely, kék kredenc, kockás terítő. Az antigravity-ág hangulata adta az ötletet,
de a kép éles pixelekkel készül, körvonallal (lásd festo.py).
Kimenet: art/fejezet1/otthon_konyha.png. Futtatás a game/ mappából: python3 tools/konyha_fest.py"""
import sys, os, random
sys.path.insert(0, os.path.dirname(__file__))
from festo import Festo

f = Festo(mag=1988)
f.anyag('vonal', '15121a', fix=True)
f.anyag('fal', '1a1e24 262c30 363c3c 4c5048 686856 8a8466 ad9f78 cbb88c')
f.anyag('csempe', '1c2228 2c343a 445052 64706c 8a948a b0b4a2 d2ceb2 e8e0c0')
f.anyag('fuga', '14181c 1e2428 2c3436 404844 586058 747a68')
f.anyag('fa', '140e0c 22160e 382214 52301a 704422 905a2c b07438')
f.anyag('fa_vil', '22160e 382214 52301a 704422 905a2c b07438 c88e4c')
f.anyag('padlo_a', '121418 1c1e22 2a2a2c 3e3a36 54504a 6e6656 8c8064')
f.anyag('padlo_b', '140e10 22161a 341e1e 4a2a24 64382a 7e4a32 9c5e3c')
f.anyag('zomanc', '1c2026 30363e 4c545a 6e787a 98a09e c2c4b8 e2dcc6 f4ecd4')
f.anyag('kek', '121a22 1c2a34 28404a 385a62 4e7676 6a9288 8cae9c')
f.anyag('kek_s', '0c1218 142028 1c2e38 284048 365658 4a6c6a')
f.anyag('ejjel', '0c1020 121a32 1a2646 243460 324676 46608e', fix=True)
f.anyag('eso', '2a3a64 3a4e7a 50668e', fix=True)
f.anyag('ablakfeny', '7a5a2a b08040 e0b060 f8dc90', fix=True)
f.anyag('fuggony', '2a2a2e 403e3e 5c5852 7c766a a09684 c2b49a dcccae')
f.anyag('rez', '1e100a 361a0e 582812 7c3c18 a05820 c87a30 e8a048')
f.anyag('izzo', 'f0c070 fce4a8 fff4d4', fix=True)
f.anyag('piros', '1e0a0e 3a1016 5c1a20 82262a a03a32 c0583e')
f.anyag('zold', '0e1a10 18281a 243c22 34522a 4a6c34 668a40')
f.anyag('kenyer', '2a160a 482610 6a3a16 8c5420 aa6e2c c8904a')
f.anyag('papir', '2c2a26 46423a 666052 8a826c aea488 cec2a2 e8dcbc')
f.anyag('fem', '16181c 262a30 3c4248 5a6066 80868a a8acaa')
f.anyag('radio', '1a120e 2c1e16 44301e 5e4228 7a5834')

# ---------- fal, plafon ----------
f.teglalap(0, 0, 480, 120, 'fal', 0.78)
f.teglalap(0, 0, 480, 6, 'fal', 0.55)
for x in range(480): f.pont(x, 6, 'vonal'); f.pont(x, 7, 'fal', 0.62)
f.zaj(0, 8, 480, 120, 'fal', 0.07, 6, 90)
# ázásfolt a sarokban, kopás a kapcsoló körül
f.zaj(0, 8, 90, 50, 'fal', 0.1, 10, 6)
# csempe lambéria
f.teglalap(0, 120, 480, 202, 'csempe', 0.82)
for y in range(120, 202):
    for x in range(480):
        if (y - 120) % 11 == 0 or x % 13 == 0: f.pont(x, y, 'fuga', 0.7)
        elif (y - 120) % 11 == 1 or x % 13 == 1: f.ton[y][x] = 0.92
for x in range(480):
    f.pont(x, 119, 'vonal'); f.pont(x, 120, 'csempe', 0.95)
# néhány repedt, kicsit sötétebb csempe
for cx, cy in ((44, 1), (171, 3), (402, 6), (310, 2)):
    for y in range(120 + cy * 11 + 1, 120 + cy * 11 + 11):
        for x in range(cx // 13 * 13 + 1, cx // 13 * 13 + 13):
            if f.mat[y][x] == 'csempe': f.ton[y][x] -= 0.07
# lábazat
f.teglalap(0, 200, 480, 204, 'fa', 0.6)
for x in range(480): f.pont(x, 199, 'vonal'); f.pont(x, 204, 'vonal')

# ---------- padló: linóleum kocka, perspektívában ----------
VX, VY = 240, 150
for y in range(205, 270):
    tav = y - VY
    sor = int(900 / tav)                      # mélységi sorok: távolabb sűrűbbek
    for x in range(480):
        u = (x - VX) * 40 / tav               # perspektivikus oszlopok, a tűzpont felé futnak
        a = int((u + 1000) // 14) + sor
        f.pont(x, y, 'padlo_a' if a % 2 else 'padlo_b', 0.8 + (y - 205) * 0.002)
# a lábazat alatti sáv sötétebb
for y in range(205, 209):
    for x in range(480): f.ton[y][x] -= 0.12 * (209 - y) / 4

# ---------- ablak (bal), esős éjszaka ----------
WX0, WY0, WX1, WY1 = 26, 26, 136, 116
f.doboz(WX0, WY0, WX1, WY1, 'zomanc', 0.78)
for (x0, x1) in ((WX0 + 5, 79), (83, WX1 - 5)):
    f.teglalap(x0, WY0 + 5, x1, WY1 - 6, 'ejjel', 0.3)
    f.keret(x0 - 1, WY0 + 4, x1 + 1, WY1 - 5, 'vonal')
# odakint: szemközti ház sziluettje, néhány világos ablak
for x in range(WX0 + 5, WX1 - 5):
    for y in range(WY0 + 5, WY1 - 6):
        if f.mat[y][x] != 'ejjel': continue
        tet = 58 + (6 if 60 < x < 100 else 0) - (8 if x > 104 else 0)
        f.ton[y][x] = 0.62 - (y - WY0) * 0.004 if y < tet else 0.12
for (ax, ay) in ((40, 70), (52, 70), (40, 84), (96, 66), (108, 76), (120, 76), (96, 86)):
    f.teglalap(ax, ay, ax + 5, ay + 6, 'ablakfeny', 0.55 + random.random() * 0.3)
# eső: ferde csíkok az üvegen
random.seed(7)
for _ in range(70):
    x = random.randint(WX0 + 5, WX1 - 6); y = random.randint(WY0 + 5, WY1 - 12); l = random.randint(2, 6)
    for i in range(l):
        if f.mat[min(269, y + i)][x] == 'ejjel': f.pont(x, y + i, 'eso', 0.3 + 0.5 * (i == l - 1))
# osztóléc, párkány
f.teglalap(79, WY0 + 4, 83, WY1 - 5, 'zomanc', 0.72)
f.doboz(WX0 - 4, WY1, WX1 + 4, WY1 + 5, 'zomanc', 0.85)
# vitrázsfüggöny az alsó harmadban
for (x0, x1) in ((WX0 + 5, 79), (83, WX1 - 5)):
    for y in range(78, WY1 - 6):
        for x in range(x0, x1):
            k = (x - x0) % 5
            t = 0.95 if k in (1, 2) else (0.78 if k in (0, 3) else 0.62)
            if y >= WY1 - 10 and (y - (WY1 - 10)) > 2 - abs((x - x0) % 6 - 2.5): continue
            f.pont(x, y, 'fuggony', t)
    for x in range(x0, x1): f.pont(x, 77, 'fem', 0.7)

# ---------- polc befőttesüvegekkel és rádióval ----------
f.doboz(146, 86, 226, 90, 'fa', 0.75)
for x in (154, 216): f.sokszog([(x, 90), (x + 4, 90), (x + 1, 97)], 'fa', 0.6)
for i, (szin, h) in enumerate((('piros', 9), ('kenyer', 11), ('zold', 8), ('piros', 10), ('kenyer', 9))):
    x = 150 + i * 8
    f.doboz(x, 85 - h, x + 6, 85, szin, 0.75, el=0.2)
    f.doboz(x, 84 - h, x + 6, 86 - h, 'papir', 0.9)
f.doboz(194, 70, 222, 85, 'radio', 0.8)
f.teglalap(197, 73, 210, 82, 'fem', 0.55)
for y in range(73, 82, 2):
    for x in range(197, 210): f.pont(x, y, 'radio', 0.5)
f.ellipszis(215, 76, 2.2, 2.2, 'papir', 0.8); f.ellipszis(215, 81, 1.5, 1.5, 'papir', 0.7)
f.vonal(200, 70, 192, 56, 'fem', 0.7)

# ---------- naptár, 1988 ----------
f.doboz(234, 34, 266, 84, 'papir', 0.88)
f.teglalap(237, 37, 263, 52, 'kek', 0.75)
f.sokszog([(237, 52), (246, 43), (252, 48), (258, 41), (263, 46), (263, 52)], 'zold', 0.7)
FONT = {'1': ['010', '110', '010', '010', '111'], '9': ['111', '101', '111', '001', '111'], '8': ['111', '101', '111', '101', '111']}
for i, ch in enumerate('1988'):
    for r, row in enumerate(FONT[ch]):
        for c, b in enumerate(row):
            if b == '1': f.pont(242 + i * 4 + c, 55 + r, 'piros', 0.75)
for y in range(63, 81, 3):
    for x in range(238, 263, 4): f.teglalap(x, y, x + 2, y + 1, 'papir', 0.55)
f.pont(250, 33, 'fem', 0.8); f.vonal(250, 31, 250, 33, 'vonal')

# ---------- függőlámpa ----------
LX = 296
f.vonal(LX, 0, LX, 30, 'vonal')
f.sokszog([(LX - 6, 30), (LX + 6, 30), (LX + 15, 44), (LX - 15, 44)], 'rez', 0.9)
for x in range(LX - 15, LX + 16): f.pont(x, 44, 'rez', 0.6)
f.korvonal({'rez'})
f.teglalap(LX - 4, 45, LX + 4, 48, 'izzo', 0.9)
f.pont(LX - 5, 45, 'izzo', 0.4); f.pont(LX + 4, 45, 'izzo', 0.4)

# ---------- mosogatópult (bal) ----------
f.doboz(10, 150, 140, 200, 'zomanc', 0.8)
for x0 in (14, 78):
    f.doboz(x0, 158, x0 + 58, 196, 'zomanc', 0.74)
    f.teglalap(x0 + 52, 172, x0 + 54, 182, 'fem', 0.8)
f.doboz(6, 144, 144, 150, 'fem', 0.85)
f.teglalap(34, 145, 90, 148, 'fem', 0.45)
# csap
f.teglalap(58, 128, 61, 145, 'fem', 0.85); f.teglalap(58, 128, 70, 131, 'fem', 0.9); f.pont(69, 132, 'fem', 0.6)
f.korvonal({'fem'})
# szárítórács tányérokkal
for i in range(7):
    f.doboz(98 + i * 5, 128, 101 + i * 5, 144, 'zomanc', 0.95, vonal=None)
f.keret(96, 136, 134, 145, 'fem', 0.7)
# lavór
f.ellipszis(24, 140, 9, 5, 'kek', 0.75, 0.3); f.korvonal({'kek'})

# ---------- tűzhely ----------
f.doboz(150, 146, 208, 200, 'zomanc', 0.85)
f.doboz(156, 162, 202, 194, 'zomanc', 0.7)
f.teglalap(160, 166, 198, 184, 'vonal')
f.teglalap(161, 167, 197, 172, 'fem', 0.45)
for i in range(4): f.ellipszis(160 + i * 12, 154, 2.4, 2.4, 'vonal'); f.pont(160 + i * 12, 153, 'fem', 0.8)
f.teglalap(150, 140, 208, 146, 'fem', 0.7); f.keret(149, 139, 209, 147, 'vonal')
# fazék, gőz nélkül (a gőz a játékban mozoghat)
f.doboz(162, 124, 186, 140, 'piros', 0.85)
for y in range(127, 138, 3):
    for x in range(165, 184, 4): f.pont(x, y, 'zomanc', 0.9)
f.doboz(160, 122, 188, 125, 'piros', 0.7); f.teglalap(172, 119, 177, 122, 'vonal')
# konyharuha a sütő fogantyúján
f.teglalap(156, 158, 202, 160, 'fem', 0.85)
f.doboz(184, 158, 194, 178, 'fuggony', 0.85, el=0.1)
for y in range(162, 176, 4):
    for x in range(184, 194): f.pont(x, y, 'piros', 0.7)

# ---------- kredenc (jobb) ----------
KX0, KX1 = 364, 474
f.doboz(KX0, 28, KX1, 120, 'kek', 0.78)
f.doboz(KX0 - 3, 24, KX1 + 3, 29, 'kek', 0.85)
for (x0, x1) in ((KX0 + 6, 416), (422, KX1 - 6)):
    f.teglalap(x0, 34, x1, 104, 'kek_s', 0.45)
    f.keret(x0 - 1, 33, x1 + 1, 105, 'vonal')
    for x in range(x0 + 7, x1 - 4, 13):                  # tányérok a tálalóléc mögött, szemből
        f.ellipszis(x, 52, 5.5, 5.5, 'zomanc', 0.9, 0.2); f.ellipszis(x, 52, 3.2, 3.2, 'zomanc', 0.75)
        f.pont(x - 3, 49, 'zomanc', 1.1)
    f.teglalap(x0, 58, x1, 60, 'kek', 0.8)
    f.teglalap(x0, 66, x1, 68, 'kek', 0.7)
    for x in range(x0 + 3, x1 - 3, 7):                   # poharak
        f.doboz(x, 82, x + 5, 98, 'zomanc', 0.6, vonal=None)
    f.teglalap(x0, 99, x1, 101, 'kek', 0.7)
    for x in range(x0 + 2, x1 - 2, 9): f.pont(x, 40 + (x % 5), 'zomanc', 1.0)   # üvegcsillanás
f.korvonal({'zomanc'}, 'vonal') if False else None
f.doboz(KX0 - 3, 118, KX1 + 3, 126, 'kek', 0.9)
f.doboz(KX0, 126, KX1, 202, 'kek', 0.75)
for (x0, x1) in ((KX0 + 5, 417), (421, KX1 - 5)):
    f.doboz(x0, 132, x1, 196, 'kek', 0.7)
    f.teglalap(x1 - 6 if x0 < 418 else x0 + 4, 154, (x1 - 4) if x0 < 418 else x0 + 6, 166, 'fem', 0.85)
# kenyértartó és bögre a kredenc pultján
f.doboz(372, 106, 396, 118, 'fa_vil', 0.8)
f.doboz(450, 108, 462, 118, 'zomanc', 0.9); f.teglalap(462, 111, 465, 115, 'zomanc', 0.8)

# ---------- asztal, székek ----------
TX0, TX1, TY = 236, 352, 184
def szek(x, balra):
    hx_ = x + (14 if balra else 0)
    f.doboz(hx_, 150, hx_ + 4, 236, 'fa', 0.8)            # háttámla oszlopa, végig a lábig
    for y in (156, 168): f.doboz(hx_ - (10 if balra else 0), y, hx_ + (4 if balra else 14), y + 4, 'fa', 0.8)
    f.doboz(x, 204, x + 18, 209, 'fa_vil', 0.85)
    f.doboz(x + (0 if balra else 14), 209, x + (4 if balra else 18), 236, 'fa', 0.7)
szek(212, False)
szek(358, True)
# asztal
f.doboz(TX0 + 6, TY + 12, TX0 + 11, 238, 'fa', 0.7)
f.doboz(TX1 - 11, TY + 12, TX1 - 6, 238, 'fa', 0.7)
f.doboz(TX0 + 20, TY + 12, TX0 + 24, 228, 'fa', 0.45)
f.doboz(TX1 - 24, TY + 12, TX1 - 20, 228, 'fa', 0.45)
# kockás terítő, lelóg
for y in range(TY, TY + 16):
    for x in range(TX0, TX1):
        a = ((x - TX0) // 6 + (y - TY) // 4) % 2
        b = ((x - TX0) // 6) % 2 and ((y - TY) // 4) % 2
        f.pont(x, y, 'kek' if (a and not b) else ('kek_s' if b else 'zomanc'), 0.85 if y < TY + 3 else 0.72)
for x in range(TX0, TX1):
    f.pont(x, TY + 16, 'zomanc' if ((x - TX0) // 3) % 2 else 'kek', 0.6)
f.keret(TX0 - 1, TY - 1, TX1 + 1, TY + 18, 'vonal')
# az asztalon: uborkasaláta tálban, kenyér, piros bögre
f.sokszog([(268, TY - 8), (300, TY - 8), (295, TY), (273, TY)], 'zomanc', 0.95)
for x in range(270, 299):
    for y in range(TY - 11, TY - 7):
        if (x * 3 + y * 5) % 7 < 4 and abs(x - 284) < 15 - (TY - 7 - y) * 2: f.pont(x, y, 'zold', 0.75 + 0.25 * ((x + y) % 3 == 0))
f.keret(267, TY - 9, 301, TY + 1, 'vonal') if False else None
f.korvonal({'zomanc'}, 'vonal') if False else None
f.ellipszis(322, TY - 3, 11, 4, 'kenyer', 0.9, 0.4)
for x in range(316, 330, 4): f.vonal(x, TY - 5, x + 2, TY - 3, 'kenyer', 0.5)
f.doboz(252, TY - 9, 259, TY, 'piros', 0.9); f.teglalap(259, TY - 7, 262, TY - 3, 'piros', 0.7)

# ---------- árnyékok a padlón ----------
for y in range(236, 246):
    for x in range(TX0 - 8, TX1 + 8):
        k = 1 - abs(x - (TX0 + TX1) / 2) / ((TX1 - TX0) / 2 + 8)
        if f.mat[y][x] and f.mat[y][x].startswith('padlo'): f.ton[y][x] *= 1 - 0.35 * k * (1 - (y - 236) / 10)
for y in range(200, 206):
    for x in list(range(10, 141)) + list(range(150, 209)) + list(range(KX0, KX1)):
        if f.mat[y][x] and f.mat[y][x].startswith('padlo'): f.ton[y][x] *= 0.6

# ---------- fények ----------
f.amb = 0.52
f.feny(LX, 46, 250, 210, 0.75, kup=(16, 0.62, 0.55, 210))
f.feny(80, 72, 70, 60, 0.12)          # az ablak hideg derengése (a rámpa teszi hűvössé)

if __name__ == '__main__':
    import sys
    if '--felulir' not in sys.argv:
        sys.exit('A konyha most a Pixelwrightban készül; ez a régi festő. Csak --felulir kapcsolóval írja felül.')
    f.kep().save('art/fejezet1/otthon_konyha.png')
    print('kész')
