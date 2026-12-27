"""A határ (címkép és 1988) nyugatnak: nagy, kivilágított tábla, útra festett nyíl, a tető túloldalán meleg horizont fenyőkkel (Virág, 2026-12-28).
A keleti oldalon, a tájban és az alkotótábor ablakában lombos fák állnak, hogy ne mindenhol alpesi fenyves legyen (Virág, 2026-12-28).
Az eredetiből dolgozik (tools/forras/keptar), többször is futtatható: python3 tools/nyugat.py"""
import random, math
from PIL import Image, ImageDraw
F = 'tools/forras/keptar/'
C = lambda h: tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))
def korona(r, x, y, sz, m, lap=.62):      # szabálytalan lombkorona pontjai: egymásba nőtt gombócok, csipkés szél
    s = set(); n = max(5, int(sz * .7))
    k = [(x + r.uniform(-.42, .42) * sz, y - m * r.uniform(.12, .88), sz * r.uniform(.2, .34)) for _ in range(n)] + [(x, y - m * .45, sz * .36)]
    for cx, cy, q in k:
        for b in range(int(cy - q * lap * 1.4) - 1, int(cy + q * lap * 1.4) + 2):
            w = math.sqrt(max(0, 1 - ((b - cy) / (q * lap * 1.4)) ** 2)) * q + r.choice((-1, 0, 0, 1))
            for a in range(round(cx - w), round(cx + w) + 1): s.add((a, b))
    return s
def nyar(r, x, y, sz, m):      # jegenye: keskeny, lángforma
    s = set()
    for b in range(m):
        u = b / m; w = sz * .5 * math.sin(math.pi * min(1, u * .84 + .015)) ** .62 * (1 if u > .1 else .8) + r.choice((-.6, 0, 0, .7))
        for a in range(round(x - w), round(x + w) + 1): s.add((a, y - m + b))
    return s
def kopasz(r, d, x, y, m, c, dol=0.0, v=2):      # kopasz akác: ág az ágból
    def ag(x, y, sz, h, v):
        if h < 2.2: return
        a, b = x + math.cos(sz) * h, y - math.sin(sz) * h; d.line([(round(x), round(y)), (round(a), round(b))], c, v)
        for k in (-1, 1): ag(a, b, sz + k * r.uniform(.28, .62), h * r.uniform(.6, .76), 1)
    ag(x, y, math.pi / 2 + dol, m * .38, v)

# --- a táj a kocsiablakból és a határ keleti fele ---
def lombos(im, dob, sav, sotet, halvany, r, talp, hazak):
    p = im.load(); x0, x1 = dob; w = [q for y in range(sav[0], sav[1]) for q in [(x, y) for x in range(x0, x1) if p[x, y] in (C('e08a2a'), C('a85a1e'))]] if hazak else []
    ab = [(q, p[q]) for q in w]; fa = {C('131624'), C('1e2234')} if hazak else {C('131624')}
    for x in range(x0, x1):
        for y in range(sav[0], sav[1]):
            if p[x, y] in fa or (x, y) in w:
                q = y
                while q > sav[0] - 30 and (p[x, q] in fa or (x, q) in w): q -= 1
                p[x, y] = p[x, q] if p[x, q] not in (C('30354c'), C('4a4e62')) or not hazak else C('263248')
    return ab
