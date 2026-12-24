#!/bin/bash
# run.sh <w>x<h> args... : the game on a screen that is not there
s=$1; shift; exec xvfb-run -a -s "-screen 0 ${s}x24" /opt/godot/godot --path "$(dirname "$0")" --rendering-driver opengl3 --resolution $s "$@"
