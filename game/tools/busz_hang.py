"""Elhúzó busz esőben (hang/busz_el.ogg): dízelmorgás, vízsuhogás, közeledik és el. Saját szintézis. Futtatás a game/ mappából: python3 tools/busz_hang.py"""
import wave, os, subprocess, numpy as np
R = 22050; r = np.random.default_rng(3); t = np.arange(int(4.2 * R)) / R
kozel = np.exp(-((t - 1.9) / .75) ** 2); f = 47 * (1.05 - .1 / (1 + np.exp(-(t - 1.9) * 5))); ph = 2 * np.pi * np.cumsum(f) / R
m = sum(a * np.sin(ph * k + k * k) for k, a in ((1, .5), (2, 1), (3, .7), (4, .5), (6, .35), (9, .15))) * (1 + .35 * np.sin(ph / 2))
def sav(lo, hi):
    F = np.fft.rfft(r.normal(size=len(t))); q = np.fft.rfftfreq(len(t), 1 / R); x = np.fft.irfft(F * np.exp(-(q / hi) ** 2) * (1 - np.exp(-(q / lo) ** 2)), len(t)); return x / x.std()
x = m * .28 * (.15 + kozel) + sav(120, 500) * .12 * kozel + sav(900, 3800) * .2 * np.exp(-((t - 2.1) / .6) ** 2)
x *= np.minimum(1, t / .5) * np.minimum(1, (t[-1] - t) / .8); x *= .8 / np.abs(x).max()
with wave.open('hang/busz_el.wav', 'w') as w: w.setparams((1, 2, R, len(x), 'NONE', '')); w.writeframes((x * 32767).astype('<i2').tobytes())
subprocess.run('ffmpeg -y -v error -i hang/busz_el.wav -c:a libvorbis -q:a 4 hang/busz_el.ogg'.split(), check=True); os.remove('hang/busz_el.wav')
