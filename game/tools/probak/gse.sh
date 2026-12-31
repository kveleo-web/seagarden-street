# gs.sh lapnev "nev script mp k=v" ...   : 2-2 parhuzamosan, soronkent 5 kocka
l=$1; shift; i=0
for q in "$@"; do bash /tmp/claude-0/s/137674499259/scratchpad/gale.sh $q & i=$((i+1)); [ $((i%3)) = 0 ] && wait; done; wait
python3 - $l "$@" <<'P'
import sys,glob
from PIL import Image
sc=[q.split()[0] for q in sys.argv[2:]]
w=Image.new('RGB',(4*484,len(sc)*274))
for r,n in enumerate(sc):
    f=sorted(glob.glob('/tmp/claude-0/s/137674499259/scratchpad/gal/'+n+'_*.png')); k=min(4,len(f))
    for i in range(k): w.paste(Image.open(f[round(i*(len(f)-1)/max(1,k-1))]).convert('RGB'),(i*484,r*274))
w.save('/tmp/claude-0/s/137674499259/scratchpad/gal/_'+sys.argv[1]+'.png')
P
