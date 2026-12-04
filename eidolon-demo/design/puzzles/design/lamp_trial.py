"""Leander's Lamp: light holds the sea, and she casts a shadow.

Rules (one swipe, then the world settles):
  - Lamps (a veiled statue holding a lamp, '>' '<' '^' 'v') throw a beam straight on, over slabs and sea, turned by the
    bronze mirrors ('/' '\\'), stopped by a column '#', a lamp, a standing Mourner 'M' and by HER (marble is opaque).
  - Where a beam falls on the sea, the sea lies still as glass and holds her. Elsewhere the sea takes her.
  - A swipe toward a slab, a stone or a still (lit) sea cell moves her there. The cell must be still BEFORE she steps:
    so the sea just beyond her on her own beam, in her shadow, is rough. She can walk on light only toward its lamp.
  - A swipe into a mirror beside her turns it ('/' <-> '\\'); she stays. If that leaves her on dark sea, she sinks (fail).
  - A Mourner ('M', a veiled statue standing on the sea) is held up only while light falls on it. Cut its light (her
    body upstream on the beam, or a mirror turned) and it sinks for good, becoming a stone flush with the sea: a slab
    that light passes over.
  - Win: step onto the ring 'G'.

State: (her cell, mirror bits, sunk-Mourner bits). Proven by breadth-first search over every reachable state.

usage: python3 -I lamp_trial.py            (proves the boards and prints the ways)
       python3 -I lamp_trial.py search N   (random search for boards, prints the best)
"""
import sys, random
from collections import deque

DIRS = {'R': (1, 0), 'L': (-1, 0), 'U': (0, -1), 'D': (0, 1)}
LAMP = {'>': (1, 0), '<': (-1, 0), '^': (0, -1), 'v': (0, 1)}


def refl(m, d):
    dx, dy = d
    return (-dy, -dx) if m == '/' else (dy, dx)


class Board:
    def __init__(s, rows, fixed=()):
        s.rows = rows; s.H = len(rows); s.W = max(len(r) for r in rows); s.fixed = set(fixed)
        s.land = set(); s.sea = set(); s.col = set(); s.lamps = []; s.mir = []; s.M = []
        s.S = s.G = None
        for y, r in enumerate(rows):
            for x, c in enumerate(r.ljust(s.W, '~')):
                q = (x, y)
                if c in '.SG': s.land.add(q)
                if c == '~': s.sea.add(q)
                if c == '#': s.col.add(q)
                if c in LAMP: s.lamps.append((q, LAMP[c]))
                if c in '/\\': s.mir.append((q, c))
                if c == 'M': s.M.append(q); s.sea.add(q)
                if c == 'S': s.S = q
                if c == 'G': s.G = q
        s.mpos = {q: i for i, (q, _) in enumerate(s.mir)}
        s.lampcells = {q for q, _ in s.lamps}
        s.m0 = sum(1 << i for i, (q, c) in enumerate(s.mir) if c == '\\')

    def inside(s, q): return 0 <= q[0] < s.W and 0 <= q[1] < s.H

    def light(s, me, mb, sunk):
        """the set of lit cells"""
        standing = {q for i, q in enumerate(s.M) if not sunk >> i & 1}
        lit = set()
        for q0, d in s.lamps:
            q = q0; seen = set()
            while True:
                q = (q[0] + d[0], q[1] + d[1])
                if not s.inside(q) or q in s.col or q in s.lampcells: break
                lit.add(q)
                if q in standing or q == me: break
                if q in s.mpos:
                    d = refl('\\' if mb >> s.mpos[q] & 1 else '/', d)
                    if (q, d) in seen: break
                    seen.add((q, d))
        return lit

    def settle(s, me, mb, sunk):
        """sink every Mourner left in the dark (repeat: a sunk one lets the light run on)"""
        while True:
            lit = s.light(me, mb, sunk)
            new = sunk
            for i, q in enumerate(s.M):
                if not sunk >> i & 1 and q not in lit: new |= 1 << i
            if new == sunk: return sunk, lit
            sunk = new

    def floor(s, q, sunk):
        """a cell she may stand on without light"""
        if q in s.land: return True
        if q in s.M and sunk >> s.M.index(q) & 1: return True
        return False

    def start(s):
        sunk, lit = s.settle(s.S, s.m0, 0)
        return (s.S, s.m0, sunk)

    def move(s, st, dn):
        """(kind, new state): kind blocked | move | turn | win | drown"""
        me, mb, sunk = st
        d = DIRS[dn]; q = (me[0] + d[0], me[1] + d[1])
        if not s.inside(q): return 'blocked', None
        if q in s.mpos and q in s.fixed: return 'blocked', None
        if q in s.mpos:
            mb2 = mb ^ (1 << s.mpos[q])
            sunk2, lit = s.settle(me, mb2, sunk)
            if not s.floor(me, sunk2) and me not in lit: return 'drown', None
            return 'turn', (me, mb2, sunk2)
        if q in s.col or q in s.lampcells: return 'blocked', None
        standing = {p for i, p in enumerate(s.M) if not sunk >> i & 1}
        if q in standing: return 'blocked', None
        lit = s.light(me, mb, sunk)
        if not (s.floor(q, sunk) or q in lit): return 'blocked', None
        if q == s.G: return 'win', None
        sunk2, lit2 = s.settle(q, mb, sunk)
        return 'move', (q, mb, sunk2)


