#!/usr/bin/env python3
# reads a log with BELIEF lines, prints the course of the run in short, and everything that is not a BELIEF
import sys,json
last=None
for l in sys.stdin:
    if not l.startswith("BELIEF"):
        if l.strip() and "Godot Engine" not in l: print(l.rstrip()[:300])
        continue
    try: b=json.loads(l[7:])
    except ValueError: continue
    k=(b["path"],b["phase"],b["seats"],b["host"],len(b["monsters"]),[h[3] for h in b["heroes"].values()])
    if k!=last: print(f'{b["t"]/1000:6.1f}s room {len(b["path"])} {b["phase"]:6} door {b["door"]} monsters {len(b["monsters"])} heroes',{i[:4]:(h[3],h[4]) for i,h in b["heroes"].items()},"carried",len(b["carried"]),"slow",b["slow"],"prep",round(b["prep"],1),"big",b["biggest"])
    last=k
