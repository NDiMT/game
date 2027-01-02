#!/bin/sh
# tools/check.sh   does everything compile?
cd "$(dirname "$0")/.." && timeout 50 godot --headless --path . -s tests/compile_test.gd 2>&1 | grep -v "^ *at: .*:0)\|Failed to compile depended\|^$\|Godot Engine"
