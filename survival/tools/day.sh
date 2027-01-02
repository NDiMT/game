#!/bin/sh
# tools/day.sh [days] [seed] [name=value ...]   the bot lives for so many days, without a window, as fast as the machine can; prints what happened to it and the slowest pieces of work
cd "$(dirname "$0")/.." || exit 1
d=${1:-1}; s=${2:-11}; [ $# -ge 1 ] && shift; [ $# -ge 1 ] && shift
timeout -k 2 ${TIME:-58} godot --headless --path . --fixed-fps 30 -- dry=1 blank=1 bot=day days=$d seed=$s "$@" 2>&1 | grep --line-buffered -v "^Godot Engine\|^$"
