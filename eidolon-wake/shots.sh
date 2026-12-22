#!/bin/bash
# shots.sh out.jpg look.json [WxH] : stills of chosen moments, side by side
D=$(mktemp -d); LOOK="$(cat $2)" NO_MUSIC=1 SHOT_DIR=$D timeout 100 "$(dirname "$0")/run.sh" ${3:-540x1170} 2>&1 | grep -E "SCRIPT ERROR|SHADER|error|at:.*gd" | grep -v -i alsa | head -20
python3 -I - $D $1 $2 <<'P'
import sys,json
from PIL import Image
d,o,l=sys.argv[1:];W=[Image.open(f"{d}/{q['n']}.png").convert('RGB') for q in json.load(open(l))]
s=Image.new('RGB',(sum(i.width+10 for i in W)-10,W[0].height),(255,255,255));x=0
for i in W:s.paste(i,(x,0));x+=i.width+10
s.save(o,quality=90)
P
rm -rf $D
