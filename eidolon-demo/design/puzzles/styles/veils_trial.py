"""The Veils: a procession in one stroke. She lifts and lays veils only by passing beside the statues.

Rules
- One swipe: one slab (as in every level). The slab she leaves sinks into the sea behind her ('sink' mode): her walk is
  one stroke and never crosses itself. ('free' mode keeps the slabs, for comparison.)
- Passing is all she does. When she arrives on a slab, the statue beside it (4-neighbour; a board puts at most one
  statue beside any slab, so it is never ambiguous) answers:
    her hands empty and it veiled -> she lifts its veil (it stands bare, she carries the veil);
    she carries a veil and it bare -> she lays the veil on it (it stands veiled, her hands are empty).
  Otherwise nothing. She carries at most one veil. She cannot choose not to: every pass counts.
- Goal: Theron's choice turned over. Every statue he veiled ('V') must stand bare, every one he left bare ('B') must
  stand veiled; then the ring 'G' takes her (before that she cannot step onto it).
- No other loss: she is lost only when no way to the ring is left (a dead state; the game dims the ring, undo).

cells: '~' sea, '#' rock (as sea), 'o' slab, 'S' start, 'G' ring, 'V' a veiled statue, 'B' a bare statue.
usage: python3 veils_trial.py
"""
from collections import deque
import random

D4 = {(1, 0): 'R', (-1, 0): 'L', (0, 1): 'D', (0, -1): 'U'}


class Board:
    def __init__(s, rows, mode='sink'):
        s.rows = rows; s.H = len(rows); s.W = len(rows[0]); s.mode = mode
        s.slab = {}; s.stat = {}; v0 = 0; s.target = 0
        for y, r in enumerate(rows):
            assert len(r) == s.W, rows
            for x, c in enumerate(r):
                q = (x, y)
                if c in 'oSG': s.slab[q] = len(s.slab)
                if c in 'VB':
                    i = len(s.stat); s.stat[q] = i
                    if c == 'V': v0 |= 1 << i            # bit set = veiled
                    else: s.target |= 1 << i
                if c == 'S': s.S = q
                if c == 'G': s.G = q
        s.v0 = v0
        s.beside = {}
        for q in s.slab:
            nb = [(q[0] + dx, q[1] + dy) for dx, dy in D4]
            st = [s.stat[n] for n in nb if n in s.stat]
            assert len(st) <= 1 or q == s.G, ('two statues beside', q)
            s.beside[q] = st[0] if st else None
        s.all_slabs = (1 << len(s.slab)) - 1


def move(b, st, d):
    """st = (pos, veils bitmask, holding 0/1, slabs still up bitmask) -> (kind, new state, event)"""
    p, veils, hold, up = st
    q = (p[0] + d[0], p[1] + d[1])
    if q not in b.slab or not (up >> b.slab[q]) & 1: return 'blocked', None, None
    if q == b.G:
        return ('win', None, None) if veils == b.target else ('blocked', None, 'ring shut')
    if b.mode == 'sink': up &= ~(1 << b.slab[p])
    ev = None; i = b.beside[q]
    if i is not None:
        if not hold and (veils >> i) & 1: veils &= ~(1 << i); hold = 1; ev = 'lift'
        elif hold and not (veils >> i) & 1: veils |= 1 << i; hold = 0; ev = 'lay'
    return 'move', (q, veils, hold, up), ev


def start(b): return (b.S, b.v0, 0, b.all_slabs)


def analyse(b):
    s0 = start(b); seen = {s0}; dq = deque([s0]); edges = {}; wins = set()
    while dq:
        s = dq.popleft(); edges[s] = []
        for d in D4:
            k, n, _ = move(b, s, d)
            if k == 'win': wins.add(s); edges[s].append((d, 'win'))
            elif k == 'move':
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
        memo[s] = v; return v
    path = []; s = s0
    while True:
        if dist[s] == 1: path.append(next(d for d, n in edges[s] if n == 'win')); break
        for d, n in edges[s]:
            if n != 'win' and dist.get(n, 10 ** 9) == dist[s] - 1: path.append(d); s = n; break
    dead = sum(1 for s in seen if s not in dist)
    # every winning walk (in sink mode the state graph has no cycles, so this is all of them)
    allw = None
    if b.mode == 'sink':
        m2 = {}
        def tot(s):
            if s in m2: return m2[s]
            v = 0
            for d, n in edges[s]:
                if n == 'win': v += 1
                elif n in dist: v += tot(n)
            m2[s] = v; return v
        allw = tot(s0)
    return dict(L=dist[s0], ways=cnt(s0), all_ways=allw, states=len(seen), dead=dead, path=path)


def random_player(b, tries=4000, seed=1):
    rnd = random.Random(seed); won = 0
    for _ in range(tries):
        s = start(b)
        for _ in range(200):
            opts = []
            for d in D4:
                k, n, _ = move(b, s, d)
                if k in ('move', 'win'): opts.append((k, n))
            if not opts: break
            k, n = rnd.choice(opts)
            if k == 'win': won += 1; break
            s = n
    return won / tries


def show(b, st):
    p, veils, hold, up = st; out = []
    for y in range(b.H):
        row = ''
        for x in range(b.W):
            q = (x, y)
            if q == p: ch = '@' if not hold else '&'
            elif q in b.stat: ch = 'V' if (veils >> b.stat[q]) & 1 else 'b'
            elif q in b.slab: ch = ('G' if q == b.G else 'o') if (up >> b.slab[q]) & 1 else '~'
            else: ch = b.rows[y][x]
            row += ch + ' '
        out.append('   ' + row)
    return '\n'.join(out)


def trace(b, path):
    st = start(b); lines = [show(b, st), '']
    for i, d in enumerate(path):
        k, n, ev = move(b, st, d)
        lines.append('%d %s %s %s' % (i + 1, D4[d], k, ev or ''))
        if k == 'win': break
        st = n; lines.append(show(b, st)); lines.append('')
    return '\n'.join(lines)
