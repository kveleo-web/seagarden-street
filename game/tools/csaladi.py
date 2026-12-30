"""Terrence anyukájának családi fotói (scripts/csaladi.gd) -> art/fejezet3/csaladi.png. Futtatás a game mappából.
3 fotó egymás alatt, soronként öt állapot: az első a valódi kép, ezt látja Terrence is: Bluem átlagos arcú, ránctalan, Terrence-szel egykorúnak látszik, az anyukánál fiatalabbnak
(Virág, 2026-12-28). Az arcok a poszterfiú szabályai szerint (Virág, 2026-12-30): kis, tömör foltok, egy alap, egy árnyékforma, a szem a fej felénél, pár képpontnyi vonások. A többiben Bluem figyelme az orrát, a szemöldökét, az árnyékokat nagyítja föl; ott sem öregszik meg."""
import math, random
from PIL import Image, ImageDraw
W, H = 264, 172
def h(c): return tuple(int(c[i:i + 2], 16) for i in (0, 2, 4))
def sima(p, zart=True, n=7):      # sima görbe a pontokon át
    o = []; m = len(p)
    for i in range(m if zart else m - 1):
        a, b, c, d = [p[(i + k) % m] if zart else p[max(0, min(m - 1, i + k))] for k in (-1, 0, 1, 2)]
        for j in range(n):
            t = j / n; o.append(tuple(.5 * (2 * b[k] + (c[k] - a[k]) * t + (2 * a[k] - 5 * b[k] + 4 * c[k] - d[k]) * t * t + (3 * b[k] - a[k] - 3 * c[k] + d[k]) * t ** 3) for k in (0, 1)))
    return o + ([] if zart else [p[-1]])
class Kep:
    def __init__(s, c): s.im = Image.new('RGB', (W, H), h(c)); s.d = ImageDraw.Draw(s.im)
    def f(s, p, c): s.d.polygon([(round(x), round(y)) for x, y in sima(p)], h(c))
    def e(s, p, c): s.d.polygon([(round(x), round(y)) for x, y in p], h(c))
    def v(s, p, c, w=1): s.d.line([(round(x), round(y)) for x, y in sima(p, False)], h(c), w)
    def r(s, x, y, w, g, c): s.d.rectangle((round(x), round(y), round(x + w) - 1, round(y + g) - 1), h(c))
# --- fejek képpontról képpontra, a poszterfiú rácsán (Virág, 2026-12-30: „ezek még mindig durva fejek a poszterfiúhoz képest”): 64 széles rács, a közepe a 32. oszlop, az áll az 50. sor, a szem a 30–31.
# Az arc az arccsonttól az állig szűkül; egy alap, egy árnyékforma a jobb szélén, amely a nyakba fut; a szem öt képpont, fehérje nincs; az orr ék alakú árnyék. fd: merre fordul (-1, 0, 1).
def sor(k, x, y, y0, c, sorok, tukor=False):      # soronként „bal-jobb”, több darab vesszővel; „.” üres; „*n” ugyanaz n soron át
    for t in sorok.split():
        t, _, n = t.partition('*')
        for _ in range(int(n or 1)):
            if t != '.':
                for d in t.split(','):
                    a, _, b = d.partition('-'); a, b = int(a), int(b or a)
                    if tukor: a, b = 64 - b, 64 - a
                    k.d.line([(x - 32 + a, y - 50 + y0), (x - 32 + b, y - 50 + y0)], h(c))
            y0 += 1
ALAK = {      # félszélesség az álltól fölfelé
    'bluem': [4, 6, 7, 8, 9, 9, 10, 10, 11, 11, 12, 12, 13, 13, 14, 14] + [15] * 9 + [14, 14, 13, 12, 11, 9],
    'anyuka': [5, 7, 9, 10, 11, 11, 12, 12, 13, 13, 13, 14, 14, 14, 15, 15] + [15] * 9 + [14, 14, 13, 12, 11, 9],
    'terr': [5, 8, 9, 10, 10, 11, 11, 12, 12, 13, 13, 14, 14, 15, 15, 16] + [16] * 9 + [16, 16, 15, 15, 15, 15, 14, 14, 13, 12],
    'gyerek': [4, 6, 8, 9, 10, 11, 11, 12, 12, 13, 13, 13, 14] + [14] * 9 + [13, 13, 12, 11, 9]}
