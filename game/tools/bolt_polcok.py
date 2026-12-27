"""A BOMIDO két polca (Virág, 2026-12-27): a PARFÜM alatt üvegcsék, a KRÉM alatt pumpás flakon, csavaros tégely és tubus.
Futtatás a game/ mappából: python3 tools/bolt_polcok.py (a polcot mindig üresre festi, aztán újra berakja). A kiírt sor a mutatvany.gd `darab` listája."""
from PIL import Image
P = 'art/bolt/bomido_bent.png'; im = Image.open(P).convert('RGB'); px = im.load(); h = lambda s: tuple(int(s[i:i + 2], 16) for i in (0, 2, 4))
# a festék betűi: w csillanás, l világos, m közép, d árnyék; g/G arany, k/K sötét kupak, s/S ezüst, f címke, v a címke írása
KOZ = dict(g='f6b85a', G='a85a1e', k='2e1f2c', K='463e66', s='d2d6cc', S='8e9c98', f='fffbe6', v='c8a088')
SZ = {'borostyan': ('fff0d0', 'f6b85a', 'e08a2a', 'a85a1e'), 'rozsa': ('ffe4d8', 'f0a0a8', 'd8688a', '8e2a5e'), 'viz': ('eafaf4', '9cd6d0', '4aa0ae', '23687e'),
      'zold': ('eaf6d8', '9ccc88', '4e944c', '2c5e38'), 'ibolya': ('ece4fa', 'a496cc', '6a5c9c', '3c3264'), 'tiszta': ('ffffff', 'e4ece6', 'b6c4be', '7e8e8c'),
      'feher': ('ffffff', 'f0ece0', 'd2d6cc', '98a29e'), 'bordo': ('f0a0a0', 'c23446', '9c2438', '5e1628'), 'turkiz': ('c4ece6', '6cbcb8', '358a98', '235e70')}
KOCKA = '..kkk..|..kKk..|...g...|wllllld|wlmmmmd|wmfffmd|wmfffmd|wlmmmmd|wlmmmmd|wllllld|ddddddd'
GOMB = '...gG...|..gggG..|...gG...|..llld..|.lwwmmd.|lwwmmmmd|lwmmmmmd|lmmmmmmd|lmmmmmdd|.lmmmdd.|..dddd..'
KARCSU = '.gG.|.gG.|.gG.|.sS.|wlmd|wlmd|wlmd|wffd|wffd|wlmd|wlmd|wlmd|dddd'
CSEPP = '..k..|..k..|..s..|..l..|..ld.|.wlm.|.wmmd|wlmmd|wlmmd|wmmmd|wmmmd|.ddd.'
LAPOS = '...sSs...|...sSs...|..lllld..|.wlmmmmd.|wlmmmmmmd|wlffffmmd|wlmmmmmmd|.wlmmmmd.|..ddddd..'
PUMPAS = '...gG....|gg.gG....|gGgggGG..|gg.llld..|..wllmmd.|..wlmmmd.|..wffmmd.|..wffmmd.|..wlmmmd.|..ddddd..'      # gumilabdás szóró
PUMPA = 'KKKk..|..Kk..|..kk..|.ssSS.|wllmmd|wllmmd|wffffd|wfvvfd|wffffd|wllmmd|wllmmd|wllmmd|dddddd'
TUBUS = 'wlllld|dddddd|wllmmd|wffffd|wfvvfd|wffffd|wllmmd|.wlmd.|.wlmd.|.wlmd.|.sSSS.|.sSsS.|.sSSS.'
TEGELY = '.ssssS.|sSsSsSS|sSsSsSS|wlllmmd|wfffffd|wfffffd|wlllmmd|.ddddd.'
TEGELY2 = '.sssssS.|sSsSsSsS|wllllmmd|wffffffd|wllllmmd|.dddddd.'
def rak(x, alj, m, sz):      # alj: az utolsó sor a tárgy alatt még a polcon
    s = m.split('|'); f = dict(zip('wlmd', SZ[sz])); f.update(KOZ)
    for j, r in enumerate(s):
        for i, c in enumerate(r):
            if c != '.': px[x + i, alj - len(s) + 1 + j] = h(f[c])
    return max(map(len, s))
def polc(x0, x1, alj, sor):      # sor: [(minta, szín, darab, rés utána)]
    for y in range(alj - 15, alj + 1):
        for x in range(x0, x1): px[x, y] = h('45303e')
    x = x0 + 2; hol = []
    for m, sz, n, res in sor:
        for _ in range(n): w = rak(x, alj, m, sz); hol.append([x, w]); x += w + 1
        x += res
    assert x - 1 - sor[-1][3] <= x1, (alj, x, x1)
    return hol
polc(92, 176, 119, [(KOCKA, 'borostyan', 3, 3), (KARCSU, 'rozsa', 4, 4), (GOMB, 'viz', 2, 3)])
polc(92, 176, 139, [(LAPOS, 'ibolya', 2, 5), (CSEPP, 'borostyan', 3, 6), (PUMPAS, 'rozsa', 1, 2), (KARCSU, 'zold', 3, 0)])
polc(92, 176, 159, [(GOMB, 'rozsa', 3, 4), (KOCKA, 'tiszta', 2, 6), (CSEPP, 'viz', 4, 0)])
polc(92, 176, 179, [(KARCSU, 'borostyan', 3, 6), (KOCKA, 'ibolya', 3, 5), (GOMB, 'borostyan', 1, 1), (LAPOS, 'zold', 1, 0)])
polc(92, 176, 199, [(PUMPAS, 'viz', 2, 3), (KOCKA, 'rozsa', 2, 7), (KARCSU, 'tiszta', 4, 0)])
polc(292, 368, 119, [(PUMPA, 'feher', 3, 4), (TEGELY, 'turkiz', 3, 4), (TUBUS, 'rozsa', 2, 0)])
polc(292, 368, 139, [(TUBUS, 'turkiz', 4, 5), (PUMPA, 'borostyan', 2, 4), (TEGELY2, 'feher', 2, 0)])
d = polc(292, 368, 159, [(TUBUS, 'bordo', 2, 2), (TEGELY, 'feher', 1, 5), (PUMPA, 'turkiz', 1, 1), (TEGELY, 'bordo', 1, 6), (TUBUS, 'feher', 1, 2), (PUMPA, 'zold', 1, 0)])
polc(292, 368, 179, [(TEGELY2, 'rozsa', 3, 5), (TUBUS, 'zold', 3, 5), (TEGELY, 'borostyan', 1, 0)])
polc(292, 368, 199, [(PUMPA, 'viz', 2, 5), (TEGELY, 'zold', 2, 6), (PUMPA, 'feher', 1, 2), (TUBUS, 'borostyan', 2, 0)])
im.save(P); print(d)
f = 'scripts/mutatvany.gd'; s = open(f).read(); i = s.index('	var darab := [['); j = s.index('\n', i); open(f, 'w').write(s[:i] + f'	var darab := {d}      # tools/bolt_polcok.py írja' + s[j:])
