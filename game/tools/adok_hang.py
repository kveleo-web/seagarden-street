"""A rádióadók zenei alapjai (radio.gd, hangolo.gd; Virág, 2026-12-29: „több adó legyen”): saját, rövid, körbeérő dallamok kis hangszórón át.
-> hang/ado_*.ogg. Futtatás a game/ mappából: python3 tools/adok_hang.py"""
import numpy as np, wave, subprocess
from scipy.signal import butter, sosfilt
R = 22050; g = np.random.default_rng(8)
f = lambda m: 440 * 2 ** ((m - 69) / 12)
def penget(m, h, le=5.0, fel=(1, .45, .22, .1)):
    q = np.arange(int(h * R)) / R; return sum(a * np.sin(2 * np.pi * f(m) * (i + 1) * q) * np.exp(-q * le * (1 + i * .6)) for i, a in enumerate(fel)) * np.minimum(1, q * 300)
def tart(m, h, rez=5.2, mely=.006, fel=(1, .5, .33, .2, .12)):
    q = np.arange(int(h * R)) / R; w = q + mely * np.sin(2 * np.pi * rez * q) / rez / 2
    return sum(a * np.sin(2 * np.pi * f(m) * (i + 1) * w) for i, a in enumerate(fel)) * np.minimum(1, q * 14) * np.minimum(1, (h - q) * 9)
def lap(h): return np.zeros(int(h * R))
def be(x, t, y, e):
    i = int(t * R) % len(x)
    for a in range(0, len(y), len(x)):      # ami túllóg, az elejére kerül: körbeér
        z = y[a:a + len(x)]; n = min(len(z), len(x) - i); x[i:i + n] += z[:n] * e; x[:len(z) - n] += z[n:] * e
def ment(nev, x, also=260, felso=3300, zaj=.004):
    y = np.tile(x, 3); y = sosfilt(butter(2, [also, felso], 'band', fs=R, output='sos'), np.tanh(y / abs(y).max() * 1.6))[len(x):2 * len(x)]
    y = y / abs(y).max() * .7 + g.normal(0, zaj, len(x))
    with wave.open('/tmp/ado.wav', 'w') as w: w.setparams((1, 2, R, len(y), 'NONE', '')); w.writeframes((y.clip(-1, 1) * 32767).astype('<i2').tobytes())
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', '/tmp/ado.wav', '-c:a', 'libvorbis', '-q:a', '3', f'hang/ado_{nev}.ogg'], check=True)
# nyelvlecke: három fahang, óraketyegés, csend, ahová ismételni kell
b = .5; x = lap(24 * b)
for k in range(24): be(x, k * b, g.normal(0, 1, 180) * np.exp(-np.arange(180) / 22), .05)
for t, m in ((0, 67), (1, 71), (2, 74), (12, 74), (13, 71), (14, 67)): be(x, t * b, penget(m, 1.4, 4), .6)
ment('lecke', x)
# osztrák ländler citerán
b = .27; x = lap(48 * b); ak = [(48, 64, 67), (43, 62, 67), (43, 62, 65), (48, 64, 67)] * 2
dal = [(76, 0), (79, 2), (84, 3), (83, 5), (79, 6), (74, 8), (77, 9), (74, 11), (76, 12), (72, 14), (79, 15), (77, 17), (74, 18), (71, 20), (72, 21)]
for i in range(16):
    a = ak[i % 8]; be(x, i * 3 * b, penget(a[0], .8, 4), .7)
    for k in (1, 2): [be(x, (i * 3 + k) * b, penget(m, .35, 9), .25) for m in a[1:]]
for r in (0, 24):
    for m, t in dal: be(x, (t + r) * b, penget(m + (0 if r == 0 or t < 12 else -5 if m > 80 else 0), .9, 4), .55)
ment('landler', x)
# falurádió: tárogatós, lassú
b = .62; x = lap(16 * b)
for m, t, h in ((69, 0, 2), (72, 2, 1), (71, 3, 1), (69, 4, 3), (76, 8, 2), (74, 10, 1), (72, 11, 1), (71, 12, 1), (69, 13, 2.4)): be(x, t * b, tart(m, h * b, 5, .01, (1, .1, .6, .08, .3)), .5)
for m, t in ((45, 0), (52, 4), (45, 8), (52, 12)): be(x, t * b, tart(m, 3.6 * b, 3, .002), .25)
ment('falu', x)
# szívküldi: lassú szinti-ballada
b = .55; x = lap(16 * b)
for i, a in enumerate(((57, 60, 64), (53, 57, 60), (48, 55, 64), (55, 59, 62))):
    for m in a: be(x, i * 4 * b, tart(m + 12, 4 * b, .8, .012, (1, .4, .2)), .16)
    be(x, i * 4 * b, tart(a[0] - 12, 3.6 * b, 1, 0), .3)
    for k in range(8): be(x, (i * 4 + k * .5) * b, penget(a[k % 3] + 24, .5, 7), .2)
    be(x, (i * 4 + 2) * b, g.normal(0, 1, 2600) * np.exp(-np.arange(2600) / 500), .16)
ment('sziv', x)
# jósnő: üveghangok, alattuk egy kiszámíthatatlan, csúszó hang
b = .8; x = lap(16 * b)
for m, t in ((76, 0), (83, 1), (82, 2), (75, 4), (81, 5.5), (80, 7), (73, 8), (79, 9), (78, 10), (71, 12), (77, 13.5), (76, 15)): be(x, t * b, penget(m, 2.4, 1.6, (1, 0, .4, 0)), .4)
q = np.arange(len(x)) / R; T = len(x) / R; be(x, 0, np.sin(2 * np.pi * np.cumsum(220 + 24 * np.sin(2 * np.pi * q / T * 2) + 9 * np.sin(2 * np.pi * q / T * 5)) / R), .22)
ment('josno', x)
# telefonos játék: ketyegés, kis orgona, várakozás
b = .3; x = lap(32 * b)
for k in range(32): be(x, k * b, penget(96 if k % 2 else 91, .06, 60), .3)
for i, a in enumerate((60, 60, 61, 61)): [be(x, (i * 8 + k) * b, tart(m, b * .8, 6, .004, (1, .7, .1, .4)), .16) for k in (0, 3, 6) for m in (a, a + 4, a + 7)]
ment('jatek', x)
# időjárás: vibrafon, szél
b = .42; x = lap(24 * b)
for k, m in enumerate((64, 67, 71, 74, 71, 67, 62, 65, 69, 72, 69, 65) * 2): be(x, k * b, penget(m, 1.8, 2.2, (1, 0, 0, .25)) * (1 + .3 * np.sin(2 * np.pi * 5 * np.arange(int(1.8 * R)) / R)), .4)
z = sosfilt(butter(1, [300, 900], 'band', fs=R, output='sos'), g.normal(0, 1, len(x))); be(x, 0, z * (.5 - .5 * np.cos(2 * np.pi * np.arange(len(x)) / len(x) * 2)), .12)
ment('ido', x)
