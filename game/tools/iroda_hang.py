# Az ebédlő, az iroda és a német telefon hangjai (ElevenLabs; szövegek: docs/irodai-foszlanyok.md): tools/forras/iroda/*.mp3 -> hang/
#  duo_*, alfredo_*: a szomszéd asztal, kn_17..kn_22: a távolabbiak, térben elosztva (sztereó); kantin_moraj, iroda_moraj: összemosódó, körbeérő háttér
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
KN += [(haz[1], -.95, .75), (no[0], .45, .12), (haz[2], -.95, .8), (no[1], .75, .45), (haz[4], -.95, .7), (no[2], .8, .5)]      # kn_17-től: a távolabbi asztalok
for i, (x, o, t) in enumerate(KN[16:]): ki2(f'kn_{i + 17}', x, o, t)
kn = [x[0] for x in KN]
# Összefüggő beszélgetések, egy fájlban, a felvétel saját tempójában. A sorok határát a tools/szohatar.py méri ki
# (.hatar.json), mert a felvételhez kapott idők kihagyják a szüneteket. Az oldal és a távolság soronként más lehet.
def sorai(f, kell=None, vege={}):      # [(ki, hang, szünet utána)]; vege: a sor eddig tart, a lelógó szó nélkül
    a = be(f); j = json.load(open(F + f + '.mp3.hatar.json')); o = []
    for i, (w, k, v, sz) in enumerate(j):
        if kell is None or i in kell:
            v = vege.get(i, v); e = j[i - 1][2] if i else 0; u = j[i + 1][1] if i + 1 < len(j) else len(a) / R
            ra_ = min(1.1 if sz.startswith('[') else .12, max(.02, (k - e) * .8)); n = .04 if i in vege else min(.3, max(.03, (u - v) * .6))
            o.append((w, a[max(0, int((k - ra_) * R)):int((v + n) * R)], (u - v) * .22))
    return o
def melyebb(x, m):      # fiatal hangból idősebb: a hangszín is lejjebb megy, a tempó marad
    p = subprocess.run(['ffmpeg', '-v', 'error', '-f', 'f32le', '-ar', str(R), '-ac', '1', '-i', '-', '-af', f'rubberband=pitch={m}', '-f', 'f32le', '-'], input=x.astype('<f4').tobytes(), capture_output=True, check=True)
    return np.frombuffer(p.stdout, '<f4').astype(float)
def beszelgetes(nev, sorok_, oldal, tavol, eves_=()):
    ero = {w: np.sqrt(np.mean(np.concatenate([x[abs(x) > abs(x).max() * .06] for v, x, _ in sorok_ if v == w]) ** 2)) for w in {s[0] for s in sorok_}}
    ki_, t, N = [], 0, len(sorok_)
    for i, (w, x, cs) in enumerate(sorok_):
        tav = tavol[0] + (tavol[1] - tavol[0]) * i / max(1, N - 1); old = oldal[w == 'B']; y = np.concatenate([x / ero[w] * .17, np.zeros(400)])
        if i in eves_: k = int(((i * 1.3) % 3) * R); y = ra(y, eves[k:k + int(2.4 * R)], .2, .3)[:max(len(y), int(2.6 * R))]
        y = np.tanh(sav(y, 90, 9500 * (1 - tav) ** 1.6 + 1300 * tav, 2 if tav > .4 else 1) * (1 - .74 * tav) * 1.1) / 1.1
        n = int(.006 * R); y[:n] *= np.linspace(0, 1, n); y[-4 * n:] *= np.linspace(1, 0, 4 * n)
        a = (old + 1) * np.pi / 4; ki_.append((t, np.stack([y * np.cos(a), y * np.sin(a)], 1) * 1.3))
        t += len(x) + int(np.clip(sorok_[i + 1][2] if i + 1 < N else .3, .04, .35) * R)
    m = np.zeros((max(k + len(y) for k, y in ki_), 2))
    for k, y in ki_: m[k:k + len(y)] += y
    with wave.open(f'/tmp/_{nev}.wav', 'w') as w: w.setparams((2, 2, R, len(m), 'NONE', '')); w.writeframes((np.clip(m, -.98, .98) * 32767).astype('<i2').tobytes())
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', f'/tmp/_{nev}.wav', '-c:a', 'libvorbis', '-q:a', '3', f'hang/{nev}.ogg'], check=True); os.remove(f'/tmp/_{nev}.wav'); print(nev, round(len(m) / R, 1), 'mp'); return [round(k / R, 1) for k, _ in ki_]
def tapsolos(v):      # a „szekunder szégyen” mondat külön felvétel, a nő többi mondatának hangerejére igazítva
    e = lambda x: np.sqrt(np.mean(x[abs(x) > abs(x).max() * .06] ** 2)); d = sorai('taps' + v); w, x, _ = sorai('szekunder' + v)[2]
    d[8] = (w, x * np.mean([e(y) for q, y, _ in d if q == w]) / e(x), d[8][2]); return d
