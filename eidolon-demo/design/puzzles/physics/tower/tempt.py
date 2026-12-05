"""the strikes the way passes up (scratch): at every state of the way, each strike she could make instead, what it
swings on her own floor and on others, and how many swipes the tower then still needs (vs the way's own rest).
usage: python3 -I tempt.py [cand.json]"""
import sys, json
from collections import deque
sys.path.insert(0, __file__.rsplit('/', 1)[0])
import tower_trial as TT
T = json.load(open(sys.argv[1])) if len(sys.argv) > 1 else TT.TOWER
b = TT.Board(T); r = TT.analyse(b, count=False)
# distance to the win from every state
s0 = (b.S, b.down0); seen = {s0}; dq = deque([s0]); edges = {}; wins = set()
while dq:
    s = dq.popleft(); edges[s] = []
    for d in TT.D4:
        k, n, ev = TT.move(b, s, d)
        if k == 'win': wins.add(s)
        elif n is not None:
            edges[s].append(n)
            if n not in seen: seen.add(n); dq.append(n)
rev = {}
for s, l in edges.items():
    for n in l: rev.setdefault(n, []).append(s)
dist = {w: 1 for w in wins}; dq = deque(wins)
while dq:
    s = dq.popleft()
    for p in rev.get(s, []):
        if p not in dist: dist[p] = dist[s] + 1; dq.append(p)
st = s0
for i, d in enumerate(r['path']):
    rest = dist[st]
    for d2 in TT.D4:
        k, n, ev = TT.move(b, st, d2)
        if k != 'strike' or d2 == d: continue
        t = b.tier(st[0]); own = []; other = []
        for g in range(len(b.groups)):
            if ev >> g & 1:
                tg = b.tier(b.groups[g][0]); ch = b.letters[g] + ('v' if not (st[1] >> g & 1) else '^')
                (own if tg == t else other).append(ch)
        alt = dist.get(n)
        print('%2d at %s tier %s: strike %s instead -> swings here %s, elsewhere %s; then %s more (the way: %d)' % (
            i + 1, st[0], t, TT.D4[d2], ''.join(own) or '-', ''.join(other) or '-', alt - 1 if alt else 'never', rest - 1))
    k, n, ev = TT.move(b, st, d)
    if n is not None: st = n
