# A FLIDA hangja, mindkettő körbeér:
#  hang/flida_radio.wav – a mennyezeti hangszóró: kitalált osztrák műsor (ElevenLabs-hang), visszhang nélkül: a bolt tele van pakolva (Virág, 2026-12-27) és saját, 80-as évekbeli hangzású zene (ElevenLabs Music), tompán
#  hang/flida_bolt.wav – a vásárlók: zacskó, vállfa, üvegcsék, kosár, pénztárgép; zúgás és visszhang nélkül
import subprocess, wave, numpy as np
from scipy.signal import butter, sosfilt, fftconvolve
R = 22050; r = np.random.default_rng(88)
def be(f): return np.frombuffer(subprocess.run(['ffmpeg', '-v', 'error', '-i', f, '-ac', '1', '-ar', str(R), '-f', 's16le', '-'], capture_output=True, check=True).stdout, '<i2') / 32768
def sav(x, lo, hi, k=2): return sosfilt(butter(k, [lo, hi], 'band', fs=R, output='sos'), x)
def tesz(k, x, mp, g=1.0): i = np.arange(len(x)) + int(mp * R); np.add.at(k, i % len(k), x * g)      # ami túlnyúlik, az elejére kerül
def ki(nev, x, cs):
    x = x / abs(x).max() * cs
    with wave.open(f'hang/{nev}.wav', 'w') as w: w.setparams((1, 2, R, len(x), 'NONE', '')); w.writeframes((x * 32767).astype('<i2').tobytes())
    print(nev, round(len(x) / R, 2), 'mp', round(20 * np.log10(x.std()), 1), 'dB, varrat', round(abs(x[0] - x[-1]), 3))
z, m = be('tools/forras/flida_zene.mp3'), be('tools/forras/flida_musor.mp3')
z = z[int(1.0 * R):int(28.4 * R)] / .16; m = m / np.sqrt(np.mean(m[abs(m) > .02] ** 2))
k = np.zeros(int((len(z) + len(m)) - 2.6 * R))      # a zene a bemondó utolsó szavai alá úszik be, a végén ő szól rá
tesz(k, z, 0, .8); tesz(k, m, len(z) / R - 1.3)
k = np.tanh(k * .45); k = sav(np.concatenate([k[-R:], k]), 200, 4300, 1)[R:]; k += .2 * sav(np.concatenate([k[-R:], k]), 700, 1300, 1)[R:]
ki('flida_radio', k, .8)
v = be('tools/forras/zorej/vasarlok.mp3'); v = v / abs(v).max(); n = R; g = np.linspace(0, 1, n)
v[:n] = v[:n] * g ** .5 + v[-n:] * (1 - g) ** .5; v = v[:-n]      # az eleje és a vége összeér
b = np.tile(v, 2); p, ko = be('tools/forras/zorej/penztar.mp3'), be('tools/forras/zorej/kosar.mp3')
e = np.zeros(len(b))
for mp, g in ((2.6, .5), (9.4, .34), (14.8, .45)): tesz(e, p, mp, g)
for mp, g in ((6.1, .3), (13.3, .18)): tesz(e, ko, mp, g)
b = sav(b * .8 + e * .9, 90, 3200, 1)
ki('flida_bolt', np.tanh(b / b.std() * .5), .6)      # az áru elnyeli a magasat
