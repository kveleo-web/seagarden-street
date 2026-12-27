# Az ebédlő, az iroda és a német telefon hangjai (ElevenLabs; szövegek: docs/irodai-foszlanyok.md): tools/forras/iroda/*.mp3 -> hang/
#  kn_1..kn_16: a szomszéd asztal párbeszéde, evés közben, kn_17..kn_22: a távolabbiak, térben elosztva (sztereó); kantin_moraj, iroda_moraj: összemosódó, körbeérő háttér
#  sz_d_*: a német kolléga a folyosón; sz_d_h*: a hívás másik vége, telefonvonalon
import os, subprocess, json, wave, numpy as np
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
# Ebédlő (Virág, 2026-12-27): száraz, tiszta hang, mert a terem tele van tárgyakkal; a távolságot a hangerő, a tompaság és az oldal adja.
# (mondat, oldal -1..1, távolság 0..1); a sárkány és a vagány apuka a szomszéd asztalnál ül, Bluem mellett
def ki2(nev, x, old, tav):
    x = sav(x, 90, 9500 * (1 - tav) ** 1.6 + 1300 * tav, 2 if tav > .4 else 1); x = x / np.sqrt(np.mean(x[abs(x) > abs(x).max() * .06] ** 2)) * .17 * (1 - .74 * tav); x = np.tanh(x * 1.1) / 1.1
    if tav > .2:      # a messzebbi hang az asztallapokról is visszaver, de nem cseng
        for ms, g in ((7, .3), (13, .2), (21, .12)): d = int(ms * R / 1000); x[d:] += x[:-d] * g * tav
    n = int(.008 * R); x[:n] *= np.linspace(0, 1, n); x[-6 * n:] *= np.linspace(1, 0, 6 * n)
    a = (old + 1) * np.pi / 4; k = int(abs(old) * .0005 * R); m = np.zeros((len(x) + k, 2))
    m[(k if old > 0 else 0):(len(x) + (k if old > 0 else 0)), 0] = x * np.cos(a) * 1.3; m[(k if old < 0 else 0):(len(x) + (k if old < 0 else 0)), 1] = x * np.sin(a) * 1.3
    with wave.open(f'hang/{nev}.wav', 'w') as w: w.setparams((2, 2, R, len(m), 'NONE', '')); w.writeframes((np.clip(m, -.98, .98) * 32767).astype('<i2').tobytes())
    print(nev, round(len(m) / R, 2), 'mp, csúcs', round(abs(m).max(), 2))
haz, no = sorok('haz'), sorok('no')
# a szomszéd asztal egyben felvett párbeszéde (tools/parbeszed.py, duo.txt), aki kapkod, az is hallja a húg lakását és Katit
def vag(x): i = np.where(abs(x) > .012)[0]; return x[max(0, i[0] - 400):i[-1] + 1500]
def duoja(f): a = be(f); return [vag(a[int(k * R):int(v * R)]) for _, k, v, _ in json.load(open(F + f + '.mp3.json'))]
duo = duoja('duo2'); duo[1] = duoja('duo')[1]      # az Apgart az első felvételen mondja tisztán
# evés közben beszélnek: korty, falat, evőeszköz a saját asztaluknál
def et(f): x = be('../zorej/' + f); return x / abs(x).max()
korty, eves = et('korty'), et('eves')
def ra(x, z, mp, g):
    k = int(mp * R); o = np.zeros(max(len(x), k + len(z))); o[:len(x)] += x; o[k:k + len(z)] += z * g * abs(x).max(); return o
hossz = [len(x) / R for x in duo]
duo[0] = ra(duo[0], korty, hossz[0] - .1, .5)
duo[1] = ra(duo[1], eves[:int(2.6 * R)], .4, .35)
duo[3] = ra(duo[3], eves[int(2.4 * R):int(5.2 * R)], .8, .4)
duo[5] = ra(duo[5], eves[int(1 * R):int(3.4 * R)], .2, .4)
duo[9] = ra(duo[9], korty, hossz[9] - .2, .5)
duo[10] = ra(duo[10], eves[:int(5 * R)], 1, .35)
duo[12] = ra(duo[12], eves[int(3 * R):], .3, .35)
KN = [(x, -.3 if i % 2 == 0 else -.6, 0 if i % 2 == 0 else .05) for i, x in enumerate(duo)]
KN += [(haz[1], -.95, .75), (no[0], .75, .4), (haz[2], -.95, .8), (no[1], .75, .45), (haz[4], -.95, .7), (no[2], .8, .5)]      # kn_17-től: a távolabbi asztalok
for i, (x, o, t) in enumerate(KN): ki2(f'kn_{i + 1}', x, o, t)
kn = [x[0] for x in KN]
# Hosszabb foszlányok: alfredo = ebédlő folytatása, duo_en = az eleje angolul, lift = kiárusítás és költözés, folyoso = szerverek. Ogg-ban, mert hosszúak.
def blokk(nev, sorok, oldal, tavol):      # oldal: (A, B), tavol: (első, utolsó mondat)
    for i, (ki_, x) in enumerate(sorok):
        t = tavol[0] + (tavol[1] - tavol[0]) * i / max(1, len(sorok) - 1); ki2('_t', x, oldal[ki_ == 'B'], t)
        subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', 'hang/_t.wav', '-c:a', 'libvorbis', '-q:a', '3', f'hang/{nev}_{i + 1}.ogg'], check=True)
    os.remove('hang/_t.wav')
