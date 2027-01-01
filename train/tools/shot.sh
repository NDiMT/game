#!/bin/sh
# tools/shot.sh [scene.tscn] [WxH] [name=value ...]   a picture of any scene in a real window under xvfb (main.tscn when none is named); settings: main.gd. Repeated errors are shown once.
# tools/shot.sh seed=11 at=house hour=19 with=campfire@2/1 give=axe:1 out=/tmp/a.png      the real game, a new world, at that place and hour
# STEP=12 before it: every picture is 1/12 s of the game however long it takes to draw (films)      TIME=seconds at most
cd "$(dirname "$0")/.." || exit 1
scene=main.tscn; case "$1" in *.tscn) scene=$1; shift;; esac
size=844x390; case "$1" in [0-9]*x[0-9]*) size=$1; shift;; esac
[ $scene = main.tscn ] && case " $* " in *" do="*|*" new="*|*" bot="*|*" go="*|*" title="*) set -- dry=1 "$@";; *) set -- dry=1 new=1 shot=1 "$@";; esac
timeout -k 2 ${TIME:-55} xvfb-run -a -s "-screen 0 2600x1400x24" godot --path . ${STEP:+--fixed-fps $STEP} --rendering-driver opengl3 --audio-driver Dummy --resolution "$size" "$scene" -- "$@" 2>&1 | grep --line-buffered -v "V-Sync\|set_use_vsync\|OpenGL API\|^Godot Engine\|^$" | awk '!/ERROR|^ *at:|\[[0-9]+\]|backtrace/ || !seen[$0]++ {print; fflush()}'