def hatar():
    im = Image.open(F + 'hatar_regi.png').convert('RGB'); r = random.Random(12); p = im.load(); d = ImageDraw.Draw(im); reg = im.copy(); q = reg.load()
    fix = {(x, y) for x in range(150) for y in range(130, 204) if q[x, y] in map(C, ('4a4e62', '7c8094', '33382a', '1f3a5a', 'fffbe6', '7d8fa6', '0a0c15'))}
    fix |= {(x, y) for x in range(150) for y in range(170, 204) if q[x, y] == C('30354c') and any(q[x, y + k] == C('30354c') for k in (-1, 1) if y + k < 204)}      # kerítésoszlopok
    fix |= {(x, y) for x in (61, 62, 63, 64) for y in range(94, 204)}
    for x in range(150):
        for y in range(142, 204):
            if (x, y) in fix: continue
            p[x, y] = C('263248') if y < 186 or (x + y) % 2 and y < 192 else C('1e2234')
    def tesz(s, c, szor=None):
        for a, b in s:
            if 0 <= a < 150 and b < 204 and (a, b) not in fix: p[a, b] = C(szor) if szor and (a % 4 == 0 and b % 4 == 0 or a % 4 == 2 and b % 4 == 2) and b > 176 else C(c)
    for x, sz, m in ((6, 34, 17), (34, 40, 15), (66, 30, 19), (98, 42, 14), (132, 38, 18)): tesz(korona(r, x, 196, sz, m), '1e2234')      # a falu mögött
    for x, y in ((20, 178), (31, 181), (58, 182), (96, 179), (112, 181)):      # házak, az ablakuk ég
        for a in range(x - 4, x + 5):
            for b in range(y - 3 - max(0, 3 - abs(a - x)), y + 6): tesz({(a, b)}, '131624')
        tesz({(x + 1, y), (x + 1, y + 1), (x, y)}, 'e08a2a' if x % 2 else 'a85a1e')
    for x, sz, m in ((12, 9, 48), (22, 8, 41), (138, 9, 50), (147, 8, 42)): tesz(nyar(r, x, 203, sz, m), '131624', '1e2234')      # jegenyék
    t = Image.new('L', im.size); td = ImageDraw.Draw(t)
    kopasz(r, td, 47, 203, 42, 255, .06); kopasz(r, td, 84, 203, 34, 255, -.05); kopasz(r, td, 118, 203, 30, 255)
    tl = t.load(); tesz({(a, b) for a in range(150) for b in range(140, 204) if tl[a, b]}, '131624')
    tesz({(a, b) for x in (39, 76, 126) for a, b in korona(r, x, 206, 17, 11)}, '131624', '1e2234')
    # a kis tábla nyila jobbra mutat, amerre a kocsi megy
    d.rectangle([97, 149, 122, 154], C('1f3a5a')); d.rectangle([98, 151, 113, 152], C('fffbe6'))
    for i in range(4): d.line([(114 + i, 148 + i), (114 + i, 155 - i)], C('fffbe6'))
    # --- a túloldal: a tető jobb szélén kinyílik a táj, a felhők alatt meleg fény ---
    sav = ['263248', '30354c', '45303e', '6e4038', 'a85a1e', 'e08a2a', 'f6b85a']
    B = [[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]
    regi = {}
    for x in range(411, 480):
        for y in range(132, 169):
            if q[x, y] in map(C, ('263248', '2f5677', '34425a')): regi[x, y] = 1
    for x, y in regi:
        u = (y - 132) / 52 * (0.72 + .28 * (x - 411) / 69) * 6.4
        i = min(6, int(u)); i = min(6, i + (u - i > (B[y % 4][x % 4] + .5) / 16)); p[x, y] = C(sav[i])
    def nyug(s, c):
        for a, b in s:
            if (a, b) in regi: p[a, b] = C(c)
    for cx, cy, w in ((428, 148, 22), (451, 155, 26), (474, 144, 18), (438, 163, 17), (472, 166, 20)):      # felhőcsíkok, alul a fény éle
        for k in range(-1, 2): nyug({(a, cy + k) for a in range(cx - w // 2 + abs(k) * 3 + r.randint(0, 2), cx + w // 2 - abs(k) * 2)}, '45303e' if cy < 160 else 'a85a1e')
        nyug({(a, cy + 2) for a in range(cx - w // 3, cx + w // 4)}, 'e08a2a' if cy < 160 else 'f6b85a')
    nyug({(a, b) for a in range(411, 480) for b in range(int(164 - 3 * math.sin((a - 400) / 19)), 204)}, '45303e')
    def fenyo(x, y, m, c):
        for b in range(m):
            w = (b % 5) * .5 + b * .24; nyug({(a, y - m + b) for a in range(round(x - w), round(x + w) + 1)}, c)
    for x, m in ((436, 13), (449, 10), (474, 15)): fenyo(x, 168, m, '30283a')
    nyug({(a, b) for a in range(450, 455) for b in range(158, 168)} | {(452, b) for b in range(149, 158)} | {(a, b) for a in (451, 453) for b in range(153, 158)}, '1e2234')      # templomtorony
    nyug({(452, 160), (452, 161)}, 'f6b85a')
    for x, m in ((430, 17), (442, 11), (468, 20), (479, 14)): fenyo(x, 169, m, '131624')
    nyug({(a, b) for a in range(411, 480) for b in range(167, 169)}, '131624')
    # a fény kijön az útra: fekvő csíkok, jobbra sűrűbben
    for _ in range(46):
        x = 484 - int(abs(r.gauss(0, 44))); y = r.randint(207, 262); w = r.randint(4, 13)
        if x < 392: continue
        for a in range(x - w, x + w):
            if a < 480 and p[a, y] in map(C, ('1e2234', '131624', '30354c')) and (abs(a - x) < w - 4 or a % 2): p[a, y] = C('8a5632' if x > 440 else '5e4038')
    # útra festett nyíl
    for x0 in (92, 330):
        for k in range(5): d.line([(x0 + k // 2, 222 + k), (x0 + 24 + k // 2, 222 + k)], C('d8a83e')) if 1 <= k <= 3 else None
        for k in range(9): d.line([(x0 + 24, 220 + k), (x0 + 24 + (4 - abs(4 - k)) * 3, 220 + k)], C('d8a83e'))
    # --- a nagy tábla: a tetőről lóg, belülről világít ---
    X, Y, W, H = 169, 100, 104, 38
    for x in (X + 12, X + W - 13): d.rectangle([x, 88, x + 1, Y - 1], C('4a4e62')); d.line([(x, 88), (x, Y - 1)], C('7c8094'))
    d.rectangle([X, Y, X + W - 1, Y + H - 1], C('131624')); d.rectangle([X + 1, Y + 1, X + W - 2, Y + H - 2], C('fffbe6')); d.rectangle([X + 3, Y + 3, X + W - 4, Y + H - 4], C('2a7a8a'))
    d.rectangle([X + 3, Y + 3, X + W - 4, Y + 13], C('3a98a4'))
    for a in range(X + 3, X + W - 3):
        for b in (Y + 14, Y + 15):
            if (a + b) % 2: p[a, b] = C('3a98a4')
    BET = {'W': ['X...X', 'X...X', 'X...X', 'X.X.X', 'X.X.X', 'XX.XX', 'X...X'], 'I': ['XXX', '.X.', '.X.', '.X.', '.X.', '.X.', 'XXX'], 'E': ['XXXX', 'X...', 'X...', 'XXX.', 'X...', 'X...', 'XXXX'], 'N': ['X...X', 'XX..X', 'XX..X', 'X.X.X', 'X..XX', 'X..XX', 'X...X']}
    x = X + 9
    for c in 'WIEN':
        for j, s in enumerate(BET[c]):
            for i, k in enumerate(s):
                if k == 'X': d.rectangle([x + i * 2, Y + 12 + j * 2, x + i * 2 + 1, Y + 13 + j * 2], C('fffbe6'))
        x += len(BET[c][0]) * 2 + 3
    ny = X + 64      # nyíl
    d.rectangle([ny, Y + 16, ny + 18, Y + 21], C('f6c64e'))
    for i in range(10): d.line([(ny + 19 + i, Y + 9 + i), (ny + 19 + i, Y + 28 - i)], C('f6c64e'))
    for a in range(X - 10, X + W + 10):      # a tábla fénye a falon
        for b in range(Y + H, Y + H + 12):
            if q[a, b] in map(C, ('263248', '30354c', '34425a')) and p[a, b] == q[a, b] and (a + b) % 2 and (b - Y - H < 5 or a % 2): p[a, b] = C('2f5677')
    # vidám, virágos út Wien felé (Virág, 2026-12-28): virágok a táblán, alatta virágláda, az úton festett margaréták visznek a nyilakig
    VIR = [('fffbe6', 'd2d7cc', 'f0a030'), ('f29ab8', 'c85a86', 'fff0b8'), ('f6c64e', 'd8902e', '8a4a24'), ('e8564e', 'a83240', 'fff0b8'), ('b48ad8', '8058a8', 'fff0b8')]
    def virag(x, y, k, n=1):
        a, b, c = VIR[k]
        if n == 0: d.point([(x, y - 1), (x - 1, y), (x + 1, y), (x, y + 1)], C(a)); d.point([(x, y)], C(c)); return
        d.rectangle([x - 1, y - 3, x + 1, y + 3], C(a)); d.rectangle([x - 3, y - 1, x + 3, y + 1], C(a)); d.point([(x - 2, y - 2), (x + 2, y - 2), (x - 2, y + 2), (x + 2, y + 2)], C(a))
        d.point([(x + 1, y + 3), (x, y + 3), (x + 3, y + 1), (x + 2, y + 2), (x - 1, y + 3), (x - 3, y + 1)], C(b)); d.rectangle([x - 1, y - 1, x + 1, y + 1], C(c))
    def levél(x, y, s): d.line([(x, y), (x + 3 * s, y - 2)], C('5a9a4e')); d.line([(x, y + 1), (x + 3 * s, y - 1)], C('3e7440'))
    for a, b, s in ((X + 12, Y, 1), (X - 1, Y + 11, 1), (X + 19, Y + 1, 1), (X + W - 12, Y + H - 1, -1), (X + W - 1, Y + H - 12, -1), (X + W - 21, Y + H - 2, -1)): levél(a, b, s)
    for a, b, k, n in ((X + 3, Y + 3, 0, 1), (X + 11, Y + 1, 1, 1), (X, Y + 11, 2, 1), (X + 18, Y + 1, 3, 0), (X + 1, Y + 18, 4, 0), (X + W - 4, Y + H - 4, 0, 1), (X + W - 12, Y + H - 2, 3, 1), (X + W - 1, Y + H - 12, 1, 1), (X + W - 20, Y + H - 1, 2, 0), (X + W, Y + H - 19, 4, 0)): virag(a, b, k, n)
    for x0, sz in ((206, 26), (243, 26), (288, 36)):      # virágládák a fal tövében
        d.rectangle([x0, 196, x0 + sz, 203], C('6e4632')); d.line([(x0, 196), (x0 + sz, 196)], C('a8703e')); d.line([(x0, 203), (x0 + sz, 203)], C('3a2630'))
        for a in range(x0, x0 + sz + 1): d.line([(a, 195 - (a * 7 % 5) // 2 - 1), (a, 195)], C('3e7440' if a % 3 else '5a9a4e'))
        for j, a in enumerate(range(x0 + 3, x0 + sz, 6)): virag(a, 191 - j % 2 * 2, (j + x0) % 5, 0 if j % 3 == 1 else 1)
    vr = random.Random(5)      # festett virágok az úton: csokrokban, nyugat felé sűrűbben, két nyíl között kopottabban
    for kx, db in ((30, 2), (70, 3), (140, 5), (186, 3), (222, 6), (268, 4), (308, 6), (384, 7), (428, 6), (462, 6)):
        for j in range(db):
            a, b2 = kx + round(vr.gauss(0, 9)), 224 + vr.choice((-4, -2, 0, 1, 3, 4))
            if any(x0 - 5 <= a <= x0 + 42 for x0 in (92, 330)): continue
            if j == 0: d.line([(a - 6, b2 + 2), (a - 3, b2 + 1)], C('3e7440')); d.line([(a + 3, b2 + 3), (a + 7, b2 + 2)], C('3e7440'))
            virag(a, b2, vr.choice((0, 0, 1, 2, 4)), 1 if j % 2 == 0 else 0)
    for j in range(20):      # a szegély mentén, nyugat felé egyre több
        a = 478 - int((j / 20) ** 1.6 * 300); virag(a, 201 - j % 3 * 2, (j * 3) % 5, 0) if not (326 <= a <= 412 or 154 <= a <= 172 or 272 <= a <= 292 or 455 <= a <= 470) else None
    im.save('art/auto/hatar.png')
def taj():
    im = Image.open(F + 'taj_regi.png').convert('RGB'); p = im.load(); q = im.copy().load(); r = random.Random(5)
    fak = set()      # a fenyők pontjai a kerítés fölött és mögött
    for x in range(480):
        for y in range(96, 162):
            if q[x, y] == C('131624') and not (56 <= x <= 98 and y >= 107 and y < 137) and not (294 <= x <= 343 and y >= 118 and y < 140): fak.add((x, y))
    for x, y in sorted(fak, key=lambda s: s[1]):
        k = 0
        while (x + k, y) in fak and k < 60: k += 1
        j = 0
        while (x - j, y) in fak and j < 60: j += 1
        a = q[min(479, x + k), y]; b = q[max(0, x - j), y]
        if y < 142: p[x, y] = a if k < j and a in map(C, ('1c2436', '222b42', '30354c', '263248')) else b if b in map(C, ('1c2436', '222b42', '30354c', '263248')) else C('30354c' if y > 122 else '222b42')
    ures = {C(h) for h in ('1c2436', '222b42', '30354c', '263248', '1e2234', '131624', '5d6c88')}
    def tesz(s, c):
        for a, b in s:
            if 0 <= a < 480 and b < 161 and p[a, b] in ures: p[a, b] = C(c)
    for x, sz, m in ((8, 44, 15), (40, 36, 12), (120, 50, 13), (158, 44, 18), (206, 60, 12), (262, 52, 16), (356, 48, 13), (392, 40, 17), (440, 58, 13), (474, 40, 17)): tesz(korona(r, x, 143, sz, m), '1e2234')
    for x, sz, m in ((14, 9, 46), (24, 8, 39), (33, 9, 43), (226, 9, 48), (236, 8, 40), (366, 9, 42), (456, 9, 50), (467, 8, 43)): tesz(nyar(r, x, 144, sz, m), '131624')
    t = Image.new('L', im.size); td = ImageDraw.Draw(t); kopasz(r, td, 150, 146, 46, 255, .07); kopasz(r, td, 178, 146, 31, 255, -.08); kopasz(r, td, 258, 146, 36, 255); kopasz(r, td, 392, 146, 44, 255, -.05); kopasz(r, td, 424, 146, 28, 255)
    tl = t.load(); tesz({(a, b) for a in range(480) for b in range(90, 147) if tl[a, b]}, '131624')
    for x in (62, 112, 196, 286, 340, 410): tesz(korona(r, x, 147, 22, 9), '131624')      # bokrok
    for x, w in ((206, 11), (280, 13), (296, 9)):      # szalmabálák
        tesz({(a, b) for a in range(x - w // 2, x + w // 2 + 1) for b in range(138, 147) if ((a - x) / (w / 2 + .3)) ** 2 + ((b - 143) / 5) ** 2 <= 1}, '1c2436' if x != 280 else '131624')
    im.save('art/auto/taj.png')
def tabor():
    im = Image.open(F + 'tabor_terem_regi.png').convert('RGBA'); p = im.load(); r = random.Random(9)
    zold = {C(h) for h in ('1f4e2e', '34584a', '1f566c', '2c6638', '7a8c5a')}
    ab = {(x, y) for x in range(424, 480) for y in range(98, 176) if p[x, y][:3] in zold} | {(x, y) for x in range(427, 473) for y in range(98, 130) if p[x, y][:3] == C('5d6c88')}
    for a in ab: p[a] = C('5d6c88') + (255,)
    def tesz(s, c):
        for a in s:
            if a in ab: p[a] = C(c) + (255,)
    def fa(x, y, sz, m, c, f, a):      # lomb: gombócokból, a tetejükön fény, alul árnyék; a törzs a földig ér
        al = y - round(m * .42); tesz({(x + k, b) for k in (0, 1) for b in range(al - 6, y)}, '4a2e1e')
        for v, u, q in ((.95, 0, .3), (.72, -.26, .3), (.66, .27, .31), (.4, -.36, .3), (.44, .08, .36), (.34, .4, .27), (.2, -.12, .3)):
            cx, cy, q = x + u * sz, al - v * (m * .58) + 3, q * sz
            t = korona(r, cx, cy + q * .8, q * 1.9, q * 1.7, .8); tesz(t, a)
            tesz({(i, j) for i, j in t if (i, j + 2) in t and (i + 1, j + 1) in t}, c)
            tesz({(i, j) for i, j in t if (i - 1, j - 2) in t and (i - 1, j - 3) not in t and i < cx + q * .4}, f)
    tesz({(a, b) for a in range(424, 480) for b in range(int(122 - 5 * math.sin((a - 420) / 14)), 176)}, '1f566c')      # távoli erdős domb
    for x in (430, 440, 451, 461, 472): tesz(korona(r, x, 130, 16, 15, .8), '1f566c')
    for x, sz, m in ((426, 22, 20), (443, 20, 17), (460, 22, 21), (478, 20, 18)): tesz(korona(r, x, 146, sz, m, .8), '34584a')
    tesz({(a, b) for a in range(424, 480) for b in range(141, 176)}, '34584a')
    tesz({(a, b) for a in range(424, 480) for b in range(158 + (a * 7 % 5 == 0), 176)}, '2c6638')      # tisztás
    tesz({(a, b) for a in range(424, 480) for b in range(163, 167) if (a // 5 + b) % 3 == 0}, '1f4e2e')
    fa(434, 170, 21, 46, '1f4e2e', '2c6638', '163a24'); fa(469, 171, 23, 54, '1f4e2e', '2c6638', '163a24')
    for b in range(128, 169): tesz({(456, b), (457, b)}, 'b2b2bc'); tesz({(456 + b % 2, b)} if b % 6 < 2 else set(), '45303e')      # nyírfa, ritkás lombbal
    for x, y, q in ((456, 124, 7), (450, 131, 7), (461, 134, 6), (454, 141, 6)):
        t = korona(r, x, y + 4, q * 1.5, q * 1.2, .7); tesz(t, '2c6638'); tesz({(i, j) for i, j in t if (i + 1, j + 2) in t and (i, j - 1) in t and j < y + 3}, '62a052')
    im.save('art/fejezet3/tabor_terem.png')
hatar(); taj(); tabor()
