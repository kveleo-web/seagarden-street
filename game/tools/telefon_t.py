"""Terrence telefonja közelről (Virág, 2026-12-30: „nem jön át, hogy kihez tartozik a teló”): a kanapé karfáján, Terrence fekete ujja és tincsei mellett; hátul ugyanaz az arckép, mint a névtáblán.
160×90-es rács, négy kocka: kijelzővel föl, lefelé fordítva, és ugyanez éjjel, a párnán. A szöveget a snitt.gd írja rá. -> art/snitt/telefon_t.png. Futtatás a game/ mappából."""
from PIL import Image, ImageDraw
h = lambda s: tuple(int(s[i:i + 2], 16) for i in (0, 2, 4))
nev = Image.open('art/snitt/nevtabla.png').convert('RGB').crop((82, 11, 112, 41))      # T arcképe a névtábláról
def kep(ejjel, hatul):
    im = Image.new('RGB', (160, 90), h('16142a' if ejjel else '2b2430')); d = ImageDraw.Draw(im)
    if ejjel:      # párna, takaró
        d.polygon([(0, 16), (30, 9), (118, 8), (150, 15), (160, 24), (160, 90), (0, 90)], fill=h('3a3f63')); d.polygon([(0, 70), (60, 78), (160, 66), (160, 90), (0, 90)], fill=h('2a2c4a')); d.line((4, 17, 31, 11), fill=h('565d88')); d.line((31, 10, 117, 9), fill=h('565d88'))
        ruha, arny, fel = '100f1a', '0b0a12', '22203a'
    else:      # a kanapé karfája
        d.rectangle((0, 14, 159, 89), fill=h('2a7f95')); d.rectangle((0, 14, 159, 17), fill=h('4fa9b8')); d.rectangle((0, 74, 159, 89), fill=h('1f5f74')); d.line((0, 73, 159, 73), fill=h('184a5c'))
        ruha, arny, fel = '1c1a24', '121018', '34303e'
    # Terrence: a fekete póló ujja, a karja a kép szélén fut ki, a tincsei elé lógnak
    d.polygon([(118, 0), (160, 0), (160, 90), (132, 90), (126, 62), (121, 30)], fill=h(ruha)); d.polygon([(142, 0), (160, 0), (160, 90), (148, 90), (145, 50)], fill=h(arny)); d.line((119, 2, 122, 30), fill=h(fel)); d.line((122, 31, 127, 61), fill=h(fel))
    for x, y, w, dx in ((122, 41, 4, 2), (127, 58, 5, 3), (134, 47, 3, 1), (138, 66, 5, 2), (145, 53, 4, 1), (151, 71, 5, 0), (157, 60, 4, -1)):      # egyenes, de nem egyforma tincsek
        for yy in range(y + 1):
            v = x + round(dx * yy / y); k = w - (1 if yy > y - 3 else 0)
            for q in range(k):
                if 0 <= v + q < 160: im.putpixel((v + q, yy), h(('3a2a30' if ejjel else '6e4c38') if q == 0 else ('1c1216' if ejjel else '33221e') if q == k - 1 else ('2a1c1c' if ejjel else '4a332a')))
    # a telefon: narancs tok, vetett árnyék jobbra le
    a, b, c = ('9a5a30', '6e3e24', 'c07a40') if ejjel else ('e08a3c', 'a85c28', 'f6b46a')
    d.rectangle((30, 12, 112, 99), fill=h('1c1f38' if ejjel else '1b566a')); d.rectangle((26, 8, 107, 99), fill=h(b)); d.rectangle((26, 8, 105, 99), fill=h(a)); d.line((27, 8, 104, 8), fill=h(c)); d.line((26, 9, 26, 99), fill=h(c))
    for q in ((26, 8), (107, 8)): im.putpixel(q, h('16142a' if ejjel else '2b2430'))
    if hatul:
        d.rectangle((32, 14, 42, 24), fill=h('1a1620')); d.rectangle((34, 16, 36, 18), fill=h('5a6478')); d.rectangle((38, 20, 40, 22), fill=h('5a6478'))
        d.rectangle((51, 27, 84, 60), fill=h('8c8490' if ejjel else 'e9e2d4')); k = nev.point(lambda v: v)
        if ejjel: k = k.point(lambda v: v * 6 // 10)
        im.paste(k, (53, 29)); d.line((52, 61, 85, 61), fill=h(b)); d.line((85, 28, 85, 61), fill=h(b))
    else:
        d.rectangle((29, 11, 102, 99), fill=h('0e1420')); d.rectangle((31, 13, 100, 99), fill=h('20304a')); d.polygon([(31, 13), (62, 13), (31, 50)], fill=h('283c5a'))
        d.rectangle((33, 27, 98, 62), fill=h('dfeaf0')); d.rectangle((33, 62, 98, 62), fill=h('9fb6c4')); d.rectangle((36, 30, 43, 37), fill=h('c05a78'))
    return im
ki = Image.new('RGB', (640, 90))
for i, q in enumerate(((0, 0), (0, 1), (1, 0), (1, 1))): ki.paste(kep(*q), (i * 160, 0))
ki.save('art/snitt/telefon_t.png')
