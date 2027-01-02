#!/bin/sh
# tools/calls.sh [part ...]   the exact calls of every part as they stand in the code now (what ARCHITECTURE.md explains), e.g. tools/calls.sh country people
cd "$(dirname "$0")/.." || exit 1
[ $# -eq 0 ] && set -- core/game core/data core/deck core/eye core/mesh core/input core/bot play/me play/state play/host play/run play/shells foes/foes foes/looks crew train land fx face sound picture net/link save/keep
for k; do f=$k.gd; [ -f "$f" ] || f=$k/$k.gd; [ -f "$f" ] || { echo "== no $k"; continue; }; echo "== $f"; python3 - "$f" <<'P'
import re,sys
for l in open(sys.argv[1]):
    m=re.match(r'^\t?(static )?func ([a-z]\w*)\(',l)
    if not m: continue
    d=0
    for i in range(m.end()-1,len(l)):
        d+=(l[i]=='(')-(l[i]==')')
        if d==0: break
    r=re.match(r' -> (\w+)',l[i+1:]); print('  '+('\t' if l[0]=='\t' else '')+l[m.start(2):i+1]+(' -> '+r[1] if r and r[1]!='void' else ''))
P
done
