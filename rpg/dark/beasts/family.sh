#!/bin/sh
# dark/beasts/family.sh out=/x.png set="hound:idle:1,..."   see family.gd. SIZE=1264x584 = one picture before it is cut
cd "$(dirname "$0")/../.." || exit 1
log=$(mktemp)          # setsid: godot, the screen and timeout are one session, so none is left over
setsid timeout -k 2 ${TIME:-58} xvfb-run -a -s "-screen 0 1400x800x24" godot --path . --fixed-fps 60 --rendering-driver opengl3 --audio-driver Dummy --resolution ${SIZE:-1264x584} dark/beasts/family.tscn -- "$@" >"$log" 2>&1 & p=$!
while kill -0 $p 2>/dev/null; do sleep .2; if grep -q "Parse Error\|Compile Error\|SCRIPT ERROR\|SHADER ERROR\|Nonexistent" "$log"; then sleep .4; break; fi; done
pkill -s $p 2>/dev/null; wait $p 2>/dev/null;       # everything it started goes with it
 grep -v "V-Sync\|set_use_vsync\|OpenGL API\|^Godot Engine\|^$" "$log" | head -${LINES_:-14}; rm -f "$log"
