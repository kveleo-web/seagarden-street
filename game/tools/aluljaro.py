"""Pályaudvari aluljáró a rohanáshoz -> art/vonat/aluljaro.png (1440x270, körbeér). Futtatás a game/ mappából."""
import random, sys
from PIL import Image
r = random.Random(5); W, HH = 1440, 270; im = Image.new('RGB', (W, HH)); p = im.load()
H = lambda s: tuple(int(s[i:i + 2], 16) for i in (0, 2, 4)); B = [[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]
def t(x, y, w, h, c):
    c = H(c) if isinstance(c, str) else c
    for j in range(int(y), int(y + h)):
        for i in range(int(x), int(x + w)):
            if 0 <= j < HH: p[i % W, j] = c
FONT = {'J': '11157', 'L': '44447', 'A': '25755', 'N': '65555', 'G': '34553', 'O': '75557', 'S': '74717', 'W': '55775', 'C': '74447', 'H': '55755', 'I': '72227', 'R': '65655', 'P': '75744', 'E': '74647', 'T': '72222', 'B': '65656', 'Z': '71247', 'V': '55552', 'K': '55655', 'F': '74644', 'M': '57755', 'U': '55557', 'D': '65556', 'Y': '55222', '0': '75557', '1': '26227', '2': '71747', '3': '71317', '4': '55711', '5': '74717', '6': '74757', '7': '71122', '9': '75717', '.': '00002', ' ': '00000', '-': '00700', '!': '22202', ':': '02020'}
def ir(s, x, y, c, m=1):
    for ch in s:
        for j, b in enumerate(FONT[ch]):
            for i in range(3):
                if int(b, 8) >> (2 - i) & 1: t(x + i * m, y + j * m, m, m, c)
        x += 4 * m
# mennyezet, csempefal, padló
t(0, 0, W, 46, '15141f'); t(0, 42, W, 4, '2a2838')
for x in range(0, W, 60): t(x, 0, 3, 42, '1d1b2a')
for y in range(46, 176):
    for x in range(W):
        sor = (y - 46) // 9; k = (y - 46) % 9 == 0 or (x + sor % 2 * 7) % 14 == 0
        q = min(abs((x % 240) - 120), 120) / 120 + max(0, (y - 90)) / 190; d = q * 16 > B[y % 4][x % 4] + 3
        p[x, y] = H(('3c4a48' if d else '50605a') if k else ('566860' if d else '7a8c78'))
for _ in range(120):      # hiányzó, elszínezett csempék
    a, s = r.randrange(W // 14), r.randrange(14); x = a * 14 - s % 2 * 7 + 1; t(x, 46 + s * 9 + 1, 13, 8, r.choice(['46564f', '8a9a80', '6a7a68', '4a3f3c']))
t(0, 170, W, 8, '2c3a3a'); t(0, 170, W, 1, '5a6c66')
for y in range(178, 270):
    for x in range(W):
        v = abs((x % 240) - 120) / 120; f = 1 - v * v - abs(y - 196) / 60; p[x, y] = H('5a5c5c' if f * 16 > B[y % 4][x % 4] else '3a3c44' if (y - 178) / 92 * 16 < B[y % 4][x % 4] + 6 else '2c2d38')
for y, h in ((178, 1), (198, 1), (226, 1)): t(0, y, W, h, '23242e')
for x in range(0, W, 48):
    for y in range(178, 270): t(x + (y - 178) // 3, y, 1, 1, '23242e')
for _ in range(26): x, y, w = r.randrange(W), r.randrange(184, 262), r.randrange(8, 26); t(x, y, w, 2, '4c5868'); t(x + 3, y - 1, w - 6, 1, '6a7c8c')
# csövek a lámpákhoz
for x in range(0, W, 240): t(x + 82, 40, 76, 5, 'e8f4e4'); t(x + 82, 45, 76, 1, '9cc0a8'); t(x + 78, 38, 84, 2, '2a2838')
def lepcso(x, n):      # lépcső föl a peronra
    t(x - 3, 62, 92, 116, '23242e'); t(x, 66, 86, 112, '101018')
    for i in range(12): t(x + 4 + i * 3, 174 - i * 9, 82 - i * 6 + (i * 3), 4, '6a6c74'); t(x + 4 + i * 3, 178 - i * 9, 82 - i * 3, 5, '3a3c46')
    t(x + 70, 72, 3, 100, '8a8c90'); t(x + 14, 48, 58, 14, '1c2c5a'); ir(n + '. V', x + 20, 50, 'f4f0e0', 2); t(x + 56, 50, 10, 10, 'f4f0e0'); t(x + 60, 52, 2, 7, '1c2c5a'); t(x + 58, 53, 6, 2, '1c2c5a')
for i, n in enumerate(('7', '6', '5', '4')): lepcso(30 + i * 360, n)
def bodega(x):      # lángosos, lehúzott rács mellett
    t(x, 78, 116, 100, '4a2e1e'); t(x + 4, 96, 68, 46, 'f6b85a'); t(x + 4, 96, 68, 5, 'ffe6a0'); t(x - 2, 72, 120, 18, 'b82c3a'); ir('LANGOS', x + 10, 76, 'fff0b8', 2); t(x + 21, 74, 3, 1, 'fff0b8')
    t(x, 142, 76, 5, 'b8a172'); t(x + 76, 94, 38, 80, '5a5c66')
    for y in range(94, 174, 4): t(x + 76, y, 38, 1, '3a3c46')
    for i in range(3): t(x + 12 + i * 19, 134, 14, 7, 'e0a05a'); t(x + 14 + i * 19, 132, 10, 3, 'fff4d8')
    t(x + 44, 106, 12, 28, 'dfe8e0'); t(x + 45, 100, 10, 8, 'c89470'); t(x + 45, 97, 10, 4, 'f4f0e8'); t(x + 6, 148, 60, 14, 'f4ecd8'); ir('TEJFOL 200.-', x + 10, 152, '7a2430')
bodega(176); 
t(560, 84, 74, 94, '3c4a78'); t(564, 100, 66, 40, 'e8dcc0'); t(560, 78, 78, 12, '2a3560'); ir('HIRLAP', 574, 80, 'f4f0e0', 2)      # újságos
for i in range(12): t(567 + i % 6 * 11, 103 + i // 6 * 18, 8, 13, r.choice(['c23446', '4aa4aa', 'f2c14e', 'c85690', '5a7a4a'])); t(568 + i % 6 * 11, 106 + i // 6 * 18, 6, 5, 'e8b896')
t(930, 92, 60, 86, '2c2d38'); t(934, 96, 52, 82, '7a8a90'); t(934, 96, 52, 1, 'a8b8bc'); t(954, 108, 12, 12, 'f4f0e0'); ir('WC', 957, 111, '1c2c5a'); t(938, 126, 44, 20, 'f4ecd8'); ir('200 FT', 942, 129, '9c2438'); ir('NEM VALT', 942, 137, '4a2e1e')
t(1290, 104, 26, 74, 'b82c3a'); t(1293, 108, 20, 26, '26304e'); t(1294, 110, 14, 2, '94d2c8'); t(1293, 140, 20, 9, '1e1a28')      # jegyautomata, letakarva
t(1290, 150, 26, 14, 'f4ecd8'); ir('NEM', 1297, 151, '7a2430'); ir('JO', 1299, 157, '7a2430')
for x, c, c2 in ((132, 'c85690', 'f0a8c4'), (330, '4aa4aa', 'c4e4dc'), (680, 'e08a2a', 'f6dc9a'), (850, '5a7a4a', 'c4d49a'), (1050, '7a5ab0', 'd4c4f0'), (1230, 'c23446', 'f0b8a8')):      # plakátok, tépett aljjal
    t(x, 84, 36, 50, c2); t(x, 84, 36, 14, c); t(x + 6, 104, 24, 2, c); t(x + 6, 109, 18, 2, c); t(x + 6, 114, 22, 2, c)
    for i in range(9): t(x + i * 4, 132 - r.randrange(5), 3, 6 + r.randrange(4), c2 if i % 3 else '566860')
im.save('art/vonat/aluljaro.png')
if len(sys.argv) > 1: im.resize((1440 * 1, 270)).save(sys.argv[1])
