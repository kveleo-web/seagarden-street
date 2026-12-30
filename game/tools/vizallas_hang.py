# A vízállásjelentés az autórádióban: Andris hangja (tools/forras/vizallas_andris.mp3, ElevenLabs; Virág választása) régi kazettán és gyenge adáson át.
# Más felvétellel: python3 tools/vizallas_hang.py <forrás.mp3> <kimenet.wav>. Kell hozzá ffmpeg. Kimenet: hang/vizallas.wav, körbeér.  A sorok kezdete a scripts/radio.gd KEZD listájában van.
import subprocess, sys, wave, os, numpy as np
from scipy.signal import butter, sosfilt, sosfiltfilt
R = 22050; r = np.random.default_rng(12)
ELO, UTO = 1.4, 4.2      # ennyi puszta sistergés előtte és utána
m = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'forras', 'vizallas_andris.mp3')
ki = 'hang/vizallas.wav'
if len(sys.argv) > 2: m, ki = sys.argv[1:3]
a = np.frombuffer(subprocess.run(['ffmpeg', '-v', 'error', '-i', m, '-ac', '1', '-ar', str(R), '-f', 's16le', '-'], capture_output=True, check=True).stdout, '<i2') / 32768
a = np.concatenate([np.zeros(int(ELO * R)), a, np.zeros(int(UTO * R))]); n = len(a); t = np.arange(n) / R; T = n / R
def sav(x, lo, hi, k=2): return sosfilt(butter(k, [lo, hi], 'band', fs=R, output='sos'), x)
# Egy fokkal hátborzongatóbb (Virág, 2026-12-30): a bemondó alatt, két és fél másodperccel később, ugyanaz a jelentés szól mély hangon, alig hallhatóan, mintha valaki utána mondaná.
# A felvétel végére ér közelebb; a búgás lassan lüktet, a szalag a közepétől jobban nyávog. A számok végig érthetők, ijesztgetés nincs.
def mely():
    b = np.frombuffer(subprocess.run(['ffmpeg', '-v', 'error', '-i', m, '-af', 'rubberband=pitch=0.6:pitchq=quality', '-ac', '1', '-ar', str(R), '-f', 's16le', '-'], capture_output=True, check=True).stdout, '<i2') / 32768
    q = np.zeros(n); i = int((ELO + 2.5) * R); k = min(len(b), n - i); q[i:i + k] = b[:k]; return q
def lassu(hz, k=2):      # lassú, körbeérő véletlen görbe, -1..1
    f = np.fft.rfftfreq(n, 1 / R); s = np.zeros(len(f), complex); i = (f > 0) & (f < hz)
    s[i] = r.normal(size=i.sum()) + 1j * r.normal(size=i.sum()); x = np.fft.irfft(s, n); return x / abs(x).max()
# nyávogás: a szalag lassan úszik, a görgő gyorsan remeg
kor = lambda hz: 2 * np.pi * round(hz * T) / T * t
ut = np.clip((t - T * .45) / (T * .4), 0, 1)
cs = (1 + .8 * ut * np.clip((T - t) / 2, 0, 1)) * 0.0028 * np.sin(kor(0.55)) + 0.0016 * lassu(1.3) + 0.00016 * np.sin(kor(6.3)) + 0.00007 * np.sin(kor(9.7))
a = np.interp(np.clip(t + cs, 0, T), t, a)
# kis hangszóró: se mély, se magas; az 1,1 kHz körüli doboz-hang kicsit kiáll
x = sav(a, 330, 3100, 3); x += 0.7 * sav(a, 850, 1500, 1)
e = np.sqrt(sosfiltfilt(butter(1, 7, fs=R, output='sos'), x ** 2).clip(1e-9)); x = x / (e + 0.035) ** 0.55
x = np.tanh(x / np.percentile(abs(x), 99) * 1.5)
# a szalag kopott: rövid kiesések, és az adás lassan halkul-erősödik
kop = np.ones(n)
for p in r.uniform(ELO, T - UTO, 13):
    kop *= 1 - r.uniform(0.3, 0.6) * np.exp(-((t - p) / r.uniform(0.02, 0.05)) ** 2)
adas = 0.86 + 0.14 * lassu(0.4); x *= kop * adas
# sistergés, 50 Hz-es búgás, recsegés, halk fütty a szomszéd adóból
feh = lambda: r.normal(size=n)
sz = sav(feh(), 900, 6500, 1); sz /= sz.std(); sz *= 0.034 * (1.25 - 0.5 * adas + 0.18 * lassu(3))
bug = 0.012 * np.sin(kor(50)) + 0.016 * np.sin(kor(100)) + 0.007 * np.sin(kor(150))
rec = np.zeros(n); suru = 1 + 5 * (lassu(0.6) > 0.35)
for i in np.flatnonzero(r.random(n) < 5.5 * suru / R):
    h = int(r.uniform(8, 60)); h = min(h, n - i); rec[i:i + h] += r.choice([-1, 1]) * r.pareto(2.2) * 0.09 * np.exp(-np.arange(h) / r.uniform(2, 14))
rec = sav(np.clip(rec, -0.6, 0.6), 300, 7000, 1)
fut = 0.011 * np.sin(kor(2310) + 26 * lassu(0.3)) * (0.5 + 0.5 * lassu(0.25)).clip(0)
al = sav(mely(), 90, 900, 2); al /= np.percentile(abs(al), 99); al = sav(al + .5 * np.roll(al, int(.19 * R)) + .3 * np.roll(al, int(.41 * R)), 90, 1100, 1)
bug = bug * 1.3 + (.02 + .02 * ut) * np.sin(kor(55)) * (.6 + .4 * np.sin(kor(.33)))
y = 0.42 * x + sz + bug + rec + fut + al * (.05 + .07 * ut)
# keresgélés az elején: a hang a sistergésből úszik elő; a kör vége az elejére simul
k = int(0.25 * R); g = np.linspace(0, 1, k); y[:k] = y[:k] * g + y[-k:] * (1 - g); y = y[:-k]
y = np.tanh(y * 1.25); y *= 0.8 / abs(y).max()
with wave.open(ki, 'w') as w:
    w.setparams((1, 2, R, len(y), 'NONE', '')); w.writeframes((y * 32767).astype('<i2').tobytes())
def db(v): return 20 * np.log10(np.sqrt(np.mean(v ** 2)))
c = lambda p, q: y[int((ELO + p) * R):int((ELO + q) * R)]
print(f'{len(y)/R:.2f} mp  beszéd {db(c(15.8,19.3)):.1f} dB  szünet {db(c(27.5,30.5)):.1f} dB  varrat {abs(y[0]-y[-1]):.3f}')
