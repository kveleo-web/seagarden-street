"""Nagyvárosi utcazaj Budapest-módra, mérés és minta nélkül, tisztán számolva -> hang/varos.wav (nyitott füllel), varos_t.wav (fülesen át),
villamos.wav (zörög, dúdol a motor), villcseng.wav, szirena.wav. Mind körbeér, a csengő nem. Futtatás a game/ mappából."""
import wave, numpy as np
R = 22050; r = np.random.default_rng(46)
def sav(x, a, b):      # körbeérő sávszűrő
    f = np.fft.rfftfreq(len(x), 1 / R); X = np.fft.rfft(x); X *= 1 / (1 + (a / np.maximum(f, 1)) ** 4) / (1 + (f / b) ** 4); return np.fft.irfft(X, len(x))
def ki(n, x, cs=.7):
    x = np.atleast_2d(x); x = np.tanh(x / np.abs(x).max() * 1.1) * cs
    with wave.open(f'hang/{n}.wav', 'w') as w: w.setparams((len(x), 2, R, x.shape[1], 'NONE', '')); w.writeframes((x.T * 32767).astype('<i2').tobytes())
D = 32; N = D * R; t = np.arange(N) / R; z = lambda a, b: sav(r.normal(size=N), a, b) / sav(r.normal(size=N), a, b).std()
hul = lambda k: 1 + .35 * np.sin(2 * np.pi * k * t / D + r.uniform(0, 6)) + .25 * np.sin(2 * np.pi * (k + 2) * t / D + r.uniform(0, 6))
o = np.zeros((2, N))
for c in (0, 1): o[c] += z(28, 130) * .9 * hul(3) + z(120, 520) * .4 * hul(5) + z(700, 3200) * .12 * hul(4)      # távoli forgalom, nedves út
def be(x, k, pan, g): i = (np.arange(len(x)) + int(k * R)) % N; o[0][i] += x * g * (1 - pan); o[1][i] += x * g * pan
for i in range(11):      # elhúzó kocsik: suhogás és mély motor, egyik oldalról a másikra
    d = r.uniform(3.5, 6); n = int(d * R); u = np.linspace(-1, 1, n); bur = 1 / (1 + (u * 5) ** 2) * (1 - u ** 8); x = sav(r.normal(size=n), 350, 2600) * bur * 5 + np.sin(2 * np.pi * np.cumsum(np.interp(u, [-1, -.15, .15, 1], [74, 72, 63, 61])) / R) * bur * .8
    p = (u + 1) / 2 if i % 2 else (1 - u) / 2; k = i * D / 11 + r.uniform(0, 1.5); g = r.uniform(.5, 1); be(x * (1 - p), k, 0, g); be(x * p, k, 1, g)
for k, d, f, pan in ((5.2, .32, 392, .2), (5.7, .5, 392, .2), (19.4, .9, 330, .8), (27.1, .16, 466, .4)):      # duda
    u = np.arange(int(d * R)) / R; x = sum(np.sin(2 * np.pi * q * h * u) / h for q in (f, f * 1.26) for h in (1, 2, 3, 5)) * np.minimum(1, u / .02) * np.minimum(1, (d - u) / .05); be(sav(x, 200, 1500), k, pan, .32)
for k in (9, 14.5, 23, 29.5):      # robogó
    u = np.arange(int(3 * R)) / R; f = 95 + 26 * np.minimum(1, u); x = np.sign(np.sin(2 * np.pi * np.cumsum(f) / R)) * np.sin(np.pi * u / 3) ** 2; be(sav(x, 150, 900), k, r.uniform(.2, .8), .28)
for _ in range(60):      # lépések, táskakerék, kapu
    u = np.arange(int(.06 * R)) / R; be(sav(r.normal(size=len(u)), 300, 1800) * np.exp(-u * 70), r.uniform(0, D), r.uniform(.1, .9), r.uniform(.2, .8))
ki('varos', o, .72); ki('varos_t', np.array([sav(c, 25, 330) for c in o]), .55)
D = 6; N = D * R; t = np.arange(N) / R; v = np.zeros(N)
v += sav(r.normal(size=N), 40, 260) * 5 + sav(r.normal(size=N), 1400, 4200) * .7 + sum(np.sin(2 * np.pi * round(f * D) / D * t) * g for f, g in ((228, .32), (456, .2), (684, .1), (1140, .05)))
for k in np.arange(0, D, .75):      # sínillesztés: ta-tam
    for q, g in ((0, 1), (.13, .8)): u = np.arange(int(.12 * R)) / R; i = (np.arange(len(u)) + int((k + q) * R)) % N; v[i] += (np.sin(2 * np.pi * 82 * u) * 3 + r.normal(size=len(u)) * .8) * np.exp(-u * 38) * g
ki('villamos', v, .7)
u = np.arange(int(1.5 * R)) / R; c = np.zeros(len(u))
for k in (0, .22, .5): w = np.maximum(0, u - k); c += (u >= k) * np.exp(-w * 7) * sum(np.sin(2 * np.pi * f * w) * g for f, g in ((1180, 1), (2790, .5), (4310, .25)))
ki('villcseng', c, .6)
D = 8; N = D * R; t = np.arange(N) / R; f = 650 + 330 * (.5 - .5 * np.cos(2 * np.pi * t / 4)); ph = 2 * np.pi * np.cumsum(f) / R; ph *= round(ph[-1] / 2 / np.pi) * 2 * np.pi / ph[-1]
ki('szirena', sum(np.sin(ph * h) / h for h in (1, 2, 3)), .6)
