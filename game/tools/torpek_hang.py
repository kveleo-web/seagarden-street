"""A tapéta törpéi dudorásznak: saját, hatnyolcados dallam hét zümmögő férfihangon -> hang/torpek.ogg (körbeér). Csukott szájú „hmm”: orrüregi rezonancia, kevés fölhang, minden törpe kicsit máskor és máshogy hamis.
Futtatás a game/ mappából: python3 tools/torpek_hang.py"""
import numpy as np, subprocess, wave
from scipy.signal import butter, sosfilt
R = 32000; UT = .26; r = np.random.default_rng(7)
# (hang c=0 fölött félhangban, hossz nyolcadban); None: levegővétel
D = [(0, 2), (4, 1), (7, 3), (9, 2), (7, 1), (4, 3), (5, 2), (4, 1), (2, 2), (5, 1), (4, 5), (None, 1), (0, 2), (4, 1), (7, 3), (12, 2), (9, 1), (7, 3), (5, 1), (7, 1), (5, 1), (4, 2), (2, 1), (0, 5), (None, 1)]
N = int(sum(h for _, h in D) * UT * R); ki = np.zeros((N + R, 2))
for v in range(7):
    t0 = r.uniform(0, .045); hamis = r.uniform(-.13, .13); oktav = (-12, 0, -12, 0, -12, 0, -12)[v]; pan = .2 + .6 * v / 6; kesz = np.zeros(N + R); t = t0
    for m, h in D:
        L = h * UT
        if m is not None:
            n = int((L - .03) * R); x = np.arange(n) / R; also = {4: 0, 7: 4, 9: 5, 12: 7, 5: 0, 2: -1, 0: -5}[m] if v in (2, 5) else m      # ketten tercelnek
            f = 98 * 2 ** ((also + oktav + 12 + hamis) / 12) * (1 + .006 * np.sin(2 * np.pi * (4.6 + v * .15) * x + v) * np.minimum(1, x * 3)) * (1 - .05 * np.exp(-x * 26)); fi = 2 * np.pi * np.cumsum(f) / R
            y = sum(np.sin(k * fi + k * v) / k ** 1.7 * (1.25 if k < 3 else 1) for k in range(1, 11)); y = y + .02 * r.standard_normal(n)
            b = np.minimum(1, x / .07) * np.minimum(1, (n / R - x) / .09) * (1 - .25 * x / max(L, .3)); i = int(t * R); kesz[i:i + n] += y * b
        t += L
    q = sosfilt(butter(2, [90, 340 + v * 18], 'band', fs=R, output='sos'), kesz) * 1.5 + .22 * sosfilt(butter(2, [850, 1300], 'band', fs=R, output='sos'), kesz)
    ki[:, 0] += q * (1 - pan); ki[:, 1] += q * pan
ki[:R] += ki[N:]; ki = ki[:N]; vissz = sum(np.roll(ki[:, ::-1], int(d * R), 0) * g for d, g in ((.031, .16), (.053, .1), (.09, .07))); ki = ki + vissz; ki *= .5 / np.abs(ki).max()
with wave.open('/tmp/torpek.wav', 'wb') as w: w.setnchannels(2); w.setsampwidth(2); w.setframerate(R); w.writeframes((ki * 32767).astype('<i2').tobytes())
subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-i', '/tmp/torpek.wav', '-c:a', 'libvorbis', '-q:a', '3', 'hang/torpek.ogg']); print(N / R, 'mp')
