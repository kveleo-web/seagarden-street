"""A lift népe (Virág, 2026-12-28: a régiek „nem elég artsy-jellegtelen creepyk”, a tükörben „kikerekedett gömbfejek” voltak).
Multis nép: kapucnis pulóver, kopasz fej, fekete garbó, pocakra feszülő kockás ing, a nőkön hátul rövid, elöl hosszú, melírozott bubifrizura.
Nagy, egybefüggő foltok, tompa színek, három-négy árnyalat; a fejüket lehajtják vagy elfordítják. Arcuk annyi, mint másutt:
egy folt. A lap elrendezése a *_kozel lapoké (27 kocka, 160×160, a talp a 150. sorban), így a kollega_kozel.tres mintájára megy.
Futtatás a game/ mappából: python3 tools/liftesek.py"""
from PIL import Image, ImageDraw
import math, random

def hx(s): return tuple(int(s[i:i + 2], 16) for i in (0, 2, 4)) + (255,)
# sötét, közép, világos, élfény
SZIN = {
    'okker': ['5a4030', '8a6438', 'ab8246', 'd0a860'], 'szilva': ['38243c', '5a3854', '785070', '9c7490'],
    'moha': ['2e3a30', '4a5a40', '667652', '8c9a6e'], 'tegla': ['582a2c', '8a4238', 'a85a48', 'cc8062'],
    'petrol': ['1c3440', '2c5460', '427480', '6c9ca0'], 'kek': ['3a4660', '5c6e8c', '8294ac', 'aebccc'],
    'bor': ['3c1c2c', '622c40', '844458', 'a86a78'], 'ej': ['1c1c2e', '2e3048', '444a68', '666e8e'],
    'rozsda': ['4a2c26', '744632', '986244', 'bc8a62'], 'nadr': ['191a28', '262a3c', '343a50', '444c64'],
    'haj1': ['261a20', '3a2a2c', '54403a', '78604e'], 'haj2': ['4c4a56', '74727c', '9a98a0', 'c0bebe'],
    'haj3': ['1a1624', '2a2436', '3e384e', '5a5470'], 'haj4': ['5c3a28', '866040', 'aa8456', 'ccac78'],
    'bor_': ['7e4e44', 'b07a60', 'd09a78', 'e4b894'],
}
SZIN |= {
    'farmer': ['26324e', '3a4c70', '506690', '7288ac'], 'garbo': ['16161f', '24242f', '353543', '565668'],
    'szurke': ['3a3a4a', '5a5a6c', '7c7c8c', 'a4a4b0'], 'melir': ['6a4a32', '9a7648', 'c8a468', 'e8cc90'],
}
SZIN = {k: [hx(x) for x in v] for k, v in SZIN.items()}

def forg(pts, fok, o):
    a = math.radians(fok); c, s = math.cos(a), math.sin(a)
    return [(o[0] + x * c - y * s, o[1] + x * s + y * c) for x, y in pts]

class Lap:
    def __init__(s): s.k = Image.new('RGBA', (160, 160))
    def folt(s, pts, sz, i=1, benn=None):
        """egy tömör folt; ha van benn, csak az eddigi alakzaton belülre fest (nem lóg túl)"""
        m = Image.new('L', (160, 160)); ImageDraw.Draw(m).polygon([(round(x), round(y)) for x, y in pts], fill=255)
        if benn is not None: m = Image.composite(m, Image.new('L', (160, 160)), benn)
        s.k.paste(SZIN[sz][i], (0, 0), m); return m
    def test(s, pts, sz, arny, feny, sor=()):
        """kabát: alapfolt, egy árnyékforma, egy fénysík, redők"""
        m = s.folt(pts, sz, 1)
        s.folt(arny, sz, 0, m); s.folt(feny, sz, 2, m)
        for a in sor: s.folt(a, sz, 0, m)
        s.el(m, sz); return m
    def el(s, m, sz):
        """felülről jövő fény: ami fölött üres a hely, az az él világos, de csak a felső felén és szakadozva"""
        p = m.load(); k = s.k.load(); r = random.Random(7)
        teteje = m.getbbox()[1]
        for x in range(1, 159):
            for y in range(1, 159):
                if p[x, y] and not p[x, y - 1]:
                    if y < teteje + 16: k[x, y] = SZIN[sz][3]
                    break

