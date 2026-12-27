# A vonatos bemondó (Alice, ElevenLabs; Virág választása) hangszóróból: tools/forras/vo_*.mp3 -> hang/vo_*.wav
# p1, p2: a pályaudvar tölcsérei, visszhanggal. h1..h5: a kocsi rossz hangszórója; a MARAD-ban nem szereplő részek kiesnek, ahogy a feliratból is.
import subprocess, json, wave, os, numpy as np
from scipy.signal import butter, sosfilt, fftconvolve
R = 22050; F = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'forras')
MARAD = {'h1': ['Tisztelt utas', 'onatunk hátsó', 'omáson', 'kell átszáll', 'Köszönjük.'], 'h3': ['szétkapcs', 'az első két', 'Seagard', 'a többi koc', 'jó pihenést kívánunk.']}
def sav(x, lo, hi, k=2): return sosfilt(butter(k, [lo, hi], 'band', fs=R, output='sos'), x)
def simit(x, mp): n = int(mp * R); return np.convolve(x, np.ones(n) / n, 'same')
for nev in ('p1', 'p2', 'h1', 'h2', 'h3', 'h4', 'h5'):
    r = np.random.default_rng(sum(map(ord, nev))); m = f'{F}/vo_{nev}.mp3'
    a = np.frombuffer(subprocess.run(['ffmpeg', '-v', 'error', '-i', m, '-ac', '1', '-ar', str(R), '-f', 's16le', '-'], capture_output=True, check=True).stdout, '<i2') / 32768
    pu = nev[0] == 'p'; elo, uto = (.35, 2.2) if pu else (.3, .5)
    megy = np.ones(len(a) + int((elo + uto) * R))
    if nev in MARAD:
        j = json.load(open(m + '.json')); sz = ''.join(j['characters']); megy[:] = 0; h = 0
        for d in MARAD[nev]:
            i = sz.index(d, h); h = i + len(d)
            megy[int((elo + j['character_start_times_seconds'][i] - .03) * R):int((elo + j['character_end_times_seconds'][h - 1] + .03) * R)] = 1
        megy = simit(megy, .012)
    a = np.concatenate([np.zeros(int(elo * R)), a, np.zeros(int(uto * R))]); n = len(a); t = np.arange(n) / R; T = t[-1]
    if pu:
        x = sav(a, 340, 4600, 2) + .5 * sav(a, 1500, 2600, 1); x = np.tanh(x / np.percentile(abs(x), 99) * 1.2)
        b = np.zeros(int(1.9 * R)); tb = np.arange(len(b)) / R; b[0] = 1
        for k, g in ((.093, .24), (.171, .14), (.262, .08), (.41, .04)): b[int(k * R)] += g      # a távolabbi oszlopok
        b += sav(r.normal(size=len(b)), 250, 2600, 1) * np.exp(-tb / .42) * (tb > .02) * .016
        y = fftconvolve(x, b)[:n]; y /= abs(y).max(); veg = 1.4
        z = sav(r.normal(size=n), 300, 3000, 1) * .035
    else:
        x = sav(a, 480, 2900, 3) + .9 * sav(a, 900, 1500, 1); x = np.tanh(x / np.percentile(abs(x), 99) * 2.4) * megy
        x[int(.019 * R):] += .22 * x[:-int(.019 * R)]      # a kocsi szűk fala
        y = x / abs(x).max(); veg = .1
        z = sav(r.normal(size=n), 500, 5000, 1) * (.05 + .12 * (1 - megy) * (simit(r.normal(size=n), .02) > 0))
        rec = np.where(r.random(n) < 14 / R * (1 + 6 * (1 - megy)), r.normal(size=n) * .8, 0); z += sav(rec, 600, 6000, 1)
    z *= np.clip(t / .02, 0, 1) * np.clip((T - veg - t) / .04, 0, 1)      # bekapcsolt mikrofon
    y = (y + z) * np.clip((T - t) / .25, 0, 1); y *= .85 / abs(y).max()
    with wave.open(f'hang/vo_{nev}.wav', 'w') as w: w.setparams((1, 2, R, n, 'NONE', '')); w.writeframes((y * 32767).astype('<i2').tobytes())
    print(nev, round(n / R, 2), 'mp', round(20 * np.log10(y.std()), 1), 'dB')
