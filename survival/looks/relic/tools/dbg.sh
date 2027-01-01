#!/bin/sh
# tools/dbg.sh shader "expression" out.png   shows one value of a shader
cd "$(dirname "$0")/.."; cp shaders/$1.gdshader /tmp/claude-0/s/055610348836/scratchpad/survival/dbg.bak; python3 - "$1" "$2" <<'P'
import sys
p='shaders/%s.gdshader'%sys.argv[1];s=open(p).read();i=s.rindex('ALBEDO=');j=s.index(';',i);s=s[:i]+'ALBEDO='+sys.argv[2]+s[j:];open(p,'w').write(s)
P
tools/shot.sh 844x390 pic=dusk brush=0 shot=$3; cp /tmp/claude-0/s/055610348836/scratchpad/survival/dbg.bak shaders/$1.gdshader
