import sys
sys.path.insert(0, '.')
from mirror_trial import Board, solve, play
from boards import BOARDS
from collections import deque

def all_shortest(b, limit=20):
    r = solve(b)
    best = r['best']
    s0 = b.start_state()
    out = []
    # DFS limited to best with dist pruning
    dist = {s0: 0}
    q = deque([s0]); order = [s0]
    while q:
        s = q.popleft()
        for d in 'URDL':
            k, ns = b.step(s, d)
            if k in ('none', 'win'): continue
            if ns not in dist:
                dist[ns] = dist[s] + 1; q.append(ns)
    def rec(s, path):
        if len(out) >= limit: return
        for d in 'URDL':
            k, ns = b.step(s, d)
            if k == 'win' and len(path) + 1 == best:
                out.append(path + d)
            elif k not in ('none', 'win') and dist.get(ns) == len(path) + 1 and len(path) + 1 < best:
                rec(ns, path + d)
    rec(s0, '')
    return out

for i in map(int, sys.argv[1:]):
    b = Board(BOARDS[i])
    print(BOARDS[i]['name'], all_shortest(b))
