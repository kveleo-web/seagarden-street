"""A könyv hangtere (hang/varo.ogg): egy húszas évekbeli szanatórium magánpavilonjának várója (Virág, 2026-12-29). Harmadik szobából hallott, kicsit elhangolt szalonzongora, saját lassú keringő;
közelebb sakkfigurák koppannak, állóóra jár, valaki gyufát gyújt, pohár csendül. Végtelenített, 48 mp. Futtatás a game/ mappából: python3 tools/varo.py"""
import wave, numpy as np
R = 22050; r = np.random.default_rng(1922); UT = 60 / 90; HOSSZ = 72 * UT; N = int(HOSSZ * R)
def rak(k, x, mp, g=1.0):      # körbeér
    i = (int(mp * R) + np.arange(len(x))) % N; np.add.at(k, i, x * g)
def hang(m, d, ero):
    f = 440 * 2 ** ((m - 69) / 12) * (1 + r.normal() * .0012); t = np.arange(int(d * R)) / R; x = 0
    for h, a in ((1, 1), (2, .42), (3, .2), (4, .1), (5, .05)): x = x + a * np.sin(2 * np.pi * f * h * (1 + .0004 * h * h) * t + r.uniform(0, 6)) * np.exp(-t * (1.1 + .7 * h) * (m / 60) ** 1.5)
    return x * np.minimum(1, t / .006) * np.minimum(1, (d - t) / .12) * ero
zene = np.zeros(N)
AK = [(38, (65, 69)), (43, (62, 70)), (45, (61, 67)), (38, (65, 69)), (41, (65, 72)), (46, (62, 65)), (45, (64, 67)), (45, (61, 67)), (38, (65, 69)), (43, (62, 70)), (48, (64, 70)), (41, (65, 69)), (46, (62, 65)), (43, (62, 70)), (45, (61, 67)), (38, (62, 65))]
AK = [AK[i % 16] for i in range(24)]; AK[22], AK[23] = (45, (61, 67)), (38, (62, 65))
DAL = [(0, 77, 2), (2, 76, 1), (3, 74, 2), (5, 70, 1), (6, 73, 1.5), (7.5, 74, .5), (8, 76, 1), (9, 74, 3), (12, 81, 2), (14, 79, 1), (15, 77, 2), (17, 74, 1), (18, 76, 1), (19, 77, 1), (20, 79, 1), (21, 76, 3),
 (24, 77, 2), (26, 81, 1), (27, 82, 2), (29, 79, 1), (30, 76, 1.5), (31.5, 77, .5), (32, 79, 1), (33, 77, 3), (36, 74, 1), (37, 77, 1), (38, 82, 1), (39, 81, 2), (41, 79, 1), (42, 77, 1), (43, 76, 1), (44, 73, 1), (45, 74, 3),
 (51, 81, 1), (52, 79, 1), (53, 77, 1), (54, 76, 2), (56, 73, 1), (60, 77, 1.5), (61.5, 76, .5), (62, 74, 1), (66, 73, 1), (67, 76, 1), (68, 79, 1), (69, 74, 3)]
for i, (b, ak) in enumerate(AK):
    u = i * 3 * UT; rak(zene, hang(b, 1.6, .5), u)
    for k in (1, 2):
        for m in ak: rak(zene, hang(m - 12 if m > 66 else m, .7, .16), u + (k + r.normal() * .02) * UT)
for u, m, d in DAL: rak(zene, hang(m, d * UT * 1.3 + .3, .42 * r.uniform(.8, 1.1)), (u + r.normal() * .025) * UT)
F = np.fft.rfft(zene); f = np.fft.rfftfreq(N, 1 / R); zene = np.fft.irfft(F / (1 + (f / 620) ** 2) * (f > 70), N)      # falak és szőnyeg közte
i = (np.arange(N) + 26 * np.sin(2 * np.pi * np.arange(N) / N * 31)).astype(int) % N; zene = zene[i]      # a hangszer (vagy a lemez) kicsit hullámzik
zene *= .3 / np.abs(zene).max(); k = np.zeros(N)
def kopp(f, cs, zaj=.5): t = np.arange(int(cs * 6 * R)) / R; return (np.sin(2 * np.pi * f * t) + .5 * np.sin(2 * np.pi * f * 2.7 * t) + zaj * r.normal(size=len(t)) * np.exp(-t / .003)) * np.exp(-t / cs)
for s in range(int(HOSSZ)): rak(k, kopp(900 if s % 2 else 1120, .006, .9), s * HOSSZ / int(HOSSZ), .035)      # állóóra
for mp in (3.1, 9.8, 10.15, 17.6, 25.2, 31.9, 32.2, 40.7, 44.9): rak(k, kopp(r.uniform(330, 420), .018), mp, r.uniform(.11, .2))      # sakk
def zaj(d, lo, hi):
    n = int(d * R); F = np.fft.rfft(r.normal(size=n)); q = np.fft.rfftfreq(n, 1 / R); return np.fft.irfft(F * (q > lo) * (q < hi), n)
g = zaj(.9, 1800, 7000); t = np.arange(len(g)) / R; rak(k, g / np.abs(g).max() * (np.exp(-((t - .06) / .03) ** 2) + .3 * np.exp(-t / .25)), 21.4, .16)      # gyufa
g = zaj(1.6, 200, 900); t = np.arange(len(g)) / R; rak(k, g / np.abs(g).max() * np.sin(np.pi * t / 1.6) ** 2, 23.4, .05)      # kifújja a füstöt
for mp in (14.3, 36.6): t = np.arange(int(1.2 * R)) / R; rak(k, sum(a * np.sin(2 * np.pi * q * t) * np.exp(-t / c) for q, a, c in ((2350, 1, .28), (3720, .5, .16), (5480, .25, .09))), mp, .035)      # pohár
g = zaj(1.1, 120, 700); t = np.arange(len(g)) / R; rak(k, g / np.abs(g).max() * np.abs(np.sin(2 * np.pi * 9 * t)) ** 6 * np.sin(np.pi * t / 1.1), 28.4, .1)      # bőrfotel
x = zene + k + zaj(HOSSZ + .01, 60, 400)[:N] * .004; x *= .8 / np.abs(x).max()
with wave.open('hang/varo.wav', 'w') as w: w.setparams((1, 2, R, N, 'NONE', '')); w.writeframes((x * 32767).astype('<i2').tobytes())
import subprocess, os; subprocess.run('ffmpeg -y -v error -i hang/varo.wav -c:a libvorbis -q:a 4 hang/varo.ogg'.split(), check=True); os.remove('hang/varo.wav')
print(HOSSZ, 'mp', 'zene rms', np.sqrt((zene ** 2).mean()))
