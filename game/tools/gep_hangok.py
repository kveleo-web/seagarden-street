"""Az otthoni gép hangjai: a meghajtó kerregése és a morajlás, amikor elvész egy élet. Futtatás a game/ mappából."""
import numpy as np, wave
SR = 22050; r = np.random.default_rng(3)
def ment(n, x, v):
    x = x / np.abs(x).max() * v
    with wave.open(f'hang/{n}.wav', 'wb') as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((x * 32767).astype(np.int16).tobytes())
def szur(x, a):
    y = np.zeros_like(x); s = 0.0
    for i, q in enumerate(x): s += a * (q - s); y[i] = s
    return y
# meghajtó: motorzúgás, rajta egyenetlen kattogás
t = np.arange(int(SR * 1.7)) / SR
x = .10 * np.sin(2 * np.pi * 92 * t) + .05 * np.sin(2 * np.pi * 184 * t)
for k in np.cumsum(r.choice([.045, .045, .045, .09, .2], 26)):
    i = int((k + .12) * SR)
    if i > len(t) - 900: break
    u = np.arange(800) / SR; x[i:i + 800] += np.sin(2 * np.pi * r.choice([410, 470, 330]) * u) * np.exp(-u * 160) * .8 + r.normal(0, .25, 800) * np.exp(-u * 260)
ment('meghajto', x * np.minimum(1, t / .08) * np.minimum(1, (t[-1] - t) / .15), .5)
# morajlás: mély zaj, ami megindul és elhal
t = np.arange(int(SR * 2.1)) / SR
x = szur(szur(r.normal(0, 1, len(t)), .045), .09)
x = x / np.abs(x).max() + .35 * np.sin(2 * np.pi * np.cumsum(62 - 18 * t) / SR)
ment('morajlas', x * np.minimum(1, t / .12) * np.exp(-t * 1.5) * (1 + .4 * np.sin(2 * np.pi * 9 * t)), .8)
