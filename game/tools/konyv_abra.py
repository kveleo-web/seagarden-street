"""A „Mentális test” fényképei (tools/forras/flibs_{1,2,3}.png): kitalált húszas évekbeli műtermi fotók, kiszámolt térben, egyetlen reflektorral (Virág, 2026-12-30, a küldött régi könyvek után).
1: a várószoba, csúcsidőben; 2: sakk a harmadikon; 3: a kedves olvasó, oldalnézetben. Szürke kép + piros átnyomás (R csatorna: fény, G: piros folt). A rasztert a konyv.py teszi rá, a ferde lap rácsán. Futtatás a game/ mappából."""
import sys, numpy as np
from PIL import Image
W, HH = 300, 348; V = lambda *a: np.array(a, float); norm = lambda v: v / np.maximum(np.linalg.norm(v, axis=-1, keepdims=True), 1e-9); ln = lambda v: np.linalg.norm(v, axis=-1)
def gomb(p, c, r): return ln(p - V(*c)) - r
def ell(p, c, r): q = (p - V(*c)); r = V(*r); k0 = ln(q / r); k1 = ln(q / (r * r)); return k0 * (k0 - 1) / np.maximum(k1, 1e-6)
def kap(p, a, b, r, r2=None):
    a, b = V(*a), V(*b); pa, ba = p - a, b - a; h = np.clip((pa @ ba) / (ba @ ba), 0, 1); return ln(pa - h[..., None] * ba) - (r if r2 is None else r + (r2 - r) * h)
def hen(p, c, r, h): q = p - V(*c); dx = np.hypot(q[..., 0], q[..., 2]) - r; dy = np.abs(q[..., 1]) - h; return np.minimum(np.maximum(dx, dy), 0) + np.hypot(np.maximum(dx, 0), np.maximum(dy, 0))
def doboz(p, c, b, r=0.0): q = np.abs(p - V(*c)) - V(*b) + r; return ln(np.maximum(q, 0)) + np.minimum(q.max(-1), 0) - r
def gyuru(p, c, R, r): q = p - V(*c); return np.hypot(np.hypot(q[..., 0], q[..., 2]) - R, q[..., 1]) - r
def sima(a, b, k): h = np.clip(.5 + .5 * (b - a) / k, 0, 1); return b + (a - b) * h - k * h * (1 - h)
def ford(p, t, o=(0, 0, 0)):      # z tengely körül
    c, s = np.cos(t), np.sin(t); q = p - V(*o); return np.stack([c * q[..., 0] + s * q[..., 1], -s * q[..., 0] + c * q[..., 1], q[..., 2]], -1) + V(*o)
def fordy(p, t, o=(0, 0, 0)):
    c, s = np.cos(t), np.sin(t); q = p - V(*o); return np.stack([c * q[..., 0] - s * q[..., 2], q[..., 1], s * q[..., 0] + c * q[..., 2]], -1) + V(*o)
def szek(p, x, z, t=0.0):
    p = fordy(p - V(x, 0, z), t); d = hen(p, (0, .92, 0), .46, .035)
    for a in (-1, 1): d = np.minimum(d, np.minimum(kap(p, (a * .33, .9, .3), (a * .42, 0, .4), .035), kap(p, (a * .36, 1.75, -.42), (a * .4, 0, -.46), .035)))
    q = p - V(0, 1.75, -.42); iv = np.where(q[..., 1] > 0, np.hypot(np.hypot(q[..., 0], q[..., 1]) - .36, q[..., 2]) - .035, 9); d = np.minimum(d, iv)
    iv2 = np.where(q[..., 1] > -.1, np.hypot(np.hypot(q[..., 0], q[..., 1] + .1) - .2, q[..., 2]) - .025, 9); d = np.minimum(d, iv2); d = np.minimum(d, np.minimum(kap(p, (.2, 1.65, -.42), (.2, .95, -.4), .025), kap(p, (-.2, 1.65, -.42), (-.2, .95, -.4), .025)))
    return np.minimum(d, hen(p, (0, .45, 0), .36, .015) + 0) if False else d
