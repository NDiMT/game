"""The Mourners' Way: the Veils as one sanctuary of terraces climbing a hill out of the sea (4/12; the owner played
the ten and asked for each as a whole tower whose floors play in combination).

Each terrace is a shallow pool of stepping stones, five places wide and three deep, set three places further back
(and one storey higher) than the terrace below, so the whole climbs up and away from the eye and she is never hidden.
Veiled and bare Mourners stand on plinths in the pools. A stair joins a landing at the back of a terrace to a landing
at the front of the one above.

The rules (the Veils' own, and three that cross the terraces):
- One swipe: one place. On a terrace she steps from stone to stone, to a landing or onto the gate's ring; a stair is
  one swipe up (from its foot, the way it climbs) or down.
- The stone she leaves sinks (landings, her start and the ring never do).
- (falls)  A stone that sinks is carried down the cascade and rises at the same place of the terrace below, if open
  water lies there; otherwise it is lost (from the lowest terrace, to the sea). Her walk above builds the walk below.
- Passing is all she does: arriving on a place, the one Mourner beside it answers: her hands empty and it veiled, she
  lifts its veil; she carries a veil and it bare, she lays the veil on it. She carries one veil at most.
- (carries) She keeps what she carries up and down the stairs.
- (shared) A Mourner standing at a terrace's front edge is beside the place below it at the back of the terrace
  under it, and is answered from either.
- Goal: Theron's choice turned over: every Mourner he veiled ('V') stands bare, every one he left bare ('B') veiled.
  Then the gate's ring on the summit takes her (before that she cannot step onto it).
- No other loss: she is lost only when no way to the ring is left (a dead state; the page dims the ring).

Cells (local rows, v=0 the back row, v=2 the front): 'o' a stone, '~' open water (a stone may rise there), 'L' a
landing, 'S' her start (a landing), 'G' the ring, 'V' / 'B' a Mourner veiled / bare, '#' the terrace's parapet.
Global coordinates: x = u, y = 3 * (floors - 1 - k) + v (k = 0 the lowest terrace), as the other towers' grids
(x to the screen's lower right, y to its lower left).

usage: python3 tower_trial.py            (proves the tower: its way, terrace by terrace, the cuts, a random player)
"""
from collections import deque
import random, sys, json

D4 = {(1, 0): 'R', (-1, 0): 'L', (0, 1): 'D', (0, -1): 'U'}
DV = {v: k for k, v in D4.items()}
DEPTH = 3


class Tower:
    def __init__(s, floors, stairs, cut=()):
        """floors: [(name, rows)] from the lowest up; stairs: [x] or [(x_lower, x_upper)] per joint (k, k+1): the
        landings' columns; cut: links to cut for the proof ('falls', 'carries', 'shared')."""
        s.floors = floors; s.N = len(floors); s.cut = set(cut); s.D = D = len(floors[0][1])
        s.kind = {}; s.floor_of = {}; s.pool = []; s.pidx = {}; s.stat = {}; s.walk = set(); s.S = s.G = None
        s.W = len(floors[0][1][0])
        for k, (name, rows) in enumerate(floors):
            assert len(rows) == D, name
            for v, r in enumerate(rows):
                assert len(r) == s.W, name
                for u, c in enumerate(r):
                    q = (u, D * (s.N - 1 - k) + v)
                    s.kind[q] = c; s.floor_of[q] = k
                    if c in 'o~': s.pidx[q] = len(s.pool); s.pool.append(q)
                    if c in 'VB': s.stat[q] = len(s.stat)
                    if c in 'oLSG~': s.walk.add(q)
                    if c == 'S': s.S = q
                    if c == 'G': s.G = q
        s.stone0 = sum(1 << s.pidx[q] for q in s.pool if s.kind[q] == 'o')
        s.veil0 = sum(1 << i for q, i in s.stat.items() if s.kind[q] == 'V')
        s.target = sum(1 << i for q, i in s.stat.items() if s.kind[q] == 'B')
        # stairs: (lower landing, upper landing)
        s.stair = {}
        s.stairs = []
        for k, cols in enumerate(stairs):
            for c in (cols if isinstance(cols, (list, tuple)) else [cols]):
                lo = (c, D * (s.N - 1 - k)); hi = (c, D * (s.N - 1 - k) - 1)
                assert s.kind[lo] in 'LS' and s.kind[hi] in 'LG', ('a stair needs landings', lo, hi)
                s.stair[(lo, (0, -1))] = hi; s.stair[(hi, (0, 1))] = lo; s.stairs.append((lo, hi))
        # the cell under each pool cell (the same place of the terrace below)
        s.below = {}
        for q in s.pool:
            k = s.floor_of[q]
            if k > 0:
                b = (q[0], q[1] + D)
                if b in s.pidx: s.below[q] = b
        # the Mourner beside each walkable place
        s.beside = {}
        for q in s.walk:
            n = []
            for d in D4:
                r = (q[0] + d[0], q[1] + d[1])
                if r in s.stat:
                    if 'shared' in s.cut and s.floor_of[r] != s.floor_of[q]: continue
                    n.append(s.stat[r])
            assert len(n) <= 1 or q == s.G, ('two Mourners beside', q)
            s.beside[q] = n[0] if n else None

    def start(s): return (s.S, s.veil0, 0, s.stone0)

    def move(s, st, d):
        """one swipe -> (kind, new state, events). kind: blocked | move | stair | win"""
        p, veils, hold, stones = st
        ev = {}
        if (p, d) in s.stair:
            if hold and 'carries' in s.cut: return 'blocked', None, None
            q = s.stair[(p, d)]; kind = 'stair'
        else:
            q = (p[0] + d[0], p[1] + d[1])
            if q not in s.walk or s.floor_of[q] != s.floor_of[p]: return 'blocked', None, None
            if q in s.pidx and not (stones >> s.pidx[q]) & 1: return 'blocked', None, None
            if q == s.G:
                return ('win', None, None) if veils == s.target else ('blocked', None, 'ring shut')
            kind = 'move'
            if p in s.pidx:      # the stone she leaves sinks, and comes up on the terrace below
                stones &= ~(1 << s.pidx[p]); ev['sank'] = p
                b = s.below.get(p)
                if b is not None and 'falls' not in s.cut and not (stones >> s.pidx[b]) & 1:
                    stones |= 1 << s.pidx[b]; ev['rose'] = b
        i = s.beside.get(q)
        if i is not None:
            if not hold and (veils >> i) & 1: veils &= ~(1 << i); hold = 1; ev['lift'] = i
            elif hold and not (veils >> i) & 1: veils |= 1 << i; hold = 0; ev['lay'] = i
        return kind, (q, veils, hold, stones), ev


