# A nyaraló beszélgetései (ElevenLabs, forrás és hangok: tools/forras/nyaralo/OLVASS.md) mondatonként: hang/sz_n_*.wav. Fából épült, teli szoba: visszhang nincs.
# Futtatás a game/ mappából: python3 tools/nyaralo_hang.py
import subprocess, wave, json, numpy as np
from scipy.signal import butter, sosfilt
R = 22050
def be(f, m=1): return np.frombuffer(subprocess.run(['ffmpeg', '-v', 'error', '-i', f, *(['-af', f'rubberband=pitch={m}'] if m != 1 else []), '-ac', '1', '-ar', str(R), '-f', 's16le', '-'], capture_output=True, check=True).stdout, '<i2') / 32768
A = 'a0 a5 a1 a2 a3 r0 r1 r2 r3 r4'.split()
# Ingrid kislányosabb (Virág, 2026-12-27): a hangja a formánsokkal együtt feljebb megy; a „Papa! Wann geht's los?” a régi felvételről való, változatlanul
FEL = {'ingrid': 1.12}
KI = {'ingrid': 'i1 i2 i4 i5 i6 p_1 p_3 p_5 p_6'.split(), 'ingrid_wann': [None, None, 'i3', None, None, None], 'heidi': [f'h{i}' for i in range(1, 10)] + ['p_2', 'p_4'], 'ute': 'g1b u1 u2 u3 u4 u5'.split(), 'uwe': ['w1', 'w2', 'p_uwe'], 'anyu_de': ['g1', 'g2', 'g3'], 'anyu_hu': A, 'anyu_en': [a + '_en' for a in A]}
nevek = []
def elo(n): return ('sz_' if n.startswith('p_') else 'sz_n_') + n      # p_*: a puszta
for f, nev in KI.items():
    p = f'tools/forras/nyaralo/{f}.mp3'; a = sosfilt(butter(2, [90, 9500], 'band', fs=R, output='sos'), be(p, FEL.get(f, 1)))
    a = np.tanh(a / np.sqrt(np.mean(a[abs(a) > .02] ** 2)) * .19 * 1.1) / 1.1; j = json.load(open(p + '.hatar.json')); assert len(j) == len(nev), f
    for i, (n, (_, k, v, _)) in enumerate(zip(nev, j)):
        if n is None: continue
        e = j[i - 1][2] if i else 0; u = j[i + 1][1] if i + 1 < len(j) else len(a) / R
        x = a[int(max(0, k - min(.08, (k - e) * .5)) * R):int((v + min(.2, (u - v) * .5)) * R)].copy(); m = int(.04 * R); x[:150] *= np.linspace(0, 1, 150); x[-m:] *= np.linspace(1, 0, m)
        for ki in ([n, 'i0'] if n == 'i1' else [n]):
            with wave.open(f'hang/{elo(ki)}.wav', 'w') as w: w.setparams((1, 2, R, len(x), 'NONE', '')); w.writeframes((x / max(1, abs(x).max() / .85) * 32767).astype('<i2').tobytes())
            nevek.append(elo(ki))
print(len(nevek), json.dumps(nevek))