def kep(jel, szem, cel, nap, zoom, hatter=None, ss=2, padlo=lambda x, z: np.where((np.floor(x / 1.7) + np.floor(z / 1.7)) % 2 == 0, .16, .5)):
    w, h = W * ss, HH * ss; szem, cel = V(*szem), V(*cel); f = norm(cel - szem); r = norm(np.cross(f, V(0, 1, 0))); u = np.cross(r, f)
    x, y = np.meshgrid((np.arange(w) + .5 - w / 2) / h, -(np.arange(h) + .5 - h / 2) / h); d = norm(f * zoom + x[..., None] * r + y[..., None] * u).reshape(-1, 3)
    n = len(d); t = np.zeros(n); el = np.ones(n, bool); anyag = np.full(n, -1); nap = norm(V(*nap)); 
    tp = np.where(d[:, 1] < -1e-4, -szem[1] / np.minimum(d[:, 1], -1e-4), 1e9)
    for _ in range(90):
        i = np.flatnonzero(el); 
        if not len(i): break
        q, m = jel(szem + d[i] * t[i, None]); talal = q < .002; anyag[i[talal]] = m[talal]; el[i[talal]] = False; t[i] += np.where(talal, 0, np.minimum(q * .85, 1.5)); el[i[t[i] > np.minimum(tp[i], 40)]] = False
    foldon = (anyag < 0) & (tp < 40); t[foldon] = tp[foldon]; p = szem + d * t[:, None]; nm = np.tile(V(0, 1, 0), (n, 1)); i = np.flatnonzero(anyag >= 0); e = .002
    nm[i] = norm(np.stack([jel(p[i] + V(*(e if k == j else 0 for k in range(3))))[0] - jel(p[i] - V(*(e if k == j else 0 for k in range(3))))[0] for j in range(3)], -1))
    lat = (anyag >= 0) | foldon; arny = np.ones(n); i = np.flatnonzero(lat & ((nm @ nap) > 0)); s = np.full(len(i), .03); o = p[i] + nm[i] * .01; res = np.ones(len(i))
    for _ in range(60): q, _m = jel(o + nap * s[:, None]); res = np.minimum(res, np.clip(28 * q / s, 0, 1)); s += np.clip(q, .015, .6)
    arny[i] = res; vil = np.clip(nm @ nap, 0, 1) * arny; ko = .5 + .5 * nm[:, 1]; alap = np.choose(np.clip(anyag, 0, 5), ANY); alap = np.where(foldon, padlo(p[:, 0], p[:, 2]), alap)
    refl = 2 * (nm * -d).sum(1, keepdims=True) * nm + d; cs = np.clip(refl @ nap, 0, 1) ** 28 * arny * np.where(anyag >= 0, .5, .06); perem = np.clip(1 + (nm * d).sum(1), 0, 1) ** 3 * np.where(anyag >= 0, .22, 0)
    c = alap * (vil * 1.02 + ko * .17) + cs + perem; piros = (anyag == 5).astype(float)
    if hatter: hc, hp = hatter(x.ravel(), y.ravel()); c = np.where(lat, c, hc); piros = np.where(lat, piros, hp)
    g = lambda q: q.reshape(h, w).reshape(HH, ss, W, ss).mean((1, 3)); return g(np.clip(c, 0, 1) ** .72), g(piros)
