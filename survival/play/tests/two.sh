#!/bin/sh
# play/tests/two.sh   two engines without a window and a relay of their own; prints what each of them found
cd "$(dirname "$0")/../.." || exit 1
port=$((7100 + $$ % 600)); node server/relay.js $port >/dev/null 2>&1 & r=$!; sleep .4
c=$(tr -dc ABCDEFGHJKLMNPQRSTUVWXYZ </dev/urandom | head -c 4); a="dry=1 mute=1 blank=1 seed=5 relay=ws://127.0.0.1:$port lag=60 jitter=30 loss=0.03"
timeout -k 2 56 godot --headless --path . -s play/tests/two_test.gd -- host=$c who=odile $a 2>&1 | grep "^ok\|^BAD\|^TWO\|^     \|ERROR\|res://" & h=$!; sleep 1.5
timeout -k 2 54 godot --headless --path . -s play/tests/two_test.gd -- join=$c who=barnaby $a 2>&1 | grep "^ok\|^BAD\|^TWO\|^     \|ERROR\|res://"
wait $h; kill $r 2>/dev/null
