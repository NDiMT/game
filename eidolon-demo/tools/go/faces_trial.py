"""Faces (5/12/2026, the owner: "completely other ideas ... I want the smartest puzzle game").

Theron carved a thousand bodies; a face is what gives a body its soul. The heroine is a soul in marble with no face of
her own: she can wear one face at a time, and the face drives whoever wears it, statues and her alike.

One verb besides walking: a swipe into a statue swaps faces between her and it (she stays where she is and faces it).
After every swipe that is not blocked, each face acts:
- Ione's face (I): nothing moves it; the Faithful come to it; only its wearer may pass the gate.
- the Faithful (F): its wearer steps one place toward Ione's face, wherever it is (the way it is farther first, the
  other if that is shut); it never steps into water, a column, a body or a stone. Stepping onto her, it takes her.
- the Gorgon (G): its wearer's gaze runs straight ahead (the way it last moved or swiped, a statue's own way if it has
  not moved) over slabs and water to the first body or stone: a body with a face turns to stone (her too: she is
  taken); a body with no face is only marble, and the gaze stops at it.
- no face: nothing.
Plates hold the bridges of their letter up while any body or stone stands on them; a bridge that sinks takes what
stands on it. Ione's face turned to stone or sunk is lost, and with it the gate.

cells: '.' slab, '~' water, '#' column, 'S' her start, 'E' the gate, 'a'-'d' plates, 'A'-'D' bridges; statues are
listed with their place, face (I F G or -) and the way they look (U R D L).

usage: python3 -I faces_trial.py      (proves the boards and prints their ways)"""
import random
from collections import deque

DV = {'U': (0, -1), 'R': (1, 0), 'D': (0, 1), 'L': (-1, 0)}
VD = {v: k for k, v in DV.items()}
CW = ['U', 'R', 'D', 'L']
def add(p, v): return (p[0] + v[0], p[1] + v[1])
def sgn(a): return (a > 0) - (a < 0)


class Board:
    def __init__(s, rows, statues, face='U', her='-', name=''):
        s.rows = rows; s.name = name; s.H = len(rows); s.W = len(rows[0])
        s.kind = {}; s.plate = {}; s.bridge = {}
        for y, r in enumerate(rows):
            for x, c in enumerate(r):
                q = (x, y); s.kind[q] = c
                if c == 'S': s.S = q
                if c == 'E': s.E = q
                if c in 'abcd': s.plate[q] = c.upper()
                if c in 'ABCD': s.bridge[q] = c
        s.st0 = tuple(sorted((tuple(p), f, DV[d]) for p, f, d in statues))
        s.face0 = DV[face]; s.her0 = her

    def start(s):
        # (her place, her way, her face, statues ((place, face, way), ...) sorted, stones)
        return (s.S, s.face0, s.her0, s.st0, frozenset())

    def ground(s, q, ups):
        c = s.kind.get(q)
        if c is None: return False
        if c in '.Sabcd': return True
        if c in 'ABCD': return c in ups
        return False

    def ups(s, bodies):
        return {s.plate[q] for q in bodies if q in s.plate}


def settle(b, h, hf, hface, sts, stones, ev):
    """gazes, then bridges, until nothing more follows: (kind, statues, stones, why)"""
    while True:
        bodies = {p: (f, d) for p, f, d in sts}
        # every Gorgon looks along its way to the first body or stone
        hit = set(); her_hit = False
        lookers = [(p, d) for p, f, d in sts if f == 'G'] + ([(h, hf)] if hface == 'G' else [])
        for p0, d in lookers:
            c = p0
            while True:
                c = add(c, d)
                k = b.kind.get(c)
                if k is None or k == '#' or k == 'E' or c in stones: break
                if c == h:
                    if hface != '-': her_hit = True
                    break
                if c in bodies:
                    if bodies[c][0] != '-': hit.add(c)
                    break
        if her_hit: return 'caught', None, None, 'gaze'
        if hit:
            ev.append(('stone', sorted(hit)))
            sts = tuple(x for x in sts if x[0] not in hit); stones = stones | hit; continue
        u = b.ups([h] + [p for p, f, d in sts] + list(stones))
        if h in b.bridge and b.bridge[h] not in u: return 'fell', None, None, 'bridge'
        sunk = {p for p, f, d in sts if p in b.bridge and b.bridge[p] not in u} | {p for p in stones if p in b.bridge and b.bridge[p] not in u}
        if sunk:
            ev.append(('sunk', sorted(sunk)))
            sts = tuple(x for x in sts if x[0] not in sunk); stones = stones - sunk; continue
        return 'ok', sts, stones, None


