"""Papa dúdolása: a keringő (haz_hangok.py, valcer) dallama csukott szájjal, egy oktávval lejjebb, ugyanabban a tempóban és hosszban,
hogy a kettő együtt is futhasson. Szintetizált, saját dallam -> hang/dudol.wav. Futtatás a game/ mappából: python3 tools/dudol_hang.py"""
import numpy as np, wave
from scipy.signal import butter, lfilter, iirpeak
SR = 22050; g = np.random.default_rng(31); b = .46
dal = [(69, 2), (72, 1), (76, 3), (74, 2), (71, 1), (72, 3), (69, 2), (74, 1), (77, 3), (76, 1), (74, 1), (72, 1), (71, 3)]
N = int(24 * b * SR); t = np.arange(N) / SR
def lassu(hz, m):      # lassú, véletlen ingás; a hurok elején és végén nulla
    p = g.normal(0, 1, int(24 * b * hz) + 2); return np.interp(t, np.linspace(0, t[-1], len(p)), p) * m * np.sin(np.pi * t / t[-1]) ** .3
hang = np.zeros(N); ero = np.zeros(N); lev = np.zeros(N); u = 0
for i, (m, h) in enumerate(dal):
    a, z = int(u * b * SR), int((u + h) * b * SR); s = np.arange(z - a) / SR; d = h * b
    be = min(.16, d * .3); hang[a:z] = m - 12 - 1.1 * np.exp(-s / .055) - (.25 * np.clip((s - d + .25) / .25, 0, 1))      # alulról csúszik rá
    vib = np.clip((s - .45) / .5, 0, 1) * .16 * np.sin(2 * np.pi * 4.7 * s); hang[a:z] += vib
    veg = h == 3      # a hosszú hang végén levegőt vesz
    e = np.clip(s / be, 0, 1) ** .7 * (1 - .25 * s / d) * np.clip((d - (.34 if veg else .0) - s) / .16 + (0 if veg else .55), 0, 1)
    ero[a:z] = e * (1.0 if i % 3 else .85); u += h
f = 440 * 2 ** ((hang + lassu(5, .10) + lassu(28, .035) - 69) / 12); ph = 2 * np.pi * np.cumsum(f) / SR
x = sum(np.sin(k * ph + k * k * .3) * v for k, v in enumerate([1, .62, .40, .26, .15, .09, .055, .03], 1)) + g.normal(0, .035, N)
def csucs(x, hz, q): bb, aa = iirpeak(hz, q, fs=SR); return lfilter(bb, aa, x)
lp = lfilter(*butter(2, 900, fs=SR), x); x = csucs(x, 240, 1.4) * 1.0 + lp * .32 + csucs(x, 1050, 4) * .22      # orrhang: mély, tompa
ero = np.convolve(ero, np.hanning(441) / np.hanning(441).sum(), 'same'); x = x * ero * (1 + lassu(9, .07))
x[-600:] *= np.linspace(1, 0, 600); x[:200] *= np.linspace(0, 1, 200); x = x / np.abs(x).max() * .5
with wave.open('hang/dudol.wav', 'wb') as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((x * 32767).astype(np.int16).tobytes())
