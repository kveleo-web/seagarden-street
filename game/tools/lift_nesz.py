"""Neszek a liftben: dzseki, táska, papírzacskó, belépőkártyán doboló ujjak, sóhaj -> hang/nesz_*.wav. Saját szintézis. Futtatás a game/ mappából."""
import wave, numpy as np
from scipy.signal import butter, sosfilt
R = 22050; r = np.random.default_rng(7)
sav = lambda x, a, b, k=2: sosfilt(butter(k, [a, b], 'band', fs=R, output='sos'), x)
def ki(n, x, cs):
    x = x / abs(x).max() * cs; m = int(.02 * R); x[:m] *= np.linspace(0, 1, m); x[-m:] *= np.linspace(1, 0, m)
    with wave.open(f'hang/nesz_{n}.wav', 'w') as w: w.setparams((1, 2, R, len(x), 'NONE', '')); w.writeframes((x * 32767).astype('<i2').tobytes())
def burok(n, db, lo, hi):      # egymásba csúszó, szabálytalan mozdulatok
    e = np.zeros(n); t = np.arange(n) / R
    for _ in range(db): k, s = r.uniform(.05, n / R - .1), r.uniform(lo, hi); e += r.uniform(.4, 1) * np.exp(-((t - k) / s) ** 2)
    return e
for i in (1, 2):      # műszálas dzseki: sűrű, szemcsés suhogás
    n = int(1.1 * R); x = sav(r.normal(size=n), 1800, 7600) * burok(n, 5, .04, .13); g = np.repeat(r.uniform(.25, 1, n // 90 + 1), 90)[:n]; ki(f'dzseki{i}', x * g + .3 * sav(r.normal(size=n), 500, 1500) * burok(n, 3, .06, .12), .3)
n = int(1.6 * R); x = np.zeros(n)      # papírzacskó: sok apró roppanás
for _ in range(260):
    k = int(np.clip(r.normal(r.choice([.35, .8, 1.2]), .11), 0, 1.5) * R); l = int(r.uniform(.001, .006) * R); x[k:k + l] += (r.normal(size=l) * r.uniform(.1, 1) ** 2)[:len(x[k:k + l])]
ki('papir', sav(x, 900, 8000) + .08 * sav(r.normal(size=n), 1500, 6000) * burok(n, 4, .06, .14), .34)
n = int(1.5 * R); x = np.zeros(n)      # ujjak a műanyag kártyán: kisujjtól a mutatóujjig, háromszor
for s in (.05, .52, .98):
    for q in range(4):
        k = int((s + q * .066 + r.uniform(-.006, .006)) * R); t = np.arange(int(.06 * R)) / R; f = 1150 + 130 * q
        x[k:k + len(t)] += (.55 + .15 * q) * (np.sin(2 * np.pi * f * t) * np.exp(-t * 130) + .5 * np.sin(2 * np.pi * 390 * t) * np.exp(-t * 90) + .4 * r.normal(size=len(t)) * np.exp(-t * 500))
ki('dobol', x, .3)
n = int(1.9 * R); t = np.arange(n) / R; z = r.normal(size=n)      # sóhaj: rövid be, hosszú ki, orron-szájon át
be = np.clip(np.sin(np.pi * np.clip(t / .5, 0, 1)), 0, 1) ** 1.5; kie = np.where(t > .58, np.clip((t - .58) / .12, 0, 1) * np.exp(-np.clip(t - .7, 0, 9) * 2.6), 0)
ki('sohaj', (sav(z, 1300, 3800) * .4) * be + (sav(z, 380, 900) * 1.2 + sav(z, 1000, 1700) * .8 + sav(z, 2300, 3300) * .25) * kie, .24)
n = int(1.4 * R); t = np.arange(n) / R      # táska: cipzár, aztán kotorászás és kulcs
z = np.where(t < .42, np.sign(np.sin(2 * np.pi * np.cumsum(90 + 130 * np.clip(t / .42, 0, 1)) / R)), 0) * r.normal(size=n); x = sav(z, 1500, 6500) * .7 + sav(r.normal(size=n), 300, 1600) * burok(n, 5, .04, .1) * (t > .5)
for k in (.8, .93, 1.02): i = int(k * R); u = np.arange(int(.12 * R)) / R; x[i:i + len(u)] += .22 * sum(np.sin(2 * np.pi * f * u) for f in (3350, 4720, 6130)) * np.exp(-u * 45)
ki('taska', x, .28)
