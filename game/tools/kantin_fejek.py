"""A kantin hátsó asztalainál ülők feje: gömbfej és pálcikanyak helyett egyenes, hosszúkás profil, rendes nyak (Virág, 2026-12-28).
A kantin_uj.png-n dolgozik; többször is futhat. Utána a vendeg_fejek.py-t kell futtatni. python3 tools/kantin_fejek.py"""
from PIL import Image
im = Image.open('art/kantin/kantin_uj.png').convert('RGBA'); p = im.load(); H = lambda s: tuple(int(s[i:i + 2], 16) for i in (0, 2, 4)) + (255,)
BOR = {'F': 'c08666', 'L': 'd89a84', 'S': '9a644c'}
FEJ = """..KKKKK.
.KKhhKKK
KKhKKKKK
KKKKKKKL
KKKKKFFL
KKKKFFFL
KKKKFFFL
KKKSFFFL
KKKSFFFL
KKKSFFFL
.KKSFFL.
...SSF..
...SFF..
...SFF..
..RRRRR.""".split('\n')
for x0, d, hosszu, haj, feny in ((19, 1, 0, '43362a', '5c4a38'), (79, -1, 1, '8c7a52', 'a8925f'), (111, 1, 0, '2e1f2c', '45303e'), (171, -1, 1, '43362a', '5c4a38'), (307, 1, 1, '26201e', '3c3230')):
    X = lambda u: x0 + d * u
    ruha = p[X(5), 169]; regi = {H(haj), H(feny), p[X(1), 158], *(H(c) for c in BOR.values()), ruha}
    for y in range(150, 167):      # a régi fej helyére a mögötte lévő sor kerül
        for u in range(-1, 12):
            if p[X(u), y] in regi and not (hosszu and y > 161 and u < 4):
                v = next((p[X(q), y] for q in (list(range(u + 1, 15)) if u > 4 else list(range(u - 1, -5, -1)) + list(range(u + 1, 15))) if p[X(q), y] not in regi), None)
                if v: p[X(u), y] = v
    for j, s in enumerate(FEJ):
        for u, c in enumerate(s):
            if c != '.': p[X(u), 152 + j] = ruha if c == 'R' else H({'K': haj, 'h': feny, **BOR}[c])
    if hosszu:
        for y in range(162, 170):
            for u in range(0, 3): p[X(u), y] = H(feny if u == 1 and y < 167 else haj)
            if p[X(3), y] == H(haj): p[X(3), y] = ruha if y > 165 else H(BOR['S'])
im.save('art/kantin/kantin_uj.png')
