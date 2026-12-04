"""the solver's dead flag for each case: python3 play_dead.py wake|veils cases.json > dead.json"""
import sys, json
import wake_trial as wt, veils_trial as vt
from wake_prove import BOARDS as WB
from veils_prove import BOARDS as VB
idea, f = sys.argv[1], sys.argv[2]
cases = json.load(open(f))['cases']; out = []; cache = {}
for c in cases:
    i, m = c['i'], c['m']
    if idea == 'wake':
        if i not in cache: b = wt.Board(WB[i][1]); cache[i] = (b, wt.analyse(b)['deadset'])
        b, dead = cache[i]; st = (b.S, b.rough0); won = False
        for ch in m:
            k, n, _ = wt.move(b, st, wt.DV[ch])
            if k == 'win': won = True; break
            if k != 'blocked': st = n
        out.append(None if won else (st in dead))
    else:
        if i not in cache:
            b = vt.Board(VB[i][1]); r = vt.analyse(b)
            # the dead states: reachable, from which no win
            from collections import deque
            s0 = vt.start(b); seen = {s0}; dq = deque([s0]); E = {}; W = set()
            while dq:
                s = dq.popleft(); E[s] = []
                for d in vt.D4:
                    k, n, _ = vt.move(b, s, d)
                    if k == 'win': W.add(s)
                    elif k == 'move':
                        E[s].append(n)
                        if n not in seen: seen.add(n); dq.append(n)
            good = set(W); ch = True
            while ch:
                ch = False
                for s, l in E.items():
                    if s not in good and any(n in good for n in l): good.add(s); ch = True
            cache[i] = (b, seen - good)
        b, dead = cache[i]; st = vt.start(b); won = False
        DV = {v: k for k, v in vt.D4.items()}
        for ch_ in m:
            k, n, _ = vt.move(b, st, DV[ch_])
            if k == 'win': won = True; break
            if k == 'move': st = n
        out.append(None if won else (st in dead))
print(json.dumps(out))
