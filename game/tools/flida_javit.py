# Javítókör a FLIDA hátterén (2026-12-25): nyugodt fal, rózsás plakát a pult fölött, világos kőpadló, lábtörlő, falpillér.
# Az eredeti rajzból (flida_bolt_alap.png) indul. Futtatás a game/ mappából.
from PIL import Image
import math
H=lambda s: tuple(int(s[i:i+2],16) for i in (0,2,4))
B=[[0,8,2,10],[12,4,14,6],[3,11,1,9],[15,7,13,5]]
bay=lambda x,y:(B[y&3][x&3]+0.5)/16
src='art/fejezet1/flida_bolt_alap.png'
im=Image.open(src).convert('RGB'); px=im.load()
W,Hh=im.size
WALL=[H('bcb3a8'),H('d8d0c2'),H('ece6d8')]
excl=[(248,98,426,236),(390,126,464,236),(188,182,248,236),(194,56,242,82),(122,174,152,236),(156,210,182,236)]
def inx(x,y): return any(a<=x<=c and b<=y<=d for a,b,c,d in excl)
# 1) fal: nyugodt alap, fent enyhe fény, lent lábazat
for y in range(36,236):
  for x in range(118,466):
    if inx(x,y) or px[x,y] not in WALL: continue
    t=0
    c=H('d8d0c2') if bay(x,y)<t*0.6 else H('bcb3a8')
    if 226<=y<=229: c=H('9a928a')
    if y==225: c=H('d8d0c2')
    if y==229: c=H('78716a')
    px[x,y]=c
# 1b) mennyezet és a bal szél: nyugodt sík
for y in range(0,36):
  for x in range(0,466):
    if (px[x,y] in WALL or (x<4 and px[x,y]==H('9a928a'))) and not (4<=x<=117 and y>=36):
      px[x,y]=H('d8d0c2') if y<30 or bay(x,y)>(y-29)/7 else H('bcb3a8')
for y in range(36,236):
  for x in list(range(0,4))+list(range(118,130)):
    if px[x,y] in WALL or (x>=118 and px[x,y] in (H('9a928a'),H('78716a')) and y<174): px[x,y]=H('bcb3a8') if not (226<=y<=229) else H('9a928a')
# 2) plakát a pult fölött: rózsa, Rosencreme (ugyanaz, mint a vitrin tégelye)
x0,y0,x1,y1=128,88,184,164
for y in range(y0,y1+1):
  for x in range(x0,x1+1):
    px[x,y]=H('a8386e') if (x in (x0,x1) or y in (y0,y1)) else H('ece6d8')
cx,cy=156,116
for y in range(y0+3,y1-14):
  for x in range(x0+3,x1-2):
    d=math.hypot(x-cx,(y-cy)*1.1); a=math.atan2(y-cy,x-cx)
    r=13+2.2*math.sin(a*5)
    if d<r:
      ring=math.sin(d*0.9+a*1.6)
      c=H('c85690') if ring>0.1 else H('a8386e')
      if d<4: c=H('4a1a34') if ring>0 else H('a8386e')
      if (x-cx)+(y-cy)<-10 and ring>0.4: c=H('daa07c')
      px[x,y]=c
# szár és két levél
for y in range(cy+14,y1-15):
  px[cx,y]=H('3e5a6a'); px[cx+1,y]=H('527484')
for i in range(7):
  for j in range(0,4-abs(i-3)//1):
    px[cx-2-i,cy+20+j-i//2]=H('9c9a5e'); px[cx+3+i,cy+22+j-i//2]=H('7c7a68')
# felirat-csík alul (a szöveg kis kockákból, olvashatatlan közelről sem kell)
for y in range(y1-11,y1-3):
  for x in range(x0+6,x1-5):
    px[x,y]=H('ece6d8')
for x in range(x0+8,x1-8):
  if (x//3)%4!=3: px[x,y1-9]=H('a8386e'); px[x,y1-8]=H('a8386e')
for x in range(x0+14,x1-14):
  if (x//2)%3!=2: px[x,y1-5]=H('78716a')
# 3) padló: világos, kockás kő, enyhe tükröződés; ajtónál nedves lábtörlő
vx,vy=240,96
for y in range(236,270):
  for x in range(0,466):
    t=(y-236)/34
    c=H('9a928a')
    if y<244 and bay(x,y)<(244-y)/16: c=H('bcb3a8')
    # fugák: vízszintes sorok, a távolság lefelé nő
    if y in (240,247,257): c=H('78716a')
    # függőleges fugák az enyészpont felé
    for k in range(-12,14):
      xb=240+k*44; xt=vx+(xb-vx)*(y-vy)/(270-vy)
      if abs(x-xt)<0.5: c=H('78716a')
    # tükröződés a sorok alatt
    ry=235-(y-236)*2
    if False:
      s=px[x,ry]
      if s not in (H('9a928a'),H('bcb3a8'),H('78716a')) and bay(x+1,y)<0.35*(1-(y-236)/16):
        c=s
    px[x,y]=c
for y in range(240,262):
  for x in range(14,108):
    edge = y in (240,261) or x in (14,107)
    c=H('2e2c2c') if edge else (H('3a4c50') if (x+y)%3 else H('3c3a38'))
    px[x,y]=c
# lábnyomok a lábtörlőtől befelé, halványan
for i,x in enumerate(range(116,200,12)):
  for dx in range(3):
    px[x+dx,248+(i%2)*5]=H('78716a'); px[x+dx,249+(i%2)*5]=H('78716a')
# 4) jobb szél: falpillér a fekete csík helyett
for y in range(0,270):
  for x in range(466,480):
    c=H('78716a')
    if x==466: c=H('9a928a')
    if x>=477: c=H('57534e')
    if y>=236: c=H('57534e') if x<477 else H('3c3a38')
    px[x,y]=c
im.save('art/fejezet1/flida_bolt_rajz.png')

# 5) a polcáru: a dobozok egy része flakon lesz, kupakkal (ne legyen minden egyforma tégla)
HATTER = {H('ece6d8'), H('d8d0c2'), H('bcb3a8'), H('9a928a')}
KUPAK = [H('3c3a38'), H('57534e'), H('ece6d8'), H('c85690')]
for y in range(100, 232):
    x = 250
    while x < 464:
        p = px[x, y]
        if p in HATTER or px[x, y - 1] not in HATTER or px[x, y - 2] not in HATTER:
            x += 1; continue
        x0 = x
        while x < 464 and px[x, y] == p and px[x, y - 1] in HATTER: x += 1
        w = x - x0
        if 3 <= w <= 8 and (x0 * 7 + y * 3) % 5 < 3:
            kw = max(1, w // 3); kx = x0 + (w - kw) // 2
            kc = KUPAK[(x0 + y) % len(KUPAK)]
            for yy in (y - 1, y - 2):
                for xx in range(kx, kx + kw): px[xx, yy] = kc
            if w >= 5:   # váll
                px[x0, y] = px[x0, y - 1] if False else px[x0 - 1, y] if px[x0 - 1, y] in HATTER else px[x0, y]
                px[x - 1, y] = px[x, y] if px[x, y] in HATTER else px[x - 1, y]
im.save('art/fejezet1/flida_bolt_rajz.png')
