# Az ágy a nyaralóban: puha berogyás, utána rugózás (egyre kisebb lengés, halk nyikorgással). Saját hang, kattanás nélkül. -> hang/agyrugo.wav
import wave, numpy as np
R = 22050; n = int(.75 * R); t = np.arange(n) / R; r = np.random.default_rng(5)
be = np.minimum(1, t / .025)      # lágy indulás
leng = np.exp(-t * 5.5) * np.cos(2 * np.pi * 7.5 * t)      # a matrac lengése
hang = lambda f0, m: np.sin(2 * np.pi * np.cumsum(f0 * (1 + m * leng)) / R)
x = .9 * hang(88, .35) * np.exp(-t * 9)      # a test súlya
x += .34 * hang(212, .28) * np.exp(-t * 5) + .2 * hang(331, .3) * np.exp(-t * 5.5) + .1 * hang(547, .3) * np.exp(-t * 7)      # rugók
ny = np.clip(leng, 0, 1) ** 1.5 + .7 * np.clip(-np.roll(leng, int(.02 * R)), 0, 1) ** 2      # nyikorgás a lengés szélein
x += .13 * ny * (hang(790, .22) + .5 * hang(1190, .2))
F = np.fft.rfft(r.normal(size=n)); f = np.fft.rfftfreq(n, 1 / R); F[(f < 120) | (f > 700)] = 0; z = np.fft.irfft(F, n)
x += .16 * z / z.std() * np.exp(-t * 16)      # ágynemű
x *= be * np.minimum(1, (t[-1] - t) / .12); x *= .6 / abs(x).max()
with wave.open('hang/agyrugo.wav', 'w') as w: w.setparams((1, 2, R, n, 'NONE', '')); w.writeframes((x * 32767).astype('<i2').tobytes())
