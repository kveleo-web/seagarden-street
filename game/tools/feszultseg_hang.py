"""Nagyfeszültség, reaktorcsarnok, valami a falak között (Virág, 2026-12-27: „ami így tompán feszíti a fejemet”). hang/feszultseg.wav, sztereó, körbeér.
A két fül között 3,5 Hz a lebegés: ettől nyom. Fölötte tompa koronasercegés a hálózat ütemére, és egy lassan elhangolódó, üres csőszerű zúgás. Saját hang.
Futtatás a game/ mappából: python3 tools/feszultseg_hang.py"""
import numpy as np, wave
R, H = 22050, 14; n = R * H; t = np.arange(n) / R; r = np.random.default_rng(1986)
kor = lambda f: round(f * H) / H                      # egész számú hullám fér bele, így nem kattan a hurok
s = lambda f, p=0: np.sin(2 * np.pi * kor(f) * t + p)
def zaj(a, b, mely=1):
    F = np.fft.rfft(r.normal(size=n)); f = np.fft.rfftfreq(n, 1 / R)
    F *= 1 / (1 + (a / np.maximum(f, 1)) ** 4) / (1 + (f / b) ** 4); x = np.fft.irfft(F, n); return x / x.std()
lass = lambda k, p: .5 + .5 * np.sin(2 * np.pi * k / H * t + p)
ki = []
for ful, d in enumerate((0, 3.5)):
    nyom = .5 * s(52 + d / 2) + .3 * s(104 + d) * (.7 + .3 * lass(3, 1)) + .12 * s(311 + d) * lass(2, 2)      # nyomás
    trafo = sum(a * s(100 * k, k * 1.3 + ful) for k, a in ((1, .22), (2, .16), (3, .07), (4, .06), (6, .03)))      # hálózati zúgás
    ut = .35 + .65 * np.maximum(0, s(100, ful * .4)) ** 3
    sur = np.clip(zaj(.2, 1.6) * .5 + .55, .1, 1.6)                                                            # hol ritkább, hol sűrűbb
    serc = zaj(1500, 3600) * ut * sur * .11
    p = zaj(180, 1100); ke = np.arange(n); cso = np.zeros(n)
    for j in range(1, 7): cso += .8 ** j * p[(ke - (j * (R / (146 + 9 * np.sin(2 * np.pi * t / H + ful * .8)))).astype(int)) % n]
    cso *= .055 * (.4 + .6 * lass(1, 4))
    ki.append(nyom * .5 + trafo * .5 + serc + cso)
x = np.stack(ki, 1); x = np.tanh(x / np.sqrt(np.mean(x ** 2)) * .11 * 1.05); print('csúcs', abs(x).max().round(2), 'átlag', round(20 * np.log10(np.sqrt(np.mean(x ** 2))), 1))
with wave.open('hang/feszultseg.wav', 'w') as w: w.setparams((2, 2, R, n, 'NONE', '')); w.writeframes((x * 32767).astype('<i2').tobytes())
