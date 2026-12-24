#!/bin/bash
# deploy.sh <version> <site worktree> : web build, stamped, into the site's folder eidolon-waking/sea (nothing else there is touched)
set -e; V=$1; S=$2; cd "$(dirname "$0")/.."; B=build/site; rm -rf $B; mkdir -p $B
timeout 100 /opt/godot/godot --headless --path . --import 2>&1 | grep -E "SCRIPT ERROR|Parse Error" && exit 1
timeout 100 /opt/godot/godot --headless --path . --export-release Web $B/eidolon-$V.html 2>&1 | grep -E "SCRIPT ERROR|Parse Error|No loader" && exit 1
python3 -I ../eidolon-demo/tools/web_stamp.py $B $V; cp -L web/still_sea.mp3 $B/; D=$S/site/eidolon-waking/sea; rm -rf $D; mkdir -p $D; cp $B/* $D/; ls -la $D
