"""Papa szájharmonikája: a gróf keringőjének (haz_hangok.py, valcer) dallama valódi szájharmonika mintáiból (FluidR3, MIT, tools/forras/harmonika/LICENC.txt).
Ugyanolyan hosszú és ütemű, mint a valcer.wav, hogy együtt futhassanak -> hang/harmonika.wav. Futtatás a game/ mappából: python3 tools/harmonika_hang.py"""
import glob, wave, numpy as np
from scipy.signal import butter, lfilter
SR = 22050; B = .46; g = np.random.default_rng(45); N = int(24 * B * SR); M = {}
for p in glob.glob('tools/forras/harmonika/*.wav'):
    n = p.split('/')[-1][:-4].split('_'); w = wave.open(p); x = np.frombuffer(w.readframes(w.getnframes()), np.int16) / 32768
    M.setdefault(int(n[-3]), {})[n[-4][-1]] = (x, int(n[-2]), int(n[-1]))
def nyelv(m, s, old, cent):      # egy sípnyelv: a hang eleje a felvételé, a tartott rész a hurka, élő ingadozással
    gy = min(M, key=lambda k: abs(k - m) + (.1 if k < m else 0)); x, a, z = M[gy][old]; n = int(s * SR); t = np.arange(n) / SR
    ing = np.cumsum(g.normal(0, 1, n // 400 + 3)); ing = np.interp(np.arange(n) / 400, np.arange(len(ing)), ing - ing.mean()); ing *= 4 / max(1, np.abs(ing).max())
    esik = -38 * np.exp(-t / .045) - 14 * np.clip((t - s + .16) / .16, 0, 1)      # a nyelv alulról szólal meg, a végén leereszkedik
    p = np.cumsum(2 ** ((m - gy + (cent + ing + esik) / 100) / 12)) * 44100 / SR; p = np.where(p < z, p, a + (p - a) % (z - a)); return np.interp(p, np.arange(len(x)), x)
def hang(m, s, v, hosszu):
    y = nyelv(m, s, 'L', -4) + .8 * nyelv(m, s, 'R', 5) + .13 * nyelv(m - 12 if m > 74 else m - 5, s, 'L', 0) * np.exp(-np.arange(int(s * SR)) / SR / .16); t = np.arange(len(y)) / SR
    tompa = lfilter(*butter(2, 1100, fs=SR), y); k = np.clip((t - .3) / .5, 0, 1) if hosszu else np.zeros(len(y))
    nyit = .62 + .1 * np.minimum(1, t / .12) + k * .28 * np.sin(2 * np.pi * (4.3 + .5 * t) * t)      # a tenyér nyit-csuk
    return (tompa * (1 - nyit) + y * nyit) * (1 - .12 * k * np.sin(2 * np.pi * 4.6 * t)) * np.minimum(1, t / .035) ** .8 * np.clip((s - t) / .09, 0, 1) * v
def zaj(s, v): n = int(s * SR); return lfilter(*butter(2, [900, 3800], 'band', fs=SR), g.normal(0, 1, n)) * np.sin(np.linspace(0, np.pi, n)) ** 1.5 * v
dal = [(69, 2), (72, 1), (76, 3), (74, 2), (71, 1), (72, 3), (69, 2), (74, 1), (77, 3), (76, 1), (74, 1), (72, 1), (71, 3)]
y = np.zeros(N + SR); u = 0
for i, (m, h) in enumerate(dal):
    veg = h == 3; s = h * B - (.30 if veg else -.03); c = u * B + (g.uniform(.0, .035) if u else .0); q = hang(m, s, g.uniform(.86, 1) * (.92 if veg else 1), h > 1); a = int(c * SR); y[a:a + len(q)] += q
    if veg: z = zaj(.24, .012); a = int(((u + h) * B - .27) * SR); y[a:a + len(z)] += z      # levegőt vesz
    u += h
y = lfilter(*butter(1, 2300, fs=SR), y)      # szabadban, pár lépésről
y = y[:N]; y[-300:] *= np.linspace(1, 0, 300)
y = lfilter(*butter(1, 230, 'high', fs=SR), y); y = y * .82 + .18 * np.roll(y, int(.031 * SR)) + .1 * np.roll(y, int(.067 * SR)); y = y / np.abs(y).max() * .6
with wave.open('hang/harmonika.wav', 'wb') as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((y * 32767).astype(np.int16).tobytes())
