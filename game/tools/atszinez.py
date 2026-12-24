"""Meglévő figuralapok átszínezése új szereplőkké (1. fejezet demó).
anyu.png -> bluem_felnott (hosszú, vörösesbarna haj, lila dzseki, farmer), ovono (sötét haj, világos köpeny)
bluem_ovis.png -> ovis gyerekek (más haj, más kabát).
Futtatás a game/ mappából: python3 tools/atszinez.py"""
from PIL import Image

def hx(s): return tuple(int(s[i:i+2], 16) for i in (0, 2, 4))

HAJ_A = ['8c7a52', 'b8a172', 'd8c596', 'ecdeb8']
KABAT_A = ['2e4452', '3e5a6a', '527484', '6c8e9a']
NADRAG_A = ['222a3e', '2e3a54', '3e4c6a', '52628a']
CIPO_A = ['8e9c98', 'a1ada6', 'b2bcb3', 'c3cac0', 'd2d7cc']
OVIS_KABAT = ['6e1a2c', '9c2438', 'c23446', 'dc5660']
OVIS_HAJ = ['8c7a52', 'b8a172', 'd8c596', 'ecdeb8']
OVIS_NADRAG = ['22283e', '363f60']
OVIS_CIPO = ['3a4c50', '4a5e60', '5c7070']

def map_(src, dst):
    return {hx(a): hx(b) for a, b in zip(src, dst)}

def szinez(img, m):
    im = img.convert('RGBA'); px = im.load()
    for y in range(im.height):
        for x in range(im.width):
            p = px[x, y]
            if p[3] and p[:3] in m:
                px[x, y] = m[p[:3]] + (255,)
    return im

def hosszu_haj(im, fw, hajszinek, hossz=9):
    """A haj hátul (balra, mert jobbra néz) leér a lapockáig. Képkockánként."""
    px = im.load(); hs = [hx(c) for c in hajszinek]; ol = hx('1d1922')
    for f in range(im.width // fw):
        x0 = f * fw
        pts = [(x, y) for y in range(im.height) for x in range(x0, x0 + fw) if px[x, y][3] and px[x, y][:3] in hs]
        if not pts: continue
        minx = min(p[0] for p in pts); maxy = max(p[1] for p in pts)
        for x in range(minx, minx + 4):
            col = [p[1] for p in pts if p[0] == x]
            if not col: continue
            yb = max(col)
            for y in range(yb + 1, min(maxy + hossz - (x - minx), im.height)):
                px[x, y] = hs[1 if x - minx < 2 else 2] + (255,)
            px[x, min(maxy + hossz - (x - minx), im.height - 1)] = ol + (255,)
            if x == minx:
                for y in range(yb + 1, min(maxy + hossz, im.height)):
                    if x - 1 >= x0: px[x - 1, y] = ol + (255,)
    return im

anyu = Image.open('art/fejezet1/anyu.png')
ovis = Image.open('art/fejezet1/bluem_ovis.png')

# felnőtt Bluem a szereplőlap színeiből
bf_haj = ['3a1610', '5c2018', '802c1e', 'a44228']
m = map_(HAJ_A, bf_haj) | map_(KABAT_A, ['282244', '3a2e60', '5c4e8c', '7c6ca6']) | map_(NADRAG_A, ['1e2438', '282e46', '303850', '424e68']) | map_(CIPO_A, ['14101c', '1c1826', '241f30', '2c2838', '34303f'])
hosszu_haj(szinez(anyu, m), 64, bf_haj).save('art/fejezet1/bluem_felnott.png')

# óvónő: sötét haj, világos köpeny, barna szoknya-nadrág
m = map_(HAJ_A, ['2c241e', '43362a', '5a4938', '6e5a46']) | map_(KABAT_A, ['8e9c98', 'b2bcb3', 'd2d7cc', 'e4e8e0']) | map_(NADRAG_A, ['3a2a26', '5a4034', '7a5a44', '8a6a50']) | map_(CIPO_A, ['2a2a2c', '3a3a3c', '3a3a3c', '4c4b4a', '4c4b4a'])
szinez(anyu, m).save('art/fejezet1/ovono.png')

# ovis gyerekek
gyerekek = {
    'ovis_a': (['43362a', '5a4938', '6e5a46', '86705a'], ['2c4a3c', '3e5e44', '56744c', '7a8c5a']),   # barna haj, zöld kabát
    'ovis_b': (['1c1816', '2c241e', '43362a', '5a4938'], ['222a3e', '2e3a54', '3e4c6a', '52628a']),   # sötét haj, kék kabát
    'ovis_c': (['8c5a32', 'a46c3e', 'c08a56', 'd8a870'], ['6e6450', '86775a', '9c8962', 'b09c70']),   # vöröses haj, okker kabát
}
for n, (haj, kabat) in gyerekek.items():
    szinez(ovis, map_(OVIS_HAJ, haj) | map_(OVIS_KABAT, kabat)).save('art/fejezet1/%s.png' % n)
print('kész')

# FLIDA-vásárlók (2026-12-24): ősz hajú néni teveszőr kabátban, és egy sötét hajú nő zöld kabátban
m = map_(HAJ_A, ['6e6a66', '8e8a84', 'aeaaa2', 'c8c4bc']) | map_(KABAT_A, ['5a4430', '7a5c3e', '9a7a52', 'b4966a']) | map_(NADRAG_A, ['2a2622', '3a342e', '4a433a', '5a5248']) | map_(CIPO_A, ['1e1a18', '2a2420', '2a2420', '362e28', '362e28'])
szinez(anyu, m).save('art/fejezet1/vevo_a.png')
m = map_(HAJ_A, ['1c1614', '2c221c', '3c2e24', '4c3a2e']) | map_(KABAT_A, ['233a2e', '2e4c3a', '3e624a', '527a5c']) | map_(NADRAG_A, ['2a2430', '38303e', '463c4e', '564a5e']) | map_(CIPO_A, ['3a2a20', '4a3628', '4a3628', '5a4434', '5a4434'])
szinez(anyu, m).save('art/fejezet1/vevo_b.png')