def arcuj(k, x, y, ki, fd, st=0, fent=False):
    a, b, n = (('dca47c', 'be825e', 'a06a4c') if ki == 'terr' else ('e6b08c', 'c98a68', 'aa6c50')); v = {'terr': '3c2820', 'gyerek': '4e3626'}.get(ki, '5a3428')
    w = 9 if ki == 'terr' else (6 if ki == 'gyerek' else 7); sor(k, x, y, 44, n, f'{32 - w}-{32 + w}*13')      # nyak
    for i, f in enumerate(ALAK[ki]):
        c = 50 - i; sor(k, x, y, c, a, f'{32 - f}-{32 + f}')
        e = [2, 4, 6, 7, 7, 7, 7, 8, 8, 8, 8, 8, 8, 9, 9, 9, 10, 10, 9, 9, 9, 9, 9, 10, 10, 9, 9, 8, 8, 7, 6][min(i, 30)] - (st + 1) // 2 + (1 if fd > 0 else 0)
        if e <= f: sor(k, x, y, c, b, f'{32 + e}-{32 + f}')
    o = fd * 2; g = 3 if ki == 'gyerek' else 0; F = lambda y0, c, t: sor(k, x + o, y, y0 + g, c, t)
    le = 1 if st > 2 else 0
    if fent and st > 2: F(19, 'f0c6a2', '27-37 25-38 25-37 27-35')
    # szemöldök és szem
    vast = '*2' if ki in ('terr', 'bluem') or st else ''
    F(27 + le, SZEMOLD[ki], '21-27' + vast + ' '); F(27 + le, SZEMOLD[ki], '36-42' + vast)
    if ki == 'anyuka': F(27, SZEMOLD[ki], '22-27,36-41')
    if st > 1: F(29 + le, SZEMOLD[ki], '27,36')
    if st > 2: F(26, b, '31,33 31')
    F(30 + le, v, '22-26,37-41 22,26,37,41'); F(31 + le, {'bluem': '4c6a48', 'terr': '4a3222', 'anyuka': '5478a0', 'gyerek': '4a3a2a'}[ki], '23-25,38-40')
    if ki in ('anyuka', 'bluem'): F(29 + le, b, '22-26'); F(29 + le, n, '37-41')
    if ki == 'anyuka': F(33, b, '22-25,38-41')
    if st > 1: F(33 + le, b, '22-26'); F(33 + le, n, '37-41')
    if st > 2: F(34 + le, n, '23-25,38-40')
    # orr: ék az orrnyeregtől, alul a sötétje; ha Bluem nézi, hosszabb és szélesebb
    j = 1 if fd >= 0 else -1; T = lambda y0, c, t: sor(k, x + o, y, y0 + g, c, t, j < 0)
    hossz = [0, 0, 1, 2, 3][st]; sz = [0, 1, 1, 2, 3][st]
    if ki == 'gyerek': T(33, b, '33 33 33-34'); T(36, n, '31-34')
    else:
        T(31, b, f'32 32 32-33 32-33 32-34*{2 + hossz} 31-{35 + sz // 2} {30 - sz // 2}-{35 + (sz + 1) // 2}'); T(39 + hossz, n, f'{30 - sz // 2}-{34 + (sz + 1) // 2}')
        if st > 2: T(38 + hossz, n, f'{35 + sz // 2}-{35 + (sz + 1) // 2}'); T(30, 'f0c6a2', f'30-31*{7 + hossz}')
    if st > 2: F(38, b, '24 23 23 22'); F(38, n, '41 42 42 43')
    # száj
    m = [0, 0, 1, 2, 3][st]
    if ki == 'terr': return
    aj = 'a4544c' if ki != 'gyerek' else '94503e'
    if st < 3: F(43 + m - (1 if ki == 'gyerek' else 0), aj, ('27,37 28-36' if st < 2 else '. 28-36')); F(45 + m - (1 if ki == 'gyerek' else 0), 'cc7a68' if ki != 'gyerek' else b, '30-34')
    else: F(43 + m, '8a443e', '28-36 26-27,37-38')
    if ki == 'anyuka': F(39, b, '25 24 24'); F(39, n, '39 40 40')
    if st < 4 and ki != 'gyerek': F(48, b, '30-34')