def fej(L, x, y, haj, fok=0, fazon='rovid', hatul=False):
    """x, y: a nyak töve a gallérnál. A koponya nem gömb: homlok, állkapocs, tarkó. fok > 0: előre hajtja."""
    o = (x, y)
    if hatul:
        L.folt(forg([(-6, 3), (-5, -9), (5, -9), (7, 3)], fok, o), 'bor_', 0)
        k = [(-8, -8), (-10, -15), (-9, -22), (-5, -27), (1, -28), (7, -25), (10, -19), (9, -12), (6, -7), (1, -5), (-4, -5)]
        if fazon == 'karen': k = [(-6, -9), (-9, -4), (-12, -2), (-13, -14), (-11, -24), (-5, -30), (1, -32), (8, -28), (13, -20), (14, -8), (13, -1), (10, -4), (7, -9), (1, -11)]
        if fazon == 'kopasz': k = [(-8, -8), (-9, -15), (-8, -22), (-4, -26), (1, -27), (6, -24), (9, -18), (8, -11), (6, -5), (-5, -5)]
        if fazon == 'hosszu': k = [(-11, 12), (-12, -4), (-10, -18), (-6, -26), (1, -28), (7, -25), (10, -18), (12, -2), (10, 9), (5, 14), (-2, 12), (-6, 15)]
        m = L.folt(forg(k, fok, o), haj, 1)
        L.folt(forg([(2, -30), (12, -26), (14, 16), (4, 16), (6, -8), (5, -18)], fok, o), haj, 0, m)
        L.folt(forg([(-9, -20), (-5, -26), (1, -27), (-2, -23), (-6, -17)], fok, o), haj, 2, m)
        if fazon == 'hosszu': L.folt(forg([(-7, -8), (-5, -9), (-4, 13), (-6, 13)], fok, o), haj, 0, m)
        elif fazon == 'karen':
            for a in ([(-8, -24), (-4, -29), (-6, -20), (-8, -9), (-10, -8)], [(1, -30), (4, -29), (4, -20), (2, -12), (0, -13)], [(8, -26), (10, -22), (11, -10), (9, -9)]): L.folt(forg(a, fok, o), haj, 3, m)
            L.folt(forg([(-6, -9), (1, -11), (7, -9), (5, -13), (-5, -13)], fok, o), haj, 0, m)
        elif fazon in ('rovid', 'kopasz'):      # a fül, hogy érezni: ember
            L.folt(forg([(-11, -16), (-9, -17), (-9, -11), (-10, -11)], fok, o), 'bor_', 1)
            L.folt(forg([(9, -16), (11, -16), (10, -11), (9, -11)], fok, o), 'bor_', 0)
        elif fazon == 'konty':
            m = L.folt(forg([(-4, -8), (-5, -13), (-1, -16), (4, -15), (6, -10), (3, -6)], fok, o), haj, 1)
            L.folt(forg([(-4, -8), (0, -11), (6, -10), (3, -6)], fok, o), haj, 0, m)
            L.folt(forg([(-3, -13), (0, -15), (3, -14), (0, -13)], fok, o), haj, 2, m)
        return
    L.folt(forg([(-6, 4), (-5, -8), (4, -8), (6, 4)], fok * .6, o), 'bor_', 0)      # nyak, végig árnyékban
    ar = forg([(-3, -24), (5, -25), (8, -21), (9, -17), (11, -13), (9, -11), (9, -8), (6, -4), (2, -4), (-4, -9)], fok, o)
    m = L.folt(ar, 'bor_', 2)
    L.folt(forg([(-5, -26), (1, -26), (2, -14), (4, -8), (6, -3), (-5, -3)], fok, o), 'bor_', 1, m)
    L.folt(forg([(7, -21), (9, -17), (11, -13), (9, -12), (7, -16)], fok, o), 'bor_', 3, m)
    k = {'rovid': [(-8, -7), (-11, -13), (-11, -20), (-7, -26), (0, -29), (6, -27), (9, -22), (4, -21), (1, -17), (0, -12), (-3, -11), (-4, -6)],
         'bubi': [(-9, -3), (-12, -12), (-11, -21), (-6, -27), (1, -29), (7, -26), (9, -20), (5, -18), (4, -9), (3, -2), (-3, -1)],
         'konty': [(-7, -8), (-10, -14), (-10, -21), (-6, -27), (1, -29), (7, -26), (9, -21), (3, -20), (0, -14), (-3, -9)],
         'hosszu': [(-13, 14), (-13, -6), (-11, -20), (-6, -27), (1, -29), (7, -26), (9, -20), (4, -18), (3, -8), (0, 3), (-3, 13), (-8, 17)],
         'karen': [(-6, -9), (-11, -12), (-14, -18), (-12, -25), (-6, -31), (2, -32), (8, -28), (11, -21), (8, -18), (6, -12), (9, -3), (6, 0), (1, -3), (-1, -9)],
         'kopasz': [(-7, -7), (-10, -12), (-10, -18), (-8, -21), (-4, -20), (-1, -16), (-2, -11), (-4, -6)]}[fazon]
    if fazon == 'kopasz':
        t = L.folt(forg([(-10, -18), (-7, -25), (-1, -28), (5, -26), (8, -21), (3, -20), (-4, -15)], fok, o), 'bor_', 2)
        L.folt(forg([(-9, -20), (-6, -25), (-1, -27), (3, -26), (-3, -22)], fok, o), 'bor_', 3, t)
    m = L.folt(forg(k, fok, o), haj, 1)
    L.folt(forg([(-14, -14), (-6, -14), (-1, -10), (4, 18), (-14, 18)], fok, o), haj, 0, m)
    L.folt(forg([(-8, -21), (-3, -26), (3, -27), (5, -24), (-1, -23), (-6, -17)], fok, o), haj, 2, m)
    if fazon == 'karen':      # melírcsíkok, a tarkó rövid és sötétebb
        for a in ([(-9, -24), (-4, -29), (-2, -29), (-7, -22), (-10, -17)], [(0, -29), (3, -29), (4, -20), (5, -8), (7, -2), (5, -3), (2, -14), (1, -22)]):
            L.folt(forg(a, fok, o), haj, 3, m)
        L.folt(forg([(-6, -9), (-11, -12), (-13, -15), (-7, -14), (-3, -9)], fok, o), haj, 0, m)
    if fazon == 'konty':
        m = L.folt(forg([(-9, -9), (-14, -10), (-17, -15), (-14, -19), (-9, -18)], fok, o), haj, 1)
        L.folt(forg([(-18, -13), (-8, -12), (-8, -8), (-18, -8)], fok, o), haj, 0, m)

