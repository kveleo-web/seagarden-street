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
# a pénztárnál: „Wie immer?” „Wie immer.” (tools/forras/wieimmer.txt)
import json
for i in (1, 2):
    a = be(f'tools/forras/wieimmer_{i}.mp3'); a = sav(a, 110, 6000, 1); a = a / np.sqrt(np.mean(a[abs(a) > .02] ** 2)) * .16
    o = np.zeros(0)
    for n, (_, k, v, _) in enumerate(json.load(open(f'tools/forras/wieimmer_{i}.mp3.json'))):
        x = a[int(k * R):int(v * R)]; w = np.where(abs(x) > .015)[0]; x = x[max(0, w[0] - 300):w[-1] + 1200]; o = np.concatenate([o, x, np.zeros(int(R * (.3, 1.7, .25, 0)[n]))])      # köztük csendben becsomagol
    ki(f'flida_penz{i}', o, min(.75, abs(o).max()))
# két nő a polcnál: szelektív, a magyar szomszédok, a drága autó (tools/forras/flida_nok.txt); szárazon, közelről, egyben, hogy a szünetek is övék legyenek
a = be('tools/forras/flida_nok.mp3'); a = sav(a, 100, 8500, 1); a = a / np.sqrt(np.mean(a[abs(a) > .02] ** 2)) * .17; a = np.tanh(a * 1.1) / 1.1
w = np.where(abs(a) > .015)[0]; a = a[max(0, w[0] - 400):w[-1] + 1500]
# ugyanez a mátrixtáblából (tabla88.gd): előtte egy kis dallam és csend (ELO = 9 mp), utána megint a dallam; kis hangszóró
d = np.zeros(int(72 * R)); q = a / abs(a).max() * .8; d[int(9 * R):int(9 * R) + len(q)] += q
for kezd in (.4, 64.2):
    for i, f in enumerate((523.25, 659.26, 783.99, 659.26, 1046.5)):
        s = np.arange(int(1.6 * R)) / R; tesz(d, np.sin(2 * np.pi * f * s + .6 * np.sin(4 * np.pi * f * s)) * np.exp(-s * 3.2) * np.minimum(1, s * 200) * .3, kezd + i * .3)
d = sav(np.tanh(d * 1.2), 240, 5200, 1); ki('flida_duft', d, .75)
# a biztonsági őr három mondata (tools/forras/flida_or.mp3): szláv akcentusú, folyékony osztrák német, kurtán (Virág, 2026-12-27)
a = be('tools/forras/flida_or.mp3'); a = sav(a, 90, 9000, 1); a = a / np.sqrt(np.mean(a[abs(a) > .02] ** 2)) * .19; a = np.tanh(a * 1.1) / 1.1
for i, (k, v) in enumerate(((.02, 2.28), (2.46, 5.28), (5.46, 7.7))): ki(f'sz_f_o{i + 1}', a[int(k * R):int(v * R)], min(.85, abs(a).max()))
# anyu (Annika, eleven_v3, nyelv: hu). A német két mondat szándékosan magyaros helyesírással készült, ettől magyar az akcentusa:
#   "Entschuldigung, ich szúhe nur den Teszter!" / "Oh! Das vuszte ich nicht. Entschuldigung!"      (Virág, 2026-12-27)
#   Az Entschuldigungot szépen ki tudja mondani, azt begyakorolta.
def anyu(f, reszek):
    a = sav(be(f), 90, 9000, 1); a = np.tanh(a / np.sqrt(np.mean(a[abs(a) > .02] ** 2)) * .19 * 1.1) / 1.1
    for nev, tol, ig in reszek:
        x = a[max(0, int((tol - .07) * R)):int((ig + .16) * R)].copy(); n = int(.05 * R); x[:200] *= np.linspace(0, 1, 200); x[-n:] *= np.linspace(1, 0, n); ki('sz_' + nev, x, min(.85, abs(x).max()))
# régi hang, a csalad_hang.py may_flida és mayde váltja (2026-12-30): anyu('tools/forras/flida_anyu_de.mp3', (('f_a4', .08, 2.7), ('f_a5', 3.34, 5.88)))
# régi hang, a csalad_hang.py may_flida és mayde váltja (2026-12-30): anyu('tools/forras/flida_anyu_hu.mp3', (('f_a1', .1, 1.94), ('f_a1b', 2.42, 4.18), ('f_hivas', 4.88, 5.86), ('f_a2', 6.4, 7.88), ('f_a3', 8.28, 10.76), ('f_a3b', 11.24, 12.68), ('f_a3c', 12.86, 14.88)))
