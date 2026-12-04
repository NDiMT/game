"""The House at Four Ages: one room, stacked as a tower, each floor the same room at a later age.

A bronze gate hangs on a post between two places of the room and closes one of them: swing it (a swipe into the leaf
that is shut) and that place opens and the other shuts; she does not move, and she cannot swing it shut on herself.
The rule of the tower: what she does to a gate in an age, the gate is so in every age above it (the past writes the
future; a later swing writes only its own age and those above).
Stairs join each floor to the next (a swipe along the stair from its foot goes up, back from its head goes down).

floors: lists of rows, the oldest (bottom) first. cells: '.' floor, '~' sea (the ruin's broken floor), '#' wall or
statue, 'S' start (floor 0), 'G' the way out (top floor), 'a'..'i' a bronze ring in the floor: stepping onto it swings
gate 1..9 (in this age and every age above), digits '1'..'9' the leaves of gate n: the first leaf in
reading order of the oldest floor that has both is the one shut at the start, unless listed in OPEN.
stairs: (floor, foot (x, y), direction, head (x, y)) from floor to floor + 1.

usage: python3 -I ages_trial.py [-v]
"""
from collections import deque
import sys
D4 = {(1, 0): 'R', (-1, 0): 'L', (0, 1): 'D', (0, -1): 'U'}


class Tower:
    def __init__(s, floors, stairs, open_first=(), leaf_swing=True):
        s.leaf_swing = leaf_swing; s.rings = [dict() for _ in floors]
        s.floors = floors; s.N = len(floors); s.H = len(floors[0]); s.W = len(floors[0][0])
        s.walk = [set() for _ in floors]; s.leaves = {}
        for k, rows in enumerate(floors):
            for y, r in enumerate(rows):
                assert len(r) == s.W
                for x, c in enumerate(r):
                    q = (x, y)
                    if c in '.SG' or c in 'abcdefghi': s.walk[k].add(q)
                    if c in 'abcdefghi': s.rings[k][q] = str('abcdefghi'.index(c) + 1)
                    if c == 'S': s.S = (k, q)
                    if c == 'G': s.G = (k, q)
                    if c.isdigit():
                        s.leaves.setdefault(c, [])
                        if q not in s.leaves[c]: s.leaves[c].append(q)
        s.gates = sorted(s.leaves)
        for g in s.gates: assert len(s.leaves[g]) == 2, g
        s.leaf_of = {q: (g, i) for g in s.gates for i, q in enumerate(s.leaves[g])}
        s.up = {}; s.down = {}
        for (k, foot, d, head) in stairs:
            s.up[(k, foot, d)] = (k + 1, head); s.down[(k + 1, head, (-d[0], -d[1]))] = (k, foot)
        # state of gate g on floor k: which leaf is SHUT (0 or 1)
        s.g0 = tuple(tuple((1 if g in open_first else 0) for k in range(s.N)) for g in s.gates)

    def has_leaf(s, k, q): return s.floors[k][q[1]][q[0]].isdigit()

    def start(s): return (s.S, s.g0)


def free(t, k, q, gs):
    if q in t.walk[k]: return True
    if q in t.leaf_of and t.has_leaf(k, q):
        g, i = t.leaf_of[q]; return gs[t.gates.index(g)][k] != i
    return False


def move(t, st, d):
    (k, p), gs = st
    if (k, p, d) in t.up: return 'stair', (t.up[(k, p, d)], gs), 'up'
    if (k, p, d) in t.down: return 'stair', (t.down[(k, p, d)], gs), 'down'
    q = (p[0] + d[0], p[1] + d[1])
    if (k, q) == t.G: return 'win', None, None
    if free(t, k, q, gs):
        if q in t.rings[k]:
            g = t.rings[k][q]; j = t.gates.index(g); row = list(gs[j])
            new = 1 - gs[j][k]
            for kk in range(k, t.N): row[kk] = new           # the ring swings its gate, here and above
            return 'swing', ((k, q), gs[:j] + (tuple(row),) + gs[j + 1:]), g
        return 'move', ((k, q), gs), None
    if t.leaf_swing and q in t.leaf_of and t.has_leaf(k, q):
        g, i = t.leaf_of[q]; j = t.gates.index(g); other = t.leaves[g][1 - i]
        if other == p: return 'blocked', None, 'on the other leaf'
        row = list(gs[j])
        for kk in range(k, t.N): row[kk] = 1 - i            # leaf i opens, the other shuts, here and above
        ng = gs[:j] + (tuple(row),) + gs[j + 1:]
        return 'swing', ((k, p), ng), g
    return 'blocked', None, None


