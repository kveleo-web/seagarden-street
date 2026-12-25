"""A halasbódé asztala: a régi, kézi hal_papiron rajzból külön képre teszi az uborkákat (négy állapot) és leveszi a korsót,
hogy enni és inni lehessen belőlük. Futtatás a game/ mappából: python3 tools/hal.py <régi hal_papiron.png>"""
import sys
from PIL import Image
r = Image.open(sys.argv[1]).convert('RGB'); hx = lambda c: '%02x%02x%02x' % c
UB = {'5e6a44', '7e8450', '9c9a5e', 'b6b076', 'd8e8c4', 'f0eeb8'}; KAP = {'3f7e44'}
X0, Y0, W, H = 230, 172, 120, 52
hatter = r.copy(); q = hatter.load()
# uborka helyén a papír: ahol a sor széle zsírfoltos, ott az is
for y in range(Y0, Y0 + H):
    folt = [x for x in range(215, 390) if hx(r.getpixel((x, y))) == 'fff4c4']
    for x in range(X0 - 14, X0 + W + 10):
        if hx(q[x, y]) in UB | KAP: q[x, y] = (255, 244, 196) if folt and folt[0] <= x <= folt[-1] else (255, 251, 230)
# a korsó helyén deszka: a bal felső sarok tükörképe
for y in range(50):
    for x in range(384, 480):
        u = x - 384; q[x, y] = r.getpixel((u if u < 48 else 95 - u, y))
hatter.save('art/intermezzo/hal_papiron.png')
fenn = lambda x, y: y < 203 and not (x >= 258 and y >= 196 and hx(r.getpixel((x, y))) == 'b6b076')     # a felső uborka
def resz(szur):
    k = Image.new('RGBA', (W, H + 8)); p = k.load()
    for y in range(H):
        for x in range(W):
            c = r.getpixel((X0 + x, Y0 + y))
            if hx(c) in UB | KAP and szur(X0 + x, Y0 + y, hx(c)): p[x, y] = c + (255,)
    return k
kapor = lambda x, y, c: c in KAP
felso = resz(lambda x, y, c: c in UB and c not in ('d8e8c4', 'f0eeb8') and (y < 196 or y < 200 and x < 283 and c == '5e6a44'))
also = resz(lambda x, y, c: c in UB and c not in ('d8e8c4', 'f0eeb8') and x < 332 and not (y < 196 or y < 200 and x < 283 and c == '5e6a44'))
veg = resz(lambda x, y, c: x >= 332 and c in UB and c != 'f0eeb8').crop((101, 0, 120, H))
kap = resz(kapor)
def vag(k, x):
    k = k.copy(); k.paste((0, 0, 0, 0), (x, 0, W, H + 8)); return k
ki = Image.new('RGBA', (W * 4, H + 8))
for i, retegek in enumerate([[(felso, 0, 0), (also, 0, 0), (veg, 101, 0)], [(felso, 0, 0), (vag(also, 66), 0, 0), (veg, 57, 0)], [(felso, 0, 0)], [(vag(felso, 50), 0, 0), (veg, 41, -20)]]):
    k = Image.new('RGBA', (W, H + 8))
    for a, x, y in retegek + [(kap, 0, 0)]:
        t = Image.new('RGBA', k.size); t.paste(a, (x, y)); k.alpha_composite(t)
    ki.paste(k, (i * W, 0))
ki.save('art/intermezzo/kovaszos.png')
