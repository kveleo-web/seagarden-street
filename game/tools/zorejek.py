# Zörejek a játékhoz: tools/forras/zorej/*.mp3 -> hang/*.wav. Vágás, zajtalanítás, egyforma hangerő.
# Virág készítette: kerek, ertesites, cica, kutya_nyusz, kutya_orul, szendvics. A többit a tools/zorej.py. Mind ElevenLabs.
import subprocess, wave, numpy as np
from scipy.signal import stft, istft
R = 22050
# név: (kezdet, hossz, zajszűrés dB-ben, csúcs)
L = {'kerek': (2.0, 6.0, 0, .5), 'ertesites': (0, .6, 0, .6), 'cica': (0, .6, 8, .6), 'kutya_nyusz': (.1, 2.7, 10, .7), 'kutya_orul': (0, 1.5, 10, .7), 'szendvics': (0, 5, 0, .7),
     'hal': (0, 1.6, 6, .7), 'sor': (0, 1, 6, .7), 'salata': (0, 1, 6, .7), 'uborka': (0, .8, 6, .8), 'as': (0, 1.2, 6, .6), 'omlik': (0, 2, 0, .6), 'vodor': (0, 1, 6, .7),
     'tegely_le': (0, 1.2, 0, .6), 'tegely_ra': (0, 1, 0, .6), 'krem': (0, 2, 0, .6), 'uveg': (.5, 2.3, 0, .6),
     'var_kulcs': (0, .8, 0, .5), 'var_szorny': (0, .8, 0, .5), 'var_elmerul': (0, 1.8, 0, .6), 'kvak': (0, .27, 6, .6), 'var_kapu': (0, 1, 0, .5)}      # az ágyrugó: tools/agy_hang.py
for nev, (k, h, zaj, cs) in L.items():
    sz = 'highpass=f=70' + (f',afftdn=nr={zaj}:nf=-50' if zaj else '')
    a = np.frombuffer(subprocess.run(['ffmpeg', '-v', 'error', '-ss', str(k), '-t', str(h), '-i', f'tools/forras/zorej/{nev}.mp3', '-af', sz, '-ac', '1', '-ar', str(R), '-f', 's16le', '-'], capture_output=True, check=True).stdout, '<i2') / 32768
    if nev == 'szendvics':      # a rágás alig áll ki az alapzajból: ami az átlagos zajszint körül van, az elhalkul
        _, _, Z = stft(a, R, nperseg=512); m = abs(Z); zz = np.median(m, 1, keepdims=True)
        g = np.clip((m - 2.1 * zz) / (m + 1e-9), .06, 1); a = istft(Z * g, R, nperseg=512)[1]
        e = np.array([np.sum(a[i:i + int(2.2 * R)] ** 2) for i in range(0, len(a) - int(2.2 * R), 1100)]); i = e.argmax() * 1100; a = a[i:i + int(2.2 * R)]
        a = a / abs(a).max(); a = np.sign(a) * abs(a) ** .55
    if nev in ('kerek', 'krem', 'uveg'):      # körbeér: a vége az elejébe úszik; a halkabb részek felhúzva
        if nev == 'kerek': e = np.convolve(a ** 2, np.ones(R) / R, 'same') ** .5; a = a / (e + e.max() * .15)
        n = R if nev == 'kerek' else R // 4; g = np.linspace(0, 1, n); a = a.copy(); a[:n] = a[:n] * g ** .5 + a[-n:] * (1 - g) ** .5; a = a[:-n]
    else:
        w = 220; e = np.array([abs(a[i:i + w]).max() for i in range(0, len(a) - w, w)]); on = np.flatnonzero(e > e.max() * .05)
        a = a[max(0, on[0] * w - 200):(on[-1] + 2) * w + 900].copy(); f = min(900, len(a) // 4); a[-f:] *= np.linspace(1, 0, f); a[:60] *= np.linspace(0, 1, 60)
    a = a / abs(a).max() * cs
    with wave.open(f'hang/{nev}.wav', 'w') as w_: w_.setparams((1, 2, R, len(a), 'NONE', '')); w_.writeframes((a * 32767).astype('<i2').tobytes())
    e = np.array([np.sqrt(np.mean(a[i:i + 1102] ** 2)) for i in range(0, max(1, len(a) - 1102), 1102)])
    print(f'{nev:12} {len(a)/R:.2f} mp  rms {20*np.log10(a.std()):.0f}  |', ' '.join(str(int(20 * np.log10(x + 1e-5))) for x in e[:30]))
