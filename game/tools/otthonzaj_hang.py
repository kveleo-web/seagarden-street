"""Ami anyu körül szól, miközben beszél (Virág, 2026-12-27: „nincs fölötte atmoszférikus zaj”). Saját hang, körbeér, mono.
hang/anyu_konyha.wav: hűtő, csap, késkopogás a deszkán, tányér, fedő, sistergés. hang/anyu_szoba.wav: falióra, hajtogatott ruha, padló, tévé a falon túl.
Futtatás a game/ mappából: python3 tools/otthonzaj_hang.py"""
import numpy as np, wave
from scipy.signal import butter, sosfilt
R, H = 22050, 26; n = R * H; r = np.random.default_rng(12); t = np.arange(n) / R
def szur(x, a, b): return sosfilt(butter(2, [a, b], 'band', fs=R, output='sos'), np.concatenate([x, x]))[len(x):]
def be(x, y, s, v):
    i = (int(s * R) + np.arange(len(y))) % n; np.add.at(x, i, y * v)
def csorren(f, ho, ny=.0):      # tányér, fedő, evőeszköz: néhány el nem osztható felhang, külön lecsengéssel
    k = np.arange(int(ho * R)) / R
    return sum(a * np.sin(2 * np.pi * f * m * k + m) * np.exp(-k * (5 + 3.2 * m) / ho) for m, a in ((1, 1), (2.32, .6), (3.87, .45), (5.31, .25))) * np.minimum(1, k / .0015) + ny * r.normal(size=len(k)) * np.exp(-k * 90)
def kop(f=190, tomp=60): k = np.arange(int(.13 * R)) / R; return (np.sin(2 * np.pi * f * k * (1 - k)) * np.exp(-k * tomp) + .5 * r.normal(size=len(k)) * np.exp(-k * 260))
def burok(h, a, z): k = np.arange(int(h * R)) / R; return np.minimum(1, k / a) * np.minimum(1, (h - k) / z)
def ment(nev, x, cel):
    x = np.tanh(x / np.sqrt(np.mean(x ** 2)) * 10 ** (cel / 20) * 1.1) / 1.1; print(nev, abs(x).max().round(2))
    with wave.open(f'hang/{nev}.wav', 'w') as w: w.setparams((1, 2, R, n, 'NONE', '')); w.writeframes((x * 32767).astype('<i2').tobytes())
z = r.normal(size=n)
x = .05 * np.sin(2 * np.pi * 50 * t) + .05 * np.sin(2 * np.pi * 100 * t) + .012 * szur(z, 200, 900)
sist = szur(z, 2200, 7000) * (.6 + .4 * np.interp(t, np.linspace(0, H, 90), r.random(90)))      # valami sül
x += .10 * sist * (.75 + .25 * np.sin(2 * np.pi * 2 * t / H))
for _ in range(60): be(x, r.normal(size=60) * np.hanning(60), r.random() * H, .12)      # zsír pattan
for s, h in ((4.2, 3.4), (18.5, 2.1)):      # megnyitja a csapot
    m = int(h * R); v = szur(r.normal(size=m), 500, 5200) * (.7 + .3 * np.interp(np.arange(m), np.linspace(0, m, 60), r.random(60))); be(x, v * burok(h, .12, .25), s, .30)
s = 9.0
for i in range(17):      # kés a deszkán, emberi ütemben
    be(x, kop(170 + r.random() * 40), s, .34 * (.7 + .3 * r.random())); s += .19 + r.normal() * .018 + (.55 if i in (6, 11) else 0)
for s, f, h, v in ((1.3, 1720, .5, .10), (1.42, 1430, .4, .07), (8.1, 940, .9, .12), (14.9, 2300, .3, .06), (15.05, 2480, .25, .05), (17.2, 610, 1.1, .12), (21.6, 1850, .5, .10), (23.4, 2150, .35, .07), (23.52, 1990, .3, .05)): be(x, csorren(f, h, .3), s, v)
for s in (3.3, 13.8, 22.7): be(x, kop(120, 40), s, .22)      # szekrényajtó
ment('anyu_konyha', x, -25)
y = .014 * szur(z, 120, 700)
for i in range(H): be(y, kop(1500 if i % 2 else 1250, 260), i, .07)
for s in (2.6, 3.5, 4.5, 9.8, 10.9, 16.2, 17.0, 17.9, 23.1):      # ruhát hajtogat, kisimítja
    h = .35 + r.random() * .35; m = int(h * R); be(y, szur(r.normal(size=m), 900, 5200) * np.hanning(m) * (.6 + .4 * np.interp(np.arange(m), np.linspace(0, m, 14), r.random(14))), s, .24)
for s in (6.7, 13.1, 20.4):      # roppan a padló
    for j in range(7): be(y, kop(260 + 30 * j, 120), s + j * .045 + r.random() * .02, .05)
sz = np.interp(t, np.arange(0, H, .17), r.random(len(np.arange(0, H, .17))) ** 1.6) * (np.sin(2 * np.pi * 3 * t / H + 1) > -.6); f0 = np.interp(t, np.arange(0, H, .4), 118 + 26 * r.random(len(np.arange(0, H, .4))))
y += .5 * szur(np.sign(np.sin(2 * np.pi * np.cumsum(f0) / R)) * sz, 160, 520) * .16      # tévé a falon túl, szavak nélkül
ment('anyu_szoba', y, -29)
