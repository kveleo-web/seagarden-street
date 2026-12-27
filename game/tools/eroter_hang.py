# Az erőtér hangja a szörnyalakok alatt (scripts/eroter.gd): mély dübörgés, fölötte fülledt, lebegő nyomás. Körbeér. Saját hang.
import wave, numpy as np
R, T = 22050, 16; n = R * T; t = np.arange(n) / R; r = np.random.default_rng(31)
def h(f): return round(f * T) / T      # egész számú hullám a körre, így nincs varrat
def s(f, a=0.0): return np.sin(2 * np.pi * h(f) * t + a)
def zaj(lo, hi): F = np.fft.rfft(r.normal(size=n)); f = np.fft.rfftfreq(n, 1 / R); F[(f < lo) | (f > hi)] = 0; x = np.fft.irfft(F, n); return x / x.std()
las = lambda f, m, a=0.0: 1 - m * (.5 + .5 * s(f, a))
x = .5 * zaj(32, 72) * las(.19, .6) + .5 * s(47) * las(.31, .5) + .32 * s(94.2) * las(.44, .7, 1)      # dübörgés; a felhang kis hangszórón is átjön
x += .2 * (s(141) + s(142.6)) * las(.12, .5, 2)
x += .06 * (s(226) + s(227.9) + .7 * s(339.4)) * las(.25, .8, 3) + .1 * zaj(170, 420) * las(.12, .8, 4)      # nyomás
x += .018 * zaj(1500, 2600) * np.clip(s(.37, 1) - .5, 0, 1) * (.6 + .4 * s(31))      # távoli, elvesző adás
x = np.tanh(x * .8); x *= .6 / abs(x).max()
with wave.open('hang/eroter.wav', 'w') as w: w.setparams((1, 2, R, n, 'NONE', '')); w.writeframes((x * 32767).astype('<i2').tobytes())
print(T, 'mp', round(20 * np.log10(x.std()), 1), 'dB, varrat', round(abs(x[0] - x[-1]), 4))