def analyse(b, count=True):
    s0 = b.start(); seen = {s0}; dq = deque([s0]); edges = {}; wins = set(); drowns = 0
    while dq:
        s = dq.popleft(); edges[s] = []
        for dn in 'URDL':
            k, n = b.move(s, dn)
            if k == 'win': wins.add(s); edges[s].append((dn, 'win'))
            elif k == 'drown': drowns += 1
            elif k in ('move', 'turn'):
                edges[s].append((dn, n))
                if n not in seen: seen.add(n); dq.append(n)
    if not wins: return dict(L=None, states=len(seen))
    dist = {w: 1 for w in wins}; rev = {}
    for s, l in edges.items():
        for dn, n in l:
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
        if dist[s] == 1: v = sum(1 for dn, n in edges[s] if n == 'win')
        else: v = sum(cnt(n) for dn, n in edges[s] if n != 'win' and dist.get(n, 10 ** 9) == dist[s] - 1)
        memo[s] = min(v, 999); return memo[s]
    path = []; s = s0
    while True:
        if dist[s] == 1: path.append(next(dn for dn, n in edges[s] if n == 'win')); break
        for dn, n in edges[s]:
            if n != 'win' and dist.get(n, 10 ** 9) == dist[s] - 1: path.append(dn); s = n; break
    dead = [s for s in seen if s not in dist]
    return dict(L=dist[s0], ways=cnt(s0) if count else None, states=len(seen), dead=len(dead), path=''.join(path),
                drown_moves=drowns)


def show(b, st):
    me, mb, sunk = st; lit = b.light(me, mb, sunk); out = []
    for y in range(b.H):
        row = ''
        for x in range(b.W):
            q = (x, y); c = b.rows[y][x] if x < len(b.rows[y]) else '~'
            if q == me: ch = '@'
            elif q in b.mpos: ch = '\\' if mb >> b.mpos[q] & 1 else '/'
            elif q in b.M: ch = 'o' if sunk >> b.M.index(q) & 1 else 'M'
            elif c in '.S': ch = '.'
            elif c == '~': ch = '=' if q in lit else '~'
            else: ch = c
            row += ch + ' '
        out.append(row.rstrip())
    return '\n'.join(out)


def trace(b, path, every=False):
    st = b.start(); print(show(b, st)); print()
    for i, dn in enumerate(path):
        k, n = b.move(st, dn)
        print('%d %s %s' % (i + 1, dn, k))
        if k not in ('move', 'turn'): break
        st = n
        if every: print(show(b, st)); print()
    print()


