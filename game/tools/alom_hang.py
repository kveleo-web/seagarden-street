"""Az általános derengés hangja (Virág, 2026-12-29: „sokkal dreamybb”): nagyon halk, lassan lélegző, meleg akkord, dallam nélkül; 32 másodperc, körbeér.
-> hang/alom.wav. Futtatás a game/ mappából: python3 tools/alom_hang.py, utána tools/hang_tomorit.py"""
import numpy as np, wave
SR = 22050; H = 32; N = SR * H; T = np.arange(N) / SR; x = np.zeros(N); r = np.random.default_rng(3)
for m, v in ((45, 1), (52, .8), (57, .7), (61, .5), (64, .55), (68, .35), (71, .3), (76, .14)):
    for d in (-.13, 0, .15):
        F = round(440 * 2 ** ((m + d - 69) / 12) * H) / H; k = r.integers(1, 4); q = r.uniform(0, 6.3)      # egész számú kör: nincs illesztés
        x += v * np.sin(2 * np.pi * F * T + r.uniform(0, 6.3)) * (.55 + .45 * np.sin(2 * np.pi * k * T / H + q))
x = x / np.abs(x).max() * .6
with wave.open('hang/alom.wav', 'wb') as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((x * 32767).astype(np.int16).tobytes())