def ketten(f, ki_hagy=()): a = be(f); return [(w, vag(a[int(k * R):int(v * R)])) for i, (w, k, v, _) in enumerate(json.load(open(F + f + '.mp3.json'))) if i not in ki_hagy]
def eszik(l, hol): return [(w, ra(x, eves[int(k * R):int((k + 2.4) * R)], .2, .35) if i in hol else x) for i, (w, x) in enumerate(l) for k in [(i * 1.3) % 3]]
# az angol duo3 még a régi szöveg, a szerverek nélkül; az új (duo3_en_uj.txt) felvételre vár, akkor a kihagyás is törlendő
for ny, v in (('hu', ''), ('en', '_en')):
    blokk('alfredo_' + ny, eszik(ketten('duo3' + v, (9, 10, 11, 12) if v else ()), (3, 6, 11, 16, 24)), (-.3, -.6), (0, .05))
    blokk('lift_' + ny, ketten('duo4' + v), (.45, -.5), (.12, .12))
    blokk('koltozes_' + ny, ketten('telepules' + v), (-.7, .65), (.3, .3))
    blokk('folyoso_' + ny, ketten('szerver' + v), (-.5, -.35), (.2, .5))      # elmaradnak mögötte
blokk('duo_en', eszik(ketten('duo_en'), (3, 10, 12)), (-.3, -.6), (0, .05))
# ebédlői moraj: sok mondat egyszerre, távolról, rajta evőeszköz
def moraj(l, hossz, db, hi):
    k = np.zeros(int(hossz * R))
    for i in range(db):
        x = l[i % len(l)]; p = r.uniform(.9, 1.1); x = np.interp(np.arange(0, len(x), p), np.arange(len(x)), x)
        tesz(k, x / x.std(), r.uniform(0, hossz), r.uniform(.4, 1))
    return sav(np.concatenate([k, k]), 170, hi, 2)[len(k):]
ir = sorok('ir1') + sorok('ir2') + sorok('ir3')
def gyuru(x, db, cs): return terem(np.concatenate([x, x]), db, cs)[len(x):2 * len(x)]
m = moraj(haz + no + kn[:4], 19, 34, 900); e = be('evoeszkoz'); e = e / abs(e).max(); q = np.zeros(len(m)); tesz(q, e, 0, 1); tesz(q, e, 9.4, .7)
ki('kantin_moraj', m / m.std() + q / q.std() * .55, .1, False)
k = gyuru(moraj(ir, 26, 40, 620), .012, .2); k = k / k.std(); v = np.zeros(len(k)); mp = 0
for i in r.permutation(len(ir)): tesz(v, ir[i] / ir[i].std(), mp, .5); mp += 26 / len(ir)      # egy-egy mondat félig kiválik
v = sav(np.concatenate([v, v]), 220, 1250, 1)[len(v):]
ki('iroda_moraj', k + gyuru(v, .012, .2) * .9, .1, False)
kol = sorok('kolnemet')
for n, x in zip(['d_1', 'd_2', 'd_3', 'd_4', 'd_5', 'd_6', 'd_7', 'd_8', 'd_11'], kol): ki('sz_' + n, terem(sav(x, 120, 7000), .009, .14), .17)
for n, x in zip(['d_9', 'd_10'], sorok('kolmagyar')): ki('sz_' + n, terem(sav(x, 120, 7000), .009, .14), .17)
for n, x in zip(['d_h1', 'd_h1b', 'd_h2', 'd_h2b', 'd_h3', 'd_h3b', 'd_h4'], sorok('hivas')):
    x = np.tanh(sav(x, 420, 3000, 3) / .1) ; ki('sz_' + n, x + sav(r.normal(size=len(x)), 500, 3000) * .02, .13)
