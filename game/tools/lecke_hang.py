"""A kocsirádió német nyelvleckéje (Virág, 2026-12-30: az osztrák határon csak ez szóljon). Az adok_hang.py alapja fölé kerül a bemondó és a német mondat.
-> hang/ado_lecke_hu.ogg, ado_lecke_en.ogg; kiírja a sorok kezdetét (adok.gd: LECKE).   python3 tools/lecke_hang.py felvesz | kever"""
import sys, os, re, json, base64, subprocess, wave, urllib.request, urllib.error, numpy as np
from scipy.signal import butter, sosfilt
R = 22050; F = 'tools/forras/teve/lecke_'; T = {k: (h, e) for k, h, e in re.findall(r'"(\w+)": \["((?:[^"\\]|\\.)*)", "((?:[^"\\]|\\.)*)"\]', open('scripts/szovegek.gd').read())}
BEM = {'hu': 'E8fGKK3OUNrGTdmkyRdt', 'en': 'XrExE9yKIg1WjnnlVkGX'}; NEM = 'P2ygBICzuOljdRNfs7RT'      # Réka, Matilda, Kerstin
SOR = [('b', 'ra_l1', '[formal language course narrator] '), ('n', 'ra_l2', '[slowly, clearly] '), ('b', 'ra_l3', ''), ('n', 'ra_l4', '[slowly, clearly] '), ('b', 'ra_l5', ''), ('b', 'ra_l6', '[encouraging, formal] ')]
if sys.argv[1] == 'felvesz':
    for ny in ('hu', 'en'):
        if os.path.exists(f'{F}{ny}.mp3'): continue
        inp = [{'text': m + T[k][ny == 'en'], 'voice_id': BEM[ny] if w == 'b' else NEM} for w, k, m in SOR]
        q = urllib.request.Request('https://api.elevenlabs.io/v1/text-to-dialogue/with-timestamps?output_format=mp3_44100_128', json.dumps({'model_id': 'eleven_v3', 'settings': {'stability': .5}, 'inputs': inp}).encode(), {'xi-api-key': 'kornyezet', 'content-type': 'application/json'})
        try: v = urllib.request.urlopen(q, timeout=110)
        except urllib.error.HTTPError as e: sys.exit(f'{e.code} {e.read()[:300]}')
        print(ny, 'kredit', v.headers.get('character-cost')); d = json.load(v); open(f'{F}{ny}.mp3', 'wb').write(base64.b64decode(d['audio_base64']))
        json.dump([[s['dialogue_input_index'], s['start_time_seconds'], s['end_time_seconds']] for s in d['voice_segments']], open(f'{F}{ny}.mp3.json', 'w'))
be = lambda p: np.frombuffer(subprocess.run(['ffmpeg', '-v', 'error', '-i', p, '-ac', '1', '-ar', str(R), '-f', 's16le', '-'], capture_output=True, check=True).stdout, '<i2') / 32768
def szeletek(p, kulcsok, ny):      # mondatonként [eleje, vége], a valódi csendeknél (csalad_hang.py)
    av, sys.argv = sys.argv, ['x']; sys.path.insert(0, 'tools'); import csalad_hang as c; sys.argv = av
    return c.hatarok(p, json.load(open(p + '.json')), [len(re.sub(r'\W', '', c.T[k][ny == 'en'])) for k in kulcsok])
al = be('hang/ado_lecke.ogg')
for ny in ('hu', 'en'):
    a = be(f'{F}{ny}.mp3'); s = szeletek(f'{F}{ny}.mp3', [q[1] for q in SOR], ny); t = .9; ki = np.zeros(40 * R); k = []
    for i in range(6):
        x = a[int(max(0, s[i][0] - .05) * R):int((s[i][1] + .08) * R)].copy(); x[-900:] *= np.linspace(1, 0, 900)
        x *= .17 / np.sqrt(np.mean(x[abs(x) > .02] ** 2)); k.append(round(t, 2)); ki[int(t * R):int(t * R) + len(x)] += x; t += len(x) / R + (.55 if SOR[i][0] == 'n' else .3)
    n = int((t + 3) * R); y = sosfilt(butter(3, [280, 3400], 'band', fs=R, output='sos'), ki[:n]); y = np.tanh(y * 1.6) / 1.2 + np.resize(al, n) * .16
    with wave.open('/tmp/l.wav', 'w') as w: w.setparams((1, 2, R, n, 'NONE', '')); w.writeframes((y.clip(-1, 1) * 32767).astype('<i2').tobytes())
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', '/tmp/l.wav', '-c:a', 'libvorbis', '-q:a', '3', f'hang/ado_lecke_{ny}.ogg'], check=True); print(ny, k, 'vége', round(t, 1), 'hossz', round(n / R, 1))
