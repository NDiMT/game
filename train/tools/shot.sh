#!/bin/sh
# tools/shot.sh [scene.tscn] [WxH] [name=value ...]   a picture of any scene in a real window under xvfb (main.tscn when none is named); settings: main.gd. Repeated errors are shown once.
# tools/shot.sh 844x390 new=1 fight=market_day seed=3 bot=1 "do=wait 12; shot /tmp/a.png; quit"      the real game, in that fight, after 12 s
# STEP=12 before it: every picture is 1/12 s of the game however long it takes to draw (films)      TIME=seconds at most
cd "$(dirname "$0")/.." || exit 1
scene=main.tscn; case "$1" in *.tscn) scene=$1; shift;; esac
size=844x390; case "$1" in [0-9]*x[0-9]*) size=$1; shift;; esac
[ $scene = main.tscn ] && case " $* " in *" do="*|*" new="*|*" bot="*|*" go="*|*" title="*) set -- dry=1 "$@";; *) set -- dry=1 new=1 shot=1 "$@";; esac
timeout -k 2 ${TIME:-55} xvfb-run -a -s "-screen 0 2600x1400x24" godot --path . ${STEP:+--fixed-fps $STEP} --rendering-driver opengl3 --audio-driver Dummy --resolution "$size" "$scene" -- "$@" 2>&1 | grep --line-buffered -v "V-Sync\|set_use_vsync\|OpenGL API\|^Godot Engine\|^$" | awk '!/ERROR|^ *at:|\[[0-9]+\]|backtrace/ || !seen[$0]++ {print; fflush()}'
