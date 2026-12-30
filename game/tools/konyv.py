"""A „Mentális test” nyitott lapjai (art/kozben/konyv_<oldal>_<nyelv>.png), ferdén, 960x540-es rácson (Virág, 2026-12-30, a küldött régi pszichológiakönyvek után): zöld vászonkötés, sűrű antikva
félkövér kezdőszavakkal, vastag groteszk fejezetnyitó, raszteres műtermi fényképek (tools/konyv_abra.py), és elöl a védőborító füle meg a régi gazda ceruzás sora. A szöveg a szovegek.gd-ből jön (kv_*);
a bekezdések helyét a scripts/konyv_adat.gd-be írja, onnan tudja a játék, mibe lehet belenagyítani. Futtatás a game/ mappából: python3 tools/konyv.py"""
import json, math, random, re
import numpy as np
from PIL import Image, ImageDraw, ImageFont
H = lambda s: tuple(int(s[i:i + 2], 16) for i in (0, 2, 4)); W, HH, KX, KY, DOL = 960, 540, 480, 266, -0.0454
T = {k: [json.loads('"%s"' % x) for x in (a, b)] for k, a, b in re.findall(r'^\s*"(kv_\w+)":\s*\["((?:[^"\\]|\\.)*)",\s*"((?:[^"\\]|\\.)*)"\]', open('scripts/szovegek.gd').read(), re.M)}
LIB = '/usr/share/fonts/truetype/liberation/Liberation'; F = lambda n, z, _c={}: _c.setdefault((n, z), ImageFont.truetype(f'{LIB}{n}.ttf', z))
R, B, D, G = 'Serif-Regular', 'Serif-Bold', 'Serif-Italic', 'Sans-Bold'
PAP, PAP2, TINTA, PIROS, VASZON = 'e8dcba', 'd6c79e', '2a2220', 'b43a2c', '2f4c38'
YY, XX = np.mgrid[:HH, :W]; dx, dy = XX - KX, YY - KY; LX = np.round(dx + dy * DOL).astype(int); LY = np.round(dy - LX * DOL).astype(int)      # minden képernyőpont helye a lapon
lapon = lambda x, y: (KX + round(x - y * DOL), KY + round(y + x * DOL))
class Lapok:
    def __init__(s, mag, zold=False):
        s.a = np.zeros((HH, W, 4), 'uint8'); s.r = random.Random(mag); s.reg = []; g = np.random.default_rng(mag)
        def t(x, y, w, h, c): m = (LX >= x) & (LX < x + w) & (LY >= y) & (LY < y + h); s.a[m] = H(c) + (255,); return m
        s.t = t; t(-384, -222, 768, 446, VASZON); t(-384, -222, 768, 1, '4c7054'); t(-384, 221, 768, 3, '1c3024')
        for i in range(7): t(-378 + i // 2, -218 + i, 756 - i // 2 * 2, 434 - i, PAP2 if i % 2 else 'bfae84')      # a lapok éle
        t(-375, -216, 750, 430, PAP)
        for w, c in ((26, 'e0d2ae'), (17, 'd3c39b'), (9, 'bba97f'), (3, '8f7c58')): t(-w, -216, w, 430, c); t(0, -216, max(1, w - 6), 430, c)
        for _ in range(26): x = s.r.choice((s.r.randrange(-372, -40), s.r.randrange(30, 310))); t(x, s.r.choice((-216, -215, 211, 212)), s.r.randrange(14, 60), 2, 'dccda4')
    def betuk(s, sz, x, y, n, z, c=TINTA, koz=0, meddig=9999):      # betűnként, hogy a sor kövesse a lap dőlését; y az alapvonal
        f = F(n, z); d = 0
        for ch in sz[:meddig]:
            if ch != ' ':
                m = f.getmask(ch, mode='1'); l, tt, _, _ = f.getbbox(ch, anchor='ls'); X, Y = lapon(x + d, y); q = np.array(m).reshape(m.size[1], m.size[0]) > 0 if m.size[0] else np.zeros((0, 0), bool)
                if q.size: s.a[Y + tt:Y + tt + q.shape[0], X + l:X + l + q.shape[1]][q] = H(c) + (255,)
            d += round(f.getlength(ch)) + koz
        return d
    szel = staticmethod(lambda sz, n, z, koz=0: sum(round(F(n, z).getlength(c)) + koz for c in sz) - koz)
    def kozep(s, sz, x, y, n, z, c=TINTA, koz=0): s.betuk(sz, x - s.szel(sz, n, z, koz) // 2, y, n, z, c, koz)
    def bekezdes(s, k, ny, x, y, w, z=13, sor=16, beh=14, fej=True, c=TINTA, szoveg=None):
        v = szoveg or T[k][ny]; fo, _, to = v.partition('|') if fej else ('', '', v); szavak = [(q, B) for q in fo.split()] + [(q, R) for q in to.split()]; sorok, most, h = [], [], beh; y0 = y
        for q, f in szavak:
            l = s.szel(q, f, z)
            if most and h + l > w: sorok.append((most, h - 4)); most, h = [], 0
            most.append((q, f, l)); h += l + 4
        sorok.append((most, 0))
        for i, (S, hh) in enumerate(sorok):
            xx = x + (beh if i == 0 else 0); res = w - (beh if i == 0 else 0) - sum(q[2] for q in S); n = len(S) - 1; laza = i == len(sorok) - 1 or res > n * 9
            for j, (q, f, l) in enumerate(S): s.betuk(q, xx, y, f, z, c); xx += l + (4 if laza else res // max(n, 1) + (j < res % max(n, 1)))
            y += sor
        s.reg.append([k, x - 5, y0 - sor + 2, x + w + 5, y - sor + 6]); return y
    def foto(s, n, x, y):      # a szürke kép négy tónusban, a ferde lap rácsán pöttyözve
        im = np.array(Image.open(f'tools/forras/flibs_{n}.png')).astype(float) / 255; h, w = im.shape[:2]; m = (LX >= x) & (LX < x + w) & (LY >= y) & (LY < y + h); v = im[(LY[m] - y), (LX[m] - x)]
        K = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]); suru = (K[YY[m] % 4, XX[m] % 4] + .5) / 16; q = np.clip((v[:, 0] - .06) / .82, 0, .999) * 3; i = np.clip(np.floor(q + suru), 0, 3).astype(int)
        TON = np.array([H(TINTA), H('6a5c50'), H('ab9c82'), H('efe6cc')]); VOR = np.array([H('4a1c1a'), H('8e2c26'), H('c8402f'), H('e0604a')]); o = np.where(v[:, 1:2] > .5, VOR[i], TON[i]); s.a[m] = np.concatenate([o, np.full((len(o), 1), 255)], 1).astype('uint8')
        s.reg.append([f'kv_c{n}', x, y, x + w, y + h + 20])
    def pecset(s, x, y, nyelv):
        for q in (0, 5):
            for i in range(900):
                a = i / 900 * 2 * math.pi; X, Y = lapon(x + (74 - q) * math.cos(a), y + (32 - q) * math.sin(a))
                if s.r.random() > .16 + .3 * (math.sin(a * 2 + 1) > .75): s.a[Y, X] = H('5a5f9c' if s.r.random() > .3 else '8486a8') + (255,)
        for i, z in enumerate(T['kv_p1'][nyelv].split('|')): s.kozep(z, x, y + 14 * i - 2, B, 12, '5a5f9c', 1)
    def fej(s, bal, lap, cim): s.betuk(str(lap), -350 if bal else 350 - s.szel(str(lap), R, 13), -190, R, 13); s.kozep(cim.upper(), -198 if bal else 196, -190, R, 12, koz=1)
    def rezkez(s, y):      # a lapot egy kis réz kéz fogja: négy ujj a papíron, a kézelő a könyvön kívül
        im = Image.new('RGBA', (62, 40)); d = ImageDraw.Draw(im); C = lambda q: H(q) + (255,); S_, K_, V_, F_ = map(C, ('6e4a1c', 'a87828', 'd8aa48', 'f6dc8c'))
        d.polygon([(0, 8), (12, 6), (12, 32), (0, 30)], fill=K_); d.polygon([(0, 8), (12, 6), (12, 12), (0, 13)], fill=V_); d.rectangle((12, 4, 15, 34), fill=V_); d.rectangle((14, 4, 15, 34), fill=S_)
        d.polygon([(16, 9), (30, 6), (38, 8), (38, 31), (28, 33), (16, 29)], fill=K_); d.polygon([(16, 9), (30, 6), (38, 8), (38, 13), (18, 15)], fill=V_)
        d.polygon([(24, 8), (33, 1), (42, 0), (44, 3), (36, 7), (31, 11)], fill=V_)      # hüvelykujj
        for i, l in enumerate((58, 61, 59, 53)): y = 8 + i * 6; d.rectangle((32, y, l - 2, y + 4), fill=K_); d.rectangle((32, y, l - 2, y + 1), fill=V_); d.rectangle((l - 1, y + 1, l, y + 3), fill=K_); d.line((l - 7, y, l - 3, y), fill=F_); d.line((34, y + 5, l - 2, y + 5), fill=S_)
        q = np.array(im); X, Y = lapon(-402, y); m = q[..., 3] > 0; arny = s.a[Y + 3:Y + 43, X + 2:X + 64]; f = m & (arny[..., 3] > 0); arny[f, :3] = (arny[f, :3] * .62).astype('uint8'); s.a[Y:Y + 40, X:X + 62][m] = q[m]
    def ment(s, nev): s.rezkez(102 if nev[0] == '0' else 66 if 'a' in nev else 148); Image.fromarray(s.a).save(f'art/kozben/konyv_{nev}.png', optimize=True); return s.reg
def ful(ny):
    s = Lapok(3); t = s.t; t(-375, -216, 296, 430, '6f9478'); t(-375, -216, 296, 1, '94b498'); t(-81, -216, 2, 430, '4c6c54'); t(-79, -216, 3, 430, 'c2b48c')
    c = '1c2a20'; cx = -228; s.t(-346, -186, 236, 2, c); cim = {0: 'MENTÁLIS TEST', 1: 'THE MENTAL BODY'}[ny]; s.kozep(cim, cx, -160, G, 22 if ny == 0 else 20, c); s.kozep('Core Memories', cx, -138, D, 15, c); s.t(-346, -124, 236, 1, c); s.kozep('GUDRUN FLIBS', cx, -104, B, 13, c, 2)
    fo, *bek = T['kv_h0'][ny].split('|'); y = -72; k0 = len(s.reg)
    for b in bek: y = s.bekezdes('kv_h0', ny, -346, y, 236, 14, 18, 0, False, c, b) + 9
    arak = {0: ('Kötve 18 pengő', 'Fűzve 12', 'Elmesélve ingyen'), 1: ('Cloth, 18 pengő', 'Paper, 12', 'By word of mouth, free')}[ny]; s.t(-346, 152, 236, 1, c)
    for i, q in enumerate(arak): s.betuk(q, -346, 170 + i * 15, D, 13, c)
    s.reg = [['kv_h0', -350, -190, -100, 206], ['kv_n1', 60, -190, 340, -70]]; s.pecset(250, 150, ny); return s
def lap_a(n, ny, mag, o):
    s = Lapok(mag); s.foto(n, -350, -178); s.betuk(T[f'kv_c{n}'][ny], -350, 189, D, 14); return szoveg(s, f'{n}a', ny, False, o + 1, n)
def szoveg(s, k, ny, bal, lap, n):
    x = -350 if bal else 46; cim = {0: 'Mentális test', 1: 'The Mental Body'}[ny]; s.fej(bal, lap, cim); y = -158; s.kozep(T[f'kv_t{k}'][ny].upper(), x + 152, y, B, 15, koz=2); s.t(x + 137, y + 9, 30, 1, TINTA); y += 32; i = 1
    while f'kv_{k}{i}' in T: y = s.bekezdes(f'kv_{k}{i}', ny, x, y, 304, 12 if ny else 13, 14 if ny else 16) + 4; i += 1
    s.veg = y; return s
def lap_b(n, ny, mag, o, fej):
    s = szoveg(Lapok(mag), f'{n}b', ny, True, o + 2, n); f = T[f'kv_f{n}'][ny]; x = 40; y = -150; sor = []; z = 34      # a túloldalon a következő fejezet, vastag groteszk címmel
    for q in f.split():
        if sor and s.szel(' '.join(sor + [q]), G, z, -1) > 306: s.betuk(' '.join(sor), x, y, G, z, koz=-1); y += 37; sor = []
        sor.append(q)
    s.betuk(' '.join(sor), x, y, G, z, koz=-1); s.reg.append([f'kv_f{n}', x - 4, -186, 350, y + 12]); s.bekezdes(f'kv_e{n}', ny, x, y + 34, 306, beh=0); s.betuk(fej, x - 4, 92, G, 128, PIROS, -4); t = T[f'kv_k{n}'][ny].split('|'); y = 126; s.t(x, 108, 306, 1, TINTA)
    for i in range(0, len(t), 2):
        s.betuk(t[i], x, y, R, 14); s.betuk(t[i + 1], x + 306 - s.szel(t[i + 1], R, 14), y, R, 14); y += 20
    s.reg.append([f'kv_k{n}', x - 4, 112, 350, y - 12]); return s
if __name__ == '__main__':
    ADAT = {}
    for ny, l in enumerate(('hu', 'en')):
        for nev, s in [('0', ful(ny))] + [(f'{n}a', lap_a(n, ny, n * 2 + 10, o)) for n, o in ((1, 40), (2, 96), (3, 170))] + [(f'{n}b', lap_b(n, ny, n * 2 + 11, o, f)) for n, o, f in ((1, 40, '3'), (2, 96, '6'), (3, 170, '10'))]:
            ADAT[f'{nev}_{l}'] = s.ment(f'{nev}_{l}')
            if hasattr(s, 'veg'): print(nev, l, s.veg)
    for i in range(3): Lapok(40 + i).ment(f'ures{i + 1}')      # üres lapok a végén: ide ír Bluem
    open('scripts/konyv_adat.gd', 'w').write('class_name KonyvAdat\n# A könyv bekezdéseinek helye a lapon: [kulcs, bal, felső, jobb, alsó], a gerinctől és a lap közepétől mérve. A tools/konyv.py írja ki.\nconst R := {\n' + ''.join('\t"%s": %s,\n' % (k, json.dumps(v)) for k, v in ADAT.items()) + '}\n')
