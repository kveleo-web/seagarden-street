"""A szélvédő képéről leveszi az esőcseppeket, hogy az ablaktörlő után tiszta üveg látsszon (2026-12-25).
A cseppek saját színeiből (csúcsfény, alsó fény, test) indul ki; a csepp dobozát a fölötte lévő két sor
mintájával tölti ki, így a háttér dithere folytatódik. Futtatás a game/ mappából."""
from PIL import Image
H = lambda s: tuple(int(s[i:i+2], 16) for i in (0, 2, 4))
im = Image.open('art/atcsuszas_pa/szelvedo.png').convert('RGB'); px = im.load(); W, Hh = im.size
MAG = {H('dfe9e2'), H('c8dad2'), H('93b2ae')}
CSEPP = MAG | {H('aec6c0'), H('879894'), H('3c5c5e'), H('4c6e6e')}
seen = set(); dobozok = []
for y in range(6, 214):
    for x in range(16, 470):
        if px[x, y] in MAG and (x, y) not in seen:
            st = [(x, y)]; seen.add((x, y)); comp = []
            while st:
                q = st.pop(); comp.append(q)
                for dx in (-1, 0, 1):
                    for dy in (-1, 0, 1):
                        n = (q[0] + dx, q[1] + dy)
                        if 0 <= n[0] < W and 0 <= n[1] < Hh and n not in seen and px[n] in MAG:
                            seen.add(n); st.append(n)
            xs = [c[0] for c in comp]; ys = [c[1] for c in comp]
            auto = 204 <= min(xs) and max(xs) <= 322 and 108 <= min(ys) <= 196   # az előttünk menő autó maradjon
            if max(xs) - min(xs) < 16 and max(ys) - min(ys) < 16 and min(ys) >= 16 and not auto:
                dobozok.append((min(xs) - 4, min(ys) - 5, max(xs) + 3, max(ys) + 2))
out = im.copy(); op = out.load()
for (x0, y0, x1, y1) in dobozok:
    for y in range(max(0, y0), min(Hh, y1 + 1)):
        for x in range(max(0, x0), min(W, x1 + 1)):
            if px[x, y] in CSEPP:
                sy = y0 - 1 - ((y0 - 1 - y) % 2)    # ugyanolyan paritású sor a doboz fölött
                if sy >= 0: op[x, y] = px[x, sy]
# a függőleges csorgások: egy képpont széles, világos csíkok
for x in range(16, 470):
    for y in range(6, 214):
        c = px[x, y]
        if c == H('aec6c0') and px[x, y - 1] == H('aec6c0') and px[x - 1, y] != c and px[x + 1, y] != c:
            op[x, y] = op[x - 1, y]
out.save('art/fejezet1/szelvedo_tiszta.png')
print(len(dobozok))
