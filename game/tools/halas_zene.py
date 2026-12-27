"""A halas jelenet zenéje: saját szám a kilencvenes évek eleji magyar pop-rap-jazz hangulatában (Virág, 2026-12-28). Kreditbe kerül, egyszer kell.
python3 tools/halas_zene.py   -> tools/forras/zene/halas.mp3; a vágás a fájl végén."""
import json, os, urllib.request, urllib.error
KI = 'tools/forras/zene/halas.mp3'
P = ('Early 1990s Eastern European summer pop: cheeky, playful, a bit homemade. Swinging new jack beat with a dusty breakbeat, walking synth bass, jazzy Rhodes seventh chords, '
     'bright brass stabs, a loose saxophone lick. Two women sing wordless scat in close harmony, ba-da-ba and pa-pa-pa, teasing and laughing, no real words. '
     'Warm cassette sound, 104 bpm, starts right on the beat with no intro, steady groove to the end, no fade out.')
if not os.path.exists(KI):
    r = urllib.request.Request('https://api.elevenlabs.io/v1/music?output_format=mp3_44100_128', json.dumps({'prompt': P, 'music_length_ms': 46154, 'model_id': 'music_v1'}).encode(), {'xi-api-key': 'kornyezet', 'content-type': 'application/json'})
    try: v = urllib.request.urlopen(r, timeout=115); open(KI, 'wb').write(v.read()); print('kesz', v.headers.get('character-cost'))
    except urllib.error.HTTPError as e: print(e.code, e.read()[:400])

# --- vágás: egész ütem hosszú, a vége átúszik az elejébe; kicsit tompább, mert a bódé rádiójából szól -> hang/halas.ogg
import subprocess, numpy as np
R = 44100; x = np.frombuffer(subprocess.run(['ffmpeg', '-v', 'error', '-i', KI, '-ac', '1', '-ar', str(R), '-f', 's16le', '-'], capture_output=True).stdout, '<i2') / 32768
h = 441; e = np.log1p(200 * np.array([np.abs(np.diff(x[i:i + h])).mean() for i in range(0, len(x) - h, h)])); o = np.maximum(0, np.diff(e)); o -= o.mean()
def ero(L): L0 = int(L); return (o[:-L0 - 1] * ((1 - L + L0) * o[L0:-1] + (L - L0) * o[L0 + 1:])).mean()
bpm = max(np.arange(90, 118, .02), key=lambda b: ero(100 * 240 / b) + ero(100 * 60 / b) + ero(100 * 960 / b)); utem = 240 / bpm
kezd = np.flatnonzero(np.abs(x) > .05)[0] / R; n = int((len(x) / R - kezd - .15) / utem); n -= n % 2; A = int(kezd * R); L = int(n * utem * R); F = int(.06 * R)
y = x[A:A + L].copy(); v = np.linspace(0, 1, F); veg = x[A + L:A + L + F]; y[:len(veg)] = y[:len(veg)] * np.sqrt(v[:len(veg)]) + veg * np.sqrt(1 - v[:len(veg)])
print('bpm', round(bpm, 2), 'utem', n, 'hossz', round(L / R, 2), 'kezd', round(kezd, 3))
subprocess.run(['ffmpeg', '-y', '-v', 'error', '-f', 's16le', '-ar', str(R), '-ac', '1', '-i', '-', '-af', 'highpass=f=110,lowpass=f=7500,loudnorm=I=-17:TP=-2,aresample=44100', '-c:a', 'libvorbis', '-q:a', '3', 'hang/halas.ogg'], input=(y * 32767).clip(-32767, 32767).astype('<i2').tobytes())
