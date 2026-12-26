"""A ház hangjai: tévézaj, a kitalált műsorok zenéje, pinty, dorombolás. Saját szerzemény. Futtatás a game/ mappából: python3 tools/haz_hangok.py"""
import numpy as np, wave
from scipy.signal import butter, lfilter
SR = 22050; g = np.random.default_rng(88); f = lambda m: 440 * 2 ** ((m - 69) / 12)
def szuro(x, a, b): return lfilter(*butter(2, [a, b], 'band', fs=SR), x)
def ment(n, x, v):
    x = x / np.abs(x).max() * v
    with wave.open(f'hang/{n}.wav', 'wb') as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((x * 32767).astype(np.int16).tobytes())
def hurok(s):      # a kilógó vég visszafordul az elejére, így a hurok nem kattan
    return np.zeros(int(s * SR))
def be(x, t0, y, v=1.0):
    i = (int(t0 * SR) + np.arange(len(y))) % len(x); np.add.at(x, i, y * v)
def hegedu(m, s, v=.006):
    t = np.arange(int((s + .12) * SR)) / SR; ph = 2 * np.pi * f(m) * (t + v / 6 * np.sin(2 * np.pi * 5.4 * t) / 5.4)
    return sum(np.sin(k * ph) / k ** 1.3 for k in range(1, 7)) * np.minimum(1, t / .07) * np.clip((s + .12 - t) / .16, 0, 1)
def bogo(m, s=.25):
    t = np.arange(int(s * SR)) / SR; return sum(np.sin(2 * np.pi * f(m) * k * t) / k for k in (1, 2, 3)) * np.exp(-t * 11)
def zongora(m, s=1.1):
    t = np.arange(int(s * SR)) / SR; return sum(a * np.sin(2 * np.pi * f(m) * k * t) * np.exp(-t * (2 + k)) for k, a in ((1, 1), (2, .5), (3, .22))) * np.minimum(1, t / .003) * np.clip((s - t) / .1, 0, 1)
def szinti(m, s):
    t = np.arange(int((s + .2) * SR)) / SR; y = sum(((t * f(m) * d) % 1 - .5) for d in (1, 1.006, .994))
    return lfilter(*butter(2, 1900, fs=SR), y) * np.minimum(1, t / .03) * np.clip((s + .2 - t) / .25, 0, 1)
# havas kép
n = 2 * SR; x = szuro(g.normal(0, 1, n + 2000), 900, 6500); u = np.linspace(0, 1, 2000); x[:2000] = x[:2000] * u ** .5 + x[n:] * (1 - u) ** .5
ment('havas', x[:n], .3)
# a gróf: lassú keringő, régi filmszalagról
b = .46; dal = [(69, 2), (72, 1), (76, 3), (74, 2), (71, 1), (72, 3), (69, 2), (74, 1), (77, 3), (76, 1), (74, 1), (72, 1), (71, 3)]
ak = [(45, 57, 60, 64), (45, 57, 60, 64), (40, 56, 59, 64), (45, 57, 60, 64), (38, 57, 62, 65), (38, 57, 62, 65), (45, 57, 60, 64), (40, 56, 59, 62)]
x = hurok(24 * b); t = 0
for m, h in dal: be(x, t, hegedu(m, h * b), .5); t += h * b
for i, a in enumerate(ak):
    be(x, i * 3 * b, bogo(a[0], .5), .9)
    for k in (1, 2):
        for m in a[1:]: be(x, (i * 3 + k) * b, bogo(m), .22)
x = szuro(np.tanh(x * .6), 260, 2600) + g.normal(0, .006, len(x))
for i in g.integers(0, len(x) - 60, 34): x[i:i + 40] += g.normal(0, .12, 40)
ment('valcer', x, .42)
# az olajos sorozat meg a lépcsőházas: szintetizátor, nagyképű basszussal
b = .27; x = hurok(32 * b)
for i, r in enumerate([36, 36, 32, 34]):
    for k in range(8): be(x, (i * 8 + k) * b, szinti(r + (12 if k % 4 == 3 else 0), b * .7), .5)
    for m in ((60, 64, 67), (60, 64, 67), (60, 63, 68), (62, 65, 70))[i]: be(x, i * 8 * b, szinti(m, 7 * b), .13)
for m, t, h in [(67, 0, 3), (72, 3, 1), (76, 4, 4), (74, 8, 2), (72, 10, 2), (67, 12, 4), (68, 16, 3), (72, 19, 1), (75, 20, 4), (74, 24, 3), (70, 27, 1), (74, 28, 4)]: be(x, t * b, szinti(m, h * b), .34)
for i in range(32):
    q = np.arange(int(.12 * SR)) / SR; be(x, i * b, (np.sin(2 * np.pi * np.cumsum(45 + 90 * np.exp(-q * 50)) / SR) * np.exp(-q * 20) if i % 4 < 1 else szuro(g.normal(0, 1, len(q)), 1500, 7000) * np.exp(-q * 40) * .4), .7 if i % 2 == 0 else .25)
ment('sorozat', szuro(x, 110, 4500), .42)
# a vidra: zongora, ugrálós
b = .19; x = hurok(32 * b)
for m, t in [(72, 0), (76, 2), (79, 3), (81, 4), (79, 6), (76, 7), (77, 8), (74, 10), (71, 11), (72, 12), (67, 14), (69, 16), (72, 18), (77, 19), (76, 20), (74, 22), (72, 23), (74, 24), (71, 25), (67, 26), (72, 28), (84, 30)]: be(x, t * b, zongora(m, .5), .6)
for i, r in enumerate([48, 53, 53, 48, 53, 48, 55, 48]):
    be(x, i * 4 * b, zongora(r - 12, .5), .7)
    for m in (r + 4, r + 7): be(x, (i * 4 + 2) * b, zongora(m, .3), .3)
ment('vidra', x, .42)
# pinty: rövid csipogások
r = []
for a, z, s in [(3900, 4700, .05), (4700, 4100, .06), (4200, 5200, .04), (4900, 3600, .1), (4300, 4600, .05), (4600, 3900, .12)]:
    n = int(s * SR); q = np.linspace(a, z, n); r += [np.sin(2 * np.pi * np.cumsum(q + 160 * np.sin(np.arange(n) / SR * 380)) / SR) * np.sin(np.linspace(0, np.pi, n)), np.zeros(int(g.uniform(.03, .1) * SR))]
ment('pinty', np.concatenate(r), .22)
# dorombolás
t = np.arange(int(2.2 * SR)) / SR; k = np.where(t % 1.1 < .55, 25., 22.); x = szuro(g.normal(0, 1, len(t)), 60, 420) * np.clip(np.sin(2 * np.pi * np.cumsum(k) / SR), 0, 1) ** 2
ment('dorom', x * np.sin(np.linspace(0, np.pi, len(t))) ** .5, .5)
# seprűnyél a mennyezeten
t = np.arange(int(.22 * SR)) / SR; ment('koppan', np.sin(2 * np.pi * (95 + 70 * np.exp(-t * 60)) * t) * np.exp(-t * 26) + szuro(g.normal(0, 1, len(t)), 300, 1500) * np.exp(-t * 70) * .8, .8)
