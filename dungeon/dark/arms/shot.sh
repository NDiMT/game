#!/bin/sh
# dark/arms/shot.sh out=/x.png set="hands:rest,..."   see stage.gd. One engine at a time per call, never hangs.
cd "$(dirname "$0")/../.." || exit 1
log=$(mktemp)
timeout -k 2 ${TIME:-58} xvfb-run -a -s "-screen 0 1280x720x24" godot --path . --fixed-fps 60 --rendering-driver opengl3 --audio-driver Dummy --resolution 320x180 dark/arms/stage.tscn -- "$@" >"$log" 2>&1 & p=$!
while kill -0 $p 2>/dev/null; do sleep .2; if grep -q "Parse Error\|Compile Error\|SHADER ERROR\|Invalid \(call\|access\|type\|operands\|assignment\|cast\)\|Nonexistent" "$log"; then sleep .4; pkill -P $p 2>/dev/null; kill $p 2>/dev/null; break; fi; done
wait $p 2>/dev/null; grep -v "V-Sync\|set_use_vsync\|OpenGL API\|^Godot Engine\|^$\|^ *[0-9]* |" "$log" | head -${LINES_:-14}; rm -f "$log"
