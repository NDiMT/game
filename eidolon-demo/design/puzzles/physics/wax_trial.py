"""Lost wax (a check of the example board in the ideas file).

Wax floors are soft in the sun: when she steps off one it melts, runs downhill (down the board, toward the eye) over
whatever lies below it, and sets in the first water it reaches as a wax floor again. If it reaches the board's edge it is
lost in the sea.

cells: '.' stone, '~' sea, 'w' wax, '@' start, '$' the gate's ring.  usage: python3 -I wax_trial.py 'row/row/row'"""
from collections import deque
import sys

D4 = {(1, 0): 'R', (-1, 0): 'L', (0, 1): 'D', (0, -1): 'U'}


def solve(rows):
    H = len(rows); W = len(rows[0]); stone = set(); wax0 = set()
    for y, r in enumerate(rows):
        for x, c in enumerate(r):
            if c in '.@$': stone.add((x, y))
            if c == 'w': wax0.add((x, y))
            if c == '@': S = (x, y)
            if c == '$': E = (x, y)

    def move(st, d):
        p, wax = st
        q = (p[0] + d[0], p[1] + d[1])
        if not (0 <= q[0] < W and 0 <= q[1] < H): return 'blocked', None
        if q not in stone and q not in wax: return 'blocked', None
        if q == E: return 'win', None
        if p in wax:
            wax = set(wax); wax.discard(p)
            y = p[1] + 1
            while y < H:
                c = (p[0], y)
                if c not in stone and c not in wax and c != q: wax.add(c); break
                y += 1
            wax = frozenset(wax)
        return 'move', (q, wax)

    s0 = (S, frozenset(wax0)); seen = {s0}; dq = deque([s0]); edges = {}; wins = set()
    while dq:
        s = dq.popleft(); edges[s] = []
        for d in D4:
            k, n = move(s, d)
            if k == 'win': wins.add(s); edges[s].append((d, 'win'))
            elif k == 'move':
                edges[s].append((d, n))
                if n not in seen: seen.add(n); dq.append(n)
    if not wins: return None, len(seen)
    dist = {w: 1 for w in wins}; rev = {}
    for s, l in edges.items():
        for d, n in l:
            if n != 'win': rev.setdefault(n, []).append(s)
    dq = deque(wins)
    while dq:
        s = dq.popleft()
        for p in rev.get(s, []):
            if p not in dist: dist[p] = dist[s] + 1; dq.append(p)
    if s0 not in dist: return None, len(seen)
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
    return dict(L=dist[s0], ways=cnt(s0), states=len(seen), dead=sum(1 for s in seen if s not in dist),
                path=''.join(D4[d] for d in path)), len(seen)


if __name__ == '__main__':
    r, n = solve(sys.argv[1].split('/'))
    print(r if r else 'no way (%d states)' % n)