def needed(b, rows):
    """for each mirror, Mourner and lamp: is the board still solvable without it (mirror fixed either way)?"""
    out = []
    for y, r in enumerate(rows):
        for x, c in enumerate(r):
            if c in 'M<>^v':
                rr = [list(z) for z in rows]; rr[y][x] = '~' if c == 'M' else '#'
                b2 = Board([''.join(z) for z in rr]); r2 = analyse(b2, False)
                out.append(('%s@%d,%d' % (c, x, y), r2['L']))
            if c in '/\\':
                for f in '/\\':
                    rr = [list(z) for z in rows]; rr[y][x] = '#'
                    # a fixed mirror: model it as a mirror she cannot reach is not possible in this format; drop it
                b2 = Board([''.join(z) for z in [list(z) for z in rows]])
    return out


# The boards. Each: (name, rows, fixed mirrors). Coordinates (x, y), y down; U R D L are the swipes.
BOARDS = [
    # 1. toward the light (teaching): walk the lamp's beam toward it.
    ('toward the light', ['~~~~G~',
                          'S.~~~<'], ()),
    # 2. send the light away (teaching): turn the near mirror so the beam goes round the far mirrors and comes back.
    ('send it away', ['~v~~~~~',
                      '~/~~~~\\',
                      '~.~~~~~',
                      '~S~~~~/',
                      '~~~~~G~'], [(6, 1), (6, 3)]),
    # 3. the Mourner's stone (the small proof): step into the light to sink the Mourner, cross its stone to the
    #    mirror, turn it, and walk toward the light. Traps: walk to a lamp first and you are stranded at its feet.
    ('the Mourner\'s stone', ['>~~G',
                              '.\\~~',
                              '.^.~',
                              'M~~<',
                              '~S~~'], ()),
    # 4. the strait (harder): two bronze mirrors fixed in the rock, one she turns twice; her light comes from below
    #    while she turns the mirror above her.
    ('the strait', ['~~~~MG',
                    '~>~.~~',
                    '~~~//~',
                    '...~~~',
                    '.~.\\~<',
                    '~~S.~~'], ()),
    # the same with the two mirrors that never need turning fixed in the rock (easier: no traps but the drowning one)
    ('the strait, two mirrors fixed', ['~~~~MG',
                                       '~>~.~~',
                                       '~~~//~',
                                       '...~~~',
                                       '.~.\\~<',
                                       '~~S.~~'], [(4, 2), (3, 4)]),
]


def rnd_rate(b, n=4000, steps=120, seed=1):
    r = random.Random(seed); w = 0
    for t in range(n):
        s = b.start()
        for i in range(steps):
            k, nn = b.move(s, r.choice('URDL'))
            if k == 'win': w += 1; break
            if k == 'drown': break
            if k in ('move', 'turn'): s = nn
    return w / n


def proof(name, rows, fixed):
    b = Board(rows, fixed); r = analyse(b)
    print('== %s' % name)
    for row in rows: print('   ' + ' '.join(row))
    print('   shortest %s swipes: %s   ways of that length: %s   states: %d   dead states: %d   drowning swipes: %d'
          % (r['L'], r['path'], r['ways'], r['states'], r['dead'], r['drown_moves']))
    print('   random swiper wins %.1f%% of 4000 tries (120 swipes each)' % (100 * rnd_rate(b)))
    need = []
    for y, row in enumerate(rows):
        for x, c in enumerate(row):
            if c in 'M<>^v/\\':
                rr = [list(z) for z in rows]; rr[y][x] = '~' if c in 'M/\\' else '#'
                L2 = analyse(Board([''.join(z) for z in rr], fixed), False)['L']
                need.append('%s%s:%s' % (c, (x, y), 'needed' if L2 is None else 'not needed (%d)' % L2))
            if c in '/\\' and (x, y) not in fixed:
                L2 = analyse(Board(rows, list(fixed) + [(x, y)]), False)['L']
                need.append('turning %s:%s' % ((x, y), 'needed' if L2 is None else 'not needed (%d)' % L2))
    print('   without each thing: ' + ', '.join(need))
    return b, r


if __name__ == '__main__':
    for name, rows, fixed in BOARDS:
        b, r = proof(name, rows, fixed)
        if '--trace' in sys.argv: trace(b, r['path'], every=True)


