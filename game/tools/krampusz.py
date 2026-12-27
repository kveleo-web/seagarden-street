# Krampusz az udvaron: 0 ül, 1 ül, behunyt szemmel (simogatják), 2 öregen fekszik, 3 ugyanaz behunyt szemmel. -> art/haz/haz_krampusz.png
from PIL import Image
k = Image.open('art/haz/haz_kacat.png').convert('RGBA').crop((384, 0, 408, 24)); ki = Image.new('RGBA', (96, 24)); ki.paste(k, (0, 0))
b = k.copy(); b.putpixel((19, 9), (29, 25, 34, 255)); b.putpixel((18, 9), (29, 25, 34, 255)); ki.paste(b, (24, 0))
# soványan: kilátszó bordák, behorpadt has; a bokáján és az ínyénél egy-egy koromfekete pötty
C = {'a': '26222e', 'b': '38333f', 'B': '4e4858', 'd': '1d1922', 'r': 'c23446', 'o': 'a85a1e', 'e': 'e08a2a', 'k': '000000'}
F = '''................aaa.....
...............adaba....
....bbbbbbb...addaaa....
...bbbbbbbbbbbaddeaaa...
..aabaaababababddaaaaadd
.aaaaaaabababaaddaoooodd
.aaaaaaaaaaaaaaarrokoo..
.aaaad..aaaaaaaaarraa...
.addddddooooaaaooooooo..
aadddddooooo.aaoooookoo.'''.split('\n')
for i, zar in enumerate((0, 1)):
    for y, s in enumerate(F):
        assert len(s) == 24, (y, len(s))
        for x, c in enumerate(s):
            if zar and c == 'e': c = 'd'
            if c != '.': ki.putpixel((48 + i * 24 + x, 14 + y), tuple(bytes.fromhex(C[c])) + (255,))
ki.save('art/haz/haz_krampusz.png')
