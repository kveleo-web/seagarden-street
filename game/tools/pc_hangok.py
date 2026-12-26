"""A korai windowsos gép hangjai és a CD két száma: saját szerzemény, szintetizálva. Futtatás a game/ mappából: python3 tools/pc_hangok.py"""
import numpy as np, wave
from scipy.signal import butter, lfilter
SR = 22050; g = np.random.default_rng(5); f = lambda m: 440 * 2 ** ((m - 69) / 12)
def ment(n, x, v):
    x = x / np.abs(x).max() * v
    with wave.open(f'hang/{n}.wav', 'wb') as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((x * 32767).astype(np.int16).tobytes())
def sz(x, a, b): return lfilter(*butter(2, [a, b], 'band', fs=SR), x)
def ton(fr, s, v=1): t = np.arange(int(s * SR)) / SR; return sum(np.sin(2 * np.pi * q * t) for q in fr) * v / len(fr) * np.minimum(1, np.minimum(t, s - t) / .004 + .01)
cs = lambda s: np.zeros(int(s * SR))
# betárcsázás: vonalhang, tárcsa, kicsengés, füttyök, kézfogás-zaj
r = [ton([425], .7, .5), cs(.1)]
for a, b in [(697, 1209), (770, 1336), (852, 1477), (697, 1477), (941, 1336), (770, 1209), (852, 1336)]: r += [ton([a, b], .09, .8), cs(.05)]
r += [cs(.35), ton([425], .7, .35), cs(.5), ton([2100], .8, .6), cs(.08)]
for a, s in [(1300, .12), (2100, .1), (980, .25), (1650, .3), (1180, .16), (2400, .16)]: r += [ton([a, a * 1.02], s, .8)]
n = int(1.1 * SR); r += [sz(g.normal(0, 1, n), 900, 2600) * .7 + ton([1200], 1.1, .3)[:n]]
r += [ton([600, 1800], .16, .8), ton([2250, 600], .2, .8)]
n = int(1.5 * SR); r += [sz(g.normal(0, 1, n), 400, 3400) * .8 * np.linspace(1, .55, n)]
x = np.concatenate(r); print('modem', len(x) / SR); ment('modem', sz(x, 300, 3500), .5)
t = np.arange(int(.32 * SR)) / SR; q = np.where(t < .13, 520 - 700 * t, 330 - 260 * (t - .13)); ment('uzenet', np.sign(np.sin(2 * np.pi * np.cumsum(q) / SR)) * .5 * np.where(t < .13, np.exp(-t * 9), np.exp(-(t - .13) * 12)) + np.sin(2 * np.pi * np.cumsum(q) / SR), .5)
# zene
def git(m, s, torz, nema=False):
    t = np.arange(int(s * SR)) / SR; y = 0
    for q in m:
        for d in (-.04, .05): y = y + ((t * f(q + d) + d) % 1 - .5) * 2
    y = y / len(m) * (np.exp(-t * 16) if nema else np.exp(-t * .5)); y = np.tanh(y * torz)
    return lfilter(*butter(2, 3300 if torz > 3 else 2200, fs=SR), y) * np.minimum(1, (s - t) / .01)
def dob(mi):
    t = np.arange(int(.35 * SR)) / SR
    if mi == 'k': return np.sin(2 * np.pi * np.cumsum(48 + 110 * np.exp(-t * 45)) / SR) * np.exp(-t * 13)
    if mi == 's': return sz(g.normal(0, 1, len(t)), 600, 6000) * np.exp(-t * 17) * 1.4 + np.sin(2 * np.pi * 185 * t) * np.exp(-t * 28) * .6
    return lfilter(*butter(2, 6500, 'high', fs=SR), g.normal(0, 1, len(t))) * np.exp(-t * (60 if mi == 'h' else 9)) * .5
