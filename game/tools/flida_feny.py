"""A FLIDA belseje világosban: art/fejezet1/flida_este.png -> flida_fenyes.png (csak a bolt; kint átlátszó).
Ugyanaz a rajz, világosabb falakkal, mennyezettel és kővel; plusz virág a pulton, csap a kagylóval, tükör, AKTION-kosár. Futtatás a game/ mappából."""
from PIL import Image
i = Image.open('art/fejezet1/flida_este.png').convert('RGB'); p = i.load(); o = Image.new('RGBA', i.size); q = o.load()
H = lambda c: tuple(int(c[k:k + 2], 16) for k in (0, 2, 4))
FAL = {H(a): H(b) for a, b in {'7a5446': 'e2bd92', '946654': 'eed0a8', 'c08666': 'fbe6c4', '5e4038': 'c0906a', '36242a': 'b48a70', '4e3440': '9c7060', '2e2230': '6a4a4a'}.items()}
KO = {H(a): H(b) for a, b in {'7a5446': 'e8c69c', '52363a': 'cfa27c', '36242a': 'b08468', '2e2230': '8c6454'}.items()}
PULT = {H(a): H(b) for a, b in {'7a2652': '9c3468', '4a1a34': '6e2448'}.items()}
for y in range(96, 270):
    for x in range(176, 712):
        c = p[x, y]
        if y >= 207: c = KO.get(c, c)
        else: c = FAL.get(c, PULT.get(c, c))
        q[x, y] = c + (255,)
def r(x, y, w, h, c):
    for b in range(y, y + h):
        for a in range(x, x + w): q[a, b] = H(c) + (255,)
def rajz(x, y, sorok, sz):
    for b, s in enumerate(sorok):
        for a, k in enumerate(s):
            if k in sz: q[x + a, y + b] = H(sz[k]) + (255,)
# friss virág a pénztárgép mellett
rajz(187, 162, ['..a..b...', '.aAa.bB..', 'b.a.b.b..', 'Bb.a..a..', '.g.g.aA..', '..ggg.g..', '...gggg..', '..wwwww..', '..wWwww..', '..wWwww..', '...www...', '...www...', '...www...'], {'a': 'f0a0c0', 'A': 'dc6a9c', 'b': 'fff0d0', 'B': 'f0c468', 'g': '56744c', 'w': '9cc8c8', 'W': 'd8ece4'})
# kis mosdó az illatos szappanoknak, a polc és a vitrin közt; fölötte tükör
r(533, 126, 13, 25, 'c0906a'); r(534, 127, 11, 23, 'b8d8d4'); r(535, 128, 3, 12, 'dcf0e8'); r(538, 128, 1, 7, 'dcf0e8'); r(541, 139, 3, 10, 'a0c4c4')
r(539, 157, 2, 9, 'a8b0b8'); r(534, 157, 6, 2, 'c8d0d4'); r(534, 159, 2, 2, 'a8b0b8'); r(541, 159, 3, 2, 'c23446')
rajz(531, 166, ['wwwwwwwwwwwwwww', 'wsssssssssssssw', '.wwwwwwwwwwwww.', '..wwwwwwwwwwv..', '...wwwwwwwvv...', '.....wwwvv.....', '......wvv......'], {'w': 'fff8e8', 's': 'c8d8d4', 'v': 'd0c4ac'})
r(537, 173, 3, 33, 'e0d4bc'); r(539, 173, 1, 33, 'c0b090')
# AKTION: drótkosár, tele ötletszerű apróságokkal; csak Bluem nyúl hozzá
rajz(337, 180, ['...r..yy..b....', '.rrr.yyyy.bb.g.', 'rrpprryy.bbbggg', 'pppprgggybbrrgg', 'mmmmmmmmmmmmmmm', 'mrmymbmgmrmymbm', 'mrmymbmgmrmymbm', 'mmmmmmmmmmmmmmm', 'mymrmgmbmymrmgm', 'mymrmgmbmymrmgm', '.mmmmmmmmmmmmm.', '.mgmymrmbmgmym.', '.mgmymrmbmgmym.', '.mmmmmmmmmmmmm.', '..m.........m..', '..m.........m..', '..m.........m..', '..m.........m..', '..m.........m..', '..m.........m..', '..m.........m..', '..m.........m..', '..m.........m..', '..m.........m..', '..m.........m..', '..mm.......mm..'], {'r': 'dc5660', 'y': 'e0c040', 'b': '4aa4aa', 'g': '7ab050', 'p': 'dc6a9c', 'm': '7c7078'})
r(338, 168, 13, 9, 'c23446'); r(339, 169, 11, 7, 'f0c468'); r(340, 171, 9, 1, 'c23446'); r(341, 173, 7, 1, 'c23446'); r(344, 177, 1, 4, '7c7078')
o.save('art/fejezet1/flida_fenyes.png')
k = o.crop((183, 162, 226, 207)); z = k.load()      # a pult a pénztárosnő előtt: fal nélkül
fal = set(FAL.values()) | {H('fbe6c4')}
for y in range(k.height):
    for x in range(k.width):
        if z[x, y][:3] in fal and y < 12: z[x, y] = (0, 0, 0, 0)
k.save('art/fejezet1/flida_pult.png')
# a vitrin közelről: ugyanaz a világos fal a felső polc mögött
v = Image.open('art/fejezet1/flida_vitrin.png').convert('RGB'); z = v.load()
for y in range(12, 72):
    for x in range(8, 472): z[x, y] = {H('7a5446'): H('e2bd92'), H('5e4038'): H('c89c74')}.get(z[x, y], z[x, y])
v.save('art/fejezet1/flida_vitrin_fenyes.png')
