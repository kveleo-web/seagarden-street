"""A lakás két száma (Virág, 2026-12-30: „progmetál és triphop soundtrack”): saját szerzemény, szintetizálva, sztereó, varrat nélkül körbejár.
python3 tools/lakas_zene.py [triphop|progmetal]   -> hang/lakas_triphop.ogg, hang/lakas_progmetal.ogg"""
import sys, subprocess, numpy as np
from scipy.signal import butter, sosfilt, fftconvolve
R = 32000; g = np.random.default_rng(11); hz = lambda m: 440 * 2 ** ((m - 69) / 12); ido = lambda s: np.arange(int(s * R)) / R
def sz(x, t, f, n=2): return sosfilt(butter(n, f, t, fs=R, output='sos'), x)
class Sav:      # a körbeérő farok a szám elejére kerül, így nincs varrat
    def __init__(s, utes, b): s.b = 60 / b; s.n = int(utes * s.b * R); s.x = np.zeros((2, s.n + 6 * R))
    def be(s, u, y, v=1., p=0.):
        i = int(u * s.b * R); y = np.asarray(y)[:s.x.shape[1] - i]; s.x[0, i:i + len(y)] += y * v * np.cos((p + 1) * np.pi / 4); s.x[1, i:i + len(y)] += y * v * np.sin((p + 1) * np.pi / 4)
    def kor(s): y = s.x[:, :s.n].copy(); f = s.x[:, s.n:]; y[:, :f.shape[1]] += f; return y
def ter(y, s, v, hol=2600):      # lágy terem: lecsengő zaj, tompítva
    n = int(s * R); o = []
    for c in (0, 1): ir = sz(g.normal(0, 1, n), 'low', hol, 1) * np.exp(-ido(s)[:n] * 5.5 / s); o.append(fftconvolve(np.tile(y[c], 2), ir / np.sqrt((ir ** 2).sum()))[len(y[c]):2 * len(y[c])] * v)
    return y + np.array(o)
def dob(k, laza=1.):
    t = ido(.5 if k != 'c' else 2.2)
    if k == 'k': return np.tanh(1.5 * np.sin(2 * np.pi * np.cumsum(46 + 95 * np.exp(-t * 38)) / R) * np.exp(-t * 9 * laza)) + sz(g.normal(0, 1, len(t)), 'high', 1500) * np.exp(-t * 300) * .15
    if k == 's': return sz(g.normal(0, 1, len(t)), 'band', [900, 7000]) * np.exp(-t * 15 * laza) * .9 + np.sin(2 * np.pi * np.cumsum(178 + 60 * np.exp(-t * 60)) / R) * np.exp(-t * 20) * .7
    if k == 'h': return sz(g.normal(0, 1, len(t)), 'high', 7500) * np.exp(-t * 65) * .5
    if k == 'o': return sz(g.normal(0, 1, len(t)), 'high', 6500) * np.exp(-t * 11) * .4
    if k == 'c': return sz(g.normal(0, 1, len(t)), 'high', 4200) * np.exp(-t * 2.4) * .5
    return sum(np.sin(2 * np.pi * f * t) for f in (523, 787, 1210, 1893)) * np.exp(-t * 7) * .12 + sz(g.normal(0, 1, len(t)), 'high', 6000) * np.exp(-t * 40) * .15      # cin kupola
def zongi(m, s, e=1.):      # villanyzongora
    t = ido(s); f = hz(m); return (np.sin(2 * np.pi * f * t + (1.1 * e) * np.exp(-t * 3.5) * np.sin(2 * np.pi * f * t)) + .18 * np.sin(2 * np.pi * f * 14 * t) * np.exp(-t * 22)) * np.exp(-t * .9) * np.minimum(1, t * 260) * np.minimum(1, (s - t) * 14)
