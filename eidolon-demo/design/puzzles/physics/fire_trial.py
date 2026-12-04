"""The Salamander (a check of the example board in the ideas file, not a proof of a level).

Wood burns, marble does not. A swipe into reeds sets them alight (she carries Ione's lamp); she does not move. After every
swipe the fire takes one step: every place that was burning is burnt out (planks fall into the sea, reeds leave ash she
can walk on), and every wood next to a place that was burning catches. She may stand in the fire; a plank that burns out
under her drops her into the sea (start again).

cells: '.' stone, '~' sea, '=' a plank (wood, walked), '%' reeds (wood, not walked), '@' start, '$' the gate's ring."""
from collections import deque
import sys

D4 = {(1, 0): 'R', (-1, 0): 'L', (0, 1): 'D', (0, -1): 'U'}


class Board:
    def __init__(s, rows):
        s.rows = rows; s.H = len(rows); s.W = len(rows[0])
        s.stone = set(); s.plank = set(); s.reed = set()
        for y, r in enumerate(rows):
            for x, c in enumerate(r):
                q = (x, y)
                if c in '.@$': s.stone.add(q)
                if c == '=': s.plank.add(q)
                if c == '%': s.reed.add(q)
                if c == '@': s.S = q
                if c == '$': s.E = q
        s.wood = s.plank | s.reed

    def nb(s, q):
        for d in D4:
            n = (q[0] + d[0], q[1] + d[1])
            if 0 <= n[0] < s.W and 0 <= n[1] < s.H: yield n


def step_fire(b, burn, out, lit):
    out2 = out | burn
    new = set(lit)
    for q in burn:
        for n in b.nb(q):
            if n in b.wood and n not in out2 and n not in burn: new.add(n)
    return frozenset(new - out2), frozenset(out2)


def move(b, st, d):
    p, burn, out = st
    q = (p[0] + d[0], p[1] + d[1])
    if not (0 <= q[0] < b.W and 0 <= q[1] < b.H): return 'blocked', None
    lit = ()
    if q in b.reed and q not in out:
        if q in burn: return 'blocked', None
        lit = (q,); q = p
    elif q in b.stone or (q in b.reed and q in out) or (q in b.plank and q not in out): pass
    else: return 'blocked', None
    if q == b.E: return 'win', None
    nb_, no = step_fire(b, burn, out, lit)
    if q in b.plank and q in no: return 'fell', None
    return ('light' if lit else 'move'), (q, nb_, no)


def analyse(b):
    s0 = (b.S, frozenset(), frozenset()); seen = {s0}; dq = deque([s0]); edges = {}; wins = set()
    while dq:
        s = dq.popleft(); edges[s] = []
        for d in D4:
            k, n = move(b, s, d)
            if k == 'win': wins.add(s); edges[s].append((d, 'win'))
            elif k in ('move', 'light'):
                edges[s].append((d, n))
                if n not in seen: seen.add(n); dq.append(n)
    if not wins: return dict(L=None, states=len(seen))
    dist = {w: 1 for w in wins}; rev = {}
    for s, l in edges.items():
        for d, n in l:
            if n != 'win': rev.setdefault(n, []).append(s)
    dq = deque(wins)
    while dq:
        s = dq.popleft()
        for p in rev.get(s, []):
            if p not in dist: dist[p] = dist[s] + 1; dq.append(p)
    if s0 not in dist: return dict(L=None, states=len(seen))
    memo = {}
    def cnt(s):
        if s in memo: return memo[s]
        if dist[s] == 1: v = sum(1 for d, n in edges[s] if n == 'win')
        else: v = sum(cnt(n) for d, n in edges[s] if n != 'win' and dist.get(n, 10 ** 9) == dist[s] - 1)
        memo[s] = min(v, 999); return memo[s]
    path = []; s = s0
    while True:
        if dist[s] == 1: path.append(next(d for d, n in edges[s] if n == 'win')); break
        for d, n in edges[s]:
            if n != 'win' and dist.get(n, 10 ** 9) == dist[s] - 1: path.append(d); s = n; break
    return dict(L=dist[s0], ways=cnt(s0), states=len(seen), dead=sum(1 for s in seen if s not in dist), path=path)


if __name__ == '__main__':
    rows = sys.argv[1].split('/')
    b = Board(rows); r = analyse(b)
    print(r if r['L'] is None else '%d swipes %s, shortest ways %d, %d states, %d dead' % (
        r['L'], ''.join(D4[d] for d in r['path']), r['ways'], r['states'], r['dead']))
