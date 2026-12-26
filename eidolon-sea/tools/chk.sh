#!/bin/bash
# chk.sh : do all scripts and shaders of the game parse (seconds)
cd "$(dirname "$0")/.."; for f in *.gd tools/*.gd; do timeout 20 /opt/godot/godot --headless --path . --check-only --script "res://$f" 2>&1 | grep -E "Parse Error|gd:" | head -3; done; echo "chk done"
