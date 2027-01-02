#!/bin/sh
# tools/walk.sh "<orders>" [name=value ...]   plays the real game by words and prints what it believes (LOOK), e.g.
#   tools/walk.sh "to bin; act; to gun0; act; wait .3; aim 90 .3; wait 1; look" fight=first_furrow seed=3
# orders, one after the other (main.gd _walk): to <x,z | bin | gun0 | firebox | coal | hole | mount> | stand x,z (at once) | act [s] | aim <degrees, 0 nose, 90 near> [s] | swing | wait s | foe <kind> <l r back front air> [n] | dummy <kind> x z (stands still, nobody else comes) | hold <ammo> | fill <ammo> | vote n | tap <button> | x <expression on S me foes host and game> | film <prefix> <every s> <n> | cut | costs | look | shot <png> | say <text> | quit      blank=1 without a picture (quicker, shot does nothing)
o=$1; shift; cd "$(dirname "$0")/.." || exit 1
case " $* " in *" blank=1 "*) timeout -k 2 ${TIME:-58} godot --headless --path . -- dry=1 blank=1 "do=$o; quit" "$@" 2>&1 | grep --line-buffered -v "^Godot Engine\|^$" | awk '!/ERROR|^ *at:|\[[0-9]+\]|backtrace/ || !seen[$0]++ {print; fflush()}';; *) TIME=${TIME:-58} tools/shot.sh "do=$o; quit" "$@";; esac
