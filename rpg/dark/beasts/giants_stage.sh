#!/bin/sh
# pictures of the Lantern Saint and the Penitent, see giants_stage.gd. Stops at the first script that fails.
cd "$(dirname "$0")/../.." || exit 1
log=$(mktemp)
timeout -k 2 ${TIME:-58} xvfb-run -a -s "-screen 0 1280x800x24" godot --path . --fixed-fps 60 --rendering-driver opengl3 --audio-driver Dummy --resolution ${SIZE:-300x230} dark/beasts/giants_stage.tscn -- "$@" >"$log" 2>&1 & p=$!
while kill -0 $p 2>/dev/null; do sleep .2; if grep -q "Parse Error\|Compile Error\|SCRIPT ERROR\|SHADER ERROR\|Nonexistent" "$log"; then sleep .4; pkill -P $p 2>/dev/null; kill $p 2>/dev/null; break; fi; done
wait $p 2>/dev/null; grep -v "V-Sync\|set_use_vsync\|OpenGL API\|^Godot Engine\|^$" "$log" | head -${LINES_:-14}; rm -f "$log"
