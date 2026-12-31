import glob,sys
from PIL import Image
S='/tmp/claude-0/s/137674499259/scratchpad/gal/'
for n in sys.argv[1:]:
    f=sorted(glob.glob(S+n+'_*.png')); k=max(1,-(-len(f)//24)); f=f[::k]
    w=Image.new('RGB',(4*484,((len(f)+3)//4)*274))
    for i,p in enumerate(f): w.paste(Image.open(p).convert('RGB'),(i%4*484,i//4*274))
    w.save(S+'_'+n+'.png')
