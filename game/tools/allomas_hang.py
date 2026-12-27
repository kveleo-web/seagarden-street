# Pályaudvari hangosbemondó: python3 tools/allomas_hang.py <forrás.mp3> <kimenet.wav>
# Szűk tölcsérhangszóró, túlvezérelve, több oszlopról késve, nagy csarnok visszhangjával.
import subprocess, sys, wave, numpy as np
from scipy.signal import butter, sosfilt, fftconvolve
R = 22050; r = np.random.default_rng(3); m, ki = sys.argv[1:3]
a = np.frombuffer(subprocess.run(['ffmpeg', '-v', 'error', '-i', m, '-ac', '1', '-ar', str(R), '-f', 's16le', '-'], capture_output=True, check=True).stdout, '<i2') / 32768
def sav(x, lo, hi, k=2): return sosfilt(butter(k, [lo, hi], 'band', fs=R, output='sos'), x)
a = np.concatenate([np.zeros(int(.35 * R)), a, np.zeros(int(2.2 * R))])
x = sav(a, 420, 3600, 3) + 0.8 * sav(a, 1400, 2300, 1); x = np.tanh(x / np.percentile(abs(x), 99) * 1.7)
b = np.zeros(int(1.9 * R)); t = np.arange(len(b)) / R
b[0] = 1
for k, g in ((0.093, .32), (0.171, .2), (0.262, .13), (0.41, .06)): b[int(k * R)] += g      # a távolabbi oszlopok
b += sav(r.normal(size=len(b)), 250, 2600, 1) * np.exp(-t / 0.42) * (t > 0.02) * 0.03
y = fftconvolve(x, b)[:len(x)]
z = sav(r.normal(size=len(x)), 300, 3000, 1) * 0.035; t = np.arange(len(x)) / R
z *= np.clip(t / .04, 0, 1) * np.clip((t[-1] - 1.4 - t) / .05, 0, 1)      # bekapcsolt mikrofon alapzaja
y = y / abs(y).max() + z; y *= np.clip((t[-1] - t) / .3, 0, 1); y *= .85 / abs(y).max()
with wave.open(ki, 'w') as w: w.setparams((1, 2, R, len(y), 'NONE', '')); w.writeframes((y * 32767).astype('<i2').tobytes())
