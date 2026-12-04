"""The Chisel: carve down to climb up.

The level is uncut marble in blocks stacked to heights (1 to 5) over the sea. She steps to a place one block higher,
as high or one lower; never down two or more (marble breaks). A swipe into a place two or more blocks higher than hers
strikes it with the chisel: its top block breaks off into the sea (one block lower). She does not move. Nothing is ever
put back.

cells: '~' sea, a digit a stack of that many blocks, then the board's start and gate given as (x, y).

usage: python3 -I chisel_trial.py   (proves the boards, prints their ways and a trace of the first)"""
from collections import deque
import sys

D4 = {(1, 0): 'R', (-1, 0): 'L', (0, 1): 'D', (0, -1): 'U'}


class Board:
    def __init__(s, rows, S, E):
        s.rows = rows; s.H = len(rows); s.W = len(rows[0]); s.S = S; s.E = E
        s.h0 = {}
        for y, r in enumerate(rows):
            assert len(r) == s.W, r
            for x, c in enumerate(r):
                if c != '~': s.h0[(x, y)] = int(c)
        # places that can ever be struck: three or more blocks (she stands on one or more), never the gate
        s.carv = sorted(q for q, h in s.h0.items() if h >= 3 and q != E)
        s.ci = {q: i for i, q in enumerate(s.carv)}

    def height(s, q, hs):
        i = s.ci.get(q)
        return hs[i] if i is not None else s.h0.get(q, 0)


def move(b, st, d):
    p, hs = st
    q = (p[0] + d[0], p[1] + d[1])
    H = b.height(q, hs)
    if H == 0: return 'blocked', None
    h = b.height(p, hs)
    if abs(H - h) <= 1:
        if q == b.E: return 'win', None
        return 'move', (q, hs)
    if H >= h + 2 and q in b.ci:
        i = b.ci[q]; l = list(hs); l[i] -= 1
        return 'strike', (p, tuple(l))
    return 'blocked', None


def analyse(b):
    s0 = (b.S, tuple(b.h0[q] for q in b.carv)); seen = {s0}; dq = deque([s0]); edges = {}; wins = set()
    while dq:
        s = dq.popleft(); edges[s] = []
        for d in D4:
            kind, n = move(b, s, d)
            if kind == 'win': wins.add(s); edges[s].append((d, 'win'))
            elif kind in ('move', 'strike'):
                edges[s].append((d, n))
                if n not in seen: seen.add(n); dq.append(n)
    if not wins: return dict(L=None, states=len(seen), dead=len(seen))
    dist = {w: 1 for w in wins}; rev = {}
    for s, l in edges.items():
        for d, n in l:
            if n != 'win': rev.setdefault(n, []).append(s)
    dq = deque(wins)
    while dq:
        s = dq.popleft()
        for p in rev.get(s, []):
            if p not in dist: dist[p] = dist[s] + 1; dq.append(p)
    if s0 not in dist: return dict(L=None, states=len(seen), dead=len(seen))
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
    dead = sum(1 for s in seen if s not in dist)
    strikes = 0; st = s0
    for d in path[:-1]:
        k, st = move(b, st, d); strikes += k == 'strike'
    return dict(L=dist[s0], ways=cnt(s0), states=len(seen), dead=dead, path=path, strikes=strikes)


def show(b, st):
    p, hs = st; out = []
    for y in range(b.H):
        row = ''
        for x in range(b.W):
            q = (x, y); h = b.height(q, hs)
            ch = '~' if h == 0 else str(h)
            if q == p: ch = '@' + ch
            elif q == b.E: ch = '$' + ch
            else: ch = ' ' + ch
            row += ch + ' '
        out.append(row.rstrip())
    return '\n'.join(out)


def trace(b, path):
    st = (b.S, tuple(b.h0[q] for q in b.carv)); print(show(b, st)); print()
    for i, d in enumerate(path):
        k, n = move(b, st, d); print('%d %s %s' % (i + 1, D4[d], k))
        if k not in ('move', 'strike'): break
        st = n
        if k == 'strike': print(show(b, st)); print()
    print()


def random_player(b, tries=400, swipes=150, seed=1):
    import random
    rnd = random.Random(seed); wins = 0; dirs = list(D4)
    for t in range(tries):
        st = (b.S, tuple(b.h0[q] for q in b.carv))
        for i in range(swipes):
            k, n = move(b, st, rnd.choice(dirs))
            if k == 'win': wins += 1; break
            if n is not None: st = n
    return wins / tries


# boards 2 and 3 are turned (a half turn, a quarter turn) from how they were found, so that the game's eye sees them
# with her in front of the tall stacks at the start (orient.py); the puzzles are the same
# the Quarry of the Colossus: two hand-laid boards, then one found by annealing (scored for one way, strikes on several
# blocks, at most two strikes running, no step back, few blocks): a pit she must go all the way round
BOARDS = [
    ('1 carve down to climb', ['133'], (0, 0), (2, 0)),
    ('2 leave it whole', ['541', '~52'], (2, 0), (0, 0)),
    ('3 round the pit', ['541', '353', '1~4', '242'], (2, 0), (1, 1)),
    ('4 the shoulder', ['43131', '55421', '113~~'], (1, 2), (1, 1)),
]

if __name__ == '__main__':
    for name, rows, S, E in BOARDS:
        b = Board(rows, S, E); r = analyse(b)
        if r['L'] is None: print(name, 'no way', r); continue
        print('%-26s %2d swipes %-18s %d strikes, shortest ways %d, %3d states, %3d dead, random player %.1f%%' % (
            name, r['L'], ''.join(D4[d] for d in r['path']), r['strikes'], r['ways'], r['states'], r['dead'],
            100 * random_player(b)))
    if len(sys.argv) > 1:
        name, rows, S, E = BOARDS[int(sys.argv[1])]; b = Board(rows, S, E); trace(b, analyse(b)['path'])
