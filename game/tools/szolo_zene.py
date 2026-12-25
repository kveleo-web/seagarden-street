"""A szóló zenéje (3. fejezet): saját szerzemény, szintetizálva. Lassú, lebegő: mély pengetés tremolóval, szélesen nyíló akkordok,
későn belépő, egyszerű dallam. Futtatás a game/ mappából: python3 tools/szolo_zene.py"""
import numpy as np, wave
SR = 22050; H = 47.0; N = int(H * SR); T = np.arange(N) / SR
f = lambda m: 440 * 2 ** ((m - 69) / 12)
x = np.zeros(N); U = 3.7                      # egy ütem hossza
def be(s, y, v):
    i = int(s * SR); y = y[:max(0, N - i)]; x[i:i + len(y)] += y * v
def parna(m, h):                               # puha, lassan nyíló hang: néhány elhangolt felharmonikus
    t = np.arange(int(h * SR)) / SR; y = 0
    for d in (-.06, 0, .07):
        for k, a in ((1, 1), (2, .34), (3, .16), (4, .05)): y = y + a * np.sin(2 * np.pi * f(m + d) * k * t + d * 40 + k)
    return y * np.minimum(1, t / 1.3) * np.minimum(1, (h - t) / 1.5) / 4
def penget(m, h=3.4):
    t = np.arange(int(h * SR)) / SR
    y = sum(a * np.sin(2 * np.pi * f(m) * k * t) * np.exp(-t * (0.7 + .8 * k)) for k, a in ((1, 1), (2, .6), (3, .3), (4, .16), (5, .07)))
    return y * np.minimum(1, t / .006) * (1 - .38 * (.5 + .5 * np.sin(2 * np.pi * 5.1 * t)))
def harang(m, h=4.2):
    t = np.arange(int(h * SR)) / SR; r = 2 * np.pi * f(m) * t + .004 * np.sin(2 * np.pi * 4.6 * t) * f(m) * .5
    return (np.sin(r) + .22 * np.sin(2 * r) * np.exp(-t * 2) + .07 * np.sin(3.98 * r) * np.exp(-t * 6)) * np.minimum(1, t / .03) * np.exp(-t * .85)
AK = [(41, 60, 64, 69), (45, 60, 64, 67), (38, 60, 65, 69), (43, 59, 62, 69), (41, 60, 65, 69), (36, 60, 64, 71), (38, 57, 65, 72), (43, 62, 65, 71), (41, 64, 69, 72), (45, 64, 67, 72), (38, 65, 69, 74), (36, 64, 67, 71)]
for i, (b, *a) in enumerate(AK):
    s = i * U
    if s > 43: break
    e = .55 + .45 * np.sin(np.pi * min(1, i / 10.5))
    for m in a: be(s - (.5 if i else 0), parna(m, U + 1.6), .34 * e)
    be(s, penget(b), .5); be(s + U / 2, penget(b + 12), .26); be(s + U * .75, penget(b + 7), .2)
D = [(2.2, 72, 1), (2.65, 71, .7), (3, 67, 1), (4.1, 69, .9), (4.55, 72, .8), (5, 76, 1.1), (5.6, 74, .8), (6, 71, 1), (6.75, 72, .8), (7.1, 77, 1.1), (7.5, 76, 1), (8, 79, 1.2), (8.6, 77, .8), (9, 76, 1), (9.5, 72, .8), (10, 74, 1), (10.6, 72, .7), (11, 67, .9)]
for u, m, v in D: be(u * U, harang(m), .3 * v)
for d, g in ((.31, .3), (.47, .22), (.83, .16)):   # nagy, üres terem
    k = int(d * SR); y = np.zeros(N); y[k:] = x[:-k]; x = x + g * y
x *= np.minimum(1, (H - T) / 3.5); x = x / np.abs(x).max() * .62
with wave.open('hang/szolo.wav', 'wb') as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((x * 32767).astype(np.int16).tobytes())
