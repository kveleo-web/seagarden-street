"""Más sziluett a sablonfiguráknak (1. fejezet, 2026-12-25): ne csak a színük különbözzön.
óvónő: térdig érő köpenyruha, sötét harisnya; vevo_a: térd alá érő kabát; ovis_c: kislányruha.
A kabát alját képkockánként A-vonalban lefelé húzza a lábak fölé; a láb a szegély alól folytatódik.
Futtatás a game/ mappából: python3 tools/atszinez.py && python3 tools/formak.py && python3 tools/fejek.py"""
from PIL import Image

def hx(s): return tuple(int(s[i:i+2], 16) for i in (0, 2, 4))
OL = hx('1d1922')

def hosszabb(nev, fw, kabat, hossz, bov=4, csere=None):
    im = Image.open(f'art/fejezet1/{nev}.png').convert('RGBA'); px = im.load()
    k = [hx(c) for c in kabat]; ks = set(k)
    if csere:
        cs = {hx(a): hx(b) for a, b in csere.items()}
        for y in range(im.height):
            for x in range(im.width):
                p = px[x, y]
                if p[3] and p[:3] in cs: px[x, y] = cs[p[:3]] + (255,)
    for f in range(im.width // fw):
        x0 = f * fw
        pts = [(x, y) for y in range(im.height) for x in range(x0, x0 + fw) if px[x, y][3] and px[x, y][:3] in ks]
        if not pts: continue
        # a törzs alja: alulról az első sor, ahol a kabát egybefüggően elég széles (a lelógó kar nem számít)
        hem = None
        for y in range(max(p[1] for p in pts), min(p[1] for p in pts), -1):
            xs = sorted(p[0] for p in pts if p[1] == y)
            run, best, start = 1, (0, 0, 0), xs[0] if xs else 0
            for i in range(1, len(xs) + 1):
                if i < len(xs) and xs[i] == xs[i - 1] + 1:
                    run += 1
                else:
                    if run > best[0]: best = (run, xs[i - run], xs[i - 1])
                    run = 1
            if best[0] >= (5 if fw == 48 else 7):
                hem, a, b = y, best[1], best[2]; break
        if hem is None: continue
        a -= 1; b += 1
        for i in range(1, hossz + 1):
            y = hem + i
            if y >= im.height - 3: break
            t = i // bov
            l, r = a - t, b + t
            # csak ott, ahol láb vagy üres hely van a test alatt (a kéz, a táska marad)
            for x in range(max(x0, l), min(x0 + fw, r + 1)):
                p0 = px[x, y]
                if p0[3] and p0[:3] in ks | {hx('daa07c'), hx('c08666')} and x not in (l, r):
                    continue   # a lelógó kéz és ujj marad elöl
                if x == l or x == r or i == hossz:
                    px[x, y] = OL + (255,)
                else:
                    szin = k[3] if x - l <= 1 else (k[1] if r - x <= 2 else k[2])
                    if i == hossz - 1: szin = k[1]
                    px[x, y] = szin + (255,)
    im.save(f'art/fejezet1/{nev}.png')

# óvónő: világos köpeny térdig, alatta sötét harisnya
hosszabb('ovono', 64, ['8e9c98', 'b2bcb3', 'd2d7cc', 'e4e8e0'], 9, 5,
         csere={'3a2a26': '221e28', '5a4034': '2c2632', '7a5a44': '36303e', '8a6a50': '403a48'})
# az ősz hajú néni: teveszőr kabát a térd alá
hosszabb('vevo_a', 64, ['5a4430', '7a5c3e', '9a7a52', 'b4966a'], 11, 4)
# ovis kislány: okker ruha
hosszabb('ovis_c', 48, ['6e6450', '86775a', '9c8962', 'b09c70'], 5, 3)
print('kész')
