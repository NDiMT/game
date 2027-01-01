#!/bin/sh
# tools/look.sh out.png name:turn[:args] ...   carvings side by side
O=/tmp/claude-0/s/055610348836/scratchpad/survival/relicout; out=$1; shift; cd "$(dirname "$0")"; i=0; L=""
for q in "$@"; do n=${q%%:*}; r=${q#*:}; tu=${r%%:*}; x=""; case "$r" in *:*) x=${r#*:};; esac; ./shot.sh ${SZ:-640x640} one=$n turn=$tu shot=$O/_$i.png $(echo $x|tr : ' ') > $O/_$i.txt & L="$L $O/_$i.png"; i=$((i+1)); [ $((i%2)) = 0 ] && wait; done; wait
python3 - $out $L <<'P'
import sys;from PIL import Image
I=[Image.open(f).convert('RGB') for f in sys.argv[2:]];w,h=I[0].size;c=min(3,len(I));o=Image.new('RGB',(w*c,h*((len(I)+c-1)//c)))
for i,m in enumerate(I):o.paste(m,(i%c*w,i//c*h))
o.save(sys.argv[1])
P
cat $O/_0.txt
