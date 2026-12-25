"""Halk, egyszerű hangok az 1. fejezet demójához (szintetizálva, nincs külső forrás).
Futtatás a game/ mappából: python3 tools/hangok.py"""
import numpy as np, wave
SR = 22050
rng = np.random.default_rng(1988)

def ment(nev, x, vol=0.5):
    x = np.clip(x / (np.max(np.abs(x)) + 1e-9) * vol, -1, 1)
    with wave.open('hang/%s.wav' % nev, 'wb') as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes((x * 32767).astype(np.int16).tobytes())

def lp(x, a):  # egypólusú aluláteresztő
    y = np.empty_like(x); s = 0.0
    for i, v in enumerate(x):
        s += a * (v - s); y[i] = s
    return y

def env(n, att, dec):
    t = np.arange(n) / SR
    return np.minimum(1, t / max(att, 1e-4)) * np.exp(-t / dec)

def hurok(x, fade=0.3):  # zökkenőmentes ismétlés
    f = int(fade * SR); x = x.copy()
    x[:f] = x[:f] * np.linspace(0, 1, f) + x[-f:] * np.linspace(1, 0, f)
    return x[:-f]

t = lambda s: np.arange(int(s * SR)) / SR
# betűhang: puha, rövid
n = int(0.035 * SR); ment('betu', np.sin(2 * np.pi * 540 * t(0.035)) * env(n, 0.002, 0.01), 0.25)
# lépés: tompa koppanás
n = int(0.08 * SR); ment('lepes', lp(rng.normal(size=n), 0.08) * env(n, 0.002, 0.018), 0.35)
# harsanás (uborka)
x = np.zeros(int(0.35 * SR))
for k in range(9):
    s = int(rng.uniform(0, 0.25) * SR); m = int(0.03 * SR)
    x[s:s + m] += (rng.normal(size=m) - lp(rng.normal(size=m), 0.3)) * env(m, 0.001, 0.008) * rng.uniform(0.4, 1)
ment('harsanas', x, 0.5)
# eső az üvegen (ismétlődő)
d = 6.0; x = lp(rng.normal(size=int(d * SR)), 0.25) * 0.25
for k in range(int(d * 60)):
    s = int(rng.uniform(0, d - 0.05) * SR); m = int(0.02 * SR)
    x[s:s + m] += rng.normal(size=m) * env(m, 0.0005, 0.004) * rng.uniform(0.2, 1)
ment('eso', hurok(lp(x, 0.5)), 0.3)
# óra ketyegése (ovi)
d = 2.0; x = np.zeros(int(d * SR))
for s in (0.0, 1.0):
    m = int(0.012 * SR); i = int(s * SR); x[i:i + m] += np.sin(2 * np.pi * 2600 * t(0.012)) * env(m, 0.0005, 0.003)
ment('ora', x, 0.15)
# bolti zsongás: halk zúgás
d = 6.0; x = lp(rng.normal(size=int(d * SR)), 0.02) + 0.15 * np.sin(2 * np.pi * 100 * t(d))
ment('zsongas', hurok(x), 0.12)
# motor: mély, egyenletes
d = 4.0; x = np.sin(2 * np.pi * 46 * t(d)) * (1 + 0.3 * np.sin(2 * np.pi * 3 * t(d))) + 0.5 * lp(rng.normal(size=int(d * SR)), 0.01)
ment('motor', hurok(x), 0.2)
# csap csöpögése (konyha)
d = 3.0; x = np.zeros(int(d * SR))
for s in (0.4, 1.9):
    m = int(0.06 * SR); i = int(s * SR); f = np.linspace(900, 1500, m)
    x[i:i + m] += np.sin(2 * np.pi * np.cumsum(f) / SR) * env(m, 0.001, 0.015)
ment('csepp', x, 0.2)
# pláza: távoli moraj
d = 6.0; x = lp(rng.normal(size=int(d * SR)), 0.04)
ment('plaza', hurok(x), 0.12)
# csavarás: kis kattanás
n = int(0.05 * SR); ment('kattan', rng.normal(size=n) * env(n, 0.0005, 0.006), 0.35)
print('kész')

# belépőkártya: két rövid csippanás; lift: egy lágy gong
n = int(0.09 * SR); x = np.sin(2 * np.pi * 1760 * t(0.09)) * env(n, 0.002, 0.2)
ment('csippan', np.concatenate([x, np.zeros(int(0.05 * SR)), np.sin(2 * np.pi * 2217 * t(0.09)) * env(n, 0.002, 0.2), np.zeros(200)]), 0.3)
n = int(1.6 * SR); ment('ding', (np.sin(2 * np.pi * 660 * t(1.6)) + 0.4 * np.sin(2 * np.pi * 1322 * t(1.6))) * env(n, 0.003, 0.45), 0.4)

# rádió: a fal túloldalán hallott bemondó. Szó nem vehető ki belőle, csak a hanghordozás; a szöveg a képen fut.
def rezonator(x, f, bw):
    r = np.exp(-np.pi * bw / SR); y = np.zeros_like(x); a = b = 0.0
    c1 = 2 * r * np.cos(2 * np.pi * f / SR); c2 = -r * r; g = 1 - r
    for i in range(len(x)):
        v = g * x[i] + c1[i] * a + c2 * b; b = a; a = v; y[i] = v
    return y
d = 9.0; N = int(d * SR); f0 = np.zeros(N); er = np.zeros(N); zaj = np.zeros(N); F1 = np.full(N, 500.0); F2 = np.full(N, 1400.0)
HANG_ = [(720, 1250), (520, 1750), (330, 2200), (480, 900), (340, 800), (500, 1500), (360, 1800)]
hol = 0.25
for szotag, szunet in [(8, .5), (11, .7), (6, .35), (9, .9), (10, .5)]:
    for k in range(szotag):
        h = rng.uniform(.12, .19) * (1.5 if k == szotag - 1 else 1); a_, b_ = int(hol * SR), min(N, int((hol + h) * SR))
        if b_ - a_ < 200: break
        q = np.linspace(0, 1, b_ - a_); v = HANG_[rng.integers(len(HANG_))]
        f0[a_:b_] = (132 if k == 0 else 122) - 26 * k / szotag + 5 * np.sin(np.pi * q)
        er[a_:b_] = np.sin(np.pi * np.clip(q * 1.15, 0, 1)) ** .6 * (1 if k == 0 else rng.uniform(.6, .9))
        F1[a_:b_] = v[0]; F2[a_:b_] = v[1]
        m = min(int(.035 * SR), b_ - a_)
        if rng.random() < .45: zaj[a_:a_ + m] += rng.normal(size=m) * .25 * np.hanning(m)
        hol += h
    hol += szunet
f0 = np.where(f0 > 0, f0, 110); faz = np.cumsum(f0) / SR; gerj = (1 - 2 * (faz % 1)) * er
F1 = lp(F1 - 500, .004) + 500; F2 = lp(F2 - 1400, .004) + 1400
x = rezonator(gerj, F1, 90) + .7 * rezonator(gerj, F2, 130) + .25 * rezonator(gerj, np.full(N, 2600.0), 200) + zaj * .15
x = lp(x, .42); x = x - lp(x, .07)
x = x / np.max(np.abs(x)) + .035 * lp(rng.normal(size=N), .5)
for k in range(14):
    i = rng.integers(0, N - 60); x[i:i + 40] += rng.normal(size=40) * .12 * np.hanning(40)
ment('radio', hurok(x), 0.32)
