"""The Wake ("the day without a wave"): a sliding puzzle on the goddess's stilled sea.

Rules
- Still water ('~') is glass: swiped onto it, she glides on and on in that direction.
- She stops: ON a slab she glides onto ('o', 'S', 'G'); or on the glass just BEFORE a rock/column ('#') or rough water.
- Her wake breaks the glass: every water cell she glides over, or stands on and leaves, becomes rough water ('x')
  for good. Rough water stops her as stone does, and she cannot step onto it.
- On slabs she walks one place a swipe, as in every level.
- She will not set off on a glide that nothing would stop (it would carry her out into the open sea past the board's
  edge): that swipe does nothing, as walking into the sea does nothing in the other levels.
- Reaching the gate's ring 'G' wins. There is no other way to lose: a board is lost only when the ring can no longer be
  reached (a dead state), which the game shows by the ring dimming (and an undo).

cells: '#' rock or column, '~' still water, 'x' rough water, 'o' slab, 'S' her start (slab), 'G' the ring (slab).
usage: python3 -I wake_trial.py
"""
from collections import deque
import random

D4 = {(1, 0): 'R', (-1, 0): 'L', (0, 1): 'D', (0, -1): 'U'}
DV = {v: k for k, v in D4.items()}


class Board:
    def __init__(s, rows):
        s.rows = rows; s.H = len(rows); s.W = len(rows[0])
        s.water = {}; s.slab = set(); s.rock = set(); rough0 = 0
        for y, r in enumerate(rows):
            assert len(r) == s.W, rows
            for x, c in enumerate(r):
                q = (x, y)
                if c in '~x':
                    s.water[q] = len(s.water)
                    if c == 'x': rough0 |= 1 << s.water[q]
                elif c in 'oSG': s.slab.add(q)
                elif c == '#': s.rock.add(q)
                else: raise ValueError(c)
                if c == 'S': s.S = q
                if c == 'G': s.G = q
        s.rough0 = rough0

    def inside(s, q): return 0 <= q[0] < s.W and 0 <= q[1] < s.H


def move(b, st, d):
    """one swipe -> (kind, new state, info). kind: blocked | step | glide | win"""
    p, rough = st
    q = (p[0] + d[0], p[1] + d[1])
    if not b.inside(q) or q in b.rock: return 'blocked', None, None
    def still(c): return c in b.water and not (rough >> b.water[c]) & 1
    if q in b.water and not still(q): return 'blocked', None, None
    nr = rough
    if p in b.water: nr |= 1 << b.water[p]            # she leaves the glass she stood on: it breaks
    if q in b.slab:
        return ('win' if q == b.G else 'step'), (q, nr), None
    # glide
    cur = q; passed = [q]
    while True:
        n = (cur[0] + d[0], cur[1] + d[1])
        if not b.inside(n): return 'blocked', None, 'open sea'    # nothing would stop her: she won't set off
        if still(n): cur = n; passed.append(n); continue
        break
    if n in b.slab:                                     # glides up onto the slab
        for c in passed: nr |= 1 << b.water[c]
        return ('win' if n == b.G else 'glide'), (n, nr), 'onto slab'
    for c in passed[:-1]: nr |= 1 << b.water[c]         # stops on the glass before rock / rough water
    return 'glide', (cur, nr), 'stopped by ' + ('rock' if n in b.rock else 'wake' if n in b.water else '?')


def analyse(b):
    s0 = (b.S, b.rough0); seen = {s0}; dq = deque([s0]); edges = {}; wins = set()
    while dq:
        s = dq.popleft(); edges[s] = []
        for d in D4:
            k, n, _ = move(b, s, d)
            if k == 'win': wins.add(s); edges[s].append((d, 'win'))
            elif k in ('step', 'glide'):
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
    dead = [s for s in seen if s not in dist]
    # 'one way' in the stricter sense: every winning way, of any length, that never repeats a state, is the same
    # sequence of glides once walking about on a slab island is folded away (counted below by simple paths, capped)
    return dict(L=dist[s0], ways=cnt(s0), states=len(seen), dead=len(dead), path=path, dist=dist, edges=edges,
                s0=s0, deadset=set(dead))


def all_wins(b, cap=200000, maxlen=60):
    """every winning swipe string that never revisits a state (capped): to see whether the shortest way is the only
    idea or one of many"""
    s0 = (b.S, b.rough0); out = []; n = [0]
    def rec(s, seen, path):
        if n[0] > cap or len(path) > maxlen: return
        for d in D4:
            k, nx, _ = move(b, s, d)
            if k == 'win': out.append(path + [d]); continue
            if k in ('step', 'glide') and nx not in seen:
                n[0] += 1; seen.add(nx); rec(nx, seen, path + [d]); seen.discard(nx)
    rec(s0, {s0}, [])
    return out, n[0] > cap


def random_player(b, tries=2000, swipes=60, seed=1):
    """a player swiping at random (only swipes that do something): how often does she come through?"""
    rnd = random.Random(seed); won = 0
    for _ in range(tries):
        s = (b.S, b.rough0)
        for _ in range(swipes):
            opts = []
            for d in D4:
                k, n, _ = move(b, s, d)
                if k != 'blocked': opts.append((k, n))
            if not opts: break
            k, n = rnd.choice(opts)
            if k == 'win': won += 1; break
            s = n
    return won / tries


def show(b, st):
    p, rough = st; out = []
    for y in range(b.H):
        row = ''
        for x in range(b.W):
            q = (x, y)
            if q == p: ch = '@'
            elif q in b.water: ch = 'x' if (rough >> b.water[q]) & 1 else '~'
            else: ch = b.rows[y][x].replace('S', 'o')
            row += ch + ' '
        out.append('   ' + row)
    return '\n'.join(out)


def trace(b, path):
    st = (b.S, b.rough0); lines = [show(b, st), '']
    for i, d in enumerate(path):
        k, n, info = move(b, st, d)
        lines.append('%d %s  %s %s' % (i + 1, D4[d], k, info or ''))
        if k == 'win': break
        st = n; lines.append(show(b, st)); lines.append('')
    return '\n'.join(lines)


def glide_kinds(b, path):
    st = (b.S, b.rough0); kinds = []
    for d in path:
        k, n, info = move(b, st, d); kinds.append(info or k)
        if k == 'win': break
        st = n
    return kinds


BOARDS = []

if __name__ == '__main__':
    import sys
    for name, rows in BOARDS:
        b = Board(rows); r = analyse(b)
        print(name, r['L'], ''.join(D4[d] for d in r['path']), r['ways'], r['states'], r['dead'])