def explore(t):
    s0 = t.start(); seen = {s0}; dq = deque([s0]); edges = {}; wins = set()
    while dq:
        s = dq.popleft(); edges[s] = []
        for d in D4:
            k, n, _ = t.move(s, d)
            if k == 'win': wins.add(s); edges[s].append((d, 'win'))
            elif k in ('move', 'stair'):
                edges[s].append((d, n))
                if n not in seen: seen.add(n); dq.append(n)
    return s0, seen, edges, wins


def analyse(t):
    s0, seen, edges, wins = explore(t)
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
        memo[s] = v; return v
    path = []; s = s0
    while True:
        if dist[s] == 1: path.append(next(d for d, n in edges[s] if n == 'win')); break
        for d, n in edges[s]:
            if n != 'win' and dist.get(n, 10 ** 9) == dist[s] - 1: path.append(d); s = n; break
    dead = sum(1 for s in seen if s not in dist)
    return dict(L=dist[s0], ways=cnt(s0), states=len(seen), dead=dead, path=path, dist=dist)


def random_player(t, tries=4000, swipes=300, seed=1):
    rnd = random.Random(seed); won = 0
    for _ in range(tries):
        s = t.start()
        for _ in range(swipes):
            opts = []
            for d in D4:
                k, n, _ = t.move(s, d)
                if k != 'blocked': opts.append((k, n))
            if not opts: break
            k, n = rnd.choice(opts)
            if k == 'win': won += 1; break
            s = n
    return won / tries


def show(t, st):
    p, veils, hold, stones = st; out = []
    for k in range(t.N - 1, -1, -1):
        for v in range(t.D):
            y = t.D * (t.N - 1 - k) + v; row = ''
            for u in range(t.W):
                q = (u, y); c = t.kind[q]
                if q == p: ch = '&' if hold else '@'
                elif q in t.stat: ch = 'V' if (veils >> t.stat[q]) & 1 else 'b'
                elif q in t.pidx: ch = 'o' if (stones >> t.pidx[q]) & 1 else '~'
                else: ch = c
                row += ch + ' '
            out.append(('   %-8s ' % (t.floors[k][0] if v == 0 else '')) + row)
        out.append('')
    return '\n'.join(out)


def trace(t, path, frames=True):
    st = t.start(); lines = [show(t, st)]
    for i, d in enumerate(path):
        k, n, ev = t.move(st, d)
        lines.append('%d %s %s %s' % (i + 1, D4[d], k, ev or ''))
        if k == 'win': break
        st = n
        if frames: lines.append(show(t, st))
    return '\n'.join(lines)


