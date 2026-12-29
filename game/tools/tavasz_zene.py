"""A Tavasz ébredése projekt zenéje (Virág, 2026-12-29: a hívásban corporate művi happiness): saját, túl vidám céges háttérzene. Pengetett húr, harangjáték, fütty, taps; hibátlanul egyforma.
-> hang/tavasz.wav. Futtatás a game/ mappából: python3 tools/tavasz_zene.py, utána tools/hang_tomorit.py"""
import numpy as np, wave
SR = 22050; B = 60 / 118; N = int(32 * B * SR); x = np.zeros(N); rng = np.random.default_rng(7); f = lambda m: 440 * 2 ** ((m - 69) / 12)
def be(s, y, v):
    i = int(s * B * SR); k = (i + np.arange(len(y))) % N; np.add.at(x, k, y * v)      # a vége átfolyik az elejébe
def t(h): return np.arange(int(h * SR)) / SR
def hur(m, h=.5):      # pengetett húr
    n = int(SR / f(m)); b = rng.uniform(-1, 1, n); b = (b + np.roll(b, 1)) / 2; o = np.empty(int(h * SR))
    for i in range(0, len(o), n):
        q = b[:len(o) - i]; o[i:i + len(q)] = q; b = .994 * (.5 * b + .5 * np.roll(b, -1))
    return o * np.minimum(1, (len(o) - np.arange(len(o))) / 400)
def har(m): u = t(1.1); return (np.sin(2 * np.pi * f(m) * u) * np.exp(-u * 4) + .4 * np.sin(2 * np.pi * f(m) * 3.98 * u) * np.exp(-u * 12))
def fut(m, h): u = t(h * B); return np.sin(2 * np.pi * f(m) * u + .9 * np.sin(2 * np.pi * 5.5 * u) * np.minimum(1, u * 4)) * np.minimum(1, u / .04) * np.minimum(1, (u[-1] - u) / .06)
AK = [(60, 64, 67, 72), (55, 62, 67, 71), (57, 64, 69, 72), (53, 65, 69, 72)] * 2
for i, a in enumerate(AK):
    s = i * 4
    for q, v in ((0, 1), (1, .7), (1.5, .8), (2.5, .8), (3, .7), (3.5, .9)):
        for j, m in enumerate(a): be(s + q + j * .03, hur(m + 12), .2 * v)
    for q in (0, 2): u = t(.3); be(s + q, np.sin(2 * np.pi * f(a[0] - 12) * u) * np.exp(-u * 7), .5)
    for q in (1, 3):
        for d in (0, .012, .027): u = t(.09); be(s + q + d / B, np.diff(rng.normal(0, 1, len(u) + 1)) * np.exp(-u * 60), .07)
    for q, m in ((0, a[3] + 12), (.75, a[2] + 12), (2, a[1] + 24)): be(s + q, har(m), .13)
for s, m, h in ((16, 79, 1), (17, 76, .5), (17.5, 79, .5), (18, 84, 1.8), (20, 83, 1), (21, 79, .5), (21.5, 81, .5), (22, 79, 1.8), (24, 76, 1), (25, 79, .5), (25.5, 81, .5), (26, 84, 1), (27, 81, .9), (28, 81, 1), (29, 79, 1), (30, 77, 1), (31, 74, .9)): be(s, fut(m, h), .12)
F = np.fft.rfft(x); q = np.fft.rfftfreq(N, 1 / SR); x = np.fft.irfft(F / (1 + (q / 5200) ** 4) * (q > 80), N); x = np.tanh(x / np.abs(x).max() * 1.5) * .6
with wave.open('hang/tavasz.wav', 'wb') as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((x * 32767).astype(np.int16).tobytes())
