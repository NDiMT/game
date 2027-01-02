#!/bin/sh
# sound/tools/live.sh <out.wav> <seconds> [name=value ...]   what the real game with a bot sounds like, recorded by the engine itself (not in real time). SCENE= another scene, W= its size
cd "$(dirname "$0")/../.." || exit 1
out=$1; secs=$2; shift 2; tmp=$(mktemp -d)
timeout -k 2 ${TIME:-100} xvfb-run -a -s "-screen 0 640x480x24" godot --path . --rendering-driver opengl3 --write-movie "$tmp/m.avi" --fixed-fps ${FPS:-30} --resolution ${W:-160x90} "${SCENE:-sound/tools/live.tscn}" -- alone=1 bot=walk secs=$secs "$@" 2>&1 | grep -v "V-Sync\|set_use_vsync\|OpenGL API\|^Godot Engine\|^$\|ovie"
ffmpeg -v error -y -i "$tmp/m.avi" -vn "$out"; rm -rf "$tmp"
