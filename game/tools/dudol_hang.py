"""Papa dúdolása: a saját hangján felvett szabad dúdolás (tools/forras/dudol), ráhangolva a keringő (haz_hangok.py, valcer) dallamára.
A hangszín, a levegő és a remegés a felvételé, csak a hangmagasság és a tempó igazodik; ugyanolyan hosszú, mint a valcer.wav.
Futtatás a game/ mappából (pip install pyworld): python3 tools/dudol_hang.py [forrás] [kimenet]"""
import sys, subprocess, wave, numpy as np, pyworld as pw
from scipy.ndimage import gaussian_filter1d as sima
SR = 22050; B = .46; F = 5.0      # ms
be = sys.argv[1] if len(sys.argv) > 1 else 'tools/forras/dudol/c.mp3'; ki = sys.argv[2] if len(sys.argv) > 2 else 'hang/dudol.wav'
x = np.frombuffer(subprocess.run(['ffmpeg', '-v', 'error', '-i', be, '-f', 's16le', '-ac', '1', '-ar', str(SR), '-'], capture_output=True).stdout, np.int16) / 32768; x = np.pad(x, (0, 2000))
f0, t = pw.harvest(x, SR, f0_floor=65, f0_ceil=260, frame_period=F); sp = pw.cheaptrick(x, f0, t, SR); ap = pw.d4c(x, f0, t, SR)
e_ = sima(np.array([np.sqrt((x[int(q * F * SR / 1000):int(q * F * SR / 1000) + 440] ** 2).mean() + 1e-12) for q in range(len(f0))]), 20 / F)
z = (f0 > 0) & (e_ > .16 * np.percentile(e_, 95)); ut = []; a = None      # összefüggő dúdolt részek; a 0,25 mp-nél rövidebb szünet nem számít
for i in range(len(z) + 1):
    if i < len(z) and z[i]:
        if a is None: a = i
        v = i
    elif a is not None and (i == len(z) or i - v > 160 / F): ut.append((a, v + 1)); a = None
ut = sorted(sorted([u for u in ut if u[1] - u[0] > 900 / F], key=lambda u: u[0] - u[1])[:4]); print('frázisok (mp):', [(round(a * F / 1000, 2), round((b - a) * F / 1000, 2)) for a, b in ut])
FR = [[(69, 2), (72, 1), (76, 3)], [(74, 2), (71, 1), (72, 3)], [(69, 2), (74, 1), (77, 3)], [(76, 1), (74, 1), (72, 1), (71, 3)]]
N = int(24 * B * 1000 / F); of = np.zeros(N); os = np.full((N, sp.shape[1]), 1e-12); oa = np.ones((N, sp.shape[1]))
for p, fr in enumerate(FR):
    a, b = ut[p % len(ut)]; q = np.arange(a, b); m0 = np.interp(q, q[z[q]], 69 + 12 * np.log2(f0[q][z[q]] / 440))
    apro = m0 - sima(m0, 90 / F)      # a hang saját apró ingása
    k = int(p * 6 * B * 1000 / F); n = int(5.35 * B * 1000 / F); hol = np.linspace(0, len(q) - 1, n)
    cel = np.concatenate([np.full(int(h * B * 1000 / F) + 1, m - 24.0) for m, h in fr])[:n]
    cel = sima(cel, 32 / F, mode='nearest'); s = np.arange(n) * F / 1000; cel -= 1.0 * np.exp(-s / .07)      # csúszik a hangok közt, alulról indul
    hossz = np.clip((s - 3 * B - .35) / .5, 0, 1); cel += .13 * hossz * np.sin(2 * np.pi * 4.8 * s) - .3 * np.clip((s - s[-1] + .3) / .3, 0, 1)
    of[k:k + n] = 440 * 2 ** ((cel + .8 * np.interp(hol, np.arange(len(q)), apro) - 69) / 12)
    i0 = np.clip(np.round(hol).astype(int), 0, len(q) - 1) + a; e = np.clip(s / .09, 0, 1) * np.clip((s[-1] - s) / .3, 0, 1)
    e *= 1 - .22 * sum(np.exp(-((s - sum(h for _, h in fr[:j]) * B) / .06) ** 2) for j in range(1, len(fr)))      # hangváltáskor kis lélegzetvétel
    szint = np.sqrt(sp[i0].sum(1)); kieg = (np.median(szint) / np.maximum(szint, np.median(szint) * .25)) ** .5
    os[k:k + n] = sp[i0] * (e * kieg)[:, None] ** 2; oa[k:k + n] = ap[i0]
y = pw.synthesize(of, os.copy(order='C'), oa.copy(order='C'), SR, F); L = int(24 * B * SR); y = np.pad(y, (0, L))[:L]; Y = np.fft.rfft(y); fr_ = np.fft.rfftfreq(L, 1 / SR); y = np.fft.irfft(Y * 10 ** ((9 * np.clip(np.log2(np.maximum(fr_, 1) / 170) / 1.6, 0, 1) - 6 * np.clip(np.log2(np.maximum(fr_, 1) / 3500), 0, 2)) / 20), L)      # kis hangszórón is hallatsszon
y[-400:] *= np.linspace(1, 0, 400); y = y / np.abs(y).max() * .7
with wave.open(ki, 'wb') as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((y * 32767).astype(np.int16).tobytes())
