# Javítókör az ovis termen (2026-12-25): a fal szemcséi el, az ablakon túl ködös őszi fák a terepmintás foltok helyett.
# Az eredeti rajzból (ovi_terem_alap.png) indul. Futtatás a game/ mappából.
from PIL import Image
import math
H=lambda s: tuple(int(s[i:i+2],16) for i in (0,2,4))
B=[[0,8,2,10],[12,4,14,6],[3,11,1,9],[15,7,13,5]]
bay=lambda x,y:(B[y&3][x&3]+0.5)/16
im=Image.open('art/fejezet1/ovi_terem_alap.png').convert('RGB'); px=im.load()
W,Hh=im.size
# 1) a fal szemcséi: magányos pöttyök el
for _ in range(2):
  ch=[]
  for y in range(1,160):
    for x in range(1,W-1):
      if px[x,y] in (H('ece6d8'),H('bcb3a8')):
        n=sum(px[x+dx,y+dy]==H('d8d0c2') for dx in (-1,0,1) for dy in (-1,0,1) if dx or dy)
        if n>=5: ch.append((x,y))
  for p in ch: px[p]=H('d8d0c2')
# 2) kint: ködös őszi udvar, fák törzzsel és lombbal (rövidlátás: kevés részlet)
F={H('9c977e'),H('c3cac0'),H('d2d7cc'),H('8c8872'),H('7c7a68'),H('bcb3a8'),H('86775a')}
fak=[(46,88,14),(70,96,10),(96,84,17),(122,92,12),(170,90,15),(198,82,18),(226,94,11),(246,88,13)]
def kint(x,y):
  c=H('d2d7cc') if bay(x,y)>(y-40)/90 else H('c3cac0')
  if y>=124: c=H('9c977e') if bay(x,y)>0.25 else H('c3cac0')
  for (tx,ty,r) in fak:
    if abs(x-tx)<=1 and ty<y<126: c=H('7c7a68')
    if (x-tx) in (2,-2) and ty+r*0.4<y<ty+r*0.7 and bay(x,y)<0.5: c=H('7c7a68')
    # a lomb három egymásba csúszó foltból áll, nem egy körből
    d=min(math.hypot(x-tx,(y-ty)/0.85), math.hypot(x-tx+r*0.45,(y-ty-r*0.3)/0.8)+r*0.25, math.hypot(x-tx-r*0.5,(y-ty-r*0.2)/0.8)+r*0.3)
    if d<r:
      edge=r-d
      if edge<2 and bay(x,y)>edge/2: continue
      c=H('8c8872') if (x-tx)+(y-ty)*1.2>r*0.5 else H('9c977e')
  return c
for y in range(30,150):
  for x in range(30,250):
    if px[x,y] in F: px[x,y]=kint(x,y)
im.save('art/fejezet1/ovi_terem_rajz.png')

