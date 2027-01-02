#!/bin/sh
# play/tests/many.sh "1 2 4" <runs each> <skill> [from=1] [jobs=3] [settings of bench.gd ...]      many whole runs of bots side by side, and their sum for each crew size. Stays under a minute (TIME=56): what is not done by then is left out.
cd "$(dirname "$0")/../.." || exit 1; N=$1; R=$2; K=$3; shift 3; F=1; J=3
for x in "$@"; do case $x in from=*) F=${x#*=};; jobs=*) J=${x#*=};; esac; done
T=$(mktemp -d); E=$(($(date +%s)+${TIME:-56})); export T E K; export A="$*"
for r in $(seq "$F" $((F+R-1))); do for n in $N; do echo "$n $r"; done; done | xargs -P "$J" -L 1 sh -c 's=$((E-$(date +%s))); [ $s -gt 4 ] && timeout $s nice -n 5 godot --headless --path . -s play/tests/bench.gd -- json=1 secs=$((s-1)) runs=1 n=$1 seed=$2 skill=$K $A > "$T/$1_$2" 2>&1; true' x
python3 play/tests/many.py "$T" "$K"; rm -rf "$T"
