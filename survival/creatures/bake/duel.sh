#!/bin/sh
# creatures/bake/duel.sh style=careful foes=skulk:2 give=spear:1 ...   see duel.gd; runs as fast as the machine can
cd "$(dirname "$0")/../.." || exit 1
timeout -k 2 ${TIME:-55} godot --headless --path . --fixed-fps 30 creatures/bake/duel.tscn -- dry=1 new=1 blank=1 seed=${SEED:-5} hour=18.2 day=2 at=start "$@" 2>&1 | grep "DUEL\|ERROR\|at: .*creat\|STRUCK" | grep -v "'hud'" | awk "!s[\$0]++"
