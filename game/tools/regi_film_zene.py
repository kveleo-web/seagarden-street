"""A nagyszülők régi filmje alatt szóló zene (Virág, 2026-12-30: „a Huntázia legyen valami régi magyar film zenéjeként, csak hangszeresen és modern vájbok nélkül, mamáéknál”).
Virág száma, a Huntázia Parkplacc refrénjének dallama lassú filmtangóként: klarinét, hegedűk, harmonika, zongora, bőgő, egy szordínós trombita. Dob nincs.
Hangszerek: FluidR3 GM (MIT licenc), apt: fluidsynth fluid-soundfont-gm. -> hang/regi_film.ogg   python3 tools/regi_film_zene.py"""
import mido, subprocess, tempfile, os, numpy as np, wave
from scipy.signal import butter, sosfilt
B = 480; BPM = 100; g = np.random.default_rng(1938)
N = {'C': 0, 'C#': 1, 'D': 2, 'Eb': 3, 'E': 4, 'F': 5, 'F#': 6, 'G': 7, 'G#': 8, 'A': 9, 'Bb': 10, 'H': 11}
h = lambda n: N[n[:-1]] + 12 * (int(n[-1]) + 1)
# a refrén, ahogy éneklik (hang, ütem negyedekben); „semmi, semmi, semmi, semmi nem … szól”
A = 'A4 1 Bb4 1 Bb4 1 Bb4 1|Bb4 1.5 A4 .5 G4 2|G4 1 D4 .5 C4 .5 D4 .5 C4 .5 D4 1|C#4 .5 D4 1.5 D4 1 Eb4 .5 D4 .5|C#4 1 Bb3 1 C#5 .5 D5 .5 H4 .5 Bb4 .5|Bb4 3 G#4 1|G4 4|A4 1.5 Bb4 .5 A4 2'
Z = 'A4 .5 D5 .5 C5 .5 D5 .5 C5 .5 D5 .5 C5 .5 D5 .5|D5 1 C5 .5 D5 1.5 C5 .5 Bb4 .5|Bb4 4|Eb5 1.5 D5 .5 C#5 .5 H4 .5 Bb4 1|Bb4 1 C5 1 A4 1 Bb4 .5 A4 .5|Bb4 1 A4 1 Bb4 .5 A4 .5 F#4 1|G4 4|G4 3 r 1'
AK = ['Gm', 'Gm', 'D7', 'Gm', 'D7', 'Gm', 'Cm', 'D7', 'D7', 'D7', 'Gm', 'Cm', 'D7', 'D7', 'Gm', 'Gm']
H = {'Gm': ('G2', 'D2', ('G3', 'Bb3', 'D4')), 'Cm': ('C2', 'G2', ('G3', 'C4', 'Eb4')), 'D7': ('D2', 'A2', ('F#3', 'A3', 'C4'))}
sav = {}
def hang(cs, m, t, d, v): sav.setdefault(cs, []).append((t + g.normal(0, .012), m, d, int(np.clip(v + g.normal(0, 4), 20, 120))))
def dallam(cs, sor, t0, v, okt=0, rov=.96, csak=None):
    for i, ut in enumerate(sor.split('|')):
        t = t0 + i * 4; x = ut.split()
        for n, d in zip(x[::2], x[1::2]):
            d = float(d)
            if n != 'r' and (csak is None or i in csak): hang(cs, h(n) + okt, t, d * rov, v + (6 if t % 2 == 0 else 0))
            t += d
