#!/bin/sh
# tools/check.sh   does everything compile? When it does, the whole project is kept as the last good state ($GOOD), on which tools/with.sh lets one test while others are in the middle of something.
# When it does not: the folders with something broken in them are taken from the last good state, and if that mixture compiles, IT is the new good state (said in the last line).
cd "$(dirname "$0")/.." || exit 1
run() { timeout 50 godot --headless --path "$1" -s tests/compile_test.gd 2>&1 | grep -v "^ *at: .*:0)\|Failed to compile depended\|^$\|Godot Engine"; }
o=$(run .); echo "$o"; r=0; case "$o" in *" bad 0"*) ;; *) r=1;; esac
S=/tmp/claude-0/s/055610348836/scratchpad/survival/GOOD; [ "$PWD" = /home/user/game/survival ] && [ -d "${S%/*}" ] || exit $r
[ $r = 0 ] || [ -d "$S" ] || exit 1
( flock -n 9 || exit 0; n=$S.$$; mkdir -p "$n"; tar cf - --exclude=./build --exclude=./looks --exclude=./old --exclude=./.godot . | tar xf - -C "$n"
  if [ $r = 1 ]; then
    k=$(echo "$o" | sed -n 's#^BAD res://\([^/]*\)/.*#\1#p' | sort -u); for d in $k; do rm -rf "$n/$d"; cp -r "$S/$d" "$n/$d"; done
    q=$(run "$n"); rm -rf "$n/.godot"; case "$q" in *" bad 0"*) echo "GOOD is new, with the older $(echo $k)";; *) rm -rf "$n"; echo "GOOD stays as it was"; exit 0;; esac
  fi
  ln -sfn "$n" "$S.l" && mv -T "$S.l" "$S"
  for d in "$S".[0-9]*; do [ "$d" = "$n" ] || { [ -n "$(find "$d" -maxdepth 0 -mmin +3)" ] && rm -rf "$d"; }; done ) 9>"$S.lock"
exit $r
