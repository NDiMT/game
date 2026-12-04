"""The Caryatid (a plank puzzle): marble beams between pedestals in the sea; she takes up the beam she crosses.

Rules
- She stands on pedestals ('P', 'S', 'G'). Beams lie straight between two pedestals in a row or a column with only water
  between them (a beam's length is how far apart they are).
- Swipe along a beam from her pedestal: she walks across it (one swipe). If her hands are empty she takes the beam up
  behind her (she carries it now); if she carries one, the beam she walks over stays.
- Swipe where no beam goes, carrying a beam of length L: if a pedestal stands exactly L away that way, with open water
  between (no pedestal, rock or other beam across it), she lays the beam there (she does not move).
- Otherwise nothing. Reaching 'G' wins. No other loss; a board is lost when the ring can no longer be reached.
cells: '~' sea, '#' rock, 'P' pedestal, 'S' start, 'G' ring; beams given as ((x1,y1),(x2,y2)).
"""
from collections import deque
D4 = {(1, 0): 'R', (-1, 0): 'L', (0, 1): 'D', (0, -1): 'U'}


class Board:
    def __init__(s, rows, beams):
        s.rows = rows; s.H = len(rows); s.W = len(rows[0]); s.ped = set(); s.rock = set()
        for y, r in enumerate(rows):
            for x, c in enumerate(r):
                if c in 'PSG': s.ped.add((x, y))
                if c == '#': s.rock.add((x, y))
                if c == 'S': s.S = (x, y)
                if c == 'G': s.G = (x, y)
        s.beams0 = frozenset(tuple(sorted(b)) for b in beams)
        for a, b in s.beams0: assert a in s.ped and b in s.ped


def cells_between(a, b):
    (x1, y1), (x2, y2) = a, b
    if x1 == x2: return [(x1, y) for y in range(min(y1, y2) + 1, max(y1, y2))]
    return [(x, y1) for x in range(min(x1, x2) + 1, max(x1, x2))]


def move(bd, st, d):
    p, beams, hold = st
    # a beam from p that way?
    for bm in beams:
        if p in bm:
            o = bm[1] if bm[0] == p else bm[0]
            dx, dy = o[0] - p[0], o[1] - p[1]
            if (dx and dy) or (dx > 0) - (dx < 0) != d[0] or (dy > 0) - (dy < 0) != d[1]: continue
            if o == bd.G: return 'win', None, None
            if hold == 0:
                L = abs(dx) + abs(dy)
                return 'move', (o, beams - {bm}, L), 'cross and take'
            return 'move', (o, beams, hold), 'cross'
    if hold:
        q = (p[0] + d[0] * hold, p[1] + d[1] * hold)
        if q not in bd.ped: return 'blocked', None, None
        mid = cells_between(p, q)
        if any(c in bd.ped or c in bd.rock for c in mid): return 'blocked', None, None
        used = set()
        for bm in beams: used.update(cells_between(*bm))
        if any(c in used for c in mid): return 'blocked', None, None
        nb = tuple(sorted((p, q)))
        if nb in beams: return 'blocked', None, None
        return 'move', (p, beams | {nb}, 0), 'lay'
    return 'blocked', None, None


def analyse(bd):
    s0 = (bd.S, bd.beams0, 0); seen = {s0}; dq = deque([s0]); edges = {}; wins = set()
    while dq:
        s = dq.popleft(); edges[s] = []
        for d in D4:
            k, n, _ = move(bd, s, d)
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
    return dict(L=dist[s0], ways=cnt(s0), states=len(seen), dead=dead, path=path)


def trace(bd, path):
    st = (bd.S, bd.beams0, 0); out = []
    for i, d in enumerate(path):
        k, n, ev = move(bd, st, d); out.append('%d %s %s %s' % (i + 1, D4[d], k, ev or ''))
        if k == 'win': break
        st = n; out.append('   at %s carrying %s beams %s' % (st[0], st[2], sorted(st[1])))
    return '\n'.join(out)