ANY = [.1, .86, .5, .28, .95, .5]      # 0 fekete szövet, 1 világos, 2 fa, 3 sötét fa, 4 fehér, 5 piros átnyomás
def unio(*L): D = np.stack([a for a, _ in L]); i = D.argmin(0); return D.min(0), np.array([m for _, m in L])[i]
def varo(p):
    q = p - V(0, 0, .02)
    torzs = sima(kap(q, (0, 1.2, -.05), (0, 1.95, -.12), .36, .3), ell(q, (0, 2.0, -.12), (.52, .2, .24)), .16)
    ol = sima(torzs, doboz(q, (0, 1.05, .2), (.36, .12, .36), .1), .15); alj = doboz(q, (0, .68, .52), (.38, .42, .07), .06); test = sima(ol, alj, .1)
    for a in (-1, 1): test = np.minimum(test, sima(kap(q, (a * .5, 1.98, -.1), (a * .62, 1.42, .06), .14, .12), kap(q, (a * .62, 1.42, .06), (a * .26, 1.22, .55), .12, .1), .05))
    nyak = np.maximum(hen(q, (0, 2.2, -.1), .2, .13), -hen(q, (0, 2.3, -.1), .155, .2)); kez = np.minimum(gomb(q, (.24, 1.21, .6), .001), 9)
    mand = np.minimum(kap(q, (.29, 1.235, .5), (.23, 1.21, .62), .105), kap(q, (-.29, 1.235, .5), (-.23, 1.21, .62), .105))
    h = ford(q, .12, (0, 2.95, -.1)); kal = np.minimum(np.maximum(ell(h, (0, 2.86, -.1), (.27, .3, .3)), 2.86 - h[..., 1]), hen(h, (0, 2.86, -.1), .43, .02)); sziv = kap(q, (.05, 2.52, .12), (.2, 2.48, .42), .032)
    sz = np.minimum(np.minimum(szek(p, -1.75, .1, .25), szek(p, 1.75, -.1, -.35)), szek(p, 0, 0)); bot = np.minimum(kap(p, (.95, .02, .75), (.83, 1.45, .4), .028), kap(p, (.83, 1.45, .4), (.7, 1.45, .4), .034))
    return unio((test, 0), (np.minimum(nyak, mand), 4), (kal, 5), (sziv, 2), (sz, 3), (bot, 1))
def figura(p, x, z, nagy=1.0): q = (p - V(x, 1.42, z)) / nagy; return np.minimum(np.minimum(kap(q, (0, .04, 0), (0, .2, 0), .035, .05), gomb(q, (0, .3, 0), .042)), hen(q, (0, .335, 0), .055, .006)) * nagy
def sakk(p):
    def test(q, m):      # esztergált bábu: talp, derék, gallér
        y = q[..., 1]; r = np.hypot(q[..., 0], q[..., 2]); prof = .17 + .3 * np.exp(-((y - .35) / .42) ** 2) + .05 * np.exp(-((y - m) / .2) ** 2); d = np.maximum((r - prof) * .7, np.maximum(-y, y - m)); return sima(np.minimum(hen(q, (0, .1, 0), .5, .1) - .02, gyuru(q, (0, m, 0), .2, .07)), d, .06)
    a = ford(p - V(-1.45, 0, 0), -.13); gy = np.minimum(test(a, 2.0), gomb(a, (0, 2.38, 0), .36))
    b = ford(p - V(1.45, 0, 0), .11); ve = np.minimum(test(b, 2.55), np.maximum(kap(b, (0, 2.6, 0), (0, 3.1, 0), .16, .36), b[..., 1] - 3.12))
    for k in range(8): t = k * np.pi / 4; ve = np.minimum(ve, gomb(b, (.33 * np.cos(t), 3.16, .33 * np.sin(t)), .075))
    ve = np.minimum(ve, gomb(b, (0, 3.22, 0), .13)); asz = np.minimum(np.minimum(hen(p, (0, 1.33, 0), .82, .035), kap(p, (0, 1.3, 0), (0, .1, 0), .06)), hen(p, (0, .05, 0), .42, .05)); tab = doboz(p, (0, 1.395, 0), (.42, .025, .42))
    negy = (np.floor(p[..., 0] / .14) + np.floor(p[..., 2] / .14)) % 2; nep = np.minimum.reduce([figura(p, x, z, .95) for x, z in ((-.21, .21), (-.35, -.07), (.07, .07), (.21, -.21), (.35, .21), (-.07, -.35))])
    D, m = unio((gy, 1), (ve, 0), (asz, 3), (tab, 4), (nep, 5)); return D, np.where((m == 4) & (negy == 0), 0, m)
