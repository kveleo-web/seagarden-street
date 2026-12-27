"""BOMIDO-lista, tinderes beszélgetés, karácsonyi zenedoboz, csillám. Futtatás a game/ mappából: python3 tools/bolt_hang.py
A két szám saját szerzemény. Ha megvan az énekelt változat (tools/dal.py -> tools/forras/bolt/dal_trap.mp3, dal_nyar.mp3), az kerül a helyére.
A Stille Nacht dallama közkincs (1818), a zenedoboz hangja szintetizált. A felolvasott recept: tools/forras/zimtsterne.mp3, ha már fel van véve."""
import os, subprocess, wave, numpy as np
import importlib.util
src = open('tools/iroda_hang.py', encoding='utf-8').read(); i = src.index("haz, no = sorok"); j = src.index('def et(f)'); k = src.index("hossz = [len(x)"); m = src.index('def sorai('); n = src.index("if __name__")
g = {}; exec(src[:i] + src[j:k] + src[m:n], g); R = g['R']; rng = np.random.default_rng(24)
f = lambda q: 440 * 2 ** ((q - 69) / 12)
def ki(nev, x, cs):      # sztereó ogg
    x = x / abs(x).max() * cs
    with wave.open('/tmp/_b.wav', 'w') as w: w.setparams((2, 2, R, len(x), 'NONE', '')); w.writeframes((x * 32767).astype('<i2').tobytes())
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', '/tmp/_b.wav', '-c:a', 'libvorbis', '-q:a', '3', f'hang/{nev}.ogg'], check=True); print(nev, round(len(x) / R, 1), 'mp')
def tesz(x, mp, y, v, o=0):
    i = (np.arange(len(y)) + int(mp * R)) % len(x); a = (o + 1) * np.pi / 4; np.add.at(x, i, np.stack([y * np.cos(a), y * np.sin(a)], 1) * v)
# --- zenedoboz ---
def fog(q, s=2.6, f_=1): t = np.arange(int(s * R)) / R; return sum(a * np.sin(2 * np.pi * f(q) * k * t) * np.exp(-t * d) for a, k, d in ((1, 1, 1.9), (.32, 2.76, 5), (.16, 5.4, 9)) if f(q) * k < R * .46) * np.minimum(1, t / .002)
DAL = [(67, 1.5), (69, .5), (67, 1), (64, 3)] * 2 + [(74, 2), (74, 1), (71, 3), (72, 2), (72, 1), (67, 3)] + [(69, 2), (69, 1), (72, 1.5), (71, .5), (69, 1), (67, 1.5), (69, .5), (67, 1), (64, 3)] * 2 \
    + [(74, 2), (74, 1), (77, 1.5), (74, .5), (71, 1), (72, 3), (76, 3), (72, 1.5), (67, .5), (64, 1), (67, 1.5), (65, .5), (62, 1), (60, 6)]
