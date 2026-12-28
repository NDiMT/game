#!/bin/sh
# the faces on the signs, see portraits.gd. Runs with a fixed clock, so the same words give the same picture. SIZE=844x390
cd "$(dirname "$0")/../.." || exit 1
log=$(mktemp)
timeout -k 2 ${TIME:-58} xvfb-run -a -s "-screen 0 2600x1400x24" godot --path . --fixed-fps 60 --rendering-driver opengl3 --audio-driver Dummy --resolution ${SIZE:-844x390} tools/art/portraits.tscn -- "$@" >"$log" 2>&1 & p=$!
while kill -0 $p 2>/dev/null; do sleep .2; if grep -q "Parse Error\|Compile Error\|Invalid \(call\|access\|type\|operands\|assignment\|cast\)\|Nonexistent" "$log"; then sleep .3; pkill -P $p 2>/dev/null; kill $p 2>/dev/null; break; fi; done
wait $p 2>/dev/null; grep -v "V-Sync\|set_use_vsync\|OpenGL API\|^Godot Engine\|^$" "$log" | head -${LINES_:-14}; rm -f "$log"
