# Az irodai táblán a tengerpartos kép helyén céges asztalrend-lap (Virág, 2026-12-27: Bluem nem teszi személyessé az irodai helyét).
from PIL import Image
P = 'art/fejezet3/'
for f in ('iroda_elol.png',):
    a = Image.open(P + f).convert('RGBA')
    def r(x, y, w, h, c): a.paste(tuple(int(c[i:i + 2], 16) for i in (0, 2, 4)) + (255,), (x, y, x + w, y + h))
    r(434, 160, 34, 24, 'ece6da'); r(434, 183, 34, 1, 'b8b0a4')
    r(434, 160, 34, 5, 'e08a2a')
    r(450, 158, 3, 3, 'e0323c')
    r(437, 168, 12, 8, '9aa2b0'); r(438, 169, 10, 6, '4c5a78'); r(442, 176, 2, 2, '9aa2b0')      # monitor
    r(436, 178, 15, 1, '8a5a3a')      # üres asztal
    for y, w in ((168, 12), (171, 9), (174, 12), (177, 7)): r(453, y, w, 1, '6a6a74')
    r(436, 181, 28, 1, 'd8d0c2')
    a.save(P + f); print(f)
