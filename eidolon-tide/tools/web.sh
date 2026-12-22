#!/bin/bash
# the browser build, stamped with its version: web.sh <version> <empty folder>
set -e; P=$(cd "$(dirname "$0")/.." && pwd); O=$(realpath -m "$2"); mkdir -p "$O"; [ -z "$(ls -A "$O")" ] || { echo "the folder is not empty"; exit 1; }
G=${GODOT:-/opt/godot/godot}; timeout 90 $G --headless --path "$P" --import >/dev/null 2>&1 || true
timeout 90 $G --headless --path "$P" --export-release "Web" "$O/eidolon-$1.html" 2>&1 | grep -E "ERROR|rror" || true
python3 "$P/../eidolon-demo/tools/web_stamp.py" "$O" "$1"; ls "$O"
