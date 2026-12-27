#!/bin/sh
# dark/ui/bake/armour.sh   paints the icons of armour from its real pieces (dark/heroes/armour.gd): two pictures of all 48, on black and on white, then armour.py cuts them out -> armour.png, which bake.py lays into the atlas
cd "$(dirname "$0")/../../.." || exit 1; t=${KEEP:-$(mktemp -d)}; O="oath siege moss crow ash star candle bone rag king drown gold"
for k in helm:20:d1.55 chest:14:d1.95 hands:0:d1.55 feet:32:d1.70; do n=${k%%:*}; r=${k#*:}; turn=${r%%:*}; d=${r#*:}; set=; for s in $O; do set="$set,piece-$n:$s:2:$turn:$d+y1.0+h1.12"; done
  for bg in 000000 ffffff; do [ -f $t/$n-$bg.png ] || SIZE=448x448 TIME=110 dark/heroes/shot.sh out=$t/$n-$bg.png cols=12 fov=30 flat=1 key=15 fill=6 bg=$bg set="${set#,}"; done; done
python3 dark/ui/bake/armour.py $t && { [ -n "$KEEP" ] || rm -r $t; }
