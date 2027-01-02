#!/bin/sh
# foes/tools/ok.sh   does my folder compile? says where not
cd "$(dirname "$0")/../.." || exit 1
timeout 40 godot --headless --path . --quit-after 3 foes/tools/sheet.tscn -- kinds=bumpkin 2>&1 | grep -A1 "Parse Error\|Compile" | grep -v "^--" | head -${1:-20}
