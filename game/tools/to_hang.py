"""A nyaraló hangjai: hullam.wav (tó csapkodja a stéget), tucsok.wav, siraly.wav, arboc.wav (kötél az árbocon); suttog.wav a koromsötét módhoz: a játék saját
hallott beszélgetései visszafelé, lelassítva. Számolva, idegen minta nélkül. Futtatás a game/ mappából."""
import wave, subprocess, numpy as np
R = 22050; r = np.random.default_rng(7)
def sav(x, a, b): f = np.fft.rfftfreq(len(x), 1 / R); X = np.fft.rfft(x); return np.fft.irfft(X / (1 + (a / np.maximum(f, 1)) ** 4) / (1 + (f / b) ** 4), len(x))
def ki(n, x, cs=.6):
    x = np.tanh(x / np.abs(x).max() * 1.1) * cs
    with wave.open(f'hang/{n}.wav', 'w') as w: w.setparams((1, 2, R, len(x), 'NONE', '')); w.writeframes((x * 32767).astype('<i2').tobytes())
D = 16; N = D * R; x = np.zeros(N)
def be(s, k, g): i = (np.arange(len(s)) + int(k * R)) % N; np.add.at(x, i, s * g)
for i in range(6):      # hosszú, lapos hullám
    n = int(4.6 * R); u = np.linspace(0, 1, n); be(sav(r.normal(size=n), 160, 1500) * np.sin(np.pi * u ** .6) ** 2 * 3, i * D / 6 + r.uniform(0, .6), r.uniform(.5, 1))
for _ in range(34):      # loccsanás a cölöpön
    n = int(.22 * R); u = np.arange(n) / R; f = r.uniform(280, 620); be(np.sin(2 * np.pi * (f * u + f * 1.2 * u * u)) * np.exp(-u * 24) * np.minimum(1, u / .01), r.uniform(0, D), r.uniform(.1, .45))
ki('hullam', x)
D = 8; N = D * R; t = np.arange(N) / R; x = np.zeros(N)
for f, k, g in ((4300, 3.25, 1), (4720, 2.75, .5), (3900, 2.0, .4)):
    c = (t * k) % 1; x += np.sin(2 * np.pi * f * t) * (np.sin(2 * np.pi * 38 * t) > 0) * np.clip(np.sin(np.pi * c / .55), 0, 1) * (c < .55) * g
ki('tucsok', sav(x, 2500, 6000), .35)
x = np.zeros(int(2.2 * R))
for k, d in ((0, .5), (.55, .38), (.98, .32), (1.36, .5)):
    u = np.arange(int(d * R)) / R; f = 1250 + 520 * np.sin(np.pi * np.minimum(1, u / d) ** .5) - 260 * u / d; ph = 2 * np.pi * np.cumsum(f) / R; i = int(k * R); x[i:i + len(u)] += (np.sin(ph) + .5 * np.sin(2 * ph) + .25 * np.sin(3 * ph)) * np.sin(np.pi * u / d) ** .7
ki('siraly', x, .4)
D = 9; N = D * R; x = np.zeros(N)
for k in np.cumsum(r.uniform(.5, 1.7, 7)): u = np.arange(int(.5 * R)) / R; be(sum(np.sin(2 * np.pi * f * u) * g for f, g in ((2100, 1), (3370, .6), (5230, .3))) * np.exp(-u * 16), k % D, r.uniform(.3, 1))
ki('arboc', x, .35)
o = []
for f, a in (('lift_hu', 3), ('duo_hu', 20), ('vonat_hu', 8), ('lepcsohaz_hu', 5)):
    p = subprocess.run(['ffmpeg', '-v', 'error', '-ss', str(a), '-t', '4', '-i', f'hang/{f}.ogg', '-af', 'areverse,atempo=0.72,rubberband=pitch=0.7,lowpass=1500', '-ac', '1', '-ar', str(R), '-f', 's16le', '-'], capture_output=True).stdout
    if p: y = np.frombuffer(p, '<i2') / 32768; y = y / (np.abs(y).max() + .01) * np.sin(np.linspace(0, np.pi, len(y))) ** .5; o.append(y)
print(len(o)); y = np.concatenate(o); e = int(.31 * R); y = y + .5 * np.roll(y, e) + .3 * np.roll(y, 2 * e); ki('suttog', y, .5)
