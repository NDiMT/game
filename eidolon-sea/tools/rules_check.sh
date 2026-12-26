#!/bin/bash
# rules_check.sh [fps] : all the thumb's rules, in three parts side by side (about 20 s)
cd "$(dirname "$0")/.."; D=$(mktemp -d); for p in 1 2 3; do (PART=$p timeout 55 /opt/godot/godot --headless --fixed-fps ${1:-60} --path . -s tools/rules_check.gd > $D/$p 2>&1) & done; wait; grep -h -E "^ok|^BAD|SCRIPT|gd:" $D/1 $D/2 $D/3 | cut -c1-200; echo "parts that hold: $(cat $D/? | grep -c 'all hold') of 3"; rm -r "$D"
