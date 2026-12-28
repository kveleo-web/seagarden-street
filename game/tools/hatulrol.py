"""Bluem hátulról, közelről, három korban (gyerek, kamasz, felnőtt): art/kozben/hatulrol.png, három 480×270-es lap egymás alatt.
R: árnyalat (0-3, 60-asával), G: 0 semmi, 128 ruha, 255 haj, B: a tincs saját üteme. A színt a hajido.gdshader adja, kor szerint. Futtatás a game/ mappából."""
import math, random
from PIL import Image, ImageDraw

def bez(p, n=26):
    o = []
    for i in range(n + 1):
        t = i / n; q = p
        while len(q) > 1: q = [((1-t)*a[0]+t*b[0], (1-t)*a[1]+t*b[1]) for a, b in zip(q, q[1:])]
        o.append(q[0])
    return o

FAZIS, NYAK = 0.0, 100
def hullam(y):      # laza hullám, a nyaktól lefelé egyre erősebb
    return min(1, max(0, (y-NYAK)/60))*(3.6*math.sin(y*.085+FAZIS)+1.6*math.sin(y*.041+1.9*FAZIS))

def tincs(d, p, szel, c):
    """egy tincs: ívre húzott, a végén elvékonyodó folt; szel(t) a fél szélesség"""
    v = [(x+hullam(y), y) for x, y in bez(p)]; n = len(v) - 1; b, j = [], []
    for i, (x, y) in enumerate(v):
        a = v[max(0, i-1)]; e = v[min(n, i+1)]
        l = math.hypot(e[0]-a[0], e[1]-a[1]) or 1
        nx, ny = -(e[1]-a[1])/l, (e[0]-a[0])/l; w = szel(i/n)
        b.append((x+nx*w, y+ny*w)); j.append((x-nx*w, y-ny*w))
    d.polygon(b + j[::-1], fill=c)

TI = 110      # az éppen húzott tincs üteme (B)
H = lambda s: (max(0, min(3, s))*60, 255, TI, 255)
R = lambda s: (max(0, min(3, s))*60, 128, 0, 255)