AK = {'C': (48, 55, 60, 64), 'F': (53, 57, 60, 65), 'G': (43, 50, 59, 65)}
b = .4; x = np.zeros((int(72 * b * R), 2)); u = 0
for q, h in DAL: tesz(x, u * b + rng.uniform(0, .012), fog(q + 12), .5, .12 * np.sin(u)); tesz(x, u * b + .19, fog(q + 24, 1.2), .07, -.5); u += h
assert u == 72, u
for t_, a in enumerate('CCGCFCFCGCCC'):
    for e, z in enumerate((0, 1, 2, 3, 2, 1)):
        q = AK['G' if (t_, e // 3) == (10, 1) else a][z] + 12; tesz(x, (t_ * 6 + e) * b + rng.uniform(0, .015), fog(q, 2.2), .15, -.3)
for _ in range(64): tesz(x, rng.uniform(0, 72 * b), fog(rng.choice([96, 98, 100, 103, 105, 108]), .8), rng.uniform(.012, .05), rng.uniform(-.9, .9))      # csillámok
ki('stille', x, .5)
# --- csillám: ha a krém egészen el van kenve ---
x = np.zeros((int(2.6 * R), 2))
for e, q in enumerate((79, 84, 86, 91, 96)): tesz(x, .02 + e * .11, fog(q, 1.9), .3 * .86 ** e, -.4 + .2 * e)
ki('csillam', x, .4)
# --- a BOMIDO listája: mennyezeti hangszóróból ---
def szel(mp): return np.arange(int(mp * R)) / R
def f808(q, s): t = szel(s); return np.tanh(2.2 * np.sin(2 * np.pi * np.cumsum(f(q) * (1 + .9 * np.exp(-t * 38))) / R)) * np.exp(-t * 1.5) * np.minimum(1, (s - t) / .03)
def zaj(s, lo, hi, d): t = szel(s); return g['sav'](rng.normal(size=len(t)), lo, hi, 2) * np.exp(-t * d)
def labd(): t = szel(.22); return np.sin(2 * np.pi * np.cumsum(50 + 130 * np.exp(-t * 40)) / R) * np.exp(-t * 13)
def fur(q, s, v=.004): t = szel(s); return sum(((t * f(q) * (1 + e) + e * 90) % 1 - .5) for e in (-v, 0, v)) * np.exp(-t * 1.2) * np.minimum(1, t / .006) * np.minimum(1, (s - t) / .02)
def enek(hangok, s):      # dúdoló, agyonhangolt hang szöveg nélkül
    t = szel(s); q = np.zeros(len(t)); 
    for mp, h in hangok: q[int(mp * R):] = h
    y = ((np.cumsum(f(1) * 2 ** ((q - 1) / 12)) / R) % 1 - .5); y = g['sav'](y, 500, 900, 1) + .7 * g['sav'](y, 1000, 1500, 1); return y * np.minimum(1, t / .02) * np.minimum(1, (s - t) / .05)
def trap():
    b = 60 / 140; x = np.zeros((int(64 * b * R), 2)); AKK = [(33, [69, 72, 76]), (29, [65, 69, 72]), (36, [67, 72, 76]), (31, [67, 71, 74])]
    for t_ in range(16):
        q, a = AKK[t_ // 2 % 4]; u = t_ * 4
        for e, z in enumerate((0, 1, 2, 1, 0, 2, 1, 2)): tesz(x, (u + e * .5) * b, fog(a[z] + 12, .9), .16, .4 * (-1) ** e)
        if t_ >= 4:
            tesz(x, u * b, f808(q, 2.4 * b), .5); tesz(x, (u + 2.5) * b, f808(q + (0 if t_ % 2 else 12), 1.4 * b), .4); tesz(x, u * b, labd(), .5); tesz(x, (u + 2) * b, zaj(.2, 900, 6000, 18), .5)
            for e in range(8): tesz(x, (u + e * .5) * b, zaj(.05, 6000, 10500, 70), .3, .2)
            for e in range(6 if t_ % 4 == 3 else 3): tesz(x, (u + 3 + e / 6) * b, zaj(.04, 6500, 10500, 90), .22, .2)
        if t_ >= 4 and t_ % 2 == 0:
            h = a[1]; tesz(x, u * b, enek([(0, h), (.5 * b, h), (b, h + 3 if h != 69 else h + 2), (1.5 * b, h), (2.5 * b, h - 2), (3 * b, h)], 5 * b), .8)
    return x
def nyar():      # ezredfordulós magyar tánczene
    b = 60 / 134; x = np.zeros((int(64 * b * R), 2)); AKK = [(45, [69, 72, 76]), (41, [65, 69, 72]), (48, [67, 72, 76]), (43, [67, 71, 74])]
    DL = [(0, 76), (.75, 76), (1.5, 74), (2, 72), (2.75, 74), (3.5, 76)], [(0, 72), (.75, 72), (1.5, 69), (2, 72), (3, 74)], [(0, 79), (.75, 79), (1.5, 76), (2, 72), (2.75, 74), (3.5, 76)], [(0, 74), (.75, 74), (1.5, 71), (2, 74), (3, 79)]
    for t_ in range(16):
        q, a = AKK[t_ % 4]; u = t_ * 4
        for e in range(4): tesz(x, (u + e) * b, labd(), .6); tesz(x, (u + e + .5) * b, zaj(.09, 5000, 10500, 35), .35, .2); tesz(x, (u + e + .5) * b, fur(q - 12, .4 * b), .5)
        for e in (1, 3): tesz(x, (u + e) * b, zaj(.16, 900, 7000, 22), .4)
        for z in a: tesz(x, u * b, fur(z - 12, 3.9 * b), .07, .5 * (z - a[1]) / 4)
        if t_ >= 4:
            for (mp, h) in DL[t_ % 4]: tesz(x, (u + mp) * b, fur(h, .55 * b, .008), .3 if t_ < 12 else .36, .1)
    return x
szamok = []
for nev, ir in (('trap', trap), ('nyar', nyar)):
    p = f'tools/forras/bolt/dal_{nev}.mp3'
    if os.path.exists(p): y = np.frombuffer(subprocess.run(['ffmpeg', '-v', 'error', '-i', p, '-ac', '2', '-ar', str(R), '-f', 's16le', '-'], capture_output=True, check=True).stdout, '<i2').reshape(-1, 2) / 32768
    else: y = ir()
    y = np.stack([g['sav'](y[:, c], 190, 5200, 1) for c in (0, 1)], 1); y = np.tanh(y / y.std() * .35); n = int(1.5 * R); y[-n:] *= np.linspace(1, 0, n)[:, None]; y[:400] *= np.linspace(0, 1, 400)[:, None]; szamok += [y, np.zeros((int(.9 * R), 2))]
print('a második szám kezdete:', round((len(szamok[0]) + len(szamok[1])) / R, 2)); ki('bomido_lista', np.concatenate(szamok), .7)
# --- a bolt zajai: vásárlók, pénztárgép, kosár, üvegcsék ---
def zorej(n): y = np.frombuffer(subprocess.run(['ffmpeg', '-v', 'error', '-i', f'tools/forras/zorej/{n}.mp3', '-ac', '1', '-ar', str(R), '-f', 's16le', '-'], capture_output=True, check=True).stdout, '<i2') / 32768; return y / abs(y).max()
v = zorej('vasarlok'); n = R; e = np.linspace(0, 1, n); v[:n] = v[:n] * e ** .5 + v[-n:] * (1 - e) ** .5; v = v[:-n]; x = np.zeros((3 * len(v), 2))
for i in range(3): tesz(x, i * len(v) / R, v[::1], .8, (-.35, .3, 0)[i])
H = len(x) / R
for nev, l in (('penztar', ((.13, .4), (.47, .32), (.8, .36))), ('kosar', ((.3, .26), (.66, .2))), ('uveg', ((.08, .1), (.38, .13), (.58, .09), (.9, .12)))):
    for hol, g_ in l: tesz(x, hol * H, zorej(nev), g_, .6 if nev == 'penztar' else -.4 + hol)
x = np.tanh(x / x.std() * .16); ki('bolt_zaj', x, .8)
# --- beszéd ---
for ny, v in (('hu', ''), ('en', '_en')): g['beszelgetes']('tinder_' + ny, g['sorai']('../bolt/tinder' + v), (.45, -.45), (.12, .12))
if os.path.exists('tools/forras/zimtsterne.mp3'): g['beszelgetes']('zimtsterne', g['sorai']('../zimtsterne'), (0, 0), (0, 0))
