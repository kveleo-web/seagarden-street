"""A kocsi közelképei a Virág küldötte GPT-lapról (2026-12-29: „ez legyen konkrétan”): papa, nagyi és az őr.
A formák, a színek és a vonások a lapéi; csak a játék képpontrácsára kerülnek (kétszeres képpont), és az apró dolgok (szem, gomb, virág) szabályosak lesznek.
Futtatás a game/ mappából: python3 -I tools/gpt_kozel.py <portrek.png> -> art/auto/papa_kozel.png, nagyi_kozel.png, hatar_or_kozel.png
Utána: szorny_kozel.py (az őr cellája)."""
import os, sys
import numpy as np
from PIL import Image, ImageFilter
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import portre_hatter
# kivágás, aztán a színek mintapontjai a lapon; „kis”: ezeket kivesszük, és szabályosan rakjuk vissza
LAP = {
 'papa': ((130, 34, 460, 484), dict(kalap=(240, 90), kalaps=(350, 100), szalag=(290, 139), bor=(230, 235), borar=(300, 270), nyak=(290, 322), haj=(320, 195), hajs=(368, 200), pul=(230, 420), puls=(420, 430), gall=(270, 355), szem=(208, 214), szold=(208, 195), orr=(178, 245), szaj=(188, 271))),
 'nagyi': ((580, 48, 955, 484), dict(haj=(680, 120), hajv=(790, 74), hajs=(882, 190), bor=(720, 245), borar=(840, 200), nyak=(770, 305), gall=(725, 345), galls=(815, 345), ruha=(680, 405), ruhas=(900, 460), keret=(703, 200), szold=(725, 175), orr=(770, 232), szaj=(770, 260), szem=(728, 197), gomb=(770, 389), virag=(661, 377))),
 'or': ((1060, 40, 1470, 484), dict(sapka=(1230, 90), sapkav=(1190, 68), sapkas=(1350, 100), ellen=(1270, 138), haj=(1192, 178), jel=(1270, 103), bor=(1240, 240), borar=(1338, 240), nyak=(1270, 305), szold=(1233, 178), szem=(1234, 198), orr=(1272, 224), bajusz=(1270, 248), szaj=(1270, 270), gall=(1240, 340), nykend=(1270, 420), kabat=(1200, 440), hajt=(1212, 335), kabats=(1410, 440))),
}
def kiold(A, nev, c, kis=()):
    (x0, y0, x1, y1), P = LAP[nev]
    pal = {k: np.median(A[y - 2:y + 3, x - 2:x + 3, :3].reshape(-1, 3), 0) for k, (x, y) in P.items()}
    K = [k for k in pal]; Q = np.array([pal[k] for k in K]); a = A[y0:y1, x0:x1]; m = a[..., 3] > 150
    l = np.where(m, ((a[..., None, :3] - Q) ** 2).sum(-1).argmin(-1), -1)
    W, H = int((x1 - x0) / c), int((y1 - y0) / c); r = np.full((H, W), -1)
    for y in range(H):
        for x in range(W):
            q = l[int(y * c):int((y + 1) * c), int(x * c):int((x + 1) * c)]; v, n = np.unique(q, return_counts=True)
            r[y, x] = v[n.argmax()]
    i = {k: n for n, k in enumerate(K)}
    for _ in range(3):      # magányos pötty: a szomszédaié
        u = r.copy()
        for y in range(1, H - 1):
            for x in range(1, W - 1):
                q = [r[y - 1, x], r[y + 1, x], r[y, x - 1], r[y, x + 1]]
                if r[y, x] not in q:
                    v, n = np.unique(q, return_counts=True)
                    if n.max() >= 2: u[y, x] = v[n.argmax()]
        r = u
    return r, i, {k: tuple(int(round(t)) for t in v) + (255,) for k, v in pal.items()}