SZEMOLD = {'bluem': '8c3a20', 'terr': '33241a', 'anyuka': 'a07838', 'gyerek': '5a3c28'}
def ember(k, x, y, ki, ruha, fd=0, st=0, fru=1, m=1.0, fent=False):
    x, y = round(x), round(y); K = lambda y0, c, t: sor(k, x, y, y0, c, t); P = lambda q: [(x + a * m, y + 4 + b * m) for a, b in q]
    # hátul lévő haj
    if ki == 'bluem':
        K(9, REZ[0], '27-37 23-41 21-43 19-45 18-46 17-47 16-48*2 15-49*4 14-50*8 14-51*6 13-51*7 13-52*8 12-52*9 11-53*8')
    if ki == 'terr':
        K(14, RASZ[0], '14-50*2 13-51*3 12-52*4 11-53*8 10-54*16 10-54*10 10-21,43-54*6')
        for a, v, c in ((9, 80, 1), (13, 92, 0), (17, 86, 1), (44, 88, 1), (48, 94, 0), (52, 78, 1)):
            for yy in range(40, v):
                d = 1 if yy > 58 else 0; u = a + (-d if a < 32 else d); veg = v - yy <= 2; K(yy, RASZ[c], f'{u + veg}-{u + 3 - veg}')
                if (yy + a) % 8 == 0 and not veg: K(yy, RASZ[0] if c else '241a14', f'{u}-{u + 2}')
                elif c and a < 32 and (yy + a) % 8 in (3, 4): K(yy, RASZ[2], f'{u + 1}')
    if ki == 'anyuka': K(9, SZO[0], '28-40 24-43 21-45 19-47 18-48 17-49*2 16-50*3 15-50*4 16-51*4 15-51*5 14-50*4 13-51*4 14-52*4 15-52*2 16-51 17-49')
    # ruha: egy fő szín, a jobb oldalán egy árnyék, bal vállán keskeny fény
    k.f(P([(-9, 6), (-22, 10), (-33, 17), (-39, 36), (-43, 90), (43, 90), (39, 36), (33, 17), (22, 10), (9, 6)]), ruha[1]); K(56, ruha[1], "21-43*12")
    k.f(P([(14, 8), (22, 10), (33, 17), (40, 36), (45, 90), (22, 90), (26, 44), (20, 20)]), ruha[0]); k.f(P([(-22, 11), (-32, 17), (-37, 32), (-31, 24), (-20, 14)]), ruha[2])
    arcuj(k, x, y, ki, fd, st, fent)
    # nyakkivágás: a gallér a nyak elé fekszik
    w = 9 if ki == 'terr' else (6 if ki == 'gyerek' else 7); ny, nyv = ('a06a4c', 'be825e') if ki == 'terr' else ('aa6c50', 'c98a68'); g = ruha[2] if ki != 'terr' else '3c3a48'
    ly = 4 if ki in ('terr', 'gyerek') else w      # a póló kerek, a nőké V
    for i in range(ly):
        q = i if ly == w else [0, 1, 2, 4][i]; K(56 + i, ny, f'{32 - w + q}-{32 + w - q}'); K(56 + i, nyv, f'{32 - w + q}-{33 - w + q + i // 2}')
        K(56 + i, g, f'{30 - w + q}-{31 - w + q}'); K(56 + i, ruha[0], f'{33 + w - q}-{34 + w - q}')
    e = 0 if ly == w else 4; K(56 + ly, ruha[0] if e else g, f'{32 - (w - 5 if e else 1)}-{32 + (w - 5 if e else 1)}'); K(55, g, f'{31 - w}'); K(55, ruha[0], f'{33 + w}')
    if ki == 'bluem':
        a, b, c = REZ[1], REZ[0], REZ[2]
        # két, középről szétnyíló haj; az arc szélére fekszik, a vállon elöl ér le
        K(9, a, '28-34 24-34 22-33 20-32 19-31 18-30 17-28 17-26 16-24 16-23 16-22 15-21 15-20 15-19 15-19 15-18*3 14-18*3 14-17*8 13-17*4 13-18*4 13-19*4 12-20*4 12-21*7 13-21*5 13-20*4 14-20*3 15-19*2 16-18')
        K(9, b, '35-37 35-41 34-43 34-45 35-46 36-47 37-48 39-48 41-49 42-49 43-49 44-49 44-50 45-50*2 46-50*4 47-51*9 47-51*4 46-51*5 45-52*6 44-52*6 44-52*6 45-52*4 46-51*3 47-50*2 48-49')
        K(11, c, '29-31 27-28 25-26 23-24 22 21 20 19 18*2 17*3 16*5'); K(12, c, '24-26 22-23 20-21 19 18'); K(48, c, '15*6 16*9 17*5'); K(52, c, '18*7'); K(12, a, '39-40 41-42 43 44 45 46*2 47*3 48*5'); K(50, a, '48*8 47*8 48*4')
        if fru == 1: K(13, a, '. . 27-34 25-33 23-31 22-29 21-25,27-28 20-23,27 20-22'); K(13, b, '. . 35-39 34-41 33-42 34-37,39-43 35-36,40-44 41-44 43-45'); K(14, c, '29-31 27-28 25-26 24 23 22')
        if fru == 2: K(13, a, '. 28-32 26-30 24-28 22-26 21-25 20-24 19-22 19-21 19-20'); K(13, b, '. 35-38 36-40 38-42 40-43 41-44 42-45 43-45 44-45 44-45'); K(15, a, '34 34-35 35 35')
        if fru == 3: K(13, a, '. 26-34 24-34 22-33 21-26,28-33 20-25,29-32 20-24,29-31 19-23,30 19-22 19-21'); K(13, b, '. 35-40 35-41 35-42 35-38,40-43 36-37,40-44 36,41-44 41-45 42-45 43-45'); K(15, c, '30-32 29-30 23-24,29 22,30 21')
    if ki == 'terr':
        a, b, c = RASZ[1], RASZ[0], RASZ[2]
        # a homlokból hátrasimított, vastag tincsek; két oldalt elöl is lóg egy-egy
        K(6, a, '27-37 23-41 20-44 18-46 17-47 16-48 15-49*2 14-50*2 14-24,40-50 14-21,43-50 13-20,44-51 13-19,45-51 13-18,46-51*2 13-17,47-51*4')
        K(6, b, '35-37 37-41 39-44 41-46 42-47 43-48 44-49*2 45-50*2 44-50 45-50 46-51 46-51 47-51*2 48-51*4')
        K(8, b, '30 29 28 27 26 25 24'); K(8, b, '23 22 21 20 19 18 17 17'); K(7, b, '34 34 35 35 36 36 37 38'); K(8, c, '27-28 26 25 24 23 22'); K(9, c, '21 20 19 18 17 16'); K(8, a, '40 42 43 44 45 46 47')
        K(27, a, '12-16*12 12-15*4'); K(27, b, '48-52*12 49-52*4'); K(24, b, '12*3 . 12-14 . . . . 13-16 . . . . 12-14'); K(26, '241a14', '49-51 . . . . 50-52 . . . . 49-51'); K(28, c, '14*3 . . 13*3 . . 14*2')
        # szakáll: az állkapcson fut, a bajusz az orr alatt; a szája látszik
        o = fd * 2; sor(k, x, y, 35, a, '16-17,47-48 16-18,46-48 17-19,45-47 17-20,44-47 18-21,43-46'); sor(k, x + o, y, 40, a, '20-24,28-36,40-44 20-44*2 20-44 20-44 20-44*2 21-43*2 22-42*2 23-41 24-40 25-39 26-37 28-36 30-34')
        sor(k, x, y, 40, b, '43-46 43-45 42-45 41-44 41-43*2 40-43*2 39-42*2 38-41 37-40 36-39 34-37 33-36 32-34'); sor(k, x + o, y, 43, 'a85e50', '28-36 30-34'); sor(k, x + o, y, 41, b, '32 27-28,36-37'); sor(k, x, y, 41, c, '21 21 22 22 23 23 24 25 26'); sor(k, x, y, 45, c, '. 27 28 28 29')
    if ki == 'anyuka':
        a, b, c = SZO[1], SZO[0], SZO[2]
        # rövid, laza hullám, oldalt elválasztva
        K(9, a, '29-38 25-39 22-39 20-38 19-36 18-34 17-31 17-29 16-27 16-25 15-23 15-21 16-20 16-19 16-20 15-20 15-19*3 14-18*3 13-18*3 13-19*2 14-20*3 15-20 16-19')
        K(9, b, '39-40 40-43 40-45 39-47 38-48 38-49 39-49 40-50 41-50 42-50 43-50 44-51 45-51*2 46-51*2 46-50*2 46-51*4 47-51*3 46-51*3 46-52*3 45-52*2 45-51 46-50')
        K(10, c, '29-33 26-29 24-26 22-24 21-22 20 19 18 18 17'); K(12, c, '33-36 30-33 27-30 25-27 23-25 22-23 21'); K(26, c, '17 17 16 16'); K(33, c, '17 16 16 15 15 14 14 14'); K(12, a, '42-43 44 45-46 46 47 48*3'); K(26, a, '49*3 48 48'); K(13, b, '. 35-37 32-34 30-31 28-29 26-27 24-25 22-23')
        K(41, 'f0d08a', '21*2')      # fülbevaló
    if ki == 'gyerek':
        a, b, c = BAR[1], BAR[0], BAR[2]
        K(29, 'e6b08c', '17-18*2 17-18*3'); K(29, 'aa6c50', '46-47*5'); K(31, 'c98a68', '18*2')
        K(12, a, '29-37 25-41 22-43 20-44 19-45 18-46*2 17-47*2 17-30,33-47 17-27,35-38,41-47 17-24,42-47 17-22,44-47 17-20,45-47 17-19,45-47*2 17-18,46-47*2')
        K(12, b, '35-37 37-41 39-43 40-44 41-45 41-46 42-46 42-47*2 43-47 42-47*2 44-47 45-47*3 46-47*2'); K(14, c, '27-31 25-27 23-24 22 21 20'); K(16, c, '32-35 30-31 29')
