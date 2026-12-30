"""Nagy, talpas számjegyek Bluem számlálójához (ketapp.gd, 2026-12-30). python3 tools/ketapp_szamok.py -> art/fejezet1/ketapp_szamok.png
A Liberation Serif (OFL) formájából, keskenyítve, éles képpontra; a magányos képpont kimarad. Cella: 26x40."""
from PIL import Image, ImageDraw, ImageFont
F = ImageFont.truetype('/usr/share/fonts/truetype/liberation/LiberationSerif-Regular.ttf', 232)
ki = Image.new('RGBA', (260, 40))
for d in range(10):
    k = Image.new('L', (200, 260)); ImageDraw.Draw(k).text((100, 210), str(d), 255, F, anchor='ms')
    k = k.crop((42, 54, 158, 214)).resize((26, 40), Image.BOX)
    be = {(x, y) for x in range(26) for y in range(40) if k.getpixel((x, y)) > 105}
    for x, y in be:
        if sum((x + a, y + b) in be for a in (-1, 0, 1) for b in (-1, 0, 1)) > 3: ki.putpixel((d * 26 + x, y), (255, 255, 255, 255))
ki.save('art/fejezet1/ketapp_szamok.png', optimize=True)
