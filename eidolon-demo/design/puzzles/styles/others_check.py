"""quick checks of the example boards of the other ideas in ideas_styles.md (not full trials): each a small BFS or a
brute force over the rules as the file states them. usage: python3 others_check.py"""
from collections import deque
from itertools import product
D4 = {(1, 0): 'R', (-1, 0): 'L', (0, 1): 'D', (0, -1): 'U'}


def bfs(s0, moves, is_win):
    """generic: moves(s) -> [(d, kind, n)] kind in move|win; returns L, ways (shortest), states, dead, one path"""
    seen = {s0}; dq = deque([s0]); edges = {}; wins = set()
    while dq:
        s = dq.popleft(); edges[s] = []
        for d, k, n in moves(s):
            if k == 'win': wins.add(s); edges[s].append((d, 'win'))
            else:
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
        v = sum(1 for d, n in edges[s] if n == 'win') if dist[s] == 1 else \
            sum(cnt(n) for d, n in edges[s] if n != 'win' and dist.get(n, 1e9) == dist[s] - 1)
        memo[s] = v; return v
    path = []; s = s0
    while True:
        if dist[s] == 1: path.append(next(d for d, n in edges[s] if n == 'win')); break
        for d, n in edges[s]:
            if n != 'win' and dist.get(n, 1e9) == dist[s] - 1: path.append(d); s = n; break
    dead = sum(1 for s in seen if s not in dist)
    return dict(L=dist[s0], ways=cnt(s0), states=len(seen), dead=dead, path=''.join(D4[d] for d in path)), len(seen)


def grid(rows):
    g = {}
    for y, r in enumerate(rows):
        for x, c in enumerate(r): g[(x, y)] = c
    return g


def find(g, ch): return next(q for q, c in g.items() if c == ch)


# ---------------------------------------------------------------- the Canon (two sizes)
def canon(rows):
    """small: one place a swipe onto o C D S G; not onto ~ w #. colossus: two places, over anything but '#', landing
    on o C S only (not a door D, not the ring G, which is a door). Landing on C changes her size."""
    g = grid(rows); S = find(g, 'S'); G = find(g, 'G')
    def moves(s):
        p, big = s; out = []
        for d in D4:
            if not big:
                q = (p[0] + d[0], p[1] + d[1]); c = g.get(q)
                if c is None or c in '~w#': continue
            else:
                m = (p[0] + d[0], p[1] + d[1]); q = (p[0] + 2 * d[0], p[1] + 2 * d[1]); c = g.get(q)
                if g.get(m) in (None, '#') or c is None or c not in 'oCS': continue
            if c == 'G': out.append((d, 'win', None)); continue
            out.append((d, 'move', (q, (not big) if c == 'C' else big)))
        return out
    return bfs((S, False), moves, None)


# ---------------------------------------------------------------- the Two Bells (period-2 world, a parity breaker)
def bells(rows):
    """'a' slabs stand above the water on odd swipes (after the 1st, 3rd...), 'b' on even swipes; she may only end a
    swipe on a slab that is up then. 'z' is the bench: a swipe into the sea from it is a rest (one swipe, she stays).
    The bell tolls after every swipe, a rest included."""
    g = grid(rows); S = find(g, 'S'); G = find(g, 'G')
    def up(c, t):          # t = number of swipes made so far, after the swipe
        if c in 'oSGz': return True
        if c == 'a': return t % 2 == 1
        if c == 'b': return t % 2 == 0
        return False
    def moves(s):
        p, t = s; out = []; nt = (t + 1) % 2
        for d in D4:
            q = (p[0] + d[0], p[1] + d[1]); c = g.get(q)
            if c is not None and up(c, nt):
                if c == 'G': out.append((d, 'win', None))
                else: out.append((d, 'move', (q, nt)))
            elif g.get(p) == 'z' and (c is None or c == '~'):
                out.append((d, 'move', (p, nt)))        # rest on the bench
        # standing on a slab that sinks takes her: not allowed (she won't stay there): filtered by up() of where she ends
        return out
    return bfs((S, 0), moves, None)


# ---------------------------------------------------------------- the Mosaic (each landing turns the tessera over)
def mosaic(rows, target):
    """every slab is a tessera, light '.' or dark '*'; landing on one turns it over (her start is not turned). the ring
    'G' takes her when the floor shows the target picture."""
    g = grid(rows); S = find(g, 'S'); G = find(g, 'G')
    cells = sorted(q for q, c in g.items() if c in '.*S'); idx = {q: i for i, q in enumerate(cells)}
    m0 = 0; tgt = 0
    for q in cells:
        if g[q] == '*': m0 |= 1 << idx[q]
        if target[q[1]][q[0]] == '*': tgt |= 1 << idx[q]
    def moves(s):
        p, m = s; out = []
        for d in D4:
            q = (p[0] + d[0], p[1] + d[1])
            if q == G:
                if m == tgt: out.append((d, 'win', None))
                continue
            if q in idx: out.append((d, 'move', (q, m ^ (1 << idx[q]))))
        return out
    return bfs((S, m0), moves, None)


