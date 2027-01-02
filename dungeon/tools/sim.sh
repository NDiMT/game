#!/bin/sh
# tools/sim.sh <name=value ...>   tools/sim.gd without the noise: RUN lines, and every kind of error once with its place
cd "$(dirname "$0")/.." && tools/gd.sh ${TIME:-55} -s tools/sim.gd -- "$@" 2>&1 | grep -v "^Godot Engine\|^$\|GDScript backtrace\|^ *\[" | awk '/^RUN/{print;next}{if(!s[$0]++ && n++<3000)print}'
