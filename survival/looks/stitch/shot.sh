#!/bin/sh
# ./shot.sh 1688x780 view=dusk|day|night|close|above out=/x.png [ui=1]
cd "$(dirname "$0")"; size=$1; shift; timeout -k 2 55 xvfb-run -a -s "-screen 0 1800x900x24" godot --path . --rendering-driver opengl3 --audio-driver Dummy --resolution $size main.tscn -- "$@" 2>&1 | grep -v "V-Sync\|set_use_vsync\|OpenGL API\|^Godot Engine\|^$"