def racs(nev, c, x, y): return round((x - LAP[nev][0][0]) / c), round((y - LAP[nev][0][1]) / c)
def kepe(r, i, pal):
    o = np.zeros(r.shape + (4,), np.uint8)
    for k, n in i.items(): o[r == n] = pal[k]
    return Image.fromarray(o)
def folt(r, i, regi, uj, doboz):      # egy vonást kitöröl
    x0, y0, x1, y1 = doboz; q = r[y0:y1, x0:x1]
    for k in regi: q[q == i[k]] = i[uj]
def teg(r, n, x, y, w, h): r[y:y + h, x:x + w] = n

def rajz(A, nev, c):
    r, i, pal = kiold(A, nev, c)
    reg = {'or': (322, ('sapka', 'sapkav', 'sapkas', 'ellen'), ('kabat', 'hajt', 'kabats')), 'papa': (283, ('borar',), ('nyak',))}
    if nev in reg:      # közeli árnyalatok: a kabát csak kabát, az arc árnyéka csak egy szín
        y0, F, L = reg[nev]; h = round((y0 - LAP[nev][0][1]) / c)
        for q, rossz, jo in ((r[:h], L, F), (r[h:], F, L)):
            Z = np.isin(q, [i[k] for k in rossz])
            if nev == 'or' and jo is L: Z |= np.isin(q, [i['hajt'], i['kabat'], i['kabats'], i['haj']])
            for y, x in zip(*np.nonzero(Z)):
                if nev == 'papa': q[y, x] = i[jo[0]]; continue
                X = x * c + LAP[nev][0][0]; Y = (y + (h if jo is L else 0)) * c + LAP[nev][0][1]
                if jo is F: q[y, x] = i['sapkas' if X > 1340 else 'sapka']
                else: q[y, x] = i['kabats' if X > 1360 or (X > 1290 and Y < 350 + (X - 1290) * .75) else 'hajt' if 1195 < X < 1250 and Y < 366 and X > 1180 + (Y - 320) * .4 else 'kabat']
    if nev == 'nagyi':      # a haj és a ruha árnyéka közel áll egymáshoz: a gallér fölött csak haj lehet, lejjebb csak ruha
        h = round((330 - 48) / c); f = r[:h]; f[(f == i['ruha']) | (f == i['ruhas'])] = i['hajs']
        a = round((690 - 580) / c); b = round((850 - 580) / c); f = r[round((293 - 48) / c):h, a:b]; f[np.isin(f, [i[k] for k in ('bor', 'borar', 'nyak')])] = i['nyak']
        f = r[round((236 - 48) / c):round((282 - 48) / c), a:round((826 - 580) / c)]; f[f == i['borar']] = i['bor']
    G = lambda x, y: racs(nev, c, x, y); M = lambda v: max(1, round(v / c))
    def vonas(k, lista, torol=True):      # (közép x, közép y, szélesség, magasság) a lapon; minden vonás egy téglalap, ahogy ott is
        for x, y, w, h in lista:
            ww, hh = M(w), M(h); gx, gy = round((x - LAP[nev][0][0]) / c - ww / 2), round((y - LAP[nev][0][1]) / c - hh / 2)
            teg(r, i[k], gx, gy, ww, hh)
    def tisztit(uj, x0, y0, x1, y1, hagy=()):
        a, b = G(x0, y0); e, f = G(x1, y1); q = r[b:f, a:e]; q[~np.isin(q, [i[k] for k in hagy + (uj,)])] = i[uj]
    if nev == 'papa':
        tisztit('bor', 188, 186, 262, 225); tisztit('bor', 172, 236, 200, 252); tisztit('bor', 172, 262, 215, 280)
        vonas('szold', [(209, 195, 33, 9)]); vonas('szem', [(208, 214, 19, 9)]); vonas('orr', [(179, 245, 18, 9)]); vonas('szaj', [(188.5, 271.5, 37, 9)])
    if nev == 'nagyi':
        tisztit('bor', 696, 168, 836, 270, ('borar',))
        for x in (725, 808.5):      # keret, szemöldök, szem: a két oldal egyforma
            vonas('keret', [(x, 199, 58, 40)])
            a, b = round((x - 580) / c - M(58) / 2), round((199 - 48) / c - M(40) / 2); teg(r, i['bor'], a + 2, b + 2, M(58) - 4, M(40) - 4)
            r[[b, b, b + M(40) - 1, b + M(40) - 1], [a, a + M(58) - 1, a, a + M(58) - 1]] = i['bor']
            vonas('szold', [(x + (0 if x < 770 else 0), 174.5, 33, 8)]); vonas('szem', [(x + 3 if x < 770 else x, 197, 20, 9)])
        vonas('keret', [(767, 194, 26, 7)]); vonas('orr', [(770, 232, 26, 9)]); vonas('szaj', [(770, 260, 41, 9)])
        a, b = G(592, 366); q = r[b:, a:]; x0 = G(851, 0)[0]
        for y in range(b, r.shape[0]):
            for x in range(r.shape[1]):
                if r[y, x] in (i['virag'], i['gomb'], i['orr'], i['szaj'], i['szold'], i['hajv'], i['haj'], i['hajs']) or (r[y, x] in (i['gall'], i['galls'], i['keret']) and y > G(0, 372)[1]) or (y > G(0, 372)[1] and r[y, x] >= 0): r[y, x] = i['ruhas'] if x >= x0 else i['ruha']
        vonas('gomb', [(770, y, 9, 9) for y in (389, 429, 464)])
        for x, y in ((661, 383), (640, 431), (687, 462), (719, 413), (817, 400), (835, 455), (885, 399), (915, 445)):
            gx, gy = G(x, y)
            for u, v in ((-1, -3), (-1, 1), (-3, -1), (1, -1)): teg(r, i['virag'], gx + u, gy + v, 2, 2)
    if nev == 'or':
        tisztit('bor', 1210, 172, 1330, 205, ('borar',)); tisztit('bor', 1225, 236, 1318, 280, ('borar',))
        vonas('szold', [(1233, 178.5, 33, 9), (1308, 178.5, 33, 9)]); vonas('szem', [(1234, 198, 20, 9), (1308, 198, 20, 9)]); vonas('orr', [(1272.5, 224, 26, 8)])
        vonas('bajusz', [(1270.5, 251, 80, 11), (1270.5, 243, 57, 11)]); vonas('szaj', [(1271, 270.5, 32, 9)])
    return kepe(r, i, pal)

