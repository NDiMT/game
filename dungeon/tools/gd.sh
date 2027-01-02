#!/bin/sh
# tools/gd.sh <seconds> <godot arguments...>   runs the engine without a window. Never hangs: stops at the time limit or at the first script that does not compile.
cd "$(dirname "$0")/.." || exit 1
s=$1; shift; log=$(mktemp)
timeout -k 2 "$s" godot --headless --path . "$@" >"$log" 2>&1 & p=$!
while kill -0 $p 2>/dev/null; do sleep .2; if grep -q "Parse Error\|Compile Error" "$log"; then sleep .3; kill $p 2>/dev/null; break; fi; done
wait $p 2>/dev/null; c=$?; cat "$log"; rm -f "$log"; exit $c
