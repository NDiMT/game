"""quick BFS checks of the small examples for the Gnomon's hand, the Lodestone and Chladni's sand (ideas 6-8)."""
from collections import deque
D4 = {(1, 0): 'R', (-1, 0): 'L', (0, 1): 'D', (0, -1): 'U'}

def bfs(s0, moves, win):
    seen = {s0: None}; dq = deque([s0]); ends = []
    while dq:
        s = dq.popleft()
        for d in D4:
            k, n = moves(s, d)
            if k == 'win': ends.append((s, d)); continue
            if k == 'move' and n not in seen: seen[n] = (s, d); dq.append(n)
    if not ends: return None
    # shortest win and how many shortest ways
    dist = {s0: 0}; cnt = {s0: 1}; dq = deque([s0]); order = []
    while dq:
        s = dq.popleft(); order.append(s)
        for d in D4:
            k, n = moves(s, d)
            if k == 'move':
                if n not in dist: dist[n] = dist[s] + 1; cnt[n] = cnt[s]; dq.append(n)
                elif dist[n] == dist[s] + 1: cnt[n] += cnt[s]
    best = min(dist[s] + 1 for s, d in ends)
    ways = sum(cnt[s] for s, d in ends if dist[s] + 1 == best)
    s, d = min(ends, key=lambda e: dist[e[0]]); path = [D4[d]]
    while seen[s]: s, d = seen[s]; path.append(D4[d])
    return best, ways, ''.join(reversed(path)), len(seen)

# 6 the Gnomon's hand: sun at the bottom, shadow on the two places above her
rows = ['~~b~', '~..~', '@.B$']
H, W = len(rows), len(rows[0]); at = lambda q: rows[q[1]][q[0]] if 0 <= q[0] < W and 0 <= q[1] < H else '~'
vb = (2, 0); B = (2, 2)
def g_moves(p, d):
    q = (p[0] + d[0], p[1] + d[1]); c = at(q)
    if c == '$': return 'win', None
    if c in '.@': return 'move', q
    if q == B:
        shaded = vb in ((p[0], p[1] - 1), (p[0], p[1] - 2))
        return ('move', q) if shaded else ('blocked', None)
    return 'blocked', None
print('gnomon', bfs((0, 2), g_moves, None))

# 8 the Lodestone: pulled after each move while in its clear row or column
rows = ['....L', '@~~~.', '....$']
H, W = len(rows), len(rows[0]); at = lambda q: rows[q[1]][q[0]] if 0 <= q[0] < W and 0 <= q[1] < H else '~'
L = (4, 0)
def l_moves(p, d):
    q = (p[0] + d[0], p[1] + d[1]); c = at(q)
    if c == '$': return 'win', None
    if c not in '.@': return 'blocked', None
    if q[1] == L[1] or q[0] == L[0]:
        st = (1 if L[0] > q[0] else -1 if L[0] < q[0] else 0, 1 if L[1] > q[1] else -1 if L[1] < q[1] else 0)
        cur = q; ok = True
        while True:
            n = (cur[0] + st[0], cur[1] + st[1])
            if n == L: break
            if at(n) not in '.@$': ok = False; break
            cur = n
        if ok: q = (L[0] - st[0], L[1] - st[1])
    return 'move', q
print('lodestone', bfs((0, 1), l_moves, None))

# 7 Chladni's sand: low figure the middle row, high the middle column, high gong at (3,0); the grain under her stays
rows = ['~~~h~', '@...~', '~...~', '~~$~~']
low = {(1, 1), (2, 1), (3, 1)}; high = {(2, 0), (2, 1), (2, 2)}
def c_moves(s, d):
    p, note, pin = s; q = (p[0] + d[0], p[1] + d[1])
    if q == (3, 0):
        if note == 'high': return 'blocked', None
        return 'move', (p, 'high', p)
    if q == (2, 3): return 'win', None
    fig = low if note == 'low' else high
    if q == (0, 1) or q in fig or q == pin: return 'move', (q, note, pin if q == pin else None)
    return 'blocked', None
print('chladni', bfs(((0, 1), 'low', None), c_moves, None))
