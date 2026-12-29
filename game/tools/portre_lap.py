"""Próbalap a portrékhoz: a poszterfiú, alatta mindenki logikai méretben, négyszeresen és a jelenet hátterében, mellette a mostani kép. python3 tools/portre_lap.py <ki.png>"""
import sys
from PIL import Image, ImageDraw, ImageFont
import portre as P, portre_hatter as B
ft = lambda n: ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', n)
def hosszan(f, n=140):      # a test a kép aljáig fut
    o = Image.new('RGBA', (100, n)); o.paste(f, (0, 0)); u = f.crop((0, 99, 100, 100))
    for y in range(100, n): o.paste(u, (0, y))
    return o
def be(bg, f, x, y): o = bg.copy(); o.alpha_composite(hosszan(f).crop((0, 0, 100, 135 - y)), (x, y)); return o
def orral(f):      # az őr az ablak túloldalán áll
    k = B.kocsi().transpose(0); o = be(k, f, 72, 12); m = Image.new('L', (240, 135)); ImageDraw.Draw(m).polygon([(191, 21), (65, 21), (55, 27), (23, 78), (195, 78)], fill=255); k.paste(o, (0, 0), m); return k
k, t = B.kocsi(), B.tukor()
SOR = [('Papa', P.papa(), lambda f: be(k, f, 88, 18), 'art/auto/papa_kozel.png'), ('Nagymama', P.nagyi(), lambda f: be(k.transpose(0), f, 70, 16), 'art/auto/nagyi_kozel.png'), ('Határőr', P.or_(), orral, 'art/auto/hatar_or_kozel.png'),
       ('Bluem A: a poszterhez legközelebb', P.bluem_a(), lambda f: be(t, f, 70, 18), 'art/haz/tini_tukor.png'), ('Bluem B: profil, szinte arctalan', P.bluem_b(), lambda f: be(t, f, 72, 18), None), ('Bluem C: enyhe háromnegyed', P.bluem_c(), lambda f: be(t, f, 70, 18), None)]
W, M = 1560, 420; o = Image.new('RGB', (W, 330 + M * len(SOR)), (52, 49, 60)); d = ImageDraw.Draw(o)
p = Image.open('art/dupla/kamasz_poszter.png').convert('RGB').crop((102, 124, 156, 186))
def ir(x, y, s, n=18): d.text((x, y), s, font=ft(n), fill=(236, 230, 216))
ir(20, 12, 'Minta: a szoba szőke poszterfiúja'); o.paste(p, (20, 50)); o.paste(p.resize((216, 248), 0), (150, 50))
for x, s in ((20, '1x'), (150, '4x'), (570, 'a jelenetben, 2x'), (1080, 'most a játékban')): ir(x, 304, s, 15)
for i, (nev, f, j, regi) in enumerate(SOR):
    y = 330 + i * M; ir(20, y + 2, nev); o.paste(f, (20, y + 34), f); g = f.crop((0, 8, 100, 100)).resize((400, 368), 0); o.paste(g, (150, y + 34), g); o.paste(j(f).resize((480, 270), 0), (570, y + 60))
    if regi: r = Image.open(regi).convert('RGBA'); o.paste(r, (1080 + (480 - r.width) // 2 * (r.width < 480), y + 60), r)
o.save(sys.argv[1], optimize=True)
