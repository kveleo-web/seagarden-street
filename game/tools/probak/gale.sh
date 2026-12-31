# gal.sh nev script mp [k=v]
G=/tmp/claude-0/s/137674499259/scratchpad/godot/Godot_v4.8-stable_linux.x86_64
n=$1; s=$2; m=$3; shift 3
rm -f /tmp/claude-0/s/137674499259/scratchpad/gal/${n}_*.png
timeout 100 xvfb-run -a $G --rendering-driver opengl3 --audio-driver Dummy --fixed-fps 20 --resolution 480x270 -s /tmp/claude-0/s/137674499259/scratchpad/gale.gd -- $s /tmp/claude-0/s/137674499259/scratchpad/gal/$n $m "$@" 2>&1 | grep -E "GAL|SCRIPT|at:.*gd" | head -5
python3 - $n <<'P'
import sys,glob
from PIL import Image
n=sys.argv[1]; f=sorted(glob.glob('/tmp/claude-0/s/137674499259/scratchpad/gal/'+n+'_*.png'))[:24]
if f:
    w=Image.new('RGB',(4*484,((len(f)+3)//4)*274))
    for i,p in enumerate(f): w.paste(Image.open(p).convert('RGB'),(i%4*484,i//4*274))
    w.save('/tmp/claude-0/s/137674499259/scratchpad/gal/'+n+'.png')
P
