#!/bin/sh
# tools/walk.sh "<orders>" [name=value ...]   plays the real game by words and prints what it believes (LOOK), e.g.
#   tools/walk.sh "to sapling; act 2; give flint 1; make axe; to tuliptree; act 5; shot /tmp/a.png; look" seed=11 hour=9
# orders, one after the other (main.gd _walk): go dx dz | to <thing> | act s (holds the big button) | strike s | wait s | give <item> n | make <recipe> | use <item> | hour h | page <name> | close | tap <button> | stand <kind> [metres] (at once beside the nearest) | x <expression on game> | costs (draws and triangles by shader) | look | shot <png> | say <text>     blank=1 without a picture (quicker, shot does nothing)
o=$1; shift; cd "$(dirname "$0")/.." || exit 1
case " $* " in *" blank=1 "*) timeout -k 2 ${TIME:-58} godot --headless --path . -- dry=1 blank=1 "do=$o; quit" "$@" 2>&1 | grep -v "^Godot Engine\|^$";; *) TIME=${TIME:-58} tools/shot.sh "do=$o; quit" "$@";; esac
