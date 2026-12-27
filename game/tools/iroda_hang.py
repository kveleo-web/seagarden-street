# Az ebédlő, az iroda és a német telefon hangjai (ElevenLabs; szövegek: docs/irodai-foszlanyok.md): tools/forras/iroda/*.mp3 -> hang/
#  kn_1..kn_12: a szomszéd asztalok mondatai egyenként, a terem visszhangjával; kantin_moraj, iroda_moraj: összemosódó, körbeérő háttér
#  sz_d_*: a német kolléga a folyosón; sz_d_h*: a hívás másik vége, telefonvonalon
import subprocess, json, wave, numpy as np
from scipy.signal import butter, sosfilt, fftconvolve
R = 22050; F = 'tools/forras/iroda/'; r = np.random.default_rng(41)
def be(f): return np.frombuffer(subprocess.run(['ffmpeg', '-v', 'error', '-i', F + f + '.mp3', '-ac', '1', '-ar', str(R), '-f', 's16le', '-'], capture_output=True, check=True).stdout, '<i2') / 32768
def sav(x, lo, hi, k=1): return sosfilt(butter(k, [lo, hi], 'band', fs=R, output='sos'), x)
def terem(x, db, cs, lo=250, hi=2600): t = np.arange(int(cs * 3.5 * R)) / R; b = sav(r.normal(size=len(t)), lo, hi) * np.exp(-t / cs) * db; b[0] = 1; return fftconvolve(np.concatenate([x, np.zeros(len(b))]), b)[:len(x) + len(b)]
def ki(nev, x, rms, el=True):
    x = x / np.sqrt(np.mean(x[abs(x) > abs(x).max() * .06] ** 2)) * rms; x = np.tanh(x * 1.1) / 1.1
    if el: n = int(.01 * R); x[:n] *= np.linspace(0, 1, n); x[-n * 4:] *= np.linspace(1, 0, n * 4)
    with wave.open(f'hang/{nev}.wav', 'w') as w: w.setparams((1, 2, R, len(x), 'NONE', '')); w.writeframes((x * 32767).astype('<i2').tobytes())
    print(nev, round(len(x) / R, 2), 'mp, csúcs', round(abs(x).max(), 2))
def sorok(f):
    a = be(f); j = json.load(open(F + f + '.mp3.json')); sz = ''.join(j['characters']); t = j['character_start_times_seconds']; v = j['character_end_times_seconds']; o = []; h = 0
    for s in sz.split('\n'):
        k = h + (s.index(']') + 2 if s.startswith('[') else 0)
        x = a[max(0, int((t[k] - .06) * R)):int((v[h + len(s) - 1] + .12) * R)]; h += len(s) + 1
        i = np.where(abs(x) > .012)[0]; o.append(x[max(0, i[0] - 300):i[-1] + 1200])
    return o
def tesz(k, x, mp, g): i = np.arange(len(x)) + int(mp * R); np.add.at(k, i % len(k), x * g)
haz, gy, no = sorok('haz'), sorok('gyerek'), sorok('no')
kn = [haz[0], gy[0], haz[1], no[0], gy[1], haz[2], gy[2], haz[3], no[1], gy[3], haz[4], no[2]]
for i, x in enumerate(kn): ki(f'kn_{i + 1}', terem(sav(x, 160, 3400), .05, .3), .16)
# ebédlői moraj: sok mondat egyszerre, távolról, rajta evőeszköz
def moraj(l, hossz, db, hi):
    k = np.zeros(int(hossz * R))
    for i in range(db):
        x = l[i % len(l)]; p = r.uniform(.9, 1.1); x = np.interp(np.arange(0, len(x), p), np.arange(len(x)), x)
        tesz(k, x / x.std(), r.uniform(0, hossz), r.uniform(.4, 1))
    return sav(np.concatenate([k, k]), 170, hi, 2)[len(k):]
ir = sorok('ir1') + sorok('ir2') + sorok('ir3')
def gyuru(x, db, cs): return terem(np.concatenate([x, x]), db, cs)[len(x):2 * len(x)]
m = gyuru(moraj(kn, 19, 44, 1100), .06, .5); e = be('evoeszkoz'); e = e / abs(e).max(); q = np.zeros(len(m)); tesz(q, e, 0, 1); tesz(q, e, 9.4, .7)
ki('kantin_moraj', m / m.std() + q / q.std() * .55, .1, False)
k = gyuru(moraj(ir, 26, 40, 620), .05, .3); k = k / k.std(); v = np.zeros(len(k)); mp = 0
for i in r.permutation(len(ir)): tesz(v, ir[i] / ir[i].std(), mp, .5); mp += 26 / len(ir)      # egy-egy mondat félig kiválik
v = sav(np.concatenate([v, v]), 220, 1250, 1)[len(v):]
ki('iroda_moraj', k + gyuru(v, .06, .3) * .9, .1, False)
kol = sorok('kolnemet')
for n, x in zip(['d_1', 'd_2', 'd_3', 'd_4', 'd_5', 'd_6', 'd_7', 'd_8', 'd_11'], kol): ki('sz_' + n, terem(sav(x, 120, 6000), .035, .35), .17)
for n, x in zip(['d_9', 'd_10'], sorok('kolmagyar')): ki('sz_' + n, terem(sav(x, 120, 6000), .035, .35), .17)
for n, x in zip(['d_h1', 'd_h1b', 'd_h2', 'd_h2b', 'd_h3', 'd_h3b', 'd_h4'], sorok('hivas')):
    x = np.tanh(sav(x, 420, 3000, 3) / .1) ; ki('sz_' + n, x + sav(r.normal(size=len(x)), 500, 3000) * .02, .13)
