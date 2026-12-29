"""Tányér- és evőeszközkoccanások a kantinhoz (hang/tany_1..5.wav): kemény porcelán felhangok rövid lecsengéssel, kettő-három koccanás egymás után. Futtatás a game/ mappából."""
import wave, numpy as np
R = 22050; r = np.random.default_rng(7)
def koccan(f0, cs, ero):
    t = np.arange(int(cs * 5 * R)) / R; x = np.zeros(len(t))
    for k, g, d in ((1, 1, 1), (2.32, .7, .7), (3.61, .5, .5), (5.17, .35, .32), (6.9, .22, .22)): x += g * np.sin(2 * np.pi * f0 * k * r.uniform(.995, 1.005) * t + r.uniform(0, 6)) * np.exp(-t / (cs * d))
    n = int(.004 * R); x[:n] += r.normal(size=n) * np.linspace(1.4, 0, n); return x * ero
for i, sor in enumerate((((1450, .05, 1, 0), (1710, .04, .5, .09)), ((980, .09, 1, 0), (1320, .05, .6, .05), (1290, .04, .35, .16)), ((2100, .035, 1, 0),), ((1180, .08, 1, 0), (1560, .06, .8, .13)), ((1840, .04, .7, 0), (1900, .04, 1, .07), (1500, .07, .6, .2)))):
    k = np.zeros(int(.9 * R))
    for f, cs, e, mp in sor: x = koccan(f, cs, e); a = int(mp * R); n = min(len(x), len(k) - a); k[a:a + n] += x[:n]
    k = k / abs(k).max() * .7
    with wave.open(f'hang/tany_{i + 1}.wav', 'w') as w: w.setparams((1, 2, R, len(k), 'NONE', '')); w.writeframes((k * 32767).astype('<i2').tobytes())