def fej(p):
    q = p - V(0, 0, 0); kop = sima(ell(q, (-.12, 2.55, 0), (1.0, .95, .74)), ell(q, (.3, 1.95, 0), (.62, .72, .5)), .3); orr = sima(kop, kap(q, (.86, 2.28, 0), (1.12, 1.98, 0), .06, .12), .14); szaj = sima(orr, ell(q, (.86, 1.68, 0), (.12, .06, .18)), .06); szaj = sima(szaj, ell(q, (.84, 1.52, 0), (.11, .06, .16)), .05)
    all_ = sima(szaj, ell(q, (.72, 1.27, 0), (.2, .16, .2)), .12); nyak = sima(all_, kap(q, (-.3, 1.7, 0), (-.42, .2, 0), .44, .5), .16); szem = gomb(q, (.8, 2.28, .3), .2); arc = sima(nyak, -szem, .0001) if False else np.maximum(nyak, -gomb(q, (.94, 2.26, .36), .2)); ful = np.minimum(arc, np.maximum(gyuru(ford(np.stack([q[..., 0], q[..., 2], q[..., 1]], -1), 0), (-.18, .68, 2.12), .17, .055), -9))
    also = np.maximum(ful, q[..., 1] - 2.62); ureg = np.maximum(also, -ell(q, (-.12, 2.62, 0), (.86, .5, .6)))
    f = ford(p, .34, (-1.0, 2.62, 0)) - V(0, .16, 0); fed = np.maximum(ell(f, (-.12, 2.55, 0), (1.0, .95, .74)), 2.62 - f[..., 1]); fed = np.maximum(fed, -ell(f, (-.12, 2.58, 0), (.9, .85, .64)))
    talp = doboz(p, (-.4, .1, 0), (.95, .1, .75)); lep = np.full(p.shape[:-1], 9.0)
    for k in range(13): lep = np.minimum(lep, doboz(p, (-.1 + k * .155, 2.55 - k * .2, .82 + .02 * k), (.1, .018, .16)))      # lépcső a halántéktól a földig
    kor = kap(p, (-.1, 2.95, .97), (1.76, .55, 1.2), .012); em = lambda x, y, z: np.minimum(np.minimum(kap(p, (x, y + .06, z), (x, y + .3, z), .05, .075), gomb(p, (x, y + .44, z), .065)), np.minimum(hen(p, (x, y + .5, z), .1, .012), hen(p, (x, y + .54, z), .06, .05)))
    k = 6; ember = em(-.1 + k * .155, 2.57 - k * .2, .92); tas = doboz(p, (-.1 + k * .155 + .13, 2.57 - k * .2 + .06, .95), (.09, .06, .035)); lamp = np.minimum(kap(p, (-.35, 2.2, 0), (-.35, 2.95, 0), .02), np.maximum(kap(p, (-.35, 3.02, 0), (-.35, 2.86, 0), .06, .17), 2.88 - p[..., 1])); agy = 9
    return unio((np.minimum(ureg, fed), 1), (talp, 3), (np.minimum(lep, kor), 0), (np.minimum(ember, tas), 0), (lamp, 5))
def ir(n, c, piros): Image.merge('RGB', [Image.fromarray((np.clip(a, 0, 1) * 255).astype('uint8')) for a in (c, piros, c * 0)]).save(f'tools/forras/flibs_{n}.png', optimize=True)
if __name__ == '__main__':
    k = sys.argv[1] if len(sys.argv) > 1 else '123'
    if '1' in k:
        c, p = kep(varo, (2.7, 5.1, 6.6), (.05, 1.32, .1), (-.62, .75, .5), 1.38); y, x = np.mgrid[:HH, :W]      # füst: a szivartól fölfelé, egyre tágabb hullámban
        ir(1, c, p)
    if '2' in k: c, p = kep(sakk, (-1.6, 4.6, 8.2), (0, 1.45, 0), (.7, .8, .35), 1.7); ir(2, c, p)
    if '3' in k: c, p = kep(fej, (1.4, 2.5, 8.4), (.25, 1.95, 0), (.62, .62, .62), 1.72, lambda x, y: (np.where(np.hypot(x - .06, y - .1) < .36, .97, .8 + .1 * y), (np.hypot(x - .06, y - .1) < .36) * 1.)); ir(3, c, p)
