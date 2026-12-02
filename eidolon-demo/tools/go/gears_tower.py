"""The gears as one tower (2/12; the owner, of the gears' tower: "make me the whole tower in the preview's form").
The rules are the gears' (tools/go/gears_trial.py), on many floors at once:
 - Each floor is a basin at its own height holding a floor of wheels (a hub, up to four spokes, cranks at its corners),
   slabs and columns; she walks a place a swipe on one floor, and never from one floor onto another but by a stair.
 - A stair joins a place at a floor's edge (its foot) to a place on the floor above (its head): one swipe the stair's
   way takes her up it, one swipe back down.
 - Wheels on one floor whose hubs are three places apart mesh, as in the gears. A toothed column standing between two
   floors meshes a wheel below with a wheel above (`links`): they are one train, each turning the other way. The tower's
   core is such a link too: a wheel of the last floor turns the great dial on its summit.
 - The dial is a wheel whose arms are longer (a bar two places each way across its hub); it has no crank of its own, so
   it is set only from the floor below; laid along the way from the stair's head to the gate, it is the bridge to it.
 - She reaches the gate: the tower is done.
So the way she leaves a floor sets the next: the last turns below decide how a wheel above lies when she comes up.

A tower: floors [(name, (x, y) of its first row's first place in the tower's grid, height, rows)], stairs
[((x, y) foot, 'L'|'R'|'U'|'D' the way up, (x, y) head)], links [((x, y) hub, (x, y) hub)]. Rows as the gears' boards:
'.' water, 'o' slab, '#' column, 'S' her start, 'G' the gate; a wheel 'O' its hub, '+' its arms (a place out along
the four ways), 'c' a crank (at a corner of its hub); the dial 'D' its hub, its arms as many places out as its '+'. The tower's grid: x to the screen's lower right, y to its
lower left, the eye looking toward +x +y; floors higher toward the back (never one before a place she can stand).
usage: python3 -I tools/go/gears_tower.py      (proves the tower and prints its way, floor by floor)"""
from collections import deque
D4 = {(1, 0): 'R', (-1, 0): 'L', (0, 1): 'D', (0, -1): 'U'}
DV = {v: k for k, v in D4.items()}
ARMS = [(0, -1), (1, 0), (0, 1), (-1, 0)]


def cw(v, k):
    for _ in range(k % 4): v = (-v[1], v[0])
    return v


def sgn(a): return (a > 0) - (a < 0)


