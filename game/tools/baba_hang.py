# A babák hangja a házban: elhangolt, akadozó zenedoboz, porcelánkoccanás, alig hallható szuszogás. Saját dallam, körbeér. -> hang/babak.wav
import wave, numpy as np
R = 22050; T = 26; n = R * T; r = np.random.default_rng(7); x = np.zeros(n)
def tesz(mp, y, g): i = (np.arange(len(y)) + int(mp * R)) % n; np.add.at(x, i, y * g)
def fog(f, h=2.6):      # a fésű egy foga: tiszta alaphang, elhangolt felhang, kis lebegés
    t = np.arange(int(h * R)) / R; f = f * 2 ** (r.normal(0, .18) / 12); v = f * (1 + .004 * np.sin(2 * np.pi * .7 * t + r.uniform(0, 6)))
    p = 2 * np.pi * np.cumsum(v) / R; return (np.sin(p) * np.exp(-t * 2.2) + .35 * np.sin(p * 2.76) * np.exp(-t * 5) + .16 * np.sin(p * 5.4) * np.exp(-t * 11)) * np.minimum(1, t * 400)
def koccan(): t = np.arange(int(.22 * R)) / R; return sum(np.sin(2 * np.pi * f * r.uniform(.97, 1.03) * t) * np.exp(-t * d) for f, d in ((2350, 38), (3720, 55), (5480, 80))) / 3
# a rugó lejár: egyre lassabb, két hang kimarad, aztán valaki mintha megint felhúzná
A = 440; ks = [12, 8, 7, None, 3, 7, 8, 5, None, 2, 3, -1, 0]; mp = 1.0; lep = .55
for i, k in enumerate(ks):
    if k is not None: tesz(mp, fog(A * 2 ** (k / 12)), .5)
    mp += lep; lep *= 1.075
mp += 2.2
for i, k in enumerate([12, 8, 7, 6]): tesz(mp, fog(A * 2 ** (k / 12)), .42 - .06 * i); mp += .6 + .25 * i
for m in (4.3, 9.8, 10.05, 15.9, 21.2, 21.38, 24.7): tesz(m, koccan(), r.uniform(.14, .3))
F = np.fft.rfft(r.normal(size=n)); f = np.fft.rfftfreq(n, 1 / R); F[(f < 260) | (f > 900)] = 0; z = np.fft.irfft(F, n); z /= z.std(); t = np.arange(n) / R
x += z * .012 * (.5 + .5 * np.sin(2 * np.pi * 7 / T * t)) ** 3
x = x / abs(x).max() * .6
with wave.open('hang/babak.wav', 'w') as w: w.setparams((1, 2, R, n, 'NONE', '')); w.writeframes((x * 32767).astype('<i2').tobytes())