def sig(t, st):
    """the play page's state signature: x,y|v:<veiled Mourners>|h:<0|1>|s:<stones standing>"""
    p, veils, hold, stones = st
    K = lambda q: '%d,%d' % q
    v = sorted(K(q) for q, i in t.stat.items() if (veils >> i) & 1)
    s = sorted(K(q) for q, i in t.pidx.items() if (stones >> i) & 1)
    return '%s|v:%s|h:%d|s:%s' % (K(p), ';'.join(v), hold, ';'.join(s))


def simulate(t, moves):
    st = t.start()
    for n, ch in enumerate(moves):
        k, nx, _ = t.move(st, DV[ch])
        if k == 'win': return 'win %d' % n
        if k != 'blocked': st = nx
    return sig(t, st)


# ---------------------------------------------------------------------------------------------------------------- the tower
# Seven places wide (quays at u=0 and u=6, a stair at each end of every joint), three deep, four terraces. Laid by hand,
# one idea a terrace; the '#' are broken column stumps standing in the pools (they keep one stone from falling twice).
FLOORS = [
    ('the shore',  ['L#####L',      # the shore: three in a row by the stones: bare, veiled, bare
                    'L~BVB~L',
                    'SoooooL']),
    ('terrace 2',  ['L~~~~~L',      # a veiled Mourner by the stones (her veil is for the shore)
                    'L#~~V~L',
                    'LoooooL']),
    ('terrace 3',  ['LoooooL',      # stones along the back: walked, they fall to the same places of terrace 2
                    'L#~~~~L',
                    'L~~V~~L']),    # the Mourner on the edge: nothing of this terrace beside her, only terrace 2's back row
    ('the summit', ['G~~~~~L',      # the ring at the back of the left quay; the last bare Mourner by a stone
                    'LoB~~~L',
                    'L~~~~~L']),
]
STAIRS = [[0, 6], [0, 6], [0, 6]]


def proof():
    t = Tower(FLOORS, STAIRS); r = analyse(t)
    way = ''.join(D4[d] for d in r['path'])
    out = []
    out.append("The Mourners' Way: %d swipes, %s" % (r['L'], way))
    out.append('shortest ways %d | states %d | dead states %d (%.0f%%)' % (r['ways'], r['states'], r['dead'], 100.0 * r['dead'] / r['states']))
    for c, what in (('falls', 'stones do not fall to the terrace below'), ('carries', 'no veil carried on a stair'),
                    ('shared', 'a Mourner answers only from her own terrace')):
        rc = analyse(Tower(FLOORS, STAIRS, cut=(c,)))
        out.append('cut %-8s (%s): %s (%d states)' % (c, what, 'no way at all' if rc['L'] is None else '%d swipes' % rc['L'], rc['states']))
    # the obvious local walk on the shore (pass the three from where she starts) is a dead end
    st = t.start(); seq = ''
    for ch in 'RRRRRR':
        k, n, _ = t.move(st, DV[ch]); st = n; seq += ch
        out.append('the shore walked from the start, %s: %s' % (seq, 'dead (no way left)' if st not in r['dist'] else 'alive, %d to go' % r['dist'][st]))
        if st not in r['dist']: break
    out.append('a player swiping at random: %.1f%% of 4000 tries through (400 swipes each)' % (100 * random_player(t, 4000, 400)))
    # the way, terrace by terrace
    st = t.start(); seg = ''; fl = t.floor_of[st[0]]; parts = []; downs = 0; falls = 0
    for d in r['path']:
        k, n, ev = t.move(st, d)
        if k == 'win': seg += D4[d] + '*'; break
        if k == 'stair':
            parts.append((t.floors[fl][0], seg)); seg = ''
            if d == (0, 1): downs += 1
            fl = t.floor_of[n[0]]; parts.append(('stair ' + ('down' if d == (0, 1) else 'up'), D4[d]))
            st = n; continue
        seg += D4[d]
        if ev:
            if 'rose' in ev: falls += 1
            for a in ('lift', 'lay'):
                if a in ev:
                    q = [p for p, i in t.stat.items() if i == ev[a]][0]
                    seg += '(%s %s%s)' % (a, t.floors[t.floor_of[q]][0], '' if t.floor_of[q] == t.floor_of[n[0]] else ', across')
        st = n
    parts.append((t.floors[fl][0], seg))
    out.append('the way, terrace by terrace (%d times back down, %d stones fallen):' % (downs, falls))
    for a, b in parts: out.append('   %-12s %s' % (a, b))
    return t, r, '\n'.join(out)


if __name__ == '__main__':
    t, r, text = proof()
    print(text)
    if len(sys.argv) > 1 and sys.argv[1] == 'trace': print(trace(t, r['path']))
    if len(sys.argv) > 1 and sys.argv[1] == 'json':
        print(json.dumps({'floors': [[n, rows] for n, rows in FLOORS], 'stairs': STAIRS, 'way': ''.join(D4[d] for d in r['path'])}))