class Tower:
    def __init__(s, floors, stairs=(), links=()):
        s.floors = floors; s.land = set(); s.col = set(); s.S = s.G = None
        s.hubs = []; s.arms = []; s.R = []; s.wfloor = []; s.crank = {}; s.cell = {}; s.floor_of = {}; s.height = {}
        for f, (name, (ox, oy), h, rows) in enumerate(floors):
            H = len(rows); W = len(rows[0])
            g = lambda x, y: rows[y][x] if 0 <= y < H and 0 <= x < W else '.'
            mine = set()
            for y, r in enumerate(rows):
                if len(r) != W: raise ValueError('%s: rows of other lengths' % name)
                for x, c in enumerate(r):
                    q = (ox + x, oy + y); s.floor_of[q] = f; s.height[q] = h
                    if c in 'OD':      # a wheel's arms are one place; the dial's run on as far as its '+'
                        arms = {}
                        for a in ARMS:
                            n = 0
                            while g(x + a[0] * (n + 1), y + a[1] * (n + 1)) == '+' and (c == 'D' or n < 1): n += 1
                            if n: arms[a] = n
                        R = max([1] + list(arms.values()))
                        i = len(s.hubs); s.hubs.append(q); s.arms.append(arms); s.R.append(R); s.wfloor.append(f)
                        s.cell[q] = (i, (0, 0)); mine.add((x, y))
                        for a in ARMS:
                            for n in range(1, R + 1):
                                s.cell[(q[0] + a[0] * n, q[1] + a[1] * n)] = (i, (a[0] * n, a[1] * n)); mine.add((x + a[0] * n, y + a[1] * n))
                        for cx in (-1, 1):
                            for cy in (-1, 1):
                                if g(x + cx, y + cy) == 'c': s.crank[(q[0] + cx, q[1] + cy)] = (i, (cx, cy)); mine.add((x + cx, y + cy))
            for y, r in enumerate(rows):
                for x, c in enumerate(r):
                    q = (ox + x, oy + y)
                    if c in '+c' and (x, y) not in mine: raise ValueError('%s: a spoke or crank off its wheel at %s' % (name, (x, y)))
                    if c in 'oSG': s.land.add(q)
                    if c == '#': s.col.add(q)
                    if c == 'S': s.S = q
                    if c == 'G': s.G = q
        s.up = {}; s.down = {}
        for foot, d, head in stairs:
            v = DV[d]; s.up[(foot, v)] = head; s.down[(head, (-v[0], -v[1]))] = foot
        # the trains: on a floor, hubs three apart (wheels of one place) mesh; links mesh across floors
        n = len(s.hubs); adj = [[] for _ in range(n)]
        for i in range(n):
            for j in range(i + 1, n):
                dx, dy = s.hubs[j][0] - s.hubs[i][0], s.hubs[j][1] - s.hubs[i][1]
                if s.wfloor[i] == s.wfloor[j] and s.R[i] == s.R[j] == 1 and sorted((abs(dx), abs(dy))) == [0, 3]:
                    adj[i].append(j); adj[j].append(i)
        idx = {h: i for i, h in enumerate(s.hubs)}
        s.links = []
        for a, b in links:
            i, j = idx[tuple(a)], idx[tuple(b)]; adj[i].append(j); adj[j].append(i); s.links.append((i, j))
        s.train = [-1] * n; s.sense = [1] * n; s.trains = 0
        for i in range(n):
            if s.train[i] >= 0: continue
            s.train[i] = s.trains; dq = deque([i])
            while dq:
                a = dq.popleft()
                for j in adj[a]:
                    if s.train[j] < 0: s.train[j] = s.trains; s.sense[j] = -s.sense[a]; dq.append(j)
                    elif s.sense[j] == s.sense[a]: raise ValueError('a train that jams')
            s.trains += 1

    def rot(s, turns, i): return (turns[s.train[i]] * s.sense[i]) % 4

    def walk(s, q, turns):
        if q in s.land: return True
        if q not in s.cell: return False
        i, a = s.cell[q]
        if a == (0, 0): return True
        n = abs(a[0]) + abs(a[1]); u = (sgn(a[0]), sgn(a[1]))
        return s.arms[i].get(cw(u, -s.rot(turns, i)), 0) >= n


def move(b, st, d):
    """one swipe: (kind, new state, what happened); kind: blocked | move | stair | turn | win"""
    h, turns = st
    q = (h[0] + d[0], h[1] + d[1])
    if q in b.crank and b.floor_of.get(q) == b.floor_of.get(h):
        i, r = b.crank[q]
        k = r[0] * d[1] - r[1] * d[0]
        t = b.train[i]; nt = list(turns); nt[t] = (nt[t] + k * b.sense[i]) % 4; nt = tuple(nt)
        nh = h
        if h in b.cell and b.train[b.cell[h][0]] == t:
            j, a = b.cell[h]; hx, hy = b.hubs[j]; a2 = cw(a, k * b.sense[i] * b.sense[j]); nh = (hx + a2[0], hy + a2[1])
        return 'turn', (nh, nt), (i, k)
    if (h, d) in b.up or (h, d) in b.down:
        q = b.up.get((h, d)) or b.down.get((h, d))
        if not b.walk(q, turns): return 'blocked', None, None
        if q == b.G: return 'win', None, None
        return 'stair', (q, turns), None
    if b.floor_of.get(q) != b.floor_of.get(h) or not b.walk(q, turns) or q in b.col: return 'blocked', None, None
    if q == b.G: return 'win', None, None
    return 'move', (q, turns), None


def start(b): return (b.S, tuple([0] * b.trains))


