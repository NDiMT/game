#!/bin/sh
# sound/tools/live.sh <out.wav> "<orders of tools/walk.sh>" [name=value ...]   what the real game sounds like, recorded by the engine itself (not in real time, nothing drawn). Then: python3 sound/tools/strip.py <out.wav>
cd "$(dirname "$0")/../.." || exit 1
out=$1; o=$2; shift 2; tmp=$(mktemp -d)
timeout -k 2 ${TIME:-100} xvfb-run -a -s "-screen 0 640x480x24" godot --path . --rendering-driver opengl3 --write-movie "$tmp/m.avi" --fixed-fps ${FPS:-20} --resolution 160x90 -- dry=1 blank=1 sound=1 new=1 "do=$o; quit" "$@" 2>&1 | grep -v "V-Sync\|set_use_vsync\|OpenGL API\|^Godot Engine\|^$\|ovie\|^HEAVY\|^BELIEF"
ffmpeg -v error -y -i "$tmp/m.avi" -vn "$out"; rm -rf "$tmp"
