# A szomszéd asztalnál ülő spórolós kettő: ugyanaz a kimosott, megnyúlt céges pulcsi, 2016-ból (Virág, 2026-12-27). Egyszer kell futtatni, utána a vendeg_fejek.py-t.
from PIL import Image
P = 'art/kantin/kantin_uj.png'; im = Image.open(P).convert('RGB'); px = im.load()
h = lambda s: tuple(int(s[i:i + 2], 16) for i in (0, 2, 4))
VIL, SOT, NAD, JEL = h('9a8279'), h('6f5e60'), h('46566c'), h('c9a583')
SZ = {h('74948f'): VIL, h('4c6e6e'): SOT, h('7c8094'): VIL, h('4a4e62'): SOT}
assert px[116, 175] == h('74948f'), 'már át van rajzolva'
for y in range(166, 203):
    for x in range(108, 178):
        if px[x, y] in SZ:
            comb = y >= 190 or (y >= 184 and (122 <= x <= 128 or 155 <= x <= 160))
            px[x, y] = NAD if comb else SZ[px[x, y]]
for y in range(159, 165): px[110, y] = h('4c7490')      # a férfi haja rövid
for x, y in ((117, 175), (117, 176), (117, 177), (118, 176), (118, 177)): px[x, y] = JEL      # a cég „b” betűje, kifakulva
im.save(P)