FEK = ('1c1b24', '2a2934', '43414f'); RASZ = ('33251c', '4c382a', '6e543e'); REZ = ('7c2c1c', 'a8431f', 'd06c34'); SZO = ('a8783c', 'd8ac5c', 'f4d68c'); BAR = ('4a3022', '6e4a32', '94694a')
ZOLD = ('46513a', '65704e', '8a946a'); BORD = ('6a2434', '923848', 'b85a62'); KEKR = ('2f5a7a', '4a7c9c', '78a6ba'); SAR = ('b07a34', 'd8a04c', 'f0c67c')
def kep(n, st):
    r = random.Random(n + 3)
    if n == 0:      # karácsony
        k = Kep('8a6248'); [k.r(x, 0, 9, H, '966c50') for x in range(0, W, 18)]; k.r(0, 118, W, 54, '6a4634')
        k.e([(212, 4), (170, 128), (254, 128)], '2c4a38'); [k.f([(212 + o * (8 + j * 9), 24 + j * 25), (212 + o * (16 + j * 9), 38 + j * 25), (212, 42 + j * 25), (212, 14 + j * 25)], '3e6448' if o < 0 else '2c4a38') for j in range(4) for o in (-1, 1)]
        for i in range(17): j = r.random(); x = 212 + r.uniform(-1, 1) * (6 + j * 32); k.r(x, 18 + j * 100, 4, 4, r.choice(['d8a04c', 'b83c46', 'd8ccbe'])); k.r(x, 18 + j * 100, 2, 1, 'fbeecb')
        k.r(26, 22, 40, 50, '5a3a28'); k.r(29, 25, 34, 44, '7c98a0'); k.f([(29, 60), (40, 48), (52, 56), (62, 50), (62, 68), (29, 68)], '56705a'); [k.r(*q, '5a3a28') for q in ((26, 22, 40, 3), (26, 69, 40, 3), (26, 22, 3, 50), (63, 22, 3, 50))]
        ember(k, 88, 74, 'terr', FEK, 1, m=1.05); ember(k, 188, 92, 'bluem', ZOLD, -1, st, 2); ember(k, 138, 104, 'anyuka', BORD, 0); ember(k, 40, 124, 'gyerek', SAR, 1, m=.8)
        k.f([(0, 158), (70, 152), (180, 154), (264, 150), (270, 180), (-6, 180)], 'e8dcc8'); k.v([(0, 158), (70, 152), (180, 154), (264, 150)], 'fbf4e4', 2)
    elif n == 1:      # kert, nyár
        k = Kep('9cc4cc'); k.f([(-10, 96), (20, 40), (60, 24), (110, 44), (160, 30), (220, 18), (275, 50), (275, 130), (-10, 130)], '56784a'); k.f([(-10, 100), (30, 66), (90, 58), (150, 76), (220, 60), (275, 84), (275, 140), (-10, 140)], '6e925a'); k.r(0, 116, W, 56, '8aa85e')
        for _ in range(60): x, y = r.randrange(W), r.randrange(30, 110); k.r(x, y, r.randrange(4, 9), 3, r.choice(['7ea266', '4a6a42', '64865a']))
        for x in range(0, W, 15): k.r(x, 88, 11, 40, 'e4dcc8'); k.r(x + 8, 88, 3, 40, 'bcb4a0')
        k.r(0, 97, W, 4, 'cfc6b0')
        ember(k, 74, 92, 'bluem', KEKR, 1, st, 1); ember(k, 192, 78, 'terr', FEK, -1, m=1.1); ember(k, 134, 108, 'anyuka', SAR, 1)
        k.f([(-8, 156), (60, 151), (150, 153), (272, 150), (272, 182), (-8, 182)], 'e8dcc8'); k.v([(-8, 156), (60, 151), (150, 153), (272, 150)], 'fbf4e4', 2)
        for x in range(4, W, 22): k.r(x, 154, 7, 18, 'c8606a')
        k.f([(106, 162), (112, 154), (134, 151), (158, 154), (164, 162), (134, 168)], 'fbf4e4'); k.f([(114, 158), (118, 148), (134, 144), (152, 148), (156, 158), (134, 162)], 'b8743c'); k.v([(118, 150), (134, 146), (151, 150)], 'e0a45c', 2)
    else:      # kanapé, születésnap
        k = Kep('b49a78'); [k.r(x, y, 3, 3, 'a88c6a') for x in range(6, W, 20) for y in range(8 + x // 20 % 2 * 9, 96, 18)]
        k.f([(-10, 98), (30, 88), (132, 86), (234, 88), (275, 98), (275, 180), (-10, 180)], '7a4a52'); k.v([(-8, 99), (30, 89), (132, 87), (234, 89), (272, 99)], '9c666a', 2)
        k.r(96, 14, 72, 38, '5a3e2c'); k.r(99, 17, 66, 32, 'c8b48c'); k.f([(99, 48), (118, 30), (136, 40), (152, 26), (164, 48)], '8a9a78'); [k.r(*q, '5a3e2c') for q in ((96, 14, 72, 3), (96, 49, 72, 3), (96, 14, 3, 38), (165, 14, 3, 38))]
        ember(k, 54, 96, 'anyuka', KEKR, 1); ember(k, 134, 98, 'bluem', BORD, 0, st, 3, fent=True); ember(k, 212, 84, 'terr', FEK, -1, m=1.1)
        k.f([(86, 160), (90, 146), (134, 141), (178, 146), (182, 160), (134, 168)], 'ece2d0'); k.f([(94, 158), (96, 140), (134, 135), (172, 140), (174, 158), (134, 163)], '8a5238'); k.f([(96, 140), (134, 134), (172, 140), (134, 146)], 'f0e0c8')
        # viaszszámok a tortán: 4 és 0
        for sz, e in (('7c1c2c', 1), ('d83c4c', 0)):
            k.e([(119 + e, 137 + e), (119 + e, 133 + e), (111 + e, 133 + e), (111 + e, 130 + e), (119 + e, 117 + e), (123 + e, 117 + e), (123 + e, 130 + e), (126 + e, 130 + e), (126 + e, 133 + e), (123 + e, 133 + e), (123 + e, 137 + e)], sz)
            k.f([(139 + e, 117 + e), (145 + e, 119 + e), (147 + e, 127 + e), (145 + e, 135 + e), (139 + e, 137 + e), (133 + e, 135 + e), (131 + e, 127 + e), (133 + e, 119 + e)], sz)
        k.e([(119, 122), (119, 130), (114, 130)], BORD[1]); k.f([(139, 121), (142, 123), (143, 127), (142, 131), (139, 133), (136, 131), (135, 127), (136, 123)], BORD[1])
        k.v([(120, 118), (112, 131)], 'f49aa0'); k.v([(137, 118), (133, 121), (132, 127)], 'f49aa0')
        for x, y in ((121, 116), (139, 116)): k.r(x, y - 2, 1, 2, '3a2c2c'); k.f([(x - 1, y - 3), (x - 2, y - 5), (x, y - 10), (x + 2, y - 5), (x + 1, y - 3)], 'fbb84a'); k.r(x, y - 6, 1, 3, 'fff4d0')
    return k.im
ALLAPOT = (0, .22, .45, .68, .9); FEJ = ((188, 66), (74, 66), (134, 71))      # Bluem feje a három képen
BAY = ((0, 8, 2, 10), (12, 4, 14, 6), (3, 11, 1, 9), (15, 7, 13, 5))
ki = Image.new('RGB', (W * 5, H * 3))
for n in range(3):
    for i, t in enumerate(ALLAPOT):
        a = kep(n, i); p = a.load(); fx, fy = FEJ[n]
        if i:      # beszűkül a figyelme: a feje körül sorra elhalványul a többi
            for y in range(H):
                for x in range(W):
                    r = (math.hypot(x - fx, (y - fy) / 1.25) - 78 + i * 10) / 46 + (BAY[y // 2 % 4][x // 2 % 4] / 16 - .5) * .5
                    sz = min(i, int(max(0, r) * 2 + .5))
                    if sz: f = 1 - .13 * sz; p[x, y] = (int(p[x, y][0] * f), int(p[x, y][1] * f), int(p[x, y][2] * (f + .03 * sz)))
        ki.paste(a, (i * W, n * H))
ki = ki.quantize(256, method=2, dither=0).convert('RGB'); ki.save('art/fejezet3/csaladi.png')
# aki nézi, annak a tükörképe az üvegen: Bluem, Terrence
W, H = 264, 172; tu = Image.new('RGBA', (W * 2, H))
for i in (0, 1):
    k = Kep('ff00ff'); ember(k, 60, 50, 'bluem' if i == 0 else 'terr', ZOLD if i == 0 else FEK, 0); kis = k.im.crop((16, 0, 104, 86)).resize((264, 258), 0); px = kis.load(); arc = {h(c) for c in ('e6b08c', 'c98a68', 'aa6c50', 'dca47c', 'be825e', 'a06a4c', '5a3428', '3c2820', '4c6a48', '4a3222', '8c3a20', 'a4544c', 'cc7a68', 'a85e50')}
    for x in range(264):
        for y in range(172):
            q = px[x, y]
            if q != (255, 0, 255): tu.putpixel((i * W + x, y), (255, 255, 255, 150 if q in arc else 255))
tu.save('art/fejezet3/csaladi_tukor.png')
