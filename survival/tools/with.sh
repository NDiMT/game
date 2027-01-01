#!/bin/sh
# tools/with.sh country,picture tools/shot.sh seed=5 out=/x.png     runs a tool on the last state of the project that compiled as a whole (tools/check.sh keeps it), with these folders of yours as they are now: what somebody else has half done does not stop you.
# tools/with.sh - node tools/coop.mjs ...      only the last good state, nothing newer
S=/tmp/claude-0/s/055610348836/scratchpad/survival; L=/home/user/game/survival; f=$1; shift; D=$S/with/$$/survival; mkdir -p "$D" || exit 1
trap 'rm -rf "$S/with/$$"' EXIT INT TERM
cp -r "$S/GOOD/." "$D"; ln -s /home/user/game/node_modules "$S/with/$$/node_modules"; mkdir -p "$D/build/web"; for e in index.wasm index.audio.worklet.js index.audio.position.worklet.js; do [ -f "$S/with/build/web/$e" ] && ln "$S/with/build/web/$e" "$D/build/web/$e"; done   # a page of its own for each run; only the engine, which nobody writes to, is shared
[ "$f" = - ] || for k in $(echo "$f" | tr , ' '); do rm -rf "${D:?}/$k"; cp -r "$L/$k" "$D/$k"; done
cd "$D" && "$@"
