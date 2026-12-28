"""A kisszoba gépének keresőablaka (lakas.gd) -> art/fejezet3/kereso.png. A szöveget a játék írja rá. Futtatás a game mappából."""
from PIL import Image, ImageDraw
im = Image.new('RGB', (300, 176), '#1c2030'); d = ImageDraw.Draw(im); r = lambda x, y, w, h, c: d.rectangle((x, y, x + w - 1, y + h - 1), '#' + c)
r(2, 2, 296, 172, 'e9e4d4'); r(2, 2, 296, 14, '35506e'); r(2, 2, 296, 1, '5a7c9c')
for i, c in enumerate(('c23446', 'e8b84a', '6a9a5a')): r(278 - i * 10, 6, 6, 6, c); r(278 - i * 10, 6, 6, 1, 'f0e0c8')
r(2, 16, 296, 1, '1c2030'); r(18, 48, 264, 19, '8a8478'); r(19, 49, 262, 17, 'fbf8ee'); r(19, 49, 262, 1, 'c8c0ae')
r(266, 53, 7, 7, '3a6a94'); r(268, 55, 3, 3, 'fbf8ee'); r(272, 60, 3, 3, '3a6a94')
im.save('art/fejezet3/kereso.png')