# ---------------------------------------------------------------- the Veil Line (her walk parts the pools)
def veil_line(nx, ny, pools, S, G):
    """nodes (0..nx, 0..ny) joined by ways along the grid lines; pools between them, pools[j][i] in 'v' (veiled),
    'u' (bare), '.' (empty). She walks from node S to node G, never twice on one node. At G the lit way must part the
    pools so that no part holds a veiled and a bare statue. Returns every such walk."""
    W, H = nx, ny
    def ok(path):
        lit = set()
        for a, b in zip(path, path[1:]): lit.add(frozenset((a, b)))
        comp = {}
        cells = [(i, j) for j in range(H) for i in range(W)]
        for c in cells:
            if c in comp: continue
            stack = [c]; comp[c] = c
            while stack:
                i, j = stack.pop()
                # right neighbour: shares the edge (i+1, j)-(i+1, j+1)
                for (ni, nj), e in (((i + 1, j), ((i + 1, j), (i + 1, j + 1))), ((i - 1, j), ((i, j), (i, j + 1))),
                                    ((i, j + 1), ((i, j + 1), (i + 1, j + 1))), ((i, j - 1), ((i, j), (i + 1, j)))):
                    if 0 <= ni < W and 0 <= nj < H and (ni, nj) not in comp and frozenset(e) not in lit:
                        comp[(ni, nj)] = c; stack.append((ni, nj))
        kinds = {}
        for c in cells:
            k = pools[c[1]][c[0]]
            if k != '.': kinds.setdefault(comp[c], set()).add(k)
        return all(len(v) == 1 for v in kinds.values())
    sols = []
    def rec(p, path, seen):
        if p == G:
            if ok(path): sols.append(path[:])
            return
        for d in D4:
            q = (p[0] + d[0], p[1] + d[1])
            if 0 <= q[0] <= W and 0 <= q[1] <= H and q not in seen:
                seen.add(q); path.append(q); rec(q, path, seen); path.pop(); seen.discard(q)
    rec(S, [S], {S})
    return sols


def walks_between(nx, ny, S, G):
    n = [0]
    def rec(p, seen):
        if p == G: n[0] += 1; return
        for d in D4:
            q = (p[0] + d[0], p[1] + d[1])
            if 0 <= q[0] <= nx and 0 <= q[1] <= ny and q not in seen:
                seen.add(q); rec(q, seen); seen.discard(q)
    rec(S, {S}); return n[0]


# ---------------------------------------------------------------- the Oracle's count (hollow slabs, no guessing)
def oracle(rows):
    """'.' a sound slab, '*' a hollow one (unseen by the player), 'S' start, 'G' ring (sound). Standing on a sound slab
    she reads its numeral: how many of the four slabs beside it are hollow. The total of hollow slabs is carved on the
    gate. She steps only where the numerals she has read prove it sound (no guessing). Prints the order she can prove
    the slabs, and whether the ring is reached."""
    g = grid(rows); S = find(g, 'S'); G = find(g, 'G')
    cells = sorted(q for q, c in g.items() if c in '.*SG'); hollow = {q for q in cells if g[q] == '*'}
    total = len(hollow)
    def nb(q): return [(q[0] + dx, q[1] + dy) for dx, dy in D4 if (q[0] + dx, q[1] + dy) in g and g[(q[0] + dx, q[1] + dy)] in '.*SG']
    num = {q: sum(1 for n in nb(q) if n in hollow) for q in cells}
    visited = {S}; known_safe = {S}; order = []
    while True:
        unknown = [q for q in cells if q not in known_safe]
        cons = [(set(n for n in nb(v) if n in unknown), num[v] - sum(1 for n in nb(v) if n in known_safe and n in hollow)) for v in visited]
        # all assignments over unknown cells that match every read numeral and the total
        idx = {q: i for i, q in enumerate(unknown)}; safe_all = None
        cnt = 0
        for bits in product((0, 1), repeat=len(unknown)):
            if sum(bits) != total: continue
            if all(sum(bits[idx[n]] for n in s) == k for s, k in cons):
                cnt += 1
                sf = {q for q in unknown if not bits[idx[q]]}
                safe_all = sf if safe_all is None else safe_all & sf
        proved = safe_all or set()
        frontier = [q for q in proved if any(n in visited for n in nb(q))]
        if not frontier: break
        # she walks to every provable slab beside where she has been, reading each
        for q in sorted(frontier):
            known_safe.add(q); visited.add(q); order.append(q)
        if G in visited: break
    return G in visited, order, num


