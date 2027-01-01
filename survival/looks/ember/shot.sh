#!/bin/sh
# ./shot.sh 1688x780 mode=dusk cam=sink out=/x.png
cd "$(dirname "$0")"; size=$1; shift; timeout -k 2 55 xvfb-run -a -s "-screen 0 1800x900x24" godot --path . --rendering-driver opengl3 --audio-driver Dummy --resolution $size main.tscn -- "$@" 2>&1 | grep -v "V-Sync\|set_use_vsync\|OpenGL API\|^Godot Engine\|^$"