def step(b, st, dn):
    """one swipe: (kind, new state, events); kind: blocked | move | swap | win | caught | fell"""
    h, hf, hface, sts, stones = st
    d = DV[dn]; q = add(h, d); ev = []
    bodies = {p: (f, w) for p, f, w in sts}
    u0 = b.ups([h] + list(bodies) + list(stones))
    if q in bodies:
        f, w = bodies[q]
        if f == '-' and hface == '-': return 'blocked', None, None
        sts = tuple(sorted((p, hface, ww) if p == q else (p, ff, ww) for p, ff, ww in sts))
        hface = f; nh = h; act = 'swap'; ev.append(('swap', q))
    elif b.kind.get(q) == 'E':
        if hface != 'I': return 'blocked', None, None
        return 'win', None, None
    elif b.ground(q, u0) and q not in stones:
        nh = q; act = 'move'
    else:
        return 'blocked', None, None
    hf = d
    # the Faithful step toward Ione's face
    target = nh if hface == 'I' else next((p for p, f, w in sts if f == 'I'), None)
    if target is not None:
        movers = [(p, 'statue') for p, f, w in sts if f == 'F'] + ([(nh, 'her')] if hface == 'F' else [])
        movers.sort(key=lambda m: (abs(m[0][0] - target[0]) + abs(m[0][1] - target[1]), m[0], m[1]))
        cur = {p: (f, w) for p, f, w in sts}; moved = []
        u = b.ups([nh] + list(cur) + list(stones))
        for m, who in movers:
            if who == 'statue' and m not in cur: continue
            dx, dy = target[0] - m[0], target[1] - m[1]
            tries = [(sgn(dx), 0), (0, sgn(dy))] if abs(dx) >= abs(dy) else [(0, sgn(dy)), (sgn(dx), 0)]
            for t in tries:
                if t == (0, 0): continue
                n = add(m, t)
                if who == 'statue' and n == nh:
                    if hface == 'I': return 'caught', None, ('faithful', m)
                    continue
                if n in cur or n in stones or (who == 'statue' and n == nh) or (who == 'her' and n == nh): continue
                if not b.ground(n, u): continue
                if who == 'statue':
                    f, w = cur.pop(m); cur[n] = (f, t); moved.append((m, n))
                else:
                    nh = n; hf = t; moved.append(('her', n))
                break
        sts = tuple(sorted((p, f, w) for p, (f, w) in cur.items()))
        if moved: ev.append(('moved', moved))
    r, sts2, stones2, why = settle(b, nh, hf, hface, sts, stones, ev)
    if r != 'ok': return r, None, why
    return act, (nh, hf, hface, sts2, stones2), ev


def alive(st):
    """Ione's face still exists somewhere"""
    h, hf, hface, sts, stones = st
    return hface == 'I' or any(f == 'I' for p, f, w in sts)