def husr(m, s, f0=.997, fe=.5, seb=2600):      # pengetett húr (Karplus–Strong)
    p = R / hz(m) - .5; n = int(p); fr = p - n; L = int(s * R); b = sz(g.uniform(-1, 1, n + 2), 'low', seb, 1); y = np.zeros(L + n + 2); y[:n + 2] = b
    for a in range(n + 2, L + n + 2, n): e = min(n, L + n + 2 - a); k = np.arange(a, a + e); d = (1 - fr) * y[k - n] + fr * y[k - n - 1]; d2 = (1 - fr) * y[k - n - 1] + fr * y[np.maximum(k - n - 2, 0)]; y[k] = f0 * (fe * d + (1 - fe) * d2)
    y = y[n + 2:]; t = np.arange(len(y)) / R; return y * np.minimum(1, (len(y) / R - t) * 60)
def triphop():
    z = Sav(64, 80); SW = .085      # 16 ütem, lomha, hátul ülő dob
    A = [(38, [53, 57, 60, 64]), (34, [53, 57, 60, 62]), (31, [53, 58, 62, 65]), (33, [55, 58, 61, 65])]      # Dm9, B7, Gm9, A7b9
    wah = Sav(64, 80); dobok = Sav(64, 80)
    for i in range(16):
        u = i * 4; b, h = A[i // 1 % 4]; csend = i in (7, 15)
        for j, m in enumerate(h):
            for o, l, v in ((0, 2.6, .17), (2.62, 1.2, .1)): z.be(u + o + j * .012, zongi(m, l * z.b, .9), v, (-.35, -.1, .15, .35)[j])
        t = ido(3.9 * z.b)      # mély, csúszó basszus
        for o, m, l in ((0, b, 1.3), (1.75, b, .5), (2.5, b + 7 if i % 2 else b + 12, .6), (3.25, b - 2 if i % 4 == 1 else b + 3, .65)):
            t = ido(l * z.b); z.be(u + o, np.tanh(1.3 * np.sin(2 * np.pi * np.cumsum(hz(m) * (1 - .06 * np.exp(-t * 30))) / R)) * np.minimum(1, t * 120) * np.minimum(1, (l * z.b - t) * 40), .34)
        if i >= 2 and not csend:
            for o, v in ((0, 1), (.75, .45), (2.25 + SW, .85), (2.75 if i % 2 else 3.75, .4)): dobok.be(u + o, dob('k'), .55 * v)
            for o, v in ((1.03, 1), (3.03, 1), (1.75 + SW, .16), (2.5 + SW, .13), (3.75 + SW / 2, .2)): dobok.be(u + o, dob('s'), .42 * v, .08)
            for j in range(8): dobok.be(u + j * .5 + (SW if j % 2 else 0), dob('o' if j == 7 and i % 4 == 1 else 'h'), .2 * (1 if j % 2 == 0 else .6), .3)
        elif csend: dobok.be(u, dob('k'), .55); dobok.be(u + 3.03, dob('s'), .4); dobok.be(u + 3.5, dob('s'), .2)
        if i in (0, 8): dobok.be(u, dob('c'), .12, -.4)
    dal = [(17, 74, 1), (18.5, 72, .5), (19, 69, 2), (21.5, 70, .5), (22, 69, 1), (23, 65, 2), (25.5, 67, .5), (26, 70, 1.5), (28, 69, .5), (28.5, 67, .5), (29, 64, 2.5), (33, 74, 1), (34.5, 77, .5), (35, 76, 2), (37.5, 74, .5), (38, 72, 1), (39, 69, 2), (41.5, 70, .5), (42, 74, 1.5), (44, 73, .5), (44.5, 70, .5), (45, 69, 3), (49, 65, 1), (50.5, 64, .5), (51, 62, 3), (57, 62, 1), (58, 65, 1), (59, 67, 1), (60, 64, 3)]
    for u, m, l in dal:      # remegő, tágas gitár
        y = husr(m, l * z.b + 1.2, .9965, .5, 3200); t = np.arange(len(y)) / R; wah.be(u + g.uniform(0, .02), y * (.72 + .28 * np.sin(2 * np.pi * 5.4 * t)), .5, .3)
    for i in range(4):      # vonósréteg a második felében
        t = ido(4 * z.b)
        for m in A[i][1][1:]:
            for q in range(2, 4): z.be(q * 16 + i * 4, sz(sum(((t * hz(m + 12) * (1 + d) + d * 90) % 1 - .5) for d in (-.004, .003, .006)), 'low', 1500) * np.minimum(1, t * 1.4) * np.minimum(1, (4 * z.b - t) * 2.5), .025, (m % 5 - 2) * .3)
    d = dobok.kor(); d = np.tanh(ter(d, .35, .16) * 1.5) / 1.4; d = np.array([sz(c, 'low', 7800) for c in d])
    y = z.kor() + ter(wah.kor(), 2.4, .3) + d; n = y.shape[1]
    kr = np.zeros(n); k = g.integers(0, n, 260); kr[k] = g.uniform(-1, 1, 260) ** 3; por = sz(kr, 'band', [1200, 9000]) * .5 + sz(g.normal(0, 1, n), 'band', [500, 5000]) * .0035      # lemezzaj
    return ter(y, 1.3, .09) + por
def lada(x): x = np.tanh(x * 1.0); return sz(sz(sz(x, 'high', 75), 'low', 4300, 3), 'band', [80, 5200], 1) + sz(x, 'band', [1500, 2900], 1) * .35      # gitárláda
def progmetal():
    z = Sav(164, 144); q = z.b; F = [Sav(164, 144) for _ in range(2)]; tis = Sav(164, 144); szolo = Sav(164, 144)
    AK = [[50, 57, 62, 65, 69, 65, 62], [46, 57, 62, 65, 70, 65, 62], [48, 55, 62, 64, 67, 64, 62], [45, 57, 61, 64, 69, 64, 61]]; MEL = [26, 34, 36, 33]
    def riff(u, i, mind=True):      # egy 7/8-os ütem, nyolcadokban: a két gitár, a basszus és a lábdob együtt szaggat
        M = [[26, 26, None, 26, 29, 26, 32], [26, 26, None, 26, 31, 29, 27], [26, 26, None, 26, 29, 26, 32], [26, 27, None, 29, 27, 26, 25]][i % 4]
        for j, m in enumerate(M):
            if m is None: continue
            tomp = m == 26 and j != 0
            for c in (0, 1):
                s = (.42 if tomp else .5) * q * (1.6 if j == 0 else 1); y = husr(m + 12, s, .985 if tomp else .998, .5, 2400 if tomp else 5200) + (0 if tomp else .8 * husr(m + 19, s, .998, .5, 5200)); F[c].be(u + j * .5 + g.uniform(0, .006), y * (np.exp(-np.arange(len(y)) / R * 13) if tomp else 1), 1)
            t = ido(.45 * q); z.be(u + j * .5, np.tanh(2 * np.sin(2 * np.pi * hz(m) * t) + .6 * ((t * hz(m + 12)) % 1 - .5)) * np.minimum(1, (.45 * q - t) * 60) * np.minimum(1, t * 200), .2)
            if mind: z.be(u + j * .5, dob('k', 1.6), .5); z.be(u + j * .5 + .25, dob('k', 1.6), .34 if j in (3, 5) else 0)
        if mind:
            z.be(u + 1, dob('s'), .55, .05); z.be(u + 2.5, dob('s'), .55, .05)
            for j in range(4): z.be(u + min(j, 3), dob('kup' if j else 'c'), .3 if j else (.4 if i % 4 == 0 else 0), .35)
    U = 0
    for i in range(12):      # tiszta gitár hét nyolcadban
        for j, m in enumerate(AK[i % 4]):
            y = husr(m, 1.5 * q, .9975, .5, 3800); tis.be(U + j * .5, y, .42, -.45 if j % 2 else .45); tis.be(U + j * .5 + 1.5, y, .13, .6 if j % 2 else -.6)
        if i >= 4:
            t = ido(3.3 * q); z.be(U, np.sin(2 * np.pi * hz(MEL[i % 4] + (12 if MEL[i % 4] < 30 else 0)) * t) * np.exp(-t * .8) * np.minimum(1, t * 90) * np.minimum(1, (3.3 * q - t) * 30), .3)
            for j in range(7): z.be(U + j * .5, dob('kup' if j in (0, 3) else 'h'), .3, .3)
            z.be(U, dob('k'), .45); z.be(U + 1.5, dob('k'), .3); z.be(U + 2, dob('s'), .3 if i >= 8 else .14, .05)
        U += 3.5
    for i in range(16): riff(U, i); U += 3.5
    alap = U
    for i in range(16):      # szóló a riff fölött, alatta nyitott akkordok
        if i < 8:
            for c in (0, 1):
                m = MEL[i % 4] + (12 if MEL[i % 4] < 30 else 0)
                for o in (0, 7, 12): F[c].be(U + g.uniform(0, .008), husr(m + o, 3.4 * q, .9988, .5, 5200), .62)
            for o, k, v in ((0, 'k', .5), (.75, 'k', .3), (1.5, 's', .55), (2, 'k', .4), (2.25, 'k', .3), (3, 's', .5), (0, 'c', .35)): z.be(U + o, dob(k, 1.4), v)
            t = ido(3.4 * q); z.be(U, np.tanh(2 * np.sin(2 * np.pi * hz(MEL[i % 4]+(12 if MEL[i % 4] < 30 else 0)) * t)) * np.minimum(1, (3.4 * q - t) * 40) * .8, .2)
        else: riff(U, i)
        U += 3.5
    S_ = [(0, 74, 1.5), (1.5, 77, .5), (2, 81, 1.5), (3.5, 82, 1), (4.5, 81, .5), (5, 77, 1), (6, 74, 1), (7, 76, 1.5), (8.5, 79, .5), (9, 84, 1.5), (10.5, 81, 2), (12.5, 79, .5), (13, 76, 1), (14, 77, 1.5), (15.5, 74, .5), (16, 69, 1.5), (17.5, 70, 1), (18.5, 74, .5), (19, 77, 2), (21, 79, 1.5), (22.5, 76, .5), (23, 72, 1.5), (24.5, 73, 1), (25.5, 76, .5), (26, 81, 2)]
    for u, m, l in S_:
        t = ido(l * q); vib = 1 + .006 * np.sin(2 * np.pi * 5.6 * t) * np.minimum(1, t * 3); p = np.cumsum(hz(m) * vib * (1 - .05 * np.exp(-t * 40))) / R; szolo.be(alap + u, np.tanh(4 * sz(((p % 1) - .5) + .5 * ((p * 1.003) % 1 - .5), 'low', 3000)) * np.minimum(1, t * 150) * np.minimum(1, (l * q - t) * 50), .15, .1)
    for i in range(4): z.be(U + i, dob('s'), .3 + .08 * i); z.be(U + i, dob('k'), .4)
    for c in (0, 1): F[c].be(U, husr(38, 7 * q, .9988, .5, 5200) + husr(45, 7 * q, .9988, .5, 5200), .7)
    y = z.kor() * 1.15 + ter(tis.kor(), 2.0, .22) + ter(szolo.kor(), 1.6, .25)
    for c in (0, 1): f = F[c].kor().sum(0); f = lada(np.tanh(sz(f, 'high', 95) * 7)); y[c] += f * .34; y[1 - c] += f * .07
    return ter(y, .5, .05)
if __name__ == '__main__':
    for n, f in (('triphop', triphop), ('progmetal', progmetal)):
        if len(sys.argv) > 1 and sys.argv[1] != n: continue
        y = f(); y = np.array([sz(c, 'high', 32) for c in np.tile(y, 2)])[:, y.shape[1]:]; y = np.tanh(y / np.sqrt((y ** 2).mean()) * .2) ; y *= .84 / abs(y).max(); print(n, round(y.shape[1] / R, 1), 'mp', 'rms', round(float(np.sqrt((y ** 2).mean())), 3), 'NaN' if np.isnan(y).any() else '', 'varrat', round(float(abs(y[:, 0] - y[:, -1]).max()), 3))
        subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 's16le', '-ar', str(R), '-ac', '2', '-i', '-', '-c:a', 'libvorbis', '-q:a', '2', f'hang/lakas_{n}.ogg'], input=(y.T * 32767).astype('<i2').tobytes(), check=True)