class Szam:
    def __init__(s, bpm, ut): s.b = 60 / bpm; s.x = np.zeros(int((ut * 4 * s.b + 1.5) * SR))
    def be(s, u, y, v): i = int(u * s.b * SR); y = y[:len(s.x) - i]; s.x[i:i + len(y)] += y * v
def penget(m, s=1.4):
    t = np.arange(int(s * SR)) / SR; return sum(a * np.sin(2 * np.pi * f(m) * k * t) * np.exp(-t * (1.5 + k)) for k, a in ((1, 1), (2, .6), (3, .35), (4, .2)))
def basszus(m, s): t = np.arange(int(s * SR)) / SR; return np.tanh(1.6 * (np.sin(2 * np.pi * f(m) * t) + .5 * np.sin(4 * np.pi * f(m) * t))) * np.minimum(1, (s - t) / .02) * np.exp(-t * 1.1)
# 1. szám: csendes pengetés, aztán rászakad a gitár (alter)
z = Szam(104, 16); AK = [(40, [52, 59, 64, 67, 71]), (43, [55, 59, 62, 67, 71]), (36, [48, 55, 60, 64, 71]), (45, [57, 60, 64, 69, 71])]
for i in range(16):
    b, a = AK[i % 4]; u = i * 4; er = i >= 6 and i < 14
    for j, k in enumerate([0, 2, 3, 4, 2, 3, 1, 3]): z.be(u + j * .5 + g.uniform(-.01, .01), penget(a[k] + 0), .32 if not er else .16)
    if i >= 2:
        for j in range(8): z.be(u + j * .5, basszus(b - (0 if b > 38 else 0), .5 * z.b), .34 if er else .2)
    if i >= 3:
        for j in range(8): z.be(u + j * .5, dob('h'), .22)
        for j in (0, 2.5): z.be(u + j, dob('k'), .7)
        for j in (1, 3): z.be(u + j, dob('s'), .42)
    if er:
        for j, l in ((0, 1.5), (1.5, 1), (2.5, 1.5)): z.be(u + j, git([b, b + 7, b + 12], l * z.b, 5), .3)
        if i % 4 == 0: z.be(u, dob('c'), .5)
D = [(24, 76, 1.5), (25.5, 74, .5), (26, 71, 2), (28, 74, 1), (29, 76, 1), (30, 79, 2), (32, 76, 1.5), (33.5, 74, .5), (34, 71, 2), (36, 69, 1), (37, 71, 3), (40, 76, 1.5), (41.5, 78, .5), (42, 79, 2), (44, 83, 1), (45, 81, 1), (46, 79, 2), (48, 76, 2), (50, 74, 2), (52, 71, 4)]
for u, m, l in D: z.be(u, git([m], l * z.b, 3) , .2)
ment('cd_alter', z.x * np.minimum(1, (len(z.x) - np.arange(len(z.x))) / SR / 1.5), .62)
# 2. szám: becsúszott egy metál
z = Szam(168, 14); R = [40, 40, 40, 43, 40, 40, 46, 45]; R2 = [40, 40, 41, 40, 40, 47, 46, 43]
for i in range(14):
    u = i * 4; s = R if i % 4 < 3 else R2
    if i < 2: z.be(u, git([40, 47, 52], 4 * z.b, 8), .4); z.be(u, dob('c'), .6); continue
    for j in range(8):
        m = s[j]; z.be(u + j * .5, git([m, m + 7], .5 * z.b, 8, m == 40), .5 if m == 40 else .4); z.be(u + j * .5 + .25, git([40, 47], .22 * z.b, 8, True), .35); z.be(u + j * .5, basszus(m - 12 + 12, .45 * z.b), .25)
    for j in range(16): z.be(u + j * .25, dob('k'), .5)
    for j in (1, 3): z.be(u + j, dob('s'), .55)
    for j in range(4): z.be(u + j, dob('h' if i % 4 else 'c'), .3)
ment('cd_metal', z.x * np.minimum(1, (len(z.x) - np.arange(len(z.x))) / SR / .8), .62)
