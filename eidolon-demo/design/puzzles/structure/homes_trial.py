"""The Quarry of Ione: every stone has two homes.

Each lettered stone has exactly two homes on the board: its bed and its seat. It lies in one of them (that cell is
floor); the other is an empty hole (not walkable). A swipe into an empty home calls its stone: the stone leaves its
other home (which becomes a hole) and fills this one, she does not move. She can never call the stone she stands on.
Otherwise a swipe moves her one place, onto floor, a filled home, or the gate (the win).

cells: '.' floor, '~' sea, '#' rock (high, never walkable), 'S' start (floor), 'G' gate,
       'A'..'Z' a home holding its stone, 'a'..'z' the stone's empty home (one capital and one small per letter).

usage: python3 -I homes_trial.py        proves the boards, prints their ways and a trace of the first
"""
from collections import deque
import sys
D4 = {(1, 0): 'R', (-1, 0): 'L', (0, 1): 'D', (0, -1): 'U'}
DV = {v: k for k, v in D4.items()}


class Board:
    def __init__(s, rows):
        s.rows = rows; s.H = len(rows); s.W = len(rows[0])
        s.floor = set(); s.homes = {}; full = {}
        for y, r in enumerate(rows):
            assert len(r) == s.W, r
            for x, c in enumerate(r):
                q = (x, y)
                if c in '.S': s.floor.add(q)
                if c == 'S': s.S = q
                if c == 'G': s.G = q
                if c.isalpha() and c not in 'SG':
                    L = c.upper(); s.homes.setdefault(L, []).append(q)
                    if c.isupper(): full[L] = q
        s.letters = sorted(s.homes)
        for L in s.letters: assert len(s.homes[L]) == 2 and L in full, L
        s.home_of = {q: L for L in s.letters for q in s.homes[L]}
        s.full0 = tuple(full[L] for L in s.letters)      # where each stone lies at the start

    def start(s): return (s.S, s.full0)


def move(b, st, d):
    """one swipe: (kind, new state, event); kind: blocked | move | call | win"""
    p, full = st
    q = (p[0] + d[0], p[1] + d[1])
    if q == b.G: return 'win', None, None
    if q in b.floor or q in full: return 'move', (q, full), None
    L = b.home_of.get(q)
    if L is None: return 'blocked', None, None                    # sea, rock, off the board
    i = b.letters.index(L)
    if full[i] == p: return 'blocked', None, 'under her'           # the stone she stands on stays
    nf = full[:i] + (q,) + full[i + 1:]
    return 'call', (p, nf), L


def analyse(b, count=True):
    s0 = b.start(); seen = {s0}; dq = deque([s0]); edges = {}; wins = set()
    while dq:
        s = dq.popleft(); edges[s] = []
        for d in D4:
            kind, n, ev = move(b, s, d)
            if kind == 'win': wins.add(s); edges[s].append((d, 'win'))
            elif kind in ('move', 'call'):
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
    calls = sum(1 for i in range(len(path) - 1) if False)
    return dict(L=dist[s0], ways=cnt(s0) if count else None, states=len(seen), dead=len(dead), path=path,
                dist=dist, edges=edges, seen=seen, deadset=dead)


def show(b, st):
    p, full = st; out = []
    for y in range(b.H):
        row = ''
        for x in range(b.W):
            q = (x, y)
            if q == p: ch = '@'
            elif q == b.G: ch = 'G'
            elif q in b.home_of:
                L = b.home_of[q]; ch = L if full[b.letters.index(L)] == q else L.lower()
            else: ch = b.rows[y][x].replace('S', '.')
            row += ch + ' '
        out.append(row.rstrip())
    return '\n'.join(out)


def trace(b, path):
    st = b.start(); print(show(b, st)); print()
    for i, d in enumerate(path):
        k, n, ev = move(b, st, d)
        print('%d %s %s%s' % (i + 1, D4[d], k, (' ' + ev) if ev else ''))
        if k == 'win': break
        st = n; print(show(b, st)); print()


def random_player(b, tries=400, swipes=150, seed=1):
    import random
    rnd = random.Random(seed); wins = 0
    for t in range(tries):
        st = b.start()
        for i in range(swipes):
            d = rnd.choice(list(D4)); k, n, ev = move(b, st, d)
            if k == 'win': wins += 1; break
            if n: st = n
    return wins


def report(name, rows, show_trace=False):
    b = Board(rows); r = analyse(b)
    if r['L'] is None:
        print('%s: NO WAY (%d states)' % (name, r['states'])); return r
    calls = []; st = b.start()
    for d in r['path']:
        k, n, ev = move(b, st, d)
        if k == 'call': calls.append(ev)
        if n: st = n
    print('%s: %d swipes (%s), ways %s, %d states reachable, %d dead (no way to the gate from them), calls %s, '
          'random player %d/400' % (name, r['L'], ''.join(D4[d] for d in r['path']), r['ways'], r['states'], r['dead'],
                                    ''.join(calls), random_player(b)))
    if show_trace: trace(b, r['path'])
    return r


BOARDS = [
    # 1 the bed: a hole calls its stone (the stone rises from its bed beside her and flies into the gap)
    ('the bed', ['~G~', '~a~', 'A.S']),
    # 2 under her feet: she stands on the very stone the gap needs; she must reach the hole from elsewhere
    ('under her feet', ['~G~~', '~a.~', '~A.~', '~S~~']),
    # 3 behind becomes ahead: the stone she has just crossed is called on before her
    ('behind becomes ahead', ['~~~G', '~~~a', 'S.A.']),
    # 4 the lent threshold: the gate's own threshold (C) must be borrowed to climb the quarry face and called back
    #   at the top; A and B each go there and back (found by a search, then every rock cut away: it stays one way)
    ('the lent threshold', ['~~~~G~', 'c.A~C.', '.~.~~.', 'a~b.~.', 'S~~B..']),
]

if __name__ == '__main__':
    for name, rows in BOARDS: report(name, rows, show_trace='-v' in sys.argv)
