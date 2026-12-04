"""Small solvers to check the example boards of the other ideas (not the two proven in depth).
Each idea: a start state and a move(state, dir) -> ('move', state) | ('win', None) | ('blocked'|'fail', None).

usage: python3 -I others.py
"""
from collections import deque

DIRS = {'R': (1, 0), 'L': (-1, 0), 'U': (0, -1), 'D': (0, 1)}


def bfs(s0, move):
    seen = {s0}; dq = deque([s0]); edges = {}; wins = set()
    while dq:
        s = dq.popleft(); edges[s] = []
        for dn in 'URDL':
            k, n = move(s, dn)
            if k == 'win': wins.add(s); edges[s].append((dn, 'win'))
            elif k == 'move':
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
    return dict(L=dist[s0], ways=cnt(s0), states=len(seen), dead=sum(1 for s in seen if s not in dist), path=''.join(path))


def grid(rows):
    g = {}
    for y, r in enumerate(rows):
        for x, c in enumerate(r): g[(x, y)] = c
    return g


def find(g, ch): return [q for q, c in g.items() if c == ch]


def add(q, d): return (q[0] + d[0], q[1] + d[1])


# ------------------------------------------------------------------ 3. He looks where she looks
def looks(rows, f0=(1, 0)):
    """'T' the Guardian on his pedestal (faces the way she last stepped; she starts facing f0 = up), '#' column,
    '.' slab, '~' sea, 'X' the goddess's mirror (fixed): when his gaze reaches it he sees himself and is kept: the gate
    'G' opens (and stays open). His gaze runs from him over slabs and sea until a column, the mirror or her. Seen at the
    end of a move: back to the start (fail). G is entered only open."""
    g = grid(rows); T = find(g, 'T')[0]; S = find(g, 'S')[0]; G = find(g, 'G')[0]; X = find(g, 'X')[0]
    def gaze(me, f):
        q = T
        while True:
            q = add(q, f)
            if q not in g or g[q] == '#': return None
            if q == me: return 'her'
            if q == X: return 'mirror'
    def move(st, dn):
        me, f, op = st; d = DIRS[dn]; q = add(me, d)
        if q not in g or g[q] not in '.SG': return 'blocked', None
        if q == G and not op: return 'blocked', None
        if q == G: return 'win', None
        r = gaze(q, d)
        if r == 'her': return 'fail', None
        return 'move', (q, d, op or r == 'mirror')
    s0 = (S, f0, False)
    return s0, move


# ------------------------------------------------------------------ 4. The Casts (twin stones)
def casts(rows, pairs):
    """upper case: a raised stone, lower case: its sunk twin (same letter). When she steps off a raised stone, it sinks
    and its twin rises. She stands on slabs and raised stones."""
    g = grid(rows); S = find(g, 'S')[0]; G = find(g, 'G')[0]
    stones = {q: c for q, c in g.items() if c.isalpha() and c not in 'SG'}
    letters = sorted({c.lower() for c in stones.values()})
    up0 = frozenset(q for q, c in stones.items() if c.isupper())
    twin = {}
    for q, c in stones.items():
        for q2, c2 in stones.items():
            if q2 != q and c2.lower() == c.lower(): twin[q] = q2
    def move(st, dn):
        me, up = st; q = add(me, DIRS[dn])
        if q not in g: return 'blocked', None
        ok = g[q] in '.SG' or q in up
        if not ok: return 'blocked', None
        if q == G: return 'win', None
        if me in stones and me in up:
            up = (up - {me}) | {twin[me]}
        return 'move', (q, frozenset(up))
    return (S, up0), move