def kez(L, x, y, k=1):      # lecsüngő kéz egy tömbben, a mandzsettából
    m = L.folt([(x - 3, y - 2), (x + 3, y - 2), (x + 4, y + 4), (x + 3, y + 9), (x, y + 11), (x - 3, y + 8)], 'bor_', k + 1)
    L.folt([(x - 4, y - 2), (x - 1, y - 2), (x, y + 6), (x - 1, y + 12), (x - 5, y + 9)], 'bor_', k, m)

def ujj(L, pts, sz, arny=None):      # kabátujj a vállból, egyben
    m = L.folt(pts, sz, 1)
    if arny: L.folt(arny, sz, 0, m)
    return m

def lab(L, xs, tol=112, sz='nadr'):
    for x, i in xs: L.folt([(x - 8, tol), (x + 8, tol), (x + 7, 150), (x - 6, 150)], sz, i)

def kockas(L, m, sz, x0, x1, y0, y1, haj=0):
    """kockás ing: ferdén a testtel dőlő, szabálytalan közű csíkok, csak az ingen belül"""
    k = Image.new('L', (160, 160)); d = ImageDraw.Draw(k)
    for i, x in enumerate(range(x0, x1, 8)): d.line([(x + haj, y0), (x - haj // 2, (y0 + y1) // 2), (x, y1)], fill=255, width=2 if i % 3 else 3)
    for i, y in enumerate(range(y0 + 5, y1, 9)): d.line([(x0, y - 2), ((x0 + x1) // 2, y + 2), (x1, y)], fill=255, width=2 if i % 3 != 1 else 1)
    kp, mp, q = k.load(), m.load(), L.k.load(); sor = SZIN[sz]
    for y in range(160):
        for x in range(160):
            if kp[x, y] and mp[x, y] and q[x, y] in sor: q[x, y] = sor[max(0, sor.index(q[x, y]) - 1)]

# ---------- az emberek ----------  n: 0..5, a nyúlás kockája
def hosszu(L, n):      # magas, kopasz, fekete garbó, farmer; a fejét lógatja
    lab(L, [(73, 0), (87, 1)], 106, 'farmer')
    L.test([(60, 54), (68, 45), (84, 42), (93, 48), (98, 62), (95, 88), (96, 108), (61, 109), (61, 86), (57, 66)], 'garbo',
        [(50, 60), (66, 58), (69, 88), (67, 110), (50, 110)], [(86, 46), (93, 48), (98, 62), (95, 88), (95, 104), (90, 104), (89, 78)])
    fej(L, 84, 46, 'haj2', 22, 'kopasz')
    m = L.folt([(74, 47), (75, 36), (85, 34), (93, 40), (93, 48), (84, 52)], 'garbo', 1)      # a garbó nyaka
    L.folt([(74, 47), (75, 36), (80, 36), (82, 52)], 'garbo', 0, m); L.folt([(76, 36), (85, 34), (92, 39), (84, 37)], 'garbo', 3, m)
    ujj(L, [(65, 56), (77, 53), (83, 68), (85, 88), (84, 106), (74, 107), (69, 86), (63, 70)], 'garbo', [(60, 58), (70, 66), (76, 88), (78, 108), (70, 108), (60, 78)])
    L.folt([(74, 55), (78, 54), (83, 68), (84, 84), (82, 84), (80, 68)], 'garbo', 2); kez(L, 79, 107)

def sal(L, n):      # szilvakék blézer, melírozott bubi; a kezét összefogja maga előtt
    lab(L, [(74, 0), (87, 1)], 112)
    L.test([(60, 60), (68, 52), (86, 50), (96, 58), (99, 76), (94, 98), (100, 120), (56, 121), (60, 98), (56, 78)], 'szilva',
        [(48, 66), (64, 64), (68, 98), (66, 122), (48, 122)], [(89, 56), (96, 58), (99, 76), (94, 98), (98, 116), (92, 116), (90, 96), (92, 76)],
        [[(82, 100), (84, 100), (86, 121), (82, 121)]])
    fej(L, 81, 54, 'melir', 10, 'karen')
    m = L.folt([(70, 53), (76, 49), (88, 51), (94, 58), (90, 74), (85, 62), (78, 58)], 'szilva', 2)      # hajtóka
    L.folt([(84, 60), (90, 74), (86, 76), (82, 66)], 'szilva', 0)
    ujj(L, [(66, 62), (77, 60), (83, 74), (87, 91), (95, 102), (89, 110), (78, 101), (70, 88), (64, 74)], 'szilva', [(62, 66), (69, 72), (77, 92), (89, 105), (87, 112), (73, 102), (61, 80)])
    L.folt([(88, 104), (94, 99), (100, 102), (101, 107), (95, 111), (90, 110)], 'bor_', 2); L.folt([(88, 107), (101, 107), (95, 111), (90, 110)], 'bor_', 1)

def kartyas(L, n):      # kékesszürke kardigán, sötét bubi; a kártyáján dobol, azt a jelenet rajzolja a kezére
    lab(L, [(74, 0), (86, 1)])
    L.test([(62, 56), (70, 48), (88, 48), (96, 56), (98, 74), (94, 98), (98, 128), (60, 129), (63, 98), (59, 76)], 'kek',
        [(52, 60), (68, 58), (70, 92), (68, 130), (52, 130)], [(88, 52), (96, 56), (98, 74), (94, 98), (97, 122), (91, 122), (90, 90)],
        [[(82, 98), (84, 98), (85, 129), (82, 129)]])
    fej(L, 81, 52, 'haj1', 6, 'karen')
    L.folt([(70, 51), (76, 47), (88, 49), (93, 54), (82, 57), (71, 55)], 'kek', 2)
    ujj(L, [(65, 59), (76, 57), (80, 74), (82, 86), (90, 88), (90, 99), (76, 100), (68, 90), (63, 74)], 'kek', [(60, 60), (68, 66), (72, 86), (78, 95), (90, 95), (90, 101), (72, 101), (62, 80)])

def pufi(L, n):      # piros kockás ing, a pocakra feszülve, farmer
    lab(L, [(74, 0), (92, 1)], 112, 'farmer')
    t = [(53, 66), (60, 54), (71, 47), (86, 47), (96, 54), (102, 68), (109, 84), (112, 98), (108, 110), (100, 117), (58, 118), (54, 100), (50, 82)]
    m = L.test(t, 'tegla', [(44, 60), (62, 60), (66, 92), (68, 120), (44, 120)], [(90, 50), (97, 56), (103, 70), (110, 86), (110, 94), (102, 90), (95, 72)])
    L.folt([(68, 116), (92, 112), (112, 102), (110, 112), (100, 119), (68, 120)], 'tegla', 0, m)
    kockas(L, m, 'tegla', 52, 116, 48, 118, 4)
    fej(L, 83, 49, 'haj3', 6, 'rovid')
    L.folt([(80, 42), (92, 38), (92, 45), (86, 49)], 'haj3', 1)      # szakáll
    L.folt([(69, 48), (75, 43), (88, 46), (93, 52), (84, 54), (72, 53)], 'tegla', 1); L.folt([(70, 47), (75, 43), (84, 45), (76, 47)], 'tegla', 3)
    a = ujj(L, [(58, 60), (71, 57), (78, 70), (81, 90), (81, 108), (70, 109), (64, 90), (56, 74)], 'tegla', [(54, 62), (64, 70), (71, 92), (73, 110), (66, 110), (56, 84)])
    kockas(L, a, 'tegla', 56, 84, 58, 110, -4); kez(L, 76, 109)

def kapucni(L, sz, d=0):      # hátul lehajtott kapucni, elöl zsinór
    m = L.folt([(62, 56 + d), (60, 47 + d), (66, 40 + d), (76, 39 + d), (88, 42 + d), (93, 47 + d), (84, 52 + d), (74, 58 + d), (66, 60 + d)], sz, 1)
    L.folt([(58, 50 + d), (68, 50 + d), (78, 53 + d), (72, 62 + d), (60, 62 + d)], sz, 0, m); L.folt([(62, 45 + d), (67, 40 + d), (77, 40 + d), (86, 43 + d), (74, 44 + d)], sz, 2, m)
    for x, h in ((86, 11), (90, 8)): L.folt([(x, 50 + d), (x, 50 + d + h)], sz, 3)

def dobozos(L, n):      # mohazöld kapucnis pulóver; két kézzel tartja a dobozt
    e = n / 5
    lab(L, [(74, 0), (86, 1)], 110, 'farmer')
    L.test([(58, 50), (68, 42), (84, 41), (93, 48), (99, 64), (99, 88), (96, 112), (60, 113), (57, 90), (55, 68)], 'moha',
        [(48, 54), (65, 52), (68, 84), (68, 114), (48, 114)], [(87, 46), (93, 48), (99, 64), (99, 86), (96, 104), (91, 104), (91, 80)],
        [[(58, 106), (98, 105), (98, 107), (58, 108)]])
    fej(L, 81, 45, 'haj1', 12, 'rovid')
    L.folt([(80, 39), (92, 38), (90, 43), (84, 46)], 'haj1', 1)
    kapucni(L, 'moha')
    ky = 104 - 28 * min(1, e * 2.5); kx = 82 + 20 * min(1, e * 2.5)
    ujj(L, [(63, 58), (75, 55), (81, 66), (84, 74 if e > .3 else 88), (kx, ky - 6), (kx + 1, ky + 6), (kx - 18 if e > .3 else 74, ky + 8), (68, 80), (61, 70)], 'moha', [(59, 62), (67, 68), (74, 82), (kx, ky + 2), (kx + 1, ky + 9), (66, ky + 9), (61, 78)])
    if e > .3: L.folt([(kx, ky - 4), (kx + 6, ky - 5), (kx + 9, ky - 1), (kx + 7, ky + 5), (kx, ky + 4)], 'bor_', 2)
    else: kez(L, 79, 104)

def oreg(L, n):      # kopasz, petrolkék mellény szürke ing fölött, görbe hát
    lab(L, [(74, 0), (88, 1)], 112)
    L.test([(56, 72), (60, 58), (72, 50), (88, 52), (96, 62), (99, 84), (95, 106), (96, 118), (58, 119), (57, 100)], 'petrol',
        [(48, 76), (62, 68), (67, 102), (66, 120), (48, 120)], [(76, 52), (88, 53), (96, 62), (99, 84), (92, 86), (88, 66)],
        [[(88, 62), (90, 62), (93, 118), (90, 118)]])
    fej(L, 86, 56, 'haj2', 20, 'kopasz')
    L.folt([(70, 52), (78, 47), (92, 53), (97, 60), (86, 61), (73, 58)], 'petrol', 1); L.folt([(71, 51), (78, 47), (87, 51), (78, 52)], 'petrol', 3)
    ujj(L, [(66, 66), (78, 62), (84, 78), (86, 96), (84, 110), (74, 110), (70, 92), (65, 80)], 'szurke', [(62, 68), (71, 76), (76, 94), (78, 112), (70, 112), (62, 84)])
    kez(L, 79, 110, 0)

def csuklyas(L, n):      # fölhúzott kapucni: csak az arca csíkja látszik; a kezei a zsebében
    lab(L, [(73, 0), (88, 1)], 112, 'farmer')
    L.test([(56, 58), (64, 48), (88, 47), (98, 56), (103, 76), (101, 100), (97, 115), (60, 116), (56, 98), (53, 78)], 'ej',
        [(46, 62), (63, 60), (68, 96), (68, 117), (46, 117)], [(88, 50), (98, 56), (103, 76), (100, 98), (94, 98), (93, 72)],
        [[(56, 108), (100, 107), (100, 109), (56, 110)]])
    fej(L, 82, 52, 'haj3', 16, 'rovid')
    m = L.folt([(63, 56), (66, 38), (72, 26), (82, 21), (92, 24), (97, 30), (91, 34), (88, 44), (90, 52), (84, 58), (72, 60)], 'ej', 1)
    L.folt([(62, 62), (64, 40), (72, 36), (78, 48), (84, 60)], 'ej', 0, m); L.folt([(70, 30), (76, 24), (84, 21), (92, 24), (84, 26), (76, 32)], 'ej', 2, m)
    for x, h in ((86, 12), (90, 9)): L.folt([(x, 57), (x, 57 + h)], 'ej', 3)
    ujj(L, [(62, 62), (75, 59), (81, 74), (84, 88), (95, 94), (94, 105), (80, 105), (68, 92), (60, 76)], 'ej', [(58, 64), (67, 72), (76, 93), (94, 102), (94, 108), (68, 106), (58, 78)])

def hatas(L, n):      # borvörös kiskosztüm, szőke melíros bubi, háttal
    lab(L, [(74, 0), (90, 1)], 114)
    L.test([(56, 70), (62, 58), (75, 52), (88, 52), (100, 59), (106, 72), (100, 96), (106, 122), (56, 123), (62, 96)], 'bor',
        [(90, 56), (108, 62), (112, 124), (90, 124), (94, 98)], [(57, 67), (63, 58), (75, 53), (71, 68), (67, 88), (60, 84)],
        [[(80, 66), (82, 66), (82, 123), (79, 123)], [(62, 95), (100, 95), (100, 97), (62, 97)]])
    fej(L, 81, 56, 'melir', -3, 'karen', True)
    L.folt([(68, 56), (74, 51), (88, 51), (94, 56), (88, 60), (74, 60)], 'bor', 1); L.folt([(69, 55), (74, 51), (84, 51), (76, 54)], 'bor', 3)

def apuka(L, n):      # rozsdabarna, cipzáras kapucnis pulóver; megmutatja a telefonját
    e = min(1, n / 3)
    lab(L, [(74, 0), (86, 1)], 114, 'farmer')
    L.test([(58, 58), (68, 48), (85, 47), (95, 55), (100, 72), (99, 96), (96, 118), (60, 119), (57, 96), (55, 76)], 'rozsda',
        [(48, 62), (65, 60), (68, 92), (68, 120), (48, 120)], [(88, 51), (95, 55), (100, 72), (99, 94), (96, 112), (91, 112), (91, 86)],
        [[(58, 111), (98, 110), (98, 112), (58, 113)]])
    fej(L, 82, 52, 'haj4', 10 + 6 * e, 'rovid')
    kapucni(L, 'rozsda', 6)
    kx, ky = 80 + 20 * e, 108 - 11 * e
    ujj(L, [(63, 64), (75, 61), (81, 75), (84, 88), (kx + 2 * e, ky - 6), (kx + 3, ky + 5), (kx - 12 * e - 5, ky + 7), (68, 88), (61, 76)], 'rozsda', [(59, 66), (68, 74), (75, 90), (kx, ky + 1), (kx + 3, ky + 8), (68, ky + 8), (59, 80)])
    if e > .3: L.folt([(kx + 1, ky - 4), (kx + 5, ky - 7), (kx + 8, ky - 3), (kx + 7, ky + 4), (kx + 1, ky + 4)], 'bor_', 2)
    else: kez(L, 80, 108)

def testes(L, n):      # kék kockás ing, kopasz tarkó, háttal; a fejét félrebillenti
    lab(L, [(68, 0), (94, 1)], 112)
    m = L.test([(46, 68), (55, 54), (71, 47), (91, 47), (106, 55), (114, 70), (117, 94), (111, 118), (50, 119), (43, 94)], 'kek',
        [(96, 48), (120, 60), (120, 120), (94, 120), (100, 90)], [(47, 65), (56, 54), (71, 48), (68, 64), (60, 88), (46, 86)])
    kockas(L, m, 'kek', 44, 120, 48, 119, 3)
    fej(L, 79, 50, 'bor_', -8, 'kopasz', True)
    L.folt([(68, 50), (73, 45), (88, 46), (93, 51), (88, 55), (73, 55)], 'kek', 1); L.folt([(69, 49), (73, 45), (86, 46), (76, 48)], 'kek', 3)

NEP = [hosszu, sal, kartyas, pufi, dobozos, oreg, csuklyas, hatas, apuka, testes]

def kocka(f, n): L = Lap(); f(L, n); return L.k
def ring(k, faz):      # lépésnél az egész test együtt billen: soronként tolva, így semmi nem válik le
    o = Image.new('RGBA', k.size); a = math.sin(faz)
    for y in range(160):
        d = round(a * (1.6 * (1 - y / 110) if y < 110 else -1.2 * (y - 110) / 40))
        o.paste(k.crop((0, y, 160, y + 1)), (d, y))
    e = 1 if abs(math.cos(faz)) > .7 else 0
    return o.transform(o.size, Image.AFFINE, (1, 0, 0, 0, 1, -e)) if e else o
def legzes(k):      # a melle fölött minden egy képponttal följebb
    o = k.copy(); o.paste((0, 0, 0, 0), (0, 0, 160, 80)); o.paste(k.crop((0, 1, 160, 80)), (0, 0)); o.paste(k.crop((0, 79, 160, 80)), (0, 79)); return o

if __name__ == '__main__':
    minta = open('art/fejezet1/kollega_kozel.tres').read()
    for f in NEP:
        a = kocka(f, 0); lap = Image.new('RGBA', (4320, 160))
        for i in range(27):
            if 6 <= i <= 15: k = ring(a, (i - 6) / 10 * 2 * math.pi)
            elif 18 <= i <= 23: k = kocka(f, i - 18)
            else: k = legzes(a) if i in (17, 25) else a
            lap.paste(k, (i * 160, 0))
        ut = 'art/intermezzo/liftes_%s' % f.__name__
        lap.save(ut + '.png')
        open(ut + '.tres', 'w').write(minta.replace('art/fejezet1/kollega_kozel.png', ut + '.png'))
    print(len(NEP), 'liftes kész')

# ---------- a tükörkép: ugyanezek az emberek hátulról, a tükör zöldjébe merülve; a régi gömbfejek helyén ----------
def tukor():
    p = 'art/intermezzo/lift_bent.png'; k = Image.open(p).convert('RGB'); q = k.load()
    X0, X1, Y0, Y1 = 166, 313, 48, 151
    keret = {(x, y) for x in range(X0, X1 + 1) for y in range(Y0, Y1 + 1) if sum(q[x, y]) < 75}
    def zold(c): return c[1] > c[0] + 24 and c[2] > c[0] + 24 and c[1] > 55
    for y in range(100, Y1 + 1):      # a régi alakok alól a tükör: az oszlop utolsó zöld színe
        for x in range(X0, X1 + 1):
            if (x, y) not in keret and not zold(q[x, y]): q[x, y] = (24, 62, 80) if 222 <= x <= 261 else (31, 87, 107)
    fenycsik = {(x, y): q[x, y] for x in range(X0, X1 + 1) for y in range(Y0, Y1 + 1) if q[x, y][1] > 140 and x > 230}
    r = Image.new('RGBA', k.size)
    for f, x, y, sotet in ((hatas, 206, 101, .75), (csuklyas, 276, 97, .8), (oreg, 176, 105, .7), (testes, 236, 98, .55), (pufi, 302, 104, .5), (hosszu, 186, 92, .5)):
        a = kocka(f, 0)
        if f in (oreg, hosszu): a = a.transpose(Image.FLIP_LEFT_RIGHT)
        a = a.resize((112, 112), Image.NEAREST); b = a.load()
        for yy in range(112):
            for xx in range(112):
                if b[xx, yy][3]: b[xx, yy] = tuple(round(b[xx, yy][i] * (1 - sotet) * .8 + (20, 58, 76)[i] * (.25 + sotet)) for i in range(3)) + (255,)
        r.paste(a, (x - 56, y), a)
    rr = r.load()
    for x in range(X0, X1 + 1):
        for y in range(Y0, Y1 + 1):
            if (x, y) not in keret and rr[x, y][3]: q[x, y] = rr[x, y][:3]
    for (x, y), c in fenycsik.items(): q[x, y] = c
    k.save(p)

if __name__ == '__main__':
    import sys
    if 'tukor' in sys.argv: tukor()      # csak egyszer, a régi képre
