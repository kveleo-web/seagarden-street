"""Őszi papírdíszek az ovi plafonján (2026-12-30): kivágott levél, makk, gomba, sárkány, gesztenyefigura. python3 tools/ovi_diszek.py -> art/fejezet1/ovi_diszek.png
Egy cella 17x26; a madzag a cella tetejének közepén (x = 8) fut be. A fény alulról, a neoncső felől jön: a papír alja világosabb."""
from PIL import Image
R = {
 'juhar': ("......a......", "......a......", "..a..aaa..a..", "..aa.aba.aa..", "...aaabaaa...", "a..aaabaaa..a", "aaaaaabaaaaaa", ".aabaababaaa.", "..aabababaa..", "...cabbbac...", "..cccabaccc..", "..c.ccbcc.c..", "......b......", "......b......", ".....bb......"),
 'makk': ("......m......", "......mm.....", "....eeeee....", "..eeeEeeeee..", ".eeEeeeeEeee.", ".eeeeeEeeeEe.", "...aaaaaab...", "...aaaaaab...", "...acaaaab...", "...acaaabb...", "....ccaab....", ".....ccb.....", "......c......"),
 'gomba': (".....rrr.....", "...rrrrrrr...", "..rrvvrrrrr..", ".rrrvvrrrvrr.", "rrrrrrrrvvvrr", "rvvrrrrrrvrrr", "RRRRRRRRRRRRR", "....vvvvw....", "....vvvvw....", "....vvvvw....", "....vvvvw....", "...vvvvvww...", "...vvvvvww..."),
 'sarkany': ("......a......", ".....aar.....", "....aaarr....", "...aaaarrr...", "..aaaaarrrr..", ".aaaaaarrrrr.", "..rrrrrcccc..", "...rrrrccc...", "....rrrcc....", ".....rrc.....", "......r......", "......m......", ".....m.......", "...rrmaa.....", ".....m.......", "......m......", "....aamrr....", "......m......", ".......m....."),
 'geszt': ("....ggg....", "...gggGg...", "...ggGGg...", "...ggggg...", "....ggg....", "m....g....m", ".mm.ggg.mm.", "...mgggm...", "..gggggGg..", "..gggggGG..", "..ggggggG..", "...ggggg...", "...m...m...", "...m...m...", "..mm...mm.."),
 'level': (".......a.....", "......aa.....", ".....aaba....", "....aabaa....", "...aabaaaa...", "...abaaaaa...", "..aabaaaac...", "..abaaaac....", "..aabaacc....", "...abacc.....", "...bcc.......", "..b..........", ".b..........."),
}
SZ = {'juhar': {'a': '9c4a3a', 'b': '6e3038', 'c': 'c46c44'}, 'makk': {'e': '5a4038', 'E': '7a5a46', 'a': '94683e', 'b': '6e4a38', 'c': 'b8864c', 'm': '4a3a3c'},
 'gomba': {'r': '94343e', 'R': 'b84c48', 'v': 'b4a894', 'w': '8c8078'}, 'sarkany': {'a': 'b08440', 'r': '8c3c4c', 'c': '3e6a74', 'm': '6c6070'},
 'geszt': {'g': '663a30', 'G': '94583e', 'm': 'a08c74'}, 'level': {'a': 'a47a38', 'b': '785430', 'c': 'c89a4c'}}
ki = Image.new('RGBA', (17 * len(R), 26))
for i, (n, sorok) in enumerate(R.items()):
    assert len({len(s) for s in sorok}) == 1, (n, [len(s) for s in sorok])
    x0 = i * 17 + 8 - len(sorok[0]) // 2
    for y, s in enumerate(sorok):
        for x, c in enumerate(s):
            if c != '.': h = SZ[n][c]; ki.putpixel((x0 + x, y), tuple(int(h[k:k + 2], 16) for k in (0, 2, 4)) + (255,))
ki.save('art/fejezet1/ovi_diszek.png', optimize=True)