# ---------------------------------------------------------------- search (annealing about random boards)
def path_stats(b, path):
    """steps on lit sea, mirror turns, Mourners sunk, along the way"""
    st = b.start(); sea = turns = 0
    for dn in path:
        k, n = b.move(st, dn)
        if k == 'turn': turns += 1
        if k == 'move' and not b.floor(n[0], n[2]): sea += 1
        if k in ('win',): break
        st = n
    sunk = bin(st[2]).count('1') if st else 0
    return sea, turns, sunk


def score(rows):
    try: b = Board(rows)
    except Exception: return -1e9, None
    if b.S is None or b.G is None or not b.lamps: return -1e9, None
    s0 = b.start()
    if s0[2]: return -1e9, None                     # a Mourner in the dark at the start
    r = analyse(b)
    if r['L'] is None: return -1e6, r
    L = r['L']; sc = 0
    sc += min(L, 24) * 3 - max(0, L - 24) * 6
    sc -= (r['ways'] - 1) * 8
    sea, turns, sunk = path_stats(b, r['path'])
    sc += min(sea, 8) * 3 + min(turns, 4) * 4 + sunk * 10
    sc += min(r['dead'], 60) * 0.3
    # every thing needed: lamps, Mourners, mirrors (replaced by sea / a column)
    for y, row in enumerate(rows):
        for x, c in enumerate(row):
            if c in 'M<>^v/\\':
                rr = [list(z) for z in rows]; rr[y][x] = '~' if c in 'M/\\' else '#'
                r2 = analyse(Board([''.join(z) for z in rr]), False)
                if r2['L'] is not None and r2['L'] <= L: sc -= 25
                elif r2['L'] is not None: sc -= 8
    # clutter
    n = sum(1 for row in rows for c in row if c in 'M<>^v/\\#')
    sc -= n * 1.5
    sc -= sum(1 for row in rows for c in row if c == '.') * 0.4
    return sc, r


def rand_board(W, H, rnd):
    g = [['~'] * W for _ in range(H)]
    for y in range(H):
        for x in range(W):
            if rnd.random() < 0.3: g[y][x] = '.'
    cells = [(x, y) for y in range(H) for x in range(W)]
    rnd.shuffle(cells)
    sx, sy = cells.pop(); g[sy][sx] = 'S'
    gx, gy = cells.pop(); g[gy][gx] = 'G'
    for c in rnd.sample('<>^v', rnd.choice([1, 1, 2])):
        x, y = cells.pop(); g[y][x] = c
    for _ in range(rnd.choice([1, 2, 2, 3])):
        x, y = cells.pop(); g[y][x] = rnd.choice('/\\')
    for _ in range(rnd.choice([0, 1, 1, 2])):
        x, y = cells.pop(); g[y][x] = 'M'
    return [''.join(r) for r in g]


def mutate(rows, rnd):
    g = [list(r) for r in rows]; H = len(g); W = len(g[0])
    for _ in range(rnd.choice([1, 1, 2, 3])):
        x, y = rnd.randrange(W), rnd.randrange(H)
        c = g[y][x]
        if c in 'SG':
            # move it
            x2, y2 = rnd.randrange(W), rnd.randrange(H)
            if g[y2][x2] in '.~': g[y2][x2], g[y][x] = c, '.'
            continue
        g[y][x] = rnd.choice('~~~...M/\\#<>^v')
    return [''.join(r) for r in g]


def search(iters, W, H, seed):
    rnd = random.Random(seed); best = None
    cur = rand_board(W, H, rnd); cs, _ = score(cur)
    T = 8.0
    for i in range(iters):
        nb = mutate(cur, rnd); ns, r = score(nb)
        if ns > cs or rnd.random() < pow(2.718, (ns - cs) / max(T, 0.05)):
            cur, cs = nb, ns
            if best is None or cs > best[0]: best = (cs, cur, r)
        T *= 0.9995
        if i % 2000 == 0 and cs < -1e5: cur = rand_board(W, H, rnd); cs, _ = score(cur)
    return best
