#!/bin/sh
# run.sh [WxH] [shot=/x.png at=1.1 cam=close night=1 ui=1]
cd "$(dirname "$0")"; size=1688x780; case "$1" in [0-9]*x[0-9]*) size=$1; shift;; esac
timeout -k 2 ${TIME:-55} xvfb-run -a -s "-screen 0 2600x1400x24" godot --path . --rendering-driver opengl3 --audio-driver Dummy --resolution "$size" main.tscn -- "$@" 2>&1 | grep -v "V-Sync\|set_use_vsync\|OpenGL API\|^Godot Engine\|^$" | head -${LINES_:-30}