# ------------------------------------------------------------------ 5. The Keeping Mirror
def keeping(rows, mdir):
    """plates 'a'/'b' raise the bridge cells 'A'/'B' while she stands on one. The goddess's mirror 'K' looks one way
    (mdir: 0 up, 1 right, 2 down, 3 left); a swipe into it turns it a quarter clockwise. It keeps the first raised
    bridge it sees (it looks over slabs, the sea and sunk bridges; a column stops it): a kept bridge stays up with no one
    on its plate, until the mirror is turned away. She is an image: the mirror sees through her. A bridge that sinks
    under her: fail."""
    g = grid(rows); S = find(g, 'S')[0]; G = find(g, 'G')[0]; K = find(g, 'K')[0]
    plates = {q: c.upper() for q, c in g.items() if c in 'ab'}
    bridge = {q: c for q, c in g.items() if c in 'AB'}
    D4 = [(0, -1), (1, 0), (0, 1), (-1, 0)]
    def settle(me, md, kept):
        held = {plates[me]} if me in plates else set()
        up = held | ({kept} if kept else set())
        q = K; k2 = None
        while True:
            q = add(q, D4[md])
            if q not in g or g[q] == '#': break
            if q in bridge and bridge[q] in up: k2 = bridge[q]; break
        up = held | ({k2} if k2 else set())
        return k2, up
    def move(st, dn):
        me, md, kept = st; q = add(me, DIRS[dn])
        if q == K:
            md2 = (md + 1) % 4
            k2, up = settle(me, md2, None)
            if me in bridge and bridge[me] not in up: return 'fail', None
            return 'move', (me, md2, k2)
        if q not in g: return 'blocked', None
        k1, up = settle(me, md, kept)
        if not (g[q] in '.SGab' or (q in bridge and bridge[q] in up)): return 'blocked', None
        if q == G: return 'win', None
        k2, up2 = settle(q, md, kept)
        if q in bridge and bridge[q] not in up2: return 'fail', None
        return 'move', (q, md, k2)
    k0, _ = settle(S, mdir, None)
    return (S, mdir, k0), move


# ------------------------------------------------------------------ 6. The Chisel (carving down)
def chisel(hrows, S, G):
    """each cell a height 0-9 ('~' sea). She steps to a place at most one higher or lower. A swipe into a place two or
    more higher than her carves one layer off it (she stays). Carving never goes below the sea (0)."""
    W = len(hrows[0]); H = len(hrows)
    h0 = tuple(-1 if c == '~' else int(c) for r in hrows for c in r)
    def at(hs, q): return hs[q[1] * W + q[0]] if 0 <= q[0] < W and 0 <= q[1] < H else -1
    def move(st, dn):
        me, hs = st; q = add(me, DIRS[dn]); hq = at(hs, q); hm = at(hs, me)
        if hq < 0: return 'blocked', None
        if hq - hm >= 2:
            l = list(hs); l[q[1] * W + q[0]] -= 1; return 'move', (me, tuple(l))
        if abs(hq - hm) <= 1:
            if q == G: return 'win', None
            return 'move', (q, hs)
        return 'blocked', None
    return (S, h0), move


# ------------------------------------------------------------------ 9. The Kneeling Ones
def kneeling(hrows, statues, S, G):
    """heights as in the chisel; statues: {cell: facing}. A statue kneels (its top one over its base) while she stands
    on the place just before it (in its facing), and stands (two over its base) otherwise; she may stand on a statue's
    head; a statue under her keeps the pose it had when she stepped on... no: it stands (it lifts her)."""
    W = len(hrows[0]); H = len(hrows)
    base = {(x, y): (-1 if c == '~' else int(c)) for y, r in enumerate(hrows) for x, c in enumerate(r)}
    def top(q, me):
        if q in statues:
            f = statues[q]; front = add(q, f)
            return base[q] + (1 if me == front else 2)
        return base.get(q, -1)
    def move(st, dn):
        me = st; q = add(me, DIRS[dn])
        if q not in base or base[q] < 0 and q not in statues: return 'blocked', None
        hm = top(me, me); hq = top(q, me)
        if abs(hq - hm) > 1: return 'blocked', None
        if q == G: return 'win', None
        return 'move', q
    return S, move


def report(name, s0, move):
    r = bfs(s0, move); print('%-28s %s' % (name, r)); return r