T = A + '|' + Z; L = 16
for k in range(2):
    t0 = k * L * 4
    for i, a in enumerate(AK):
        t = t0 + i * 4; b1, b2, ak = H[a]
        hang('bogo', h(b1), t, .9, 74); hang('bogo', h(b2), t + 2, .9, 64); hang('bogo', h(b1) if i % 4 != 3 else h(b2), t + 3.5, .4, 52)      # tangóbasszus
        for q, d, e in ((0, .35, 56), (1, .35, 46), (2, .35, 52), (3, .3, 46), (3.5, .3, 40)): [hang('zongora', h(m), t + q, d, e) for m in ak]
        for m in ak: hang('vonos', h(m) + 12, t, 3.9, 40 if k == 0 else 50)
        if k == 1: [hang('harmonika', h(m), t + 2, 1.8, 40) for m in ak[1:]]
    if k == 0: dallam('klarinet', T, t0, 84)
    else:
        dallam('hegedu', T, t0, 86, 12); dallam('vonos2', T, t0, 58)
        for i, f in ((5, 'D5 .5 Eb5 .5 F#5 .5 G5 1'), (6, 'G5 .5 F#5 .5 Eb5 .5 D5 1'), (10, 'D5 .5 Eb5 .5 F#5 .5 G5 1')):      # a trombita felel a hosszú hangokra
            t = t0 + i * 4 + 1.5; x = f.split()
            for n, d in zip(x[::2], x[1::2]): hang('trombita', h(n), t, float(d) * .8, 60); t += float(d)
PR = {'bogo': 32, 'zongora': 0, 'vonos': 48, 'vonos2': 48, 'harmonika': 21, 'klarinet': 71, 'hegedu': 40, 'trombita': 59}
mf = mido.MidiFile(ticks_per_beat=B); tr = mido.MidiTrack(); mf.tracks.append(tr); tr.append(mido.MetaMessage('set_tempo', tempo=mido.bpm2tempo(BPM)))
for c, (n, s) in enumerate(sav.items()):
    tr = mido.MidiTrack(); mf.tracks.append(tr); tr.append(mido.Message('program_change', channel=c, program=PR[n])); ev = []
    for t, m, d, v in s: ev += [(max(0, t), 1, m, v), (max(0, t) + d, 0, m, 0)]
    if n in ('hegedu', 'klarinet'): ev += [(q / 4, 2, 1, int(28 + 26 * abs(np.sin(q * .9)))) for q in range(L * 32)]      # rezgetés
    e = 0
    for t, k, m, v in sorted(ev):
        q = int(t * B); tr.append(mido.Message('note_on' if k == 1 else 'note_off', channel=c, note=m, velocity=v, time=q - e) if k < 2 else mido.Message('control_change', channel=c, control=1, value=v, time=q - e)); e = q
D = tempfile.mkdtemp(); mf.save(D + '/f.mid'); R = 32000
subprocess.run(['fluidsynth', '-ni', '-g', '.7', '-r', str(R), '-F', D + '/f.wav', '/usr/share/sounds/sf2/FluidR3_GM.sf2', D + '/f.mid'], check=True, capture_output=True)
x = np.frombuffer(subprocess.run(['ffmpeg', '-v', 'error', '-i', D + '/f.wav', '-ac', '1', '-f', 's16le', '-'], capture_output=True, check=True).stdout, '<i2') / 32768
n = int(2 * L * 4 * 60 / BPM * R); y = x[:n].copy(); v = x[n:2 * n]; y[:len(v)] += v      # a lecsengés az elejére kerül: körbeér
# optikai filmhang: keskeny sáv, lassú nyávogás, sercegés
q = np.arange(n) / R; y = np.interp((np.arange(n) + R * (.0016 * np.sin(2 * np.pi * q * round(.55 * n / R) / (n / R)) + .00025 * np.sin(2 * np.pi * q * round(6 * n / R) / (n / R)))) % n, np.arange(n), y)
y = sosfilt(butter(3, [190, 4200], 'band', fs=R, output='sos'), np.tile(y, 2))[n:]; y = np.tanh(y / abs(y).max() * 2.2) / np.tanh(2.2)
z = sosfilt(butter(1, [700, 4000], 'band', fs=R, output='sos'), g.normal(0, .012, n)); k = g.random(n) < 5 / R; z += sosfilt(butter(1, 3000, fs=R, output='sos'), k * g.normal(0, .5, n))
y = (y * .34 + z * .5).clip(-1, 1)
w = wave.open(D + '/k.wav', 'w'); w.setparams((1, 2, R, n, 'NONE', '')); w.writeframes((y * 32767).astype('<i2').tobytes()); w.close()
subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', D + '/k.wav', '-c:a', 'libvorbis', '-q:a', '3', 'hang/regi_film.ogg'], check=True); print('regi_film', round(n / R, 1), 'mp')
