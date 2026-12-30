"""Apuék tévéje és a kocsirádió (Virág, 2026-12-30). A nyers hangok: tools/forras/teve/ (ElevenLabs hangeffekt és zene, sima szöveges kéréssel).
 tv_verseny_hu|en: a versenyautók, fölöttük a kommentátor; tv_foci: a lelátó; tv_ole: olé, csörgés, taps; tv_gol_hu|en: beadás, gól, ujjongás; dal86: a kocsirádió dala.
 A kommentátor mondatai: csalad_hang.py felvesz teve_. Ami még nincs fölvéve, azt kihagyja.   python3 tools/teve_hang.py"""
import sys, subprocess, os, json, numpy as np, wave, re
from scipy.signal import butter, sosfilt
R = 32000; F = 'tools/forras/teve/'; K = 'tools/forras/csalad/'
be = lambda p: np.frombuffer(subprocess.run(['ffmpeg', '-v', 'error', '-i', p, '-ac', '1', '-ar', str(R), '-f', 's16le', '-'], capture_output=True, check=True).stdout, '<i2') / 32768
def ki(nev, x, q=3):
    x = x / max(1, abs(x).max() / .95)
    with wave.open('/tmp/tv.wav', 'w') as w: w.setparams((1, 2, R, len(x), 'NONE', '')); w.writeframes((x * 32767).astype('<i2').tobytes())
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', '/tmp/tv.wav', '-c:a', 'libvorbis', '-q:a', str(q), f'hang/{nev}.ogg'], check=True); print(nev, round(len(x) / R, 1), 'mp')
def doboz(x, a=230, f=5200): x = sosfilt(butter(3, [a, f], 'band', fs=R, output='sos'), x); return np.tanh(x * 1.5) / 1.2      # a tévé hangszórója
def szint(x, r): return x * r / np.sqrt(np.mean(x[abs(x) > .01] ** 2))
def korbe(x, n):      # a vége az elejébe úszik
    v = x[-n:] * np.linspace(1, 0, n); y = x[:-n].copy(); y[:n] = y[:n] * np.linspace(0, 1, n) + v; return y
def szeletek(p, kulcsok, ny):      # mondatonként [eleje, vége], a valódi csendeknél (csalad_hang.py)
    av, sys.argv = sys.argv, ['x']; sys.path.insert(0, 'tools'); import csalad_hang as c; sys.argv = av
    return c.hatarok(p, json.load(open(p + '.json')), [len(re.sub(r'\W', '', c.T[k][ny == 'en'])) for k in kulcsok])
def mondat(cs, ny, i):      # a párbeszéd i-edik mondata
    p = f'{K}{cs}_{ny}.mp3'
    if not os.path.exists(p): return None
    if cs == 'teve_g': a, b = szeletek(p, ['tv_g1', 'tv_g2'], ny)[i]
    else: q = [q for q in json.load(open(p + '.json')) if q[0] == i]; a, b = min(z[1] for z in q), max(z[2] for z in q)      # itt a motorzúgás miatt nincs csend
    x = be(p); x = x[int(max(0, a - .05) * R):int((b + .1) * R)].copy()
    x[-1200:] *= np.linspace(1, 0, 1200); return szint(x, .2)
def ra(x, y, t): i = int(t * R); n = min(len(y), len(x) - i); x[i:i + n] += y[:n]
fut = szint(be(F + 'fut.mp3'), .11); fut = np.tile(korbe(fut, R), 2)
for ny in ('hu', 'en'):
    x = fut.copy()
    for i, t in ((0, 2.5), (1, 15.5)):
        m = mondat('teve_f', ny, i)
        if m is not None: x[int((t - .3) * R):int(t * R) + len(m)] *= .6; ra(x, m, t)
    ki(f'tv_verseny_{ny}', doboz(x))
ki('tv_foci', doboz(korbe(szint(be(F + 'szotyi.mp3'), .07), R)))
ki('tv_ole', doboz(szint(be(F + 'ole.mp3'), .15)))
zaj = szint(be(F + 'golzaj.mp3'), .19)
for ny in ('hu', 'en'):
    a, b = mondat('teve_g', ny, 0), mondat('teve_g', ny, 1); t = 0 if a is None else len(a) / R + .15
    x = np.zeros(int((t + 11) * R))
    if a is not None: ra(x, a, 0); ra(x, b * 1.15, t)
    ra(x, zaj, t + (.9 if a is not None else 0)); x[-R:] *= np.linspace(1, 0, R); ki(f'tv_gol_{ny}', doboz(x)[:int((t + 10) * R)]); print('  a gól', round(t, 2))
d = be(F + 'dal86.mp3'); d = d[int(6.36 * R):]; d[:R // 3] *= np.linspace(0, 1, R // 3); d[-R * 2:] *= np.linspace(1, 0, R * 2)      # az eleje rövidebb, hogy a refrén már az úton szóljon
ki('dal86', np.tanh(sosfilt(butter(2, [150, 5600], 'band', fs=R, output='sos'), szint(d, .17)) * 1.3) / 1.1, 4)
