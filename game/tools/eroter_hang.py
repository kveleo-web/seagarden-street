# Az erőtér hangja (scripts/eroter.gd). Virág, 2026-12-28: mintha erőmű lenne a település határában, vagy kezdődő migrén:
# feszítő, tompa; bzzz, brrt, bzzzt, shhh. Saját hang. Négy réteg, a játék rendszertelenül keveri őket:
#   eroter: a körbeérő, tompa búgás (16 mp); ero_bzz, ero_brrt, ero_shh: egyszeri események.
import wave, numpy as np
R = 22050; r = np.random.default_rng(31)
def zaj(n, lo, hi):
    F = np.fft.rfft(r.normal(size=n)); f = np.fft.rfftfreq(n, 1 / R)
    F *= 1 / (1 + (lo / np.maximum(f, 1)) ** 6) / (1 + (f / hi) ** 6); x = np.fft.irfft(F, n); return x / x.std()
def ki(nev, x, cs):
    x = x * cs / abs(x).max()
    with wave.open('hang/%s.wav' % nev, 'w') as w: w.setparams((1, 2, R, len(x), 'NONE', '')); w.writeframes((x * 32767).astype('<i2').tobytes())
    print(nev, round(len(x) / R, 1), 'mp', round(20 * np.log10(x.std()), 1), 'dB, varrat', round(abs(x[0] - x[-1]), 4))
# búgás: hálózati felhangok, két kissé elhangolt gép lassú lebegése, falon túlról
T = 16; n = R * T; t = np.arange(n) / R
s = lambda f, a=0.0: np.sin(2 * np.pi * round(f * T) / T * t + a)
las = lambda f, m, a=0.0: 1 - m * (.5 + .5 * s(f, a))
x = .5 * s(50) + .42 * s(100) * las(.12, .5) + .3 * s(100.4, 1) + .2 * s(150.2, 2) * las(.19, .8) + .12 * s(200) * las(.31, .8, 2) + .05 * s(300.3) * las(.12, .9, 4)
x = x * las(.0625, .45, 1) + .22 * zaj(n, 30, 90) * las(.19, .6, 3) + .05 * zaj(n, 180, 420) * las(.12, .9, 5)
ki('eroter', np.tanh(x * .9), .6)
def bur(n, be, le): t = np.arange(n) / R; return np.clip(t / be, 0, 1) ** 2 * np.clip((n / R - t) / le, 0, 1) ** 2
def tompa(x, f):      # távolról jön: a teteje hiányzik
    F = np.fft.rfft(x); q = np.fft.rfftfreq(len(x), 1 / R); return np.fft.irfft(F / (1 + (q / f) ** 4), len(x))
# bzzz: duzzadó transzformátorzúgás, a feszültséggel följebb csúszik
n = int(R * 3.4); t = np.arange(n) / R; f = np.cumsum(100 + 5 * np.sin(t * .9) + .6 * np.sin(t * 37)) / R
x = sum(np.sin(2 * np.pi * f * k) / k ** .8 for k in range(1, 13)) * (.75 + .25 * np.sin(2 * np.pi * 7.3 * t + np.sin(t * 5)))
ki('ero_bzz', tompa(x, 900) * bur(n, 1.6, 1.3), .5)
# brrt: rövid, akadozó átütés
n = int(R * 1.1); t = np.arange(n) / R; x = np.zeros(n); p = .05
while p < .85:
    i = int(p * R); m = min(n - i, int(R * .02)); x[i:i + m] += zaj(m, 90, 1500) * np.exp(-np.arange(m) / R / .005) * r.uniform(.5, 1); p += r.uniform(.022, .034) * (1 if r.random() > .12 else 3.5)
ki('ero_brrt', tompa(x + .3 * np.sin(2 * np.pi * 50 * t) * bur(n, .1, .5), 1100) * bur(n, .03, .4), .5)
# shhh: a sistergés, amibe belefullad
n = int(R * 4.2); ki('ero_shh', zaj(n, 700, 3400) * bur(n, .9, 3.0) * (.8 + .2 * np.interp(np.arange(n), np.linspace(0, n, 40), r.uniform(-1, 1, 40))), .32)
