"""Figuragenerátor az 1. fejezethez (2026-12-25).
A testet csontvázból rajzolja: csípő, térd, boka, váll, könyök, csukló. A végtagok kapszulák, ezért az
ízületeknél mindig egybefüggnek (a végtag és a fej sosem válik le). A járásban a térd hajlik, a karok a
lábakkal ellentétesen lendülnek, és a csípő magassága abból adódik, hogy a támaszkodó láb a földön van.
Minden szereplőnek saját aránya, tartása, lépéshossza, haja és ruhája van.
Árnyék: a fény balról-felülről jön; anyagonként négy árnyalat; 1 px-es körvonal; a hátsó végtagok sötétebbek.
A lapok elrendezése a meglévő .tres fájloké: járás 11 kocka, állás 2, (nyúlás 6).
Futtatás a game/ mappából: python3 tools/figurak.py"""
from PIL import Image
import math

def hx(s): return tuple(int(s[i:i+2], 16) for i in (0, 2, 4))
def R(*c): return [hx(x) for x in c]
OL = hx('1d1922')
BOR = R('9a644c', 'c08666', 'daa07c', 'e8b890')
SZEM = hx('2a2430')

# ---------- rajzoló alapok ----------
class Vaszon:
    def __init__(s): s.b = {}; s.reszek = []
    def resz(s, ramp, hatul=False, minta=None):
        s.reszek.append((ramp, hatul, minta)); return len(s.reszek) - 1
    def kapszula(s, a, b, r, pid):
        x0, x1 = int(min(a[0], b[0]) - r - 1), int(max(a[0], b[0]) + r + 2)
        y0, y1 = int(min(a[1], b[1]) - r - 1), int(max(a[1], b[1]) + r + 2)
        dx, dy = b[0] - a[0], b[1] - a[1]; L2 = dx * dx + dy * dy or 1e-6
        for y in range(y0, y1):
            for x in range(x0, x1):
                px, py = x + 0.5, y + 0.5
                t = max(0, min(1, ((px - a[0]) * dx + (py - a[1]) * dy) / L2))
                if (px - a[0] - t * dx) ** 2 + (py - a[1] - t * dy) ** 2 <= r * r:
                    s.b[(x, y)] = pid
    def korong(s, c, r, pid):
        s.kapszula(c, c, r, pid)
    def sokszog(s, pts, pid):
        xs = [p[0] for p in pts]; ys = [p[1] for p in pts]
        for y in range(int(min(ys)), int(max(ys)) + 1):
            for x in range(int(min(xs)), int(max(xs)) + 1):
                px, py = x + 0.5, y + 0.5; ben = False; j = len(pts) - 1
                for i in range(len(pts)):
                    xi, yi = pts[i]; xj, yj = pts[j]
                    if (yi > py) != (yj > py) and px < (xj - xi) * (py - yi) / (yj - yi + 1e-9) + xi: ben = not ben
                    j = i
                if ben: s.b[(x, y)] = pid
    def kep(s, S):
        im = Image.new('RGBA', (S, S), (0, 0, 0, 0)); p = im.load()
        for (x, y), pid in s.b.items():
            if not (0 <= x < S and 0 <= y < S): continue
            ramp, hatul, minta = s.reszek[pid]
            bal = s.b.get((x - 1, y)) == pid; jobb = s.b.get((x + 1, y)) == pid
            fel = s.b.get((x, y - 1)) == pid; le = s.b.get((x, y + 1)) == pid
            i = 2
            if not bal or not fel: i = 3
            if not jobb or not le: i = 1
            if hatul: i -= 1
            # elöl lévő rész pereme a mögötte lévő felett: sötétebb vonal, hogy olvasható legyen
            for q in ((x - 1, y), (x + 1, y), (x, y + 1), (x, y - 1)):
                o = s.b.get(q)
                if o is not None and o != pid and o < pid and not s.reszek[pid][1]:
                    if s.reszek[o][0] is BOR and ramp is BOR: continue
                    if s.reszek[o][0] is ramp and s.reszek[o][1] is False and ramp is not s.reszek[-1][0] and pid - o < 2: continue
                    i = min(i, 1); break
            if minta == 'kocka' and (x // 2 + y // 2) % 2 == 0: i -= 1
            p[x, y] = ramp[max(0, min(3, i))] + (255,)
        # külső körvonal
        for (x, y) in list(s.b.keys()):
            for q in ((x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)):
                if q not in s.b and 0 <= q[0] < S and 0 <= q[1] < S:
                    p[q] = OL + (255,)
        return im, p

def fok(d): return math.radians(d)
def le_irany(a): return (math.sin(a), math.cos(a))   # 0 = egyenesen le, + = előre (jobbra)

# ---------- egy figura egy kockája ----------
def kocka(c, faz, mod='seta', nyul=0.0, lelegzik=0):
    S, F = c['S'], c['F']
    v = Vaszon()
    gy = c['gyerek']
    Lc, Ls = c['comb'], c['labszar']
    A = c['lepes'] if mod == 'seta' else 0
    def lab(f):
        if mod == 'seta':
            th = fok(A) * math.sin(f)
            kb = fok(6 + 38 * max(0.0, math.cos(f)) ** 1.4)
        else:
            th = fok(3) * (1 if f == 0 else -1); kb = fok(3)
        return th, th - kb
    elso, hatso = lab(faz), lab(faz + math.pi)
    # a csípő magassága: a lejjebb érő boka a földön
    def boka_y(t):
        th, sh = t; return Lc * math.cos(th) + Ls * math.cos(sh)
    hip_y = F - 2 - max(boka_y(elso), boka_y(hatso))
    hip = (S / 2 - 1 + c.get('elotol', 0), hip_y)
    hajol = c.get('hajol', 0)
    vall = (hip[0] + 1 + hajol * 0.5, hip[1] - c['torzs'] - lelegzik)
    nyak = (vall[0] + 1 + hajol, vall[1] - c['nyak'])
    Rf = c['fej']
    fk = (nyak[0] + 0.5 + hajol * 0.5, nyak[1] - Rf + 0.5)

    def labat_rajzol(t, hatul):
        th, sh = t
        rl = v.resz(c['also'], hatul, c.get('also_minta'))
        rc = v.resz(c['cipo'], hatul)
        terd = (hip[0] + Lc * math.sin(th), hip[1] + Lc * math.cos(th))
        boka = (terd[0] + Ls * math.sin(sh), terd[1] + Ls * math.cos(sh))
        v.kapszula(hip, terd, c['combv'], rl)
        v.kapszula(terd, boka, c['labv'], rl)
        if c.get('harisnya_comb'):   # ruha alatt: a comb a ruha színe mögött, a lábszár harisnya
            pass
        talp = (boka[0] + c['talp'], min(boka[1] + 0.8, F - 0.6))
        v.kapszula((boka[0] - 0.8, min(boka[1] + 0.8, F - 0.6)), talp, c['cipov'], rc)
        return terd, boka

    def kart_rajzol(f, hatul, emel=0.0):
        rk = v.resz(c['felso'], hatul); rb = v.resz(BOR, hatul)
        if mod == 'seta':
            a = fok(-c['kar']) * math.sin(f)
        else:
            a = fok(4) * (1 if f == 0 else -1)
        a = a * (1 - emel) + fok(78) * emel
        ko = (vall[0] + c['felkar'] * math.sin(a), vall[1] + 1 + c['felkar'] * math.cos(a))
        b = a + fok(14 + 10 * (1 - emel)) * (0.4 if emel else 1)
        cs = (ko[0] + c['alkar'] * math.sin(b), ko[1] + c['alkar'] * math.cos(b))
        v.kapszula((vall[0], vall[1] + 1), ko, c['karv'], rk)
        v.kapszula(ko, cs, c['karv'] - 0.2, rk)
        v.korong((cs[0] + math.sin(b) * 1.2, cs[1] + math.cos(b) * 1.2), c['karv'] * 0.85, rb)

    # hátul: kar, láb; a haj hátsó része
    hajszin = c['haj']
    if c['hajstilus'] in ('hosszu', 'valli'):
        rh = v.resz(hajszin, True)
        hossz = 13 if c['hajstilus'] == 'hosszu' else 5
        if c['hajstilus'] == 'hosszu':
            # dús, hosszú haj a lapockáig, járás közben kicsit hátralendül
            leng = (0.8 * math.cos(faz)) if mod == 'seta' else 0.0
            v.kapszula((fk[0] - Rf * 0.3, fk[1] - Rf * 0.2), (fk[0] - Rf * 0.9 - leng, fk[1] + Rf + hossz), Rf * 0.85, rh)
            v.kapszula((fk[0] - Rf * 0.1, fk[1] + Rf * 0.4), (fk[0] - Rf * 0.4 - leng * 0.5, fk[1] + Rf + hossz - 2), Rf * 0.6, rh)
        else:
            v.kapszula((fk[0] - Rf * 0.55, fk[1]), (fk[0] - Rf * 0.75 - (1 if mod == 'seta' else 0) * 0.5, fk[1] + Rf + hossz), Rf * 0.55, rh)
    if c.get('kapucni'):
        rkap = v.resz(c['felso'], True)
        v.korong((nyak[0] - 2.5, nyak[1] + 0.5), 3.2, rkap)
    kart_rajzol(faz + math.pi, True)
    labat_rajzol(hatso, True)
    terd1, boka1 = labat_rajzol(elso, False)
    # törzs / kabát
    rt = v.resz(c['felso'])
    m1, m2 = c['mely_vall'], c['mely_csipo']
    pts = [(vall[0] - m1 * 0.45, vall[1] - 0.5), (vall[0] + m1 * 0.55, vall[1] + 0.5),
           (hip[0] + m2 * 0.55, hip[1] + 1), (hip[0] - m2 * 0.45, hip[1] + 1)]
    v.sokszog(pts, rt)
    v.korong((vall[0], vall[1] + 1.2), m1 * 0.5, rt)
    hl = c.get('kabat', 0)
    if hl:
        # A-vonal: a szegély a combokat követi, kicsit tágabban
        hy = hip[1] + hl
        thx = [hip[0] + (hy - hip[1]) * math.tan(t[0]) for t in (elso, hatso)]
        el = max(hip[0] + m2 * 0.55 + hl * 0.18, max(thx) + c['combv'] + 0.8)
        ha = min(hip[0] - m2 * 0.45 - hl * 0.14, min(thx) - c['combv'] - 0.8)
        v.sokszog([(hip[0] - m2 * 0.45, hip[1] - 1), (hip[0] + m2 * 0.55, hip[1] - 1), (el, hy), (ha, hy)], rt)
        if c.get('szegely'):
            rs = v.resz(c['szegely'])
            for x in range(int(ha) + 1, int(el)):
                v.b[(x, int(hy) - 1)] = rs
    # nyak, fej
    rb = v.resz(BOR)
    v.kapszula((vall[0] + 0.5, vall[1] + 1), nyak, c['nyakv'], rb)
    rf = v.resz(BOR)
    v.korong(fk, Rf, rf)
    v.korong((fk[0] + Rf * 0.35, fk[1] + Rf * 0.45), Rf * 0.62, rf)   # áll, arc
    orr = (int(fk[0] + Rf + (0.3 if not gy else -0.2)), int(fk[1] + 0.8))
    v.b[orr] = rf
    if c.get('nagyorr'):
        v.b[(orr[0] + 1, orr[1])] = rf; v.b[(orr[0], orr[1] + 1)] = rf
    # haj
    rh = v.resz(hajszin)
    st = c['hajstilus']
    for (x, y), pid in list(v.b.items()):
        if pid != rf: continue
        dx, dy = x + 0.5 - fk[0], y + 0.5 - fk[1]
        teteje = dy < -Rf * (0.28 if st != 'rovid' else 0.4) + max(0, dx) * 0.12
        hatul = dx < -Rf * (0.15 if st != 'rovid' else 0.45) and dy < Rf * (0.65 if st in ('hosszu', 'valli', 'bubi', 'copfok') else 0.2)
        if st == 'bubi' and dx < Rf * 0.75 and dy < -Rf * 0.05: teteje = True
        if teteje or hatul: v.b[(x, y)] = rh
    # frufru és a fej teteje kicsit a koponya fölé (dús haj)
    v.kapszula((fk[0] - Rf * 0.6, fk[1] - Rf * 0.75), (fk[0] + Rf * 0.55, fk[1] - Rf * 0.85), 1.4 if not gy else 1.6, rh)
    if st == 'hosszu':
        v.kapszula((fk[0] - Rf * 0.45, fk[1] + Rf * 0.5), (fk[0] - Rf * 0.3, fk[1] + Rf + 6), 1.0, rh)
    if st == 'konty':
        v.korong((fk[0] - Rf - 0.6, fk[1] - Rf * 0.35), Rf * 0.5, rh)
    if st == 'copfok':
        v.korong((fk[0] - Rf - 1.2, fk[1] - 0.2 - (0.6 if mod == 'seta' and math.sin(faz) > 0 else 0)), 2.6, rh)
        rg = v.resz(c['gumi'])
        v.b[(int(fk[0] - Rf + 0.3), int(fk[1] - 0.6))] = rg
    if st == 'copf':
        v.kapszula((fk[0] - Rf - 0.2, fk[1] - 0.5), (fk[0] - Rf - 2.0, fk[1] + 4.0), 1.6, rh)
        rg = v.resz(c['gumi'])
        v.b[(int(fk[0] - Rf + 0.2), int(fk[1] - 0.6))] = rg
    if c.get('sapka'):
        rs = v.resz(R('141a26', '22283e', '2e3a54', '3e4c6a'))
        v.sokszog([(fk[0] - Rf - 0.5, fk[1] - Rf * 0.35), (fk[0] + Rf + 0.5, fk[1] - Rf * 0.35),
                   (fk[0] + Rf * 0.6, fk[1] - Rf - 1.8), (fk[0] - Rf * 0.8, fk[1] - Rf - 1.8)], rs)
        rel = v.resz(R('0e1016', '141618', '1d1f24', '2a2c30'))
        v.kapszula((fk[0] + Rf * 0.4, fk[1] - Rf * 0.3), (fk[0] + Rf + 2.4, fk[1] - Rf * 0.15), 0.7, rel)
        v.b[(int(fk[0] + Rf * 0.2), int(fk[1] - Rf - 0.5))] = v.resz(R('8c7a52', 'b8a172', 'c9a65a', 'd8c596'))
    if c.get('kalap'):
        rk = v.resz(R('3a2a26', '5a4034', '7a5a44', '8a6a50'))
        v.sokszog([(fk[0] - Rf * 0.7, fk[1] - Rf * 0.5), (fk[0] + Rf * 0.7, fk[1] - Rf * 0.5),
                   (fk[0] + Rf * 0.55, fk[1] - Rf - 2.2), (fk[0] - Rf * 0.6, fk[1] - Rf - 2.2)], rk)
        v.kapszula((fk[0] - Rf - 1.6, fk[1] - Rf * 0.45), (fk[0] + Rf + 1.6, fk[1] - Rf * 0.45), 0.7, rk)
    # elöl: a közeli kar
    kart_rajzol(faz, False, nyul)
    im, p = v.kep(S)
    # szem, száj, bajusz (a színezés után, hogy ne árnyékolódjon)
    sx, sy = int(fk[0] + Rf - (2.6 if gy else 3.0)), int(fk[1] - 0.2)
    p[sx, sy] = SZEM + (255,)
    if c.get('bajusz'):
        for dx in (0, 1, 2):
            p[int(fk[0] + Rf - 2 + dx), int(fk[1] + 2.2)] = hx('2c241e') + (255,)
    if not c.get('bajusz') and not gy:
        p[int(fk[0] + Rf - 1.2), int(fk[1] + 2.8)] = BOR[0] + (255,)
    return im

def lap(c, nyul_is):
    S = c['S']
    kockak = [kocka(c, 2 * math.pi * i / 11) for i in range(11)]
    kockak += [kocka(c, 0, 'all'), kocka(c, 0, 'all', lelegzik=1)]
    if nyul_is:
        for e in (0.15, 0.35, 0.6, 0.85, 1.0, 1.0):
            kockak.append(kocka(c, 0, 'all', nyul=e))
    out = Image.new('RGBA', (S * len(kockak), S), (0, 0, 0, 0))
    for i, k in enumerate(kockak): out.paste(k, (i * S, 0))
    return out

FELNOTT = dict(S=64, F=60, gyerek=False, comb=12.6, labszar=12.0, torzs=14.0, nyak=2.0, fej=4.0,
               combv=2.0, labv=1.6, karv=1.3, nyakv=1.2, cipov=1.2, talp=3.0,
               felkar=8.6, alkar=8.0, mely_vall=6.6, mely_csipo=5.8, lepes=24, kar=20)
GYEREK = dict(S=48, F=45, gyerek=True, comb=8.4, labszar=7.8, torzs=10.0, nyak=1.0, fej=5.0,
              combv=1.7, labv=1.4, karv=1.2, nyakv=1.2, cipov=1.2, talp=2.6,
              felkar=6.4, alkar=5.6, mely_vall=6.5, mely_csipo=6.0, lepes=27, kar=26)

def uj(alap, **k): d = dict(alap); d.update(k); return d

FIGURAK = {
    # Bluem ovisan (Virág rajza alapján: szőke copfok piros hajgumival, piros ruha; ősszel harisnyában)
    'bluem_ovis': (uj(GYEREK, haj=R('8c7a52', 'b8a172', 'd8c596', 'ecdeb8'), hajstilus='copfok', gumi=R('9c2438', 'c23446', 'dc5660', 'e87a80'),
                      felso=R('8c1c30', 'b42438', 'd8304a', 'ec5a6a'), kabat=8, szegely=R('22283e', '2e3a54', '2e3a54', '3e4c6a'),
                      also=R('1c2036', '262c48', '30385a', '3e4870'), cipo=R('14182a', '22283e', '2e3a54', '3e4c6a')), False),
    'ovis_a': (uj(GYEREK, fej=4.9, haj=R('43362a', '5a4938', '6e5a46', '86705a'), hajstilus='rovid', torzs=11.0,
                  felso=R('2c4a3c', '3e5e44', '56744c', '7a8c5a'), kabat=2, also=R('22283e', '363f60', '424c70', '525c80'),
                  cipo=R('3a2a20', '4a3628', '5a4434', '6a5440'), lepes=29), False),
    'ovis_b': (uj(GYEREK, haj=R('1c1816', '2c241e', '43362a', '5a4938'), hajstilus='copf', gumi=R('9c2438', 'c23446', 'dc5660', 'e87a80'),
                  felso=R('222a3e', '2e3a54', '3e4c6a', '52628a'), kabat=4, also=R('3a2a26', '4a3630', '5a4438', '6a5444'),
                  cipo=R('2a2a2c', '3a3a3c', '4c4b4a', '5a5856'), comb=8.0, labszar=7.4), False),
    'ovis_c': (uj(GYEREK, fej=5.2, haj=R('8c5a32', 'a46c3e', 'c08a56', 'd8a870'), hajstilus='bubi',
                  felso=R('6e6450', '86775a', '9c8962', 'b09c70'), kabat=9, also=R('3e3646', '4a4252', '564e60', '625a6c'),
                  cipo=R('3a2a20', '4a3628', '5a4434', '6a5440')), False),
    'anyu': (uj(FELNOTT, haj=R('8c7a52', 'b8a172', 'd8c596', 'ecdeb8'), hajstilus='valli',
                felso=R('2e4452', '3e5a6a', '527484', '6c8e9a'), kabat=2, also=R('222a3e', '2e3a54', '3e4c6a', '52628a'),
                cipo=R('8e9c98', 'b2bcb3', 'd2d7cc', 'e4e8e0'), mely_vall=6.4, mely_csipo=6.2), True),
    # felnőtt Bluem: hosszú vörös haj, sötét olívzöld kabát, kockás kék nadrág (Virág, 2026-12-25: ne legyen férfias, a lila mehet)
    'bluem_felnott': (uj(FELNOTT, comb=13.0, haj=R('3a1610', '5c2018', '802c1e', 'a44228'), hajstilus='hosszu',
                         felso=R('24261e', '33372a', '4a5040', '646c56'), kabat=8, mely_vall=5.8, mely_csipo=6.2, karv=1.2,
                         also=R('2e3a54', '3e4c6a', '52628a', '6c7ca0'), also_minta='kocka', combv=1.9, labv=1.5, talp=2.6,
                         cipo=R('14101c', '1c1826', '241f30', '2c2838')), True),
    'ovono': (uj(FELNOTT, torzs=13.0, haj=R('2c241e', '43362a', '5a4938', '6e5a46'), hajstilus='konty',
                 felso=R('8e9c98', 'b2bcb3', 'd2d7cc', 'e4e8e0'), kabat=10, also=R('221e28', '2c2632', '36303e', '403a48'),
                 cipo=R('2a2a2c', '3a3a3c', '4c4b4a', '5a5856'), mely_csipo=6.6, lepes=21), True),
    'vevo_a': (uj(FELNOTT, comb=11.8, labszar=11.4, torzs=13.6, hajol=1.5, haj=R('6e6a66', '8e8a84', 'aeaaa2', 'c8c4bc'), hajstilus='rovid', kalap=True,
                  felso=R('5a4430', '7a5c3e', '9a7a52', 'b4966a'), kabat=13, also=R('2a2622', '3a342e', '4a433a', '5a5248'),
                  cipo=R('1e1a18', '2a2420', '362e28', '42382f'), mely_vall=7.2, mely_csipo=7.0, lepes=16, kar=12), True),
    'vevo_b': (uj(FELNOTT, comb=12.8, haj=R('1c1614', '2c221c', '3c2e24', '4c3a2e'), hajstilus='bubi',
                  felso=R('233a2e', '2e4c3a', '3e624a', '527a5c'), kabat=7, also=R('2a2430', '38303e', '463c4e', '564a5e'),
                  cipo=R('3a2a20', '4a3628', '5a4434', '6a5440'), mely_vall=6.2, mely_csipo=5.6), True),
    'or': (uj(FELNOTT, comb=13.0, labszar=12.4, torzs=14.8, fej=4.2, haj=R('2c241e', '43362a', '5a4938', '6e5a46'), hajstilus='rovid', sapka=True, bajusz=True, nagyorr=True,
              felso=R('2a2a2c', '3a3a3c', '4c4b4a', '625f5a'), kabat=3, also=R('1e2224', '2a3032', '3a4042', '4a5052'),
              cipo=R('0e1016', '141618', '1e2224', '2a3032'), mely_vall=8.8, mely_csipo=7.0, karv=1.6, combv=2.3, labv=1.8, lepes=22), False),
}

# Arányok az antigravity-figurák mintájára (Virág, 2026-12-25): felnőttnél kb. 7,5 fejnyi magasság,
# hosszú, karcsú láb, keskeny váll, vékony kar; a gyerekek kisebbek, fejük arányosan nagyobb.
def _aranyit(c):
    if c['gyerek']:
        k = dict(comb=0.95, labszar=0.95, torzs=0.96, fej=0.92, felkar=0.95, alkar=0.95)
    else:
        k = dict(comb=1.12, labszar=1.13, torzs=1.1, fej=0.9, felkar=1.12, alkar=1.12,
                 combv=0.92, labv=0.92, karv=0.95)
    for kulcs, m in k.items(): c[kulcs] = c[kulcs] * m
for _n, (_c, _ny) in FIGURAK.items(): _aranyit(_c)

if __name__ == '__main__':
    # 2026-12-25 óta mind a tíz figura a Pixelwrightban, kézzel készül; ez a generátor csak régi mintának maradt.
    import sys
    if '--felulir' not in sys.argv:
        sys.exit('A figurák kézi rajzok (Pixelwright). Felülírni csak --felulir kapcsolóval lehet.')
    for nev, (c, nyul) in FIGURAK.items():
        if nev == 'bluem_felnott': continue   # a felnőtt Bluemot a Pixelwrightban rajzoltuk kézzel (2026-12-25)
        lap(c, nyul).save(f'art/fejezet1/{nev}.png')
    print('kész')
