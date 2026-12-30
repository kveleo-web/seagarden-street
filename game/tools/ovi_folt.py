"""Az ovi padlója a dömper és a gyűrűpiramis alatt (Virág, 2026-12-30: „lehessen további dolgokat csinálni az oviban”): a tárgy helyére a mellette lévő padló kerül, ugyanabból a sorból, a raszterhez igazítva.
-> art/fejezet1/ovi_folt.png (az ovi_panel (60, 222)-(152, 256) része). Futtatás a game/ mappából."""
from PIL import Image
a = Image.open('art/fejezet1/ovi_panel.png').convert('RGB'); X, Y, W, H = 60, 222, 92, 34; o = a.crop((X, Y, X + W, Y + H)); p = o.load(); q = a.load()
targy = lambda x, y: 65 <= x <= 109 and 230 <= y <= 253 or 124 <= x <= 148 and 226 <= y <= 252
for y in range(Y, Y + H):
    for x in range(X, X + W):
        if targy(x, y):
            for d in range(4, 200, 4):
                n = next((x + e for e in ((d, -d) if x > (87 if x < 115 else 136) else (-d, d)) if 4 < x + e < 170 and not targy(x + e, y)), None)
                if n: p[x - X, y - Y] = q[n, y]; break
o.save('art/fejezet1/ovi_folt.png')