# ---------------------------------------------------------------- Bronze remembers (walking back turns time back)
def bronze(rows, levers):
    """'o' marble slab: it sinks when she leaves it. Stepping back onto the slab she has just left is turning time back
    one step: the slab rises, she stands on it, everything of marble is as it was. Bronze keeps what it is now: a lever
    'L' (a slab) thrown when she steps on it stays thrown; bronze bridge cells 'B' are up while the lever is thrown.
    levers: unused (one lever). 'S' start, 'G' ring."""
    g = grid(rows); S = find(g, 'S'); G = find(g, 'G')
    def moves(s):
        hist, thrown = s; p = hist[-1]; out = []
        for d in D4:
            q = (p[0] + d[0], p[1] + d[1]); c = g.get(q)
            if c is None or c == '~': continue
            if c == 'B' and not thrown: continue
            if len(hist) >= 2 and q == hist[-2]:
                out.append((d, 'move', (hist[:-1], thrown))); continue       # back in time; bronze stays
            if q in hist: continue                                               # sunk
            if c == 'G': out.append((d, 'win', None)); continue
            out.append((d, 'move', (hist + (q,), thrown or c == 'L')))
        return out
    return bfs(((S,), False), moves, None)


def draw_line(nx, ny, pools, path):
    W, H = 2 * nx + 1, 2 * ny + 1
    g = [[' '] * W for _ in range(H)]
    for j in range(ny + 1):
        for i in range(nx + 1): g[2 * j][2 * i] = '+'
    for j in range(ny):
        for i in range(nx): g[2 * j + 1][2 * i + 1] = pools[j][i].replace('.', ' ')
    for a, b in zip(path, path[1:]):
        mx, my = a[0] + b[0], a[1] + b[1]
        g[my][mx] = '-' if a[1] == b[1] else '|'
    for (x, y), c in ((path[0], 'S'), (path[-1], 'G')): g[2 * y][2 * x] = c
    return '\n'.join('      ' + ''.join(r) for r in g)


if __name__ == '__main__':
    print('== the Canon')
    for rows in (['SCoo~ooCDG'], ['SoCo~ooCDG', '~o~o~~~~~~', '~ooC~~~~~~'], ['SoCo~ooCDG']):
        r, n = canon(rows); print(rows, r or 'unsolvable', n, 'states')
    print('== the Two Bells')
    for rows in (['SoaG'], ['SoaG', '~z~~'], ['SoaoobG'], ['SoaoobG', '~z~~~~~']):
        r, n = bells(rows); print(rows, r or 'unsolvable', n, 'states')
    print('== the Mosaic')
    for rows, tgt in ((['S..', '...', '..G'], ['S..', '.**', '*.G']), (['S..', '...', '..G'], ['S**', '...', '..G'])):
        r, n = mosaic(rows, tgt); print(rows, '->', tgt, r or 'unsolvable', n, 'states')
    print('== the Veil Line')
    pools = ['u..', '.u.', 'vuv']; S, G = (1, 3), (2, 0)
    sols = veil_line(3, 3, pools, S, G)
    print(pools, 'S', S, 'G', G, 'self-avoiding walks S->G', walks_between(3, 3, S, G), 'walks that part the veiled from the bare', len(sols), 'swipes', len(sols[0]) - 1)
    print(draw_line(3, 3, pools, sols[0]))
    print('== the Oracle')
    for rows in (['.*...', 'S..*G', '.....'],):
        ok, order, num = oracle(rows); print(rows, 'reached with no guess:', ok, 'order of slabs proved sound', order)
        print('   numerals', [''.join(str(num.get((x, y), '#')) if rows[y][x] != '*' else '*' for x in range(len(rows[0]))) for y in range(len(rows))])
    print('== Bronze remembers')
    for rows in (['~~L~~', '~~o~~', 'SooBG'],):
        r, n = bronze(rows, None); print(rows, r, n, 'states')
    print('== the Caryatid (beams)')
    from beams_trial import Board as BB, analyse as ba, D4 as BD
    bd = BB(['~~~P~~', '~~~~~~', 'S~~P~G'], [((0, 2), (3, 2)), ((3, 0), (3, 2))]); r = ba(bd)
    print(bd.rows, 'beams S-H (3), H-I (2):', r['L'], ''.join(BD[d] for d in r['path']), 'ways', r['ways'], 'states', r['states'], 'dead', r['dead'])
