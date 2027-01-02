#!/bin/sh
# dark/ui/bake/weapons.sh   paints the icons of the eight later families from their real models: two pictures, on black and on white, then weapons.py cuts them out -> weapons.png, which bake.py lays into the atlas
cd "$(dirname "$0")/../../.." || exit 1; t=$(mktemp -d)
for bg in 000000 ffffff; do SIZE=448x448 TIME=110 dark/hands/sheet.sh out=$t/$bg.png cell=448x448 bg=$bg icons=axe,greatsword,repeater,chakram,orb,lantern,mace2,icon; done
python3 dark/ui/bake/weapons.py $t && rm -r $t
