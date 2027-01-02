#!/bin/sh
# face/try/cost.sh      what the glass costs in the real game: in peace, in a fight, with each page open (microseconds here; a phone's page takes 3 to 6 times as long)
cd "$(dirname "$0")/../.." || exit 1
o='give axe 1; give log 9; give stone 9; give flint 4; give twigs 9; give berries 8; give pack 1; give torch 1; wait 2; x face.cost(); wait 3; x face.cost(); go 4 4; x face.cost(); x me.fight.set("_ring_t", 99.0); wait 2; x face.cost()'
for p in make pack map book pause; do o="$o; page $p; wait 2; x face.cost(); close; wait 0.3; x face.cost()"; done
TIME=${TIME:-100} tools/shot.sh "do=$o; quit" new=1 seed=11 2>&1 | grep "^X face.cost"
