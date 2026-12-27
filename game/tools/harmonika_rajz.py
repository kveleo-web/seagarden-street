"""Papa játszó póza a halasbódéhoz: a papa_strand „nyul” 4. kockájából, behajlított karral, a szájánál a szájharmonika.
Két kocka, a másodikban egy képpontot csúszik. Futtatás a game/ mappából: python3 tools/harmonika_rajz.py"""
from PIL import Image
P = {'e': 'daa07c', 'f': 'e8b896', 'g': 'c08666', 'h': '9a644c', 'S': 'ccd4da', 'W': 'f8f5ea', 'D': '5a6078', 'B': '7a3a34'}
P = {k: tuple(int(v[i:i + 2], 16) for i in (0, 2, 4)) + (255,) for k, v in P.items()}
be = Image.open('tools/forras/harmonika/papa_kar.png').convert('RGBA'); ki = Image.new('RGBA', (128, 64))
KAR = {15: (17, 'heef'), 16: (17, 'heef'), 17: (17, 'heeff'), 18: (18, 'heef'), 19: (18, 'heeff'), 20: (18, 'heeff'), 21: (18, 'heeff'), 22: (17, 'eheeff'), 23: (15, 'eeeheeff'), 24: (15, 'eeeeeeef'), 25: (15, 'heeeeeef'), 26: (17, 'hheee'), 27: (18, 'hhh')}
for k in range(2):
    im = be.copy()
    for y in range(20, 32):
        for x in range(39, 60): im.putpixel((x, y), (0, 0, 0, 0))
    for y, (x, s) in KAR.items():
        for i, c in enumerate(s): im.putpixel((22 + x + i, y), P[c])
    for y, x, s in ((12, 15 + k, 'WSSSSSS'), (13, 15 + k, 'BDBDBDB'), (14, 15 + k, 'DDDDDDD')):
        for i, c in enumerate(s): im.putpixel((22 + x + i, y), P[c])
    for y, x, s in ((13, 18, 'ef'), (14, 17, 'heff')):      # az ujjai fogják
        for i, c in enumerate(s): im.putpixel((22 + x + i, y), P[c])
    ki.paste(im, (k * 64, 0))
ki.save('art/fejezet1/papa_harmonika.png')
