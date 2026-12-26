#!/bin/sh
# tools/gd.sh <seconds> <godot arguments...>   runs the engine without a window, never hangs
cd "$(dirname "$0")/.." && s=$1 && shift && exec timeout "$s" godot --headless --path . "$@" 2>&1