# ------------------------------------------------------------------ 10. The Cymbal
def cymbal(rows):
    """'c' a bronze disc: stepping onto it rings it; the sound runs out four ways over slabs and sea until a column
    '#' or a statue; every veiled statue 'M' it reaches takes one step toward the disc (if the place is a slab or a
    plate; never onto her). A plate 'a' raises the bridge 'A' while she or a statue stands on it."""
    g = grid(rows); S = find(g, 'S')[0]; Gl = find(g, 'G')[0]
    M0 = frozenset(find(g, 'M'))
    def floor(q, ms, ups):
        return q in g and (g[q] in '.SGcaM' or (g[q] == 'A' and 'A' in ups))
    def ups_of(me, ms):
        return {'A'} if any(g.get(q) == 'a' for q in set(ms) | {me}) else set()
    def move(st, dn):
        me, ms = st; d = DIRS[dn]; q = add(me, d)
        ups = ups_of(me, ms)
        if q in ms or not floor(q, ms, ups): return 'blocked', None
        if q == Gl: return 'win', None
        ms = set(ms)
        if g[q] == 'c':
            for dd in DIRS.values():
                p = q
                while True:
                    p = add(p, dd)
                    if p not in g or g[p] == '#': break
                    if p in ms:
                        n = add(p, (-dd[0], -dd[1]))
                        if n != q and n not in ms and g.get(n) in ('.', 'a', 'S', 'M'): ms.discard(p); ms.add(n)
                        break
        ups = ups_of(q, ms)
        if g[q] == 'A' and 'A' not in ups: return 'fail', None
        return 'move', (q, frozenset(ms))
    return (S, M0), move


# ------------------------------------------------------------------ 8. The Oracle's floor: no-guess check
def oracle(truth, S):
    """truth: rows of '.' slab / '~' sea / 'G'. Each slab she has stood on shows how many of its four neighbours are
    slabs. She steps only where every layout of the unseen places that agrees with the numbers she has seen puts a slab.
    Returns the order of safe steps, or where she would have to guess."""
    import itertools
    g = grid(truth); W = len(truth[0]); H = len(truth)
    solid = {q for q, c in g.items() if c in '.SG'}
    def nb(q): return [add(q, d) for d in DIRS.values() if add(q, d) in g]
    seen = {S}; known = {S: True}; order = [S]
    while True:
        if any(q == find(g, 'G')[0] for q in seen): return order, None
        front = {p for q in seen for p in nb(q) if p not in known}
        unknown = sorted({p for q in seen for p in nb(q)} - set(known))
        sols = []
        for bits in itertools.product([0, 1], repeat=len(unknown)):
            lay = dict(known); lay.update(zip(unknown, bits))
            ok = all(sum(1 for p in nb(q) if lay.get(p)) == sum(1 for p in nb(q) if p in solid) for q in seen)
            if ok: sols.append(lay)
        safe = [p for p in front if all(l[p] for l in sols)]
        sea = [p for p in front if not any(l[p] for l in sols)]
        for p in sea: known[p] = False
        reach = [p for p in safe if any(p in nb(q) for q in seen)]
        if not reach: return order, 'guess needed at %s' % sorted(front)
        p = sorted(reach)[0]; known[p] = True; seen.add(p); order.append(p)


if __name__ == '__main__':
    # 3. He looks where she looks: make him look back at the mirror, but never while she stands in his line.
    report('3 looks', *looks(['~~..~~~~',
                              'XS....GT']))
    # 4. The Casts: step onto B and back, to raise its twin b.
    report('4 casts', *casts(['SA.bG',
                              '~~.~~',
                              '~a.B~'], None))
    # 5. The Keeping Mirror: turn the mirror onto the bridge while she holds it up.
    report('5 keeping', *keeping(['S.AA.G',
                                  '~aK~~~'], 3))
    # 6. The Chisel: carve a stair, but carve from low enough.
    report('6 chisel', *chisel(['0333',
                                '~~3~',
                                '~~33'], (0, 0), (3, 2)))
    # 9. The Kneeling Ones
    report('9 kneeling', *kneeling(['0002',
                                    '0~0~',
                                    '000~'], {(2, 0): (0, 1)}, (0, 0), (3, 0)))
    # 10. The Cymbal: ring it twice to call the veiled statue onto the plate.
    report('10 cymbal', *cymbal(['S....',
                                 '~~~~.',
                                 'M.ac.',
                                 '~~~A~',
                                 '~~~G~']))


