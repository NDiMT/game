#!/bin/sh
# dark/people/bake/all.sh <folder of the downloads> <work folder> [people|skins|hair]   makes people.bin face.bin skin.bin hair.bin
cd "$(dirname "$0")" || exit 1; dl=$1; o=$2; what=${3:-people skins hair}; mkdir -p "$o"; [ -x "$o/ao" ] || gcc -O3 -fopenmp -o "$o/ao" ao.c -lm 2>/dev/null
for w in $what; do case $w in people) python3 -B people.py "$dl" "$o" && cp "$o/people.bin" "$o/face.bin" ..;; skins) python3 -B skins.py "$dl" "$o" "$o/ao" && cp "$o/skin.bin" ..;; hair) python3 -B hair.py "$dl" "$o" && cp "$o/hair.bin" ..;; esac; done