def analyse(b, count=True, cap=2000000):
    s0 = start(b); seen = {s0}; dq = deque([s0]); edges = {}; wins = set()
    while dq:
        s = dq.popleft(); edges[s] = []
        for d in D4:
            k, n, ev = move(b, s, d)
            if k == 'win': wins.add(s); edges[s].append((d, 'win'))
            elif k != 'blocked':
                edges[s].append((d, n))
                if n not in seen:
                    seen.add(n); dq.append(n)
                    if len(seen) > cap: return None
    if not wins: return None
    dist = {w: 1 for w in wins}; rev = {}
    for s, l in edges.items():
        for d, n in l:
            if n != 'win': rev.setdefault(n, []).append(s)
    dq = deque(wins)
    while dq:
        s = dq.popleft()
        for p in rev.get(s, []):
            if p not in dist: dist[p] = dist[s] + 1; dq.append(p)
    if s0 not in dist: return None
    memo = {}

    def cnt(s):
        if s in memo: return memo[s]
        if dist[s] == 1: v = sum(1 for d, n in edges[s] if n == 'win')
        else: v = sum(cnt(n) for d, n in edges[s] if n != 'win' and dist.get(n, 10 ** 9) == dist[s] - 1)
        memo[s] = min(v, 99); return memo[s]
    path = []; s = s0; feats = dict(turns=0, rides=0, cranks=set(), back=0, stairs=0, downs=0); last = None
    while True:
        if dist[s] == 1: path.append(next(d for d, n in edges[s] if n == 'win')); break
        for d, n in edges[s]:
            if n != 'win' and dist.get(n, 10 ** 9) == dist[s] - 1:
                k, _, ev = move(b, s, d)
                if k == 'turn':
                    feats['turns'] += 1; feats['rides'] += n[0] != s[0]; feats['cranks'].add((s[0][0] + d[0], s[0][1] + d[1]))
                    if last and last[0] == 'turn' and last[1][0] == ev[0] and last[1][1] == -ev[1]: feats['back'] += 1
                elif k == 'stair':
                    feats['stairs'] += 1; feats['downs'] += (s[0], d) in b.down
                elif last and last[0] == 'move' and last[1] == (-d[0], -d[1]): feats['back'] += 1
                last = (k, ev if k == 'turn' else d)
                path.append(d); s = n; break
    feats['cranks'] = len(feats['cranks'])
    return dict(L=dist[s0], ways=cnt(s0) if count else None, states=len(seen), path=path, **feats)


def trace(b, path, out=print):
    st = start(b)
    for i, d in enumerate(path):
        k, n, ev = move(b, st, d)
        out('%d %s %s %s %s' % (i + 1, D4[d], k, n or '', ev or ''))
        if k == 'win' or k == 'blocked': break
        st = n


TOWER = dict(      # found stretch by stretch by annealing (floor 1; floors 2 and 3 with the column; floor 4 and the
    # summit with the core), each one way, every link needed (without the column or the core: no way at all), then
    # joined and proven whole: 62 swipes, one way; a player swiping at random comes through none of 400 tries in 600
    floors=[
        ('floor 1', (12, 12), 0.0, [
            '.....o',
            '.ooo.o',
            'o.c.co',
            'oo+O.o',
            '....cS',
        ]),
        ('floor 2', (3, 11), 1.6, [
            '..oc.c.o',
            '.oo.O.oo',
            '..c.+...',
            '.O+ooooo',
            '.....o..',
        ]),
        ('floor 3', (6, 4), 3.2, [
            '.......',
            'oo.o.+.',
            '.+.o.O.',
            '+O.oc..',
            '....oo.',
        ]),
        ('floor 4', (0, 2), 4.8, [
            'ooc+.',
            'o.+O+',
            'oo.+.',
            '.o.oo',
            '.oc.c',
            '.o.O+',
            '.o.+.',
        ]),
        ('summit', (-1, -6), 6.4, [
            '..G..',
            '.....',
            '.....',
            '++D++',
            '.....',
            '.....',
            '..o..',
        ]),
    ],
    stairs=[((12, 14), 'L', (10, 14)), ((10, 11), 'U', (10, 8)), ((6, 5), 'L', (4, 5)), ((1, 2), 'U', (1, 0))],
    links=[((7, 12), (7, 7)), ((3, 3), (1, -3))],      # the toothed column between floors 2 and 3; the core, floor 4 to the dial
)

if __name__ == '__main__':
    import sys
    if TOWER is None: print('no tower yet'); sys.exit(0)
    b = Tower(**TOWER); r = analyse(b)
    if r is None: print('no way'); sys.exit(1)
    print('the tower: %d swipes, ways %s, %d states; turns %d, rides %d, cranks %d, stairs %d (down %d), back %d' % (
        r['L'], r['ways'], r['states'], r['turns'], r['rides'], r['cranks'], r['stairs'], r['downs'], r['back']))
    st = start(b); line = []; f = b.floor_of[st[0]]
    for d in r['path']:
        k, n, ev = move(b, st, d)
        line.append(D4[d] + ('*' if k == 'turn' else '^' if k == 'stair' else ''))
        if k == 'win': break
        if b.floor_of[n[0]] != f: print('  %s: %s' % (b.floors[f][0], ' '.join(line))); line = []; f = b.floor_of[n[0]]
        st = n
    print('  %s: %s' % (b.floors[f][0], ' '.join(line)))