def analyse(t):
    s0 = t.start(); seen = {s0}; dq = deque([s0]); edges = {}; wins = set()
    while dq:
        s = dq.popleft(); edges[s] = []
        for d in D4:
            kind, n, ev = move(t, s, d)
            if kind == 'win': wins.add(s); edges[s].append((d, 'win'))
            elif kind in ('move', 'swing', 'stair'):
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
        for pr in rev.get(s, []):
            if pr not in dist: dist[pr] = dist[s] + 1; dq.append(pr)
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
    dead = [s for s in seen if s not in dist]
    return dict(L=dist[s0], ways=cnt(s0), states=len(seen), dead=len(dead), path=path)


def show(t, st):
    (k, p), gs = st; out = []
    for kk in range(t.N - 1, -1, -1):
        out.append('age %d%s' % (kk + 1, '   <- she is here' if kk == k else ''))
        for y in range(t.H):
            row = ''
            for x in range(t.W):
                q = (x, y); c = t.floors[kk][y][x]
                if kk == k and q == p: ch = '@'
                elif c.isdigit():
                    g, i = t.leaf_of[q]; ch = c if gs[t.gates.index(g)][kk] == i else '_'
                else: ch = c.replace('S', '.')
                row += ch + ' '
            out.append('  ' + row.rstrip())
    return '\n'.join(out)


def trace(t, path):
    st = t.start(); print(show(t, st)); print()
    for i, d in enumerate(path):
        k, n, ev = move(t, st, d)
        print('%d %s %s%s' % (i + 1, D4[d], k, (' ' + str(ev)) if ev else ''))
        if k == 'win': break
        st = n
        if k != 'move': print(show(t, st)); print()


def random_player(t, tries=400, swipes=150, seed=1):
    import random
    rnd = random.Random(seed); wins = 0
    for _ in range(tries):
        st = t.start()
        for i in range(swipes):
            d = rnd.choice(list(D4)); k, n, ev = move(t, st, d)
            if k == 'win': wins += 1; break
            if n: st = n
    return wins


def report(name, floors, stairs, open_first=(), v=False, leaf_swing=True):
    t = Tower(floors, stairs, open_first, leaf_swing); r = analyse(t)
    if r['L'] is None: print('%s: NO WAY (%d states)' % (name, r['states'])); return r
    st = t.start(); evs = []
    for d in r['path']:
        k, n, ev = move(t, st, d)
        if k in ('swing', 'stair'): evs.append(('g' + ev) if k == 'swing' else ev)
        if n: st = n
    print('%s: %d swipes (%s), ways %s, %d states reachable, %d dead, events %s, random player %d/400' % (
        name, r['L'], ''.join(D4[d] for d in r['path']), r['ways'], r['states'], r['dead'], ' '.join(evs),
        random_player(t)))
    if v: trace(t, r['path'])
    return r


ZIG = [(0, (0, 0), (0, -1), (0, 2)), (1, (3, 0), (0, -1), (3, 2))]   # age 1 back-left -> age 2 front-left; age 2 back-right -> age 3 front-right
ONE = [(0, (0, 0), (0, -1), (0, 2))]      # two ages: age 1 back-left -> age 2 front-left
TOWERS = [
    # lesson: the upper age's ring has fallen with its floor; the gate up there is swung from below
    ('the fallen ring', [['..a#', '1..#', '##1S'],          # age 1, whole: ring a beside the way, leaf (2,2) open
                         ['G~~~', '1~~~', '..1~']],         # age 2, veiled: leaf (0,1) shut before the gate, no ring
     ONE, ()),
    # lesson: the ring below swings the gate in both ages, the ring above only in its own
    ('two rings', [['.1.#', '1#a#', '...S'],                # age 1: leaf (0,1) shut before the stair
                   ['a1.G', '1###', '.~~~']],               # age 2, the statues: the way out is by leaf (1,0)
     ONE, ('1',)),
    # three ages of one room, gates 1 (west hall) and 2 (east hall), rings a (gate 1, only in the whole age) and
    # b (gate 2, only in the second age). Age 3 has no rings at all: everything there is set from below.
    ('go back down', [['.a##', '1...', '#1#S'],      # age 1, the whole house: F at (0,0), ring a beside it
                      ['b~..', '1~.~', '.1.~'],      # age 2, the veil: the floor broken, gate 1's ring gone
                      ['G2..', '~~~.', '~~2.']],     # age 3, the ruin: gate 2 shut, no ring
     ZIG, ('1',)),
]

if __name__ == '__main__':
    for name, floors, stairs, op in TOWERS: report(name, floors, stairs, op, v='-v' in sys.argv, leaf_swing=False)