def rajz(k):
    im = Image.new('RGBA', (480, 270), (0, 0, 0, 0)); d = ImageDraw.Draw(im); r = random.Random(7)
    # fej fél szélessége, fejtető, a váll magassága és fél szélessége, a haj alja
    fw, top, vy, vw, alj = [(34, 74, 174, 57, 248), (35, 48, 158, 74, 246), (35, 28, 144, 87, 238)][k]
    cx = 240
    global FAZIS, NYAK, TI; TI = 110; FAZIS, NYAK = .6, top+60
    hv = lambda v: [(x+hullam(y), y) for x, y in v]
    X = lambda f: cx + f*vw
    # váll, hát, karok: a csuklyásizom íve a nyakból fut ki, a kar a vállból lóg, egyben
    bal = bez([(cx-14, vy-22), (cx-20, vy-4), (X(-.62), vy-3), (X(-1), vy+8)], 14) + bez([(X(-1), vy+8), (X(-1.17), vy+24), (X(-1.2), vy+70), (X(-1.27), 290)], 14)
    job = [(2*cx-x, y) for x, y in bal]
    d.polygon(bal + job[::-1], fill=R(1))
    d.polygon(job[8:] + [(X(.86), 290), (X(.88), vy+64), (X(.8), vy+34), (X(.72), vy+12)], fill=R(2))           # a megvilágított kar
    d.polygon(bal[14:] + [(X(-.95), 290), (X(-.93), vy+70), (X(-1.0), vy+36)], fill=R(0))                              # a kar az árnyékos oldalon
    d.line([(X(.84), vy+44), (X(.87), vy+72), (X(.85), 280)], fill=R(0), width=2)                                    # hónalj
    d.line([(X(-.9), vy+46), (X(-.92), vy+74), (X(-.9), 280)], fill=R(0), width=2)
    for i in range(6, len(job)-1):                                                                                    # fénycsík a vállon
        (x0, y0), (x1, y1) = job[i], job[i+1]; d.line([(x0-1, y0+1), (x1-1, y1+1)], fill=R(3), width=3)
    d.line([(X(.5), vy+2), (X(.62), vy+20), (X(.6), vy+38)], fill=R(0), width=1)                                       # a vállvarrás ránca
    # a haj tömege
    cy = top + 16
    m = lambda s: bez([(cx, top), (cx+s*fw*.9, top-2), (cx+s*fw*1.2, top+30), (cx+s*fw*1.1, top+66)], 16) + \
        bez([(cx+s*fw*1.1, top+66), (cx+s*fw*1.05, vy-14), (cx+s*fw*1.5, vy+20), (cx+s*fw*1.34, vy+52), (cx+s*fw*1.05, alj-10)], 16)
    d.polygon(hv(m(-1)) + [(cx-fw*.7, alj-4), (cx, alj-14), (cx+fw*.7, alj-6)] + hv(m(1))[::-1], fill=H(1))
    d.polygon(hv(m(-1)) + [(cx-fw*.75, alj-14), (cx-fw*.7, vy+30), (cx-fw*.62, vy-20), (cx-fw*.72, top+44), (cx-fw*.4, top+12)], fill=H(0))
    # tincsek kívülről befelé, a forgóból
    n = 17; sor = sorted(range(n), key=lambda i: -abs(i-(n-1)/2))
    for i in sor:
        f = (i/(n-1))*2-1 + r.uniform(-.05, .05)
        g = f + r.uniform(-.16, .16)
        veg = (cx + g*fw*1.22 + r.uniform(-4, 4), alj + (1-abs(f))*12 + r.uniform(-14, 9))
        p = [(cx+3+f*3, cy-8), (cx+f*fw*1.25, top+4), (cx+f*fw*1.12, top+62), (cx+f*fw*.86, vy-8), (cx+f*fw*1.62+r.uniform(-7, 7), vy+34), (cx+g*fw*1.2+r.uniform(-6, 6), alj-34), veg]
        TI = r.randint(0, 255)
        FAZIS = .6+f*.9+r.uniform(-.25, .25)
        s = 0 if f < -.62 else 1 if f < .12 else 2
        if i % 4 == 1: s -= 1
        w = r.uniform(3.4, 6.2)
        prof = lambda t, w=w: w*min(1, .25+t*3)*(1 if t < .72 else max(0, (1-t)/.28)**.8)
        tincs(d, [(x-1.6, y) for x, y in p], lambda t: prof(t)+1.0, H(s-1))
        tincs(d, p, prof, H(s))
        if s >= 1 and f > -.35:                                 # fény a tincs jobb szélén, szakaszosan
            v = hv(bez(p, 60)); a = r.randint(9, 14); h = r.randint(8, 15)
            for x, y in v[a:a+h]: d.rectangle([x+w*.2, y, x+w*.2+(2 if f > .1 else 1), y+3], fill=H(s+1))
            a = r.randint(33, 40)
            for x, y in v[a:a+r.randint(6, 13)]: d.rectangle([x+w*.3, y, x+w*.3+1, y+3], fill=H(s+1))
    FAZIS = .6; v = hv(m(1))                                                      # a fény felőli szél
    for a, b in zip(v[5:26], v[6:27]): d.line([(a[0]-2, a[1]), (b[0]-2, b[1])], fill=H(3), width=2)
    # elszabadult szálak
    for s, y, h in [(1, top+58, 30), (-1, vy-20, 26), (1, vy+30, 34)]:
        x = cx+s*fw*1.12
        d.line(bez([(x-s*3, y), (x+s*5, y+h*.4), (x+s*3, y+h)], 8), fill=H(2 if s > 0 else 0), width=1)
    # egysoros vízszintes hajszálvonalak eltüntetése: a haj lefelé fut
    q = im.load()
    for _ in range(2):
        for y in range(1, 269):
            for x in range(480):
                if q[x, y][1] == 255 and q[x, y-1] == q[x, y+1] != q[x, y]: q[x, y] = q[x, y-1]
    return im

o = Image.new('RGBA', (480, 810))
for k in range(3): o.paste(rajz(k), (0, 270*k))
o.save('art/kozben/hatulrol.png')