if __name__ == '__main__':
    KOZEL = (-.3, -.6)
    # új fölvétel Virág javított szövegével (2026-12-30); a beszédhez az „Apgarja” Apgárjának írva, különben elkeni
    print('duo', [beszelgetes('duo_' + ny, sorai(f), KOZEL, (0, 0), (3, 10, 12)) for ny, f in (('hu', 'duo_uj'), ('en', 'duo_en'))])      # a sorok kezdete: a palatábla ehhez igazodik (kantin.gd: SZLOGEN)
    print('alfredo_hu', beszelgetes('alfredo_hu', sorai('otven') + sorai('duo3', range(1, 12)) + sorai('zsolti2'), KOZEL, (0, 0), (3, 6, 11, 16, 24)))
    print('alfredo_en', beszelgetes('alfredo_en', sorai('duo3_en_uj', range(0, 12)) + sorai('zsolti2_en'), KOZEL, (0, 0), (3, 6, 11, 16, 24)))
    for ny, v in (('hu', ''), ('en', '_en')):
        beszelgetes('lift_' + ny, sorai('duo4' + v), (.45, -.5), (.12, .12)); beszelgetes('koltozes_' + ny, sorai('telepules' + v), (-.7, .65), (.3, .3))
        beszelgetes('folyoso_' + ny, sorai('szerver' + v, None, {} if v else {3: 9.22}), (-.5, -.35), (.2, .5))      # elmaradnak mögötte
        beszelgetes('lap_' + ny, sorai('lap' + v), (-.6, -.3), (.22, .22)); beszelgetes('taps_' + ny, tapsolos(v), (.35, .65), (.25, .25))      # a paraván mögött; a sarok mögött
    # a vonaton két néni: a mondataik kezdete a vonat.gd-be megy, mert aki beszél, az mozdul
    sk = {ny: beszelgetes('vonat_' + ny, [(w, melyebb(x, .86) if w == 'B' and not v else x, c) for w, x, c in sorai('vonat' + v)], (-.3, .1), (.1, .1)) for ny, v in (('hu', ''), ('en', '_en'))}
    s = open('scripts/vonat.gd').read(); i = s.index('const SOROK'); open('scripts/vonat.gd', 'w').write(s[:i] + 'const SOROK := ' + json.dumps(sk) + s[s.index('\n', i):])
    # a pesti ház gangján két szomszéd (lepcsohaz.gd): ugyanígy, a sorok kezdetével, mert onnan folytatják, ahol abbahagyták
    sk = {ny: beszelgetes('lepcso_' + ny, sorai('lepcso' + v), (.12, -.15), (.14, .14)) for ny, v in (('hu', ''), ('en', '_en'))}
    for ny in sk: subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', f'hang/lepcso_{ny}.ogg', '-af', 'lowpass=f=620:p=2,lowpass=f=1100,volume=1.7', '-ac', '1', '-c:a', 'libvorbis', '-q:a', '2', f'hang/lepcso_fal_{ny}.ogg'], check=True)      # ugyanaz az ajtón át, a lakásból
    s = open('scripts/lepcsohaz.gd').read(); i = s.index('const SOROK'); open('scripts/lepcsohaz.gd', 'w').write(s[:i] + 'const SOROK := ' + json.dumps(sk) + s[s.index('\n', i):])
    for ny, v in (('hu', ''), ('en', '_en')): beszelgetes('harmadik_' + ny, sorai('../radio/harmadik' + v), (0, 0), (.16, .16))      # hangjáték a rádióból (hangolo.gd)
    # egyetlen taps, kis helyiségben
    t = np.arange(int(.35 * R)) / R; x = sav(r.normal(size=len(t)), 700, 3200, 2) * np.exp(-t * 55) + .5 * sav(r.normal(size=len(t)), 400, 1500, 2) * np.exp(-((t - .006) / .004) ** 2); ki('taps', x, .2)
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
for v in ('', '_en'):      # a vezető a babának mutatkozik be (asztal.gd): a sárkány hangján
    for i, (_, x, _) in enumerate(sorai('vezeto' + v)): ki(f'sz_as_v{i + 1}{v}', terem(sav(x, 110, 7500), .008, .1), .17)
