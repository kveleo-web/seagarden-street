"""A tánccsoport kazettája (3. fejezet): saját, egyszerű tornazene, szintetizálva, kicsit nyávogó szalaggal.
Futtatás a game/ mappából: python3 tools/torna_zene.py  (a dobbanás is itt készül)"""
import numpy as np, wave
SR = 22050; B = 60 / 112; N = int(64 * B * SR); T = np.arange(N) / SR; x = np.zeros(N)
f = lambda m: 440 * 2 ** ((m - 69) / 12); rng = np.random.default_rng(4)
def be(s, y, v):
    i = int(s * B * SR); y = y[:max(0, N - i)]; x[i:i + len(y)] += y * v
def hang(m, h, k, b):
    t = np.arange(int(h * B * SR)) / SR; y = sum(a * np.sin(2 * np.pi * f(m) * (i + 1) * t) for i, a in enumerate(k))
    return y * np.minimum(1, t / .006) * np.minimum(1, (t[-1] - t) / .03) * np.exp(-t * b)
ORG = (1, .5, .3, .22, .1, .12); BA = (1, .4, .15); ZON = (1, .1, .35, .05, .1)
AK = [(48, 64, 67, 72), (45, 64, 69, 72), (53, 65, 69, 72), (43, 62, 67, 71)] * 2 + [(53, 65, 69, 72), (48, 64, 67, 72), (50, 62, 65, 69), (43, 62, 67, 71)] * 2
D = [76, 0, 79, 76, 72, 0, 74, 0, 76, 0, 72, 69, 72, 0, 0, 0, 77, 0, 81, 77, 72, 0, 74, 76, 74, 0, 71, 67, 71, 0, 0, 0]
E_ = [81, 0, 81, 79, 77, 0, 76, 0, 79, 0, 76, 72, 76, 0, 0, 0, 74, 77, 81, 0, 79, 77, 76, 74, 74, 0, 79, 0, 71, 0, 0, 0]
for u, (b, *a) in enumerate(AK):
    s = u * 4
    for q, m in ((0, b), (1.5, b), (2, b - 5 if b > 45 else b + 7), (3, b)): be(s + q, hang(m, .8, BA, 3), .5)
    for q in (.5, 1.5, 2.5, 3.5):
        for m in a: be(s + q, hang(m, .3, ORG, 2), .1)
    for q in range(4):
        t = np.arange(int(.16 * SR)) / SR
        if q % 2 == 0: be(s + q, np.sin(2 * np.pi * (50 * t + 5 * (1 - np.exp(-t * 30)))) * np.exp(-t * 22), .8)
        else: be(s + q, rng.normal(0, 1, len(t)) * np.exp(-t * 34), .2)
        be(s + q + .5, np.diff(rng.normal(0, 1, len(t) + 1)) * np.exp(-t * 90), .07)
for i in range(128):
    m = (D * 2 + E_ * 2)[i] if i < 128 else 0
    if m: be(i / 2, hang(m, .55, ZON, 2.4), .26)
p = np.clip(np.arange(N) + 26 * np.sin(2 * np.pi * .7 * T) * np.minimum(1, (T[-1] - T)) + 5 * np.sin(2 * np.pi * 5.3 * T) * np.minimum(1, (T[-1] - T)), 0, N - 1)
x = np.interp(p, np.arange(N), x)                     # nyávogás
F = np.fft.rfft(x); q = np.fft.rfftfreq(N, 1 / SR); F *= 1 / (1 + (q / 3800) ** 4) * (q > 90); x = np.fft.irfft(F, N)
def ment(n, x):
    x = x / np.abs(x).max() * .6
    with wave.open(f'hang/{n}.wav', 'wb') as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((x * 32767).astype(np.int16).tobytes())
ment('torna', x)
t = np.arange(int(.5 * SR)) / SR; d = np.zeros(len(t))   # öt lány egyszerre pattan föl
for i, s in enumerate((0, .03, .05, .09, .13)):
    k = t >= s; u = t[k] - s; d[k] += np.sin(2 * np.pi * (70 + i * 9) * u) * np.exp(-u * 26) + rng.normal(0, .25, k.sum()) * np.exp(-u * 60)
ment('dobban', d)