def hosszan(im, h):      # a mellkas a kép aljáig fut
    o = Image.new('RGBA', (im.width, max(h, im.height))); o.paste(im, (0, 0))
    if h > im.height: o.paste(im.crop((0, im.height - 1, im.width, im.height)).resize((im.width, h - im.height), 0), (0, im.height))
    return o
if __name__ == '__main__':
    kep = Image.open(sys.argv[1]).convert('RGBA'); al = kep.getchannel('A'); kep = kep.convert('RGB').filter(ImageFilter.MedianFilter(5)); kep.putalpha(al); A = np.asarray(kep).astype(float)      # a lap finom zaja nélkül
    for nev, x, y in (('papa', 74, 8), ('nagyi', 67, 8)):      # 240×135-ös rács
        bg = portre_hatter.kocsi(); f = hosszan(rajz(A, nev, 3.55), 135 - y).crop((0, 0, 400, 135 - y)); bg.alpha_composite(f, (x, y))
        bg.resize((480, 270), 0).save(f'art/auto/{nev}_kozel.png', optimize=True)
    f = rajz(A, 'or', 5.6); f = f.resize((f.width * 2, f.height * 2), 0); f = hosszan(f, 181); o = Image.new('RGBA', (200, 200)); o.paste(f, (100 - f.width // 2, 19)); o.save('art/auto/hatar_or_kozel.png')
