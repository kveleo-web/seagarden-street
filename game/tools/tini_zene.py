"""Az ONLY 4 YOU száma: négy akkord, dob, szintibasszus, szintidallam, 118-as tempó -> hang/only4you.wav (körbeér). Saját zene. Futtatás a game/ mappából."""
import wave, numpy as np
R = 22050; T = 60 / 118; N = int(32 * T * R); x = np.zeros(N); r = np.random.default_rng(4)
def be(k, s, g): i = int(k * T * R); n = np.arange(len(s)) + i; np.add.at(x, n % N, s * g)
f = lambda m: 440 * 2 ** ((m - 69) / 12); t = lambda d: np.arange(int(d * T * R)) / R
fur = lambda m, d, h: (lambda u: sum(np.sin(2 * np.pi * f(m) * k * u) / k for k in range(1, h)) * np.minimum(1, u / .008) * np.minimum(1, (u[-1] - u) / .02))(t(d))
for b in range(32):
    u = np.arange(int(.22 * R)) / R; be(b, np.sin(2 * np.pi * (48 * u + 9 * (1 - np.exp(-u * 34)))) * np.exp(-u * 17), .5)
    if b % 2: z = r.normal(size=int(.16 * R)); be(b, np.diff(z, prepend=0) * np.exp(-np.arange(len(z)) / R * 26), .13)
    z = r.normal(size=int(.05 * R)); be(b + .5, np.diff(z, prepend=0) * np.exp(-np.arange(len(z)) / R * 80), .1)
AK = [(57, 60, 64), (53, 57, 60), (48, 52, 55), (55, 59, 62)]
for i in range(8):
    a = AK[i % 4]
    for q in range(8): be(i * 4 + q * .5, fur(a[0] - 24 + (12 if q % 2 else 0), .42, 7), .12)
    for m in a: be(i * 4, fur(m + 12, 3.9, 4), .035)
D = [(0, 76, 1), (1, 76, .5), (1.5, 74, .5), (2, 72, 1.5), (4, 72, 1), (5, 72, .5), (5.5, 74, .5), (6, 69, 1.5), (8, 67, .5), (8.5, 72, .5), (9, 76, 1), (10, 79, 1.5), (12, 77, .5), (12.5, 76, .5), (13, 74, 1), (14, 71, 1.5)]
for o in (0, 16):
    for k, m, d in D:
        u = t(d); s = sum(np.sin(2 * np.pi * f(m) * h * u + .04 * h * np.sin(2 * np.pi * 5.5 * u)) / h ** 1.5 for h in range(1, 6)) * np.minimum(1, u / .01) * np.minimum(1, (u[-1] - u) / .04); be(o + k, s, .1); be(o + k + .75, s, .03)
x = np.tanh(x * 1.5) * .6
with wave.open('hang/only4you.wav', 'w') as w: w.setparams((1, 2, R, N, 'NONE', '')); w.writeframes((x * 32767).astype('<i2').tobytes())
