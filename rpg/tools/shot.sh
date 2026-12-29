#!/bin/sh
# tools/shot.sh <scene.tscn> [WxH] [name=value ...]   a picture of any scene in a real window under xvfb; the scene saves it to out=<png>
# STEP=12 before it: every picture is 1/12 s of the game however long it takes to draw (films of a fight)
cd "$(dirname "$0")/.." || exit 1
scene=$1; shift; size=844x390; case "$1" in [0-9]*x[0-9]*) size=$1; shift;; esac
timeout -k 2 ${TIME:-55} xvfb-run -a -s "-screen 0 2600x1400x24" godot --path . ${STEP:+--fixed-fps $STEP} --rendering-driver opengl3 --audio-driver Dummy --resolution "$size" "$scene" -- "$@" 2>&1 | grep --line-buffered -v "V-Sync\|set_use_vsync\|OpenGL API\|^Godot Engine\|^$"
