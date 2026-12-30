"""A Bleibe reklámjának dőlt, vastag betűi (Virág, 2026-12-29): egy szárvastagság, vízszintes csúsztatás három soronként egy képponttal, így a szélük mindenhol egyforma lépcső.
Kimenet: art/snitt/rekl_<nyelv>_<név>.png. Futtatás a game/ mappából: python3 tools/cegres.py"""
from PIL import Image
V, N, K = 'f4ecd8', 'f8c468', '18264a'
EK = {'Á': 'A', 'É': 'E', 'Ó': 'O'}
def betu(c, w, h, s, b):
    """egy betű képpontjai; w széles, h magas, s a szár, b a gerenda"""
    q = set(); c = EK.get(c, c)
    def t(x, y, a, m):
        for i in range(x, x + a):
            for j in range(y, y + m): q.add((i, j))
    def ki(*P):
        for p in P: q.discard(p)
    m = (h - b) // 2; bal = lambda: t(0, 0, s, h); jo = lambda: t(w - s, 0, s, h); fel = lambda: t(0, 0, w, b); le = lambda: t(0, h - b, w, b); koz = lambda: t(0, m, w, b)
    BF, JF, BL, JL = (0, 0), (w - 1, 0), (0, h - 1), (w - 1, h - 1)
    if c == 'A': bal(); jo(); fel(); t(0, m + 1, w, b); ki(BF, JF); s > 1 and ki((1, 0), (0, 1), (w - 2, 0), (w - 1, 1))
    if c == 'C': bal(); fel(); le(); t(w - s, 0, s, b + 2); t(w - s, h - b - 2, s, b + 2); ki(BF, JF, BL, JL)
    if c == 'D': bal(); jo(); fel(); le(); ki(JF, JL)
    if c == 'E': bal(); fel(); le(); t(0, m, w - 1, b)
    if c == 'G': bal(); fel(); le(); t(w - s, 0, s, b + 1); t(w - s, m, s, h - m); t(w // 2, m, w - w // 2, b); ki(BF, JF, BL, JL)
    if c == 'H': bal(); jo(); koz()
    if c == 'I': bal()
    if c == 'J': jo(); le(); t(0, h - b - 2, s, b + 2); ki(BL, JL)
    if c == 'L': bal(); le()
    if c == 'B': bal(); fel(); le(); koz(); jo(); ki(JF, JL, *[(w - 1, m + i) for i in range(b)])
    if c == 'F': bal(); fel(); t(0, m, w - 2, b)
    if c == 'Z': fel(); le(); [t(round((w - s) * (1 - y / (h - 1))), y, s, 1) for y in range(h)]
    if c in 'KR':
        bal(); al = m + b
        if c == 'R': fel(); jo(); t(0, m, w, b); ki(JF); [q.discard((x, y)) for x in range(s, w) for y in range(al, h)]
        if c == 'K':
            for y in range(h): t(max(s, round(s - 1 + (w - 2 * s + 1) * abs(y - (h - 1) / 2) / ((h - 1) / 2))), y, s, 1)
        else:
            [t(w - s - (1 if y < al + 1 else 0), y, s, 1) for y in range(al, h)]; ki((w - 1, m), (w - 1, m + 1), (w - 1, al))
            if s > 2: ki((w - 2, m + 1))
    if c == 'M': bal(); jo(); [(t(s - 1 + y, y, s, 1), t(w - 2 * s + 1 - y, y, s, 1)) for y in range(max(1, (w - 2 * s) // 2 + 2))]
    if c == 'N': bal(); jo(); [t(s - 1 + round((w - 2 * s + 1) * y / (h - 1)), y, max(1, s - 1), 1) for y in range(1, h - 1)]
    if c == 'O': bal(); jo(); fel(); le(); ki(BF, JF, BL, JL)
    if c == 'P': bal(); fel(); t(w - s, 0, s, m + b); t(0, m + 1, w, b); ki(JF, (w - 1, m + b))
    if c == 'S': fel(); le(); t(0, 0, s, m + b); t(w - s, m, s, h - m); koz(); ki(BF, JL)
    if c == 'T': fel(); t((w - s) // 2, 0, s, h)
    if c == 'U': bal(); jo(); le(); ki(BL, JL)
    if c in 'VY':
        koze = (w - s) / 2; v = m if c == 'Y' else h
        for y in range(v): k = round(koze * y / (v - 1) - .2); t(k, y, s, 1); t(w - s - k, y, s, 1)
        if c == 'Y': t(int(koze), v - 1, s, h - v + 1)
    if c == 'W': bal(); jo(); le(); t((w - s) // 2, h // 3, s, h - h // 3); ki(BL, JL)
    return q
def sor(szoveg, w, h, s, b, koz, szin, ki, szo=None):
    ek = 4; im = Image.new('RGBA', (400, h + ek)); p = im.load(); x = 0; C = tuple(int(szin[i:i + 2], 16) for i in (0, 2, 4)) + (255,)
    for c in szoveg:
        if c == ' ': x += szo or w // 2 + 1; continue
        W = s if c == 'I' else w + s - 1 if c == 'W' else w
        q = {(i, j + ek) for i, j in betu(c, W, h, s, b)}
        if c in EK: q |= {(W // 2 + (1 - j) + i, j) for j in range(2 if h < 9 else 3) for i in range(max(1, s - 1))}
        for i, j in q: p[x + i + (h + ek - 1 - j) // 3, j] = C
        x += W + koz
    im.crop((0, 0, im.getbbox()[2], h + ek)).save(f'art/snitt/rekl_{ki}.png', optimize=True)
def kis(c, x, s):
    """álló, vastag, kerek kisbetűk: minden öböl ugyanabból a körből (x az x-magasság és a kör átmérője), egyetlen szárvastagsággal; (képpontok, szélesség)"""
    q = set(); R = x / 2; asc = -round(x * .42); le = round(x * .4)
    def kor(cx=0, cy=0, felt=lambda i, j: True):
        for i in range(x):
            for j in range(x):
                d = ((i + .5 - R) ** 2 + (j + .5 - R) ** 2) ** .5
                if R - s - .05 <= d <= R + .12 and felt(i, j): q.add((cx + i, cy + j))
    def t(a, b, w, h): q.update((i, j) for i in range(a, a + w) for j in range(b, b + h))
    w = x; f = x // 2
    if c in 'aá': kor(); t(x - s, 0, s, x)
    if c == 'o': kor()
    if c in 'eé': kor(felt=lambda i, j: not (i >= f and x * .6 < j + .5 < x * .76)); t(1, f - (s - 1) // 2, x - 1, s - 1)
    if c == 'd': kor(); t(x - s, asc, s, x - asc)
    if c == 'i': t(0, 0, s, x); t(0, -s - 1, s, s - 1); w = s
    if c == 'v': [t(round((x / 2 - s / 2) * j / (x - 1)), j, s, 1) or t(round(x - s - (x / 2 - s / 2) * j / (x - 1)), j, s, 1) for j in range(x)]
    if c == 'c': kor(felt=lambda i, j: not (i > x * .62 and abs(j + .5 - R) < x * .17)); w = x - 1
    if c == 'g': kor(); t(x - s, 0, s, x + le - s); kor(0, le, lambda i, j: j >= f and (i >= f or i > 1)); 
    if c == 'n': kor(felt=lambda i, j: j < f); t(0, 0, s, x); t(x - s, f, s, x - f)
    if c == 'u': kor(felt=lambda i, j: j >= f); t(0, 0, s, f); t(x - s, 0, s, x)
    if c == 'r': kor(felt=lambda i, j: j < f and i < x * .8); t(0, 0, s, x); w = round(x * .72); q = {p for p in q if p[0] < w}
    if c == 't': w = s + 2 * max(2, s // 2 + 1); a = (w - s) // 2; t(a, asc + 1, s, x - asc - 1); t(0, 0, w, s)
    if c == 'l': t(0, asc, s, x - asc); w = s
    if c == 'k':
        t(0, asc, s, x - asc); w = x - 1; k = x * .42
        for j in range(x): t(max(s, round(s - 1 + (w - 2 * s + 1) * (abs(j - k) / (k if j < k else x - 1 - k)))), j, s + 1, 1) or t(s, j, max(0, round((w - 2 * s) * (abs(j - k) / (k if j < k else x - 1 - k)) * 0)), 1)
        w += 1 if s > 3 else 0
    if c == 's':
        w = round(x * .84); r = (x - 2) // 3 if x < 15 else (x - 4) // 3; m = (x - r) // 2
        t(1, 0, w - 1, r); t(0, 1, s, m + r - 2); t(1, m, w - 2, r); t(w - s, m + 1, s, x - m - 2); t(0, x - r, w - 1, r)
    return q, w
def kisor(sorok, x, s, koz, sorkoz, ki, szin=None):
    im = Image.new('RGBA', (400, 120)); p = im.load(); C = tuple(int((szin or V)[i:i + 2], 16) for i in (0, 2, 4)) + (255,); y = round(x * .42) + 2
    for sz in sorok:
        a = 0
        for c in sz:
            q, w = kis(c, x, s)
            for i, j in q: p[a + i, y + j] = C
            A = tuple(int(N[k:k + 2], 16) for k in (0, 2, 4)) + (255,); f = x // 2      # az ékezet a térerő jele; az o-ban egy pont ül (Virág: „fél fokkal intelligensebb”)
            if c == 'á':
                n, v = (2, 1) if x < 15 else (2, 2)
                for i in range(x):
                    for j in range(x):
                        d = ((i + .5) ** 2 + (j + .5) ** 2) ** .5
                        if d < n or (n + v < d <= n + 2 * v + .3 if x < 15 else 3.2 < d <= 5 or 6.4 < d <= 8.2): p[a + f + (1 if x < 15 else 0) + i, y - 2 - j] = A
            if c == 'o':
                m = 1 if x < 15 else 3
                for i in range(m + (x < 15) * 0):
                    for j in range(m): p[a + (x - m) // 2 + i, y + (x - m) // 2 + j] = A
            a += w + koz
        y += sorkoz
    B = im.getbbox(); im.crop((0, B[1], B[2], B[3])).save(f'art/snitt/rekl_{ki}.png', optimize=True); print(ki, B)
for ny, gr, n1, n2, a, b in (('hu', 'GRATULÁLUNK', 'VADKERTI', 'ÁKOS', 'NYERJ TÉVÉT', 'VAGY TELÓT'), ('en', 'CONGRATS', 'ÁKOS', 'VADKERTI', 'WIN A TV', 'OR A PHONE')):
    kisor(('gratu', 'lálunk') if ny == 'hu' else ('con', 'grats'), 11, 3, 1, 21, f'{ny}_grat'); sor(n1, 6, 11, 2, 2, 1, N, f'{ny}_nev1'); sor(n2, 6, 11, 2, 2, 1, N, f'{ny}_nev2')
    kisor((gr.lower(),), 19, 5, 2, 0, f'{ny}_grat_l'); sor(n1 + ' ' + n2, 9, 16, 3, 3, 2, N, f'{ny}_nev_l'); sor(a, 8, 13, 3, 2, 1, K, f'{ny}_ny1'); sor(b, 8, 13, 3, 2, 1, 'f4ecd8', f'{ny}_ny2')
for ny, a, b, c in (('hu', 'TAVASZ', 'ÉBREDÉSE', 'LAPOSABB'), ('en', 'SPRING', 'AWAKENING', 'FLATTER')):      # a hívás diái: a Tavasz ébredése projekt
    sor(a, 13, 24, 4, 4, 3, K, f'{ny}_tav1'); sor(b, 13, 24, 4, 4, 3, K, f'{ny}_tav2'); sor(c, 9, 16, 3, 3, 2, K, f'{ny}_lapos')
# a kisvárosi videotéka cégére (Virág, 2026-12-30): ugyanez a kerek kisbetű dőlten, a Bleibe jelei nélkül. 0. sor: bádogtest, 1. sor: világító lap, 2. sor: fényudvar
def ceger(szo, x, s, koz, ki):
    P = set(); a = 0; ek = round(x * .42) + 2
    for c in szo:
        q, w = kis(c, x, s); P |= {(a + i, ek + j) for i, j in q}
        if c == 'é': P |= {(a + x // 2 + 2 - j + i, ek - 2 - s + 1 + j) for j in range(s - 1) for i in range(s)}
        a += w + koz
    m = max(j for _, j in P); P = {(i + (m - j) // 3 + 7, j + 7) for i, j in P}; W = max(i for i, _ in P) + 9; H = m + 17; im = Image.new('RGBA', (W, H * 3)); o = im.load(); h = lambda z: tuple(int(z[i:i + 2], 16) for i in (0, 2, 4))
    for n in (2, 1):
        for i, j in P: o[i + n, j + n] = h('5c2430' if n == 1 else '16121c') + (255,)
    for i, j in P: o[i, j] = h('9a6a50') + (255,); o[i, j + H] = h('fff0c0' if (i, j - 1) not in P else 'ffc860' if j - 7 < ek + x * .5 else 'f59a48') + (255,)
    for j in range(H):
        for i in range(W):
            d = min(((i - a) ** 2 + (j - b) ** 2) ** .5 for a, b in P)
            if 0 < d < 7: o[i, j + 2 * H] = h('ff9a50') + (round(70 * (1 - d / 7) ** 1.5),)
    im.save(ki); print(ki, W, H)
ceger('videotéka', 13, 4, 2, 'art/robogo/video.png')