def analyse(b, cap=2_000_000):
    s0 = b.start(); seen = {s0}; dq = deque([s0]); edges = {}; wins = set()
    while dq:
        s = dq.popleft(); edges[s] = []
        for dn in CW:
            k, n, ev = step(b, s, dn)
            if k == 'win': wins.add(s); edges[s].append((dn, 'win'))
            elif n is not None:
                edges[s].append((dn, n))
                if n not in seen:
                    seen.add(n); dq.append(n)
                    if len(seen) > cap: return dict(cap=True)
    if not wins: return None
    dist = {w: 1 for w in wins}; rev = {}
    for s, l in edges.items():
        for dn, n in l:
            if n != 'win': rev.setdefault(n, []).append(s)
    dq = deque(wins)
    while dq:
        s = dq.popleft()
        for p in rev.get(s, []):
            if p not in dist: dist[p] = dist[s] + 1; dq.append(p)
    if s0 not in dist: return None
    memo = {}
    def cnt(s):
        if s in memo: return memo[s]
        if dist[s] == 1: v = sum(1 for dn, n in edges[s] if n == 'win')
        else: v = sum(cnt(n) for dn, n in edges[s] if n != 'win' and dist.get(n, 10 ** 9) == dist[s] - 1)
        memo[s] = min(v, 99); return memo[s]
    import sys; sys.setrecursionlimit(100000)
    path = []; s = s0
    while True:
        if dist[s] == 1: path.append(next(dn for dn, n in edges[s] if n == 'win')); break
        for dn, n in edges[s]:
            if n != 'win' and dist.get(n, 10 ** 9) == dist[s] - 1: path.append(dn); s = n; break
    dead = sum(1 for s in seen if s not in dist)
    return dict(L=dist[s0], ways=cnt(s0), states=len(seen), dead=dead, path=''.join(path))


def random_player(b, tries=400, swipes=200, seed=1):
    rnd = random.Random(seed); won = 0
    for _ in range(tries):
        st = b.start()
        for _ in range(swipes):
            k, n, _ = step(b, st, rnd.choice(CW))
            if k == 'win': won += 1; break
            if k in ('caught', 'fell'): st = b.start(); continue
            if n is not None: st = n
    return won / tries


def show(b, st):
    h, hf, hface, sts, stones = st
    bodies = {p: (f, w) for p, f, w in sts}
    u = b.ups([h] + list(bodies) + list(stones)); out = []
    for y in range(b.H):
        row = ''
        for x in range(b.W):
            q = (x, y); c = b.kind[q]
            if q == h: ch = '@' + (hface if hface != '-' else ' ')
            elif q in bodies: ch = (bodies[q][0] if bodies[q][0] != '-' else 'o') + '^>v<'[CW.index(VD[bodies[q][1]])]
            elif q in stones: ch = 'X '
            elif c in 'ABCD': ch = (c if c in u else '_') + ' '
            elif c == 'S': ch = '. '
            else: ch = c + ' '
            row += ch + ' '
        out.append(row)
    return '\n'.join(out) + '\n  she faces %s, wears %s' % (VD[hf], hface)


def trace(b, path):
    st = b.start(); print(show(b, st)); print()
    for i, dn in enumerate(path):
        k, n, ev = step(b, st, dn); print(i + 1, dn, k, ev or '')
        if n is None:
            if k == 'blocked': continue
            break
        st = n; print(show(b, st)); print()


BOARDS = [
    dict(name='face', rows=['~~E~~', '~~.~~', '..S..'], statues=[((4, 2), 'I', 'L')]),
    dict(name='gorgon', rows=['~~E~~~', '~~.~~~', '......', '~~.~~~', '~.S.~~'],
         statues=[((0, 2), 'G', 'R'), ((1, 4), 'I', 'R'), ((3, 4), '-', 'U')]),
    dict(name='faithful', rows=['~~~~~E~', '~.....~', '......~', '~.~.~.~', '~.S...~'],
         statues=[((0, 2), 'G', 'R'), ((5, 1), 'F', 'D')], her='I'),
    dict(name='plate', rows=['~~E~~~', '~~AS..', '..a...', '......', '~...~.', '~.....'],
         statues=[((1, 2), 'G', 'R'), ((4, 1), 'F', 'U'), ((0, 2), 'I', 'U')]),
    dict(name='trade', rows=['~E~~~~', '~.~~~~', '..~.~~', '...S~~', '.....~'],
         statues=[((0, 4), 'I', 'L'), ((2, 3), 'F', 'U'), ((1, 3), 'G', 'D')]),
]

if __name__ == '__main__':
    for args in BOARDS:
        b = Board(**args); r = analyse(b)
        if r is None: print(b.name, 'no way'); continue
        print('%-22s %2d swipes, ways %s, %d states (%d dead), random %.1f%%  %s' % (
            b.name, r['L'], r['ways'], r['states'], r['dead'], 100 * random_player(b), r['path']))
