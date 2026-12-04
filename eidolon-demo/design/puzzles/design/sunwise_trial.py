"""Sunwise (epi dexia): keep the fire on your right.

Rules (one swipe, then the world settles):
  - Bronze braziers stand on rocks in the sea ('F' burning, 'f' cold). Round each one, on the sea, lie flat stones
    ('o'): a stone stands at the surface while any brazier among its eight neighbours burns, and lies under the water
    while none does.
  - A swipe moves her one place onto a slab '.', a standing stone, 'S' or the ring 'G' (never onto a brazier, the sea or a
    sunk stone).
  - As she comes into a place, the brazier just beside her on her RIGHT hand catches fire, and the brazier just beside
    her on her LEFT hand goes out (the old Greek way round an altar: keep it on your right, sunwise).
    A brazier straight ahead of her or behind her is not touched; nor is one only diagonal to her.
  - If the stone under her sinks, the sea takes her (fail).
  - Win: step onto the ring.

So going round a brazier sunwise (clockwise as the eye sees it from above) keeps it burning and its stones up under her;
going round it the other way puts it out under her. Passing between two braziers lights the one on her right and puts out
the one on her left: like two meshed gears, two fires side by side are kept by opposite ways of going.

State: (her cell, the set of burning braziers). Proven by breadth-first search over every reachable state.

usage: python3 -I sunwise_trial.py
"""
import sys
from collections import deque

DIRS = {'R': (1, 0), 'L': (-1, 0), 'U': (0, -1), 'D': (0, 1)}


class Board:
    def __init__(s, rows):
        s.rows = rows; s.H = len(rows); s.W = max(len(r) for r in rows)
        s.land = set(); s.stones = []; s.fires = []; s.S = s.G = None; lit0 = 0
        for y, r in enumerate(rows):
            for x, c in enumerate(r.ljust(s.W, '~')):
                q = (x, y)
                if c in '.SG': s.land.add(q)
                if c == 'o': s.stones.append(q)
                if c in 'Ff':
                    if c == 'F': lit0 |= 1 << len(s.fires)
                    s.fires.append(q)
                if c == 'S': s.S = q
                if c == 'G': s.G = q
        s.fpos = {q: i for i, q in enumerate(s.fires)}
        s.lit0 = lit0
        s.near = {}
        for q in s.stones:
            s.near[q] = [s.fpos[(q[0] + dx, q[1] + dy)] for dx in (-1, 0, 1) for dy in (-1, 0, 1)
                         if (q[0] + dx, q[1] + dy) in s.fpos]
        s.stoneset = set(s.stones)

    def up(s, q, lit):
        return any(lit >> i & 1 for i in s.near[q])

    def start(s): return (s.S, s.lit0)

    def move(s, st, dn):
        me, lit = st
        d = DIRS[dn]; q = (me[0] + d[0], me[1] + d[1])
        if q in s.land: pass
        elif q in s.stoneset and s.up(q, lit): pass
        else: return 'blocked', None
        if q == s.G: return 'win', None
        r = (q[0] - d[1], q[1] + d[0]); l = (q[0] + d[1], q[1] - d[0])
        if r in s.fpos: lit |= 1 << s.fpos[r]
        if l in s.fpos: lit &= ~(1 << s.fpos[l])
        if q in s.stoneset and not s.up(q, lit): return 'fall', None
        return 'move', (q, lit)


def analyse(b, count=True):
    s0 = b.start(); seen = {s0}; dq = deque([s0]); edges = {}; wins = set(); falls = 0
    while dq:
        s = dq.popleft(); edges[s] = []
        for dn in 'URDL':
            k, n = b.move(s, dn)
            if k == 'win': wins.add(s); edges[s].append((dn, 'win'))
            elif k == 'fall': falls += 1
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
    dead = [s for s in seen if s not in dist]
    return dict(L=dist[s0], ways=cnt(s0) if count else None, states=len(seen), dead=len(dead), path=''.join(path),
                fall_moves=falls)


def show(b, st):
    me, lit = st; out = []
    for y in range(b.H):
        row = ''
        for x in range(b.W):
            q = (x, y); c = b.rows[y][x] if x < len(b.rows[y]) else '~'
            if q == me: ch = '@'
            elif q in b.fpos: ch = 'F' if lit >> b.fpos[q] & 1 else 'f'
            elif q in b.stoneset: ch = 'o' if b.up(q, lit) else '_'
            elif c in '.S': ch = '.'
            else: ch = c
            row += ch + ' '
        out.append(row.rstrip())
    return '\n'.join(out)


def trace(b, path, every=True):
    st = b.start(); print(show(b, st)); print()
    for i, dn in enumerate(path):
        k, n = b.move(st, dn); print('%d %s %s' % (i + 1, dn, k))
        if k != 'move': break
        st = n
        if every: print(show(b, st)); print()
    print()


import random

# The boards (x, y; y down; U R D L the swipes). 'F' a burning brazier, 'f' a cold one, 'o' its ring of stones.
BOARDS = [
    # 1. keep it on your right (teaching): the lower way round puts the fire out under her.
    ('keep it on your right', ['~~ooo~~',
                               'S.oFo.G',
                               '~~ooo~~']),
    # 2. the handover (the proof): B will die the moment she passes it on her left, and the only way to the upper fire
    #    D passes B that way; so first light the cold fire C (up its west side, C on her right) and come back down
    #    (B dies, but C now holds the stones); then up past B and C, and round D sunwise to the ring.
    ('the handover', ['~~~oooG',
                      '~~~oFo~',
                      '~o~o.o~',
                      '~of.~~~',
                      '~oFo~~~',
                      'S...~~~']),
]


def rnd_rate(b, n=4000, steps=120, seed=1):
    r = random.Random(seed); w = 0
    for t in range(n):
        st = b.start()
        for i in range(steps):
            k, nn = b.move(st, r.choice('URDL'))
            if k == 'win': w += 1; break
            if k == 'fall': break
            if k == 'move': st = nn
    return w / n


def proof(name, rows):
    b = Board(rows); r = analyse(b)
    print('== %s' % name)
    for row in rows: print('   ' + ' '.join(row))
    print('   shortest %s swipes: %s   ways of that length: %s   states: %d   dead states: %d   falling swipes: %d'
          % (r['L'], r['path'], r['ways'], r['states'], r['dead'], r['fall_moves']))
    print('   random swiper wins %.1f%% of 4000 tries (120 swipes each)' % (100 * rnd_rate(b)))
    need = []
    for y, row in enumerate(rows):
        for x, c in enumerate(row):
            if c in 'Ff':
                for rep, what in (('~', 'gone'), ('F' if c == 'f' else 'f', 'lit' if c == 'f' else 'cold')):
                    rr = [list(z) for z in rows]; rr[y][x] = rep
                    L2 = analyse(Board([''.join(z) for z in rr]), False)['L']
                    need.append('%s%s %s:%s' % (c, (x, y), what, 'no way' if L2 is None else '%d' % L2))
    print('   each brazier changed: ' + ', '.join(need))
    return b, r


if __name__ == '__main__':
    for name, rows in BOARDS:
        b, r = proof(name, rows)
        if '--trace' in sys.argv: trace(b, r['path'])
