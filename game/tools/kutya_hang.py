# Egy halk, mély kutyavakkantás: hang/vakk.wav (saját, számolt hang)
import wave, numpy as np
R = 22050; n = int(R * 0.2); t = np.arange(n) / R; r = np.random.default_rng(4)
f = 210 + 260 * np.exp(-((t - 0.035) / 0.035) ** 2) - 300 * np.clip(t - 0.05, 0, 1)
fi = 2 * np.pi * np.cumsum(f) / R
s = sum(np.sin(k * fi + r.random()) / k ** 0.8 for k in range(1, 9))
z = np.convolve(r.normal(0, 1, n), np.ones(6) / 6, 'same')
s = np.tanh((s + z * 1.6) * 0.8) * np.minimum(t / 0.008, 1) * np.exp(-(t / 0.085) ** 2)
s = np.convolve(s, np.ones(4) / 4, 'same')
with wave.open('hang/vakk.wav', 'w') as w:
    w.setparams((1, 2, R, n, 'NONE', '')); w.writeframes((s / abs(s).max() * 21000).astype('<i2').tobytes())
