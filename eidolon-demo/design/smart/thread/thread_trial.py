"""Ariadne's thread (5/12): one line laid as she goes.

Her: one place a swipe. Her thread is tied to a bronze pin at her start, and every place she leaves keeps the thread
lying on it. She cannot step onto thread, except back onto the place she just came from: that winds the last stretch
up (a swipe like any other).

The thread is a wall for everything: for her, and for the Minotaur, a bull-headed bronze statue that after each of her
swipes takes two steps toward her (each step the way it is farther first, the other if that is shut; equal, along x
first); never onto thread, water or a column. A step onto her takes her (start again).

The thread is a weight: lying on a plate it holds the bridges of the plate's letter up, as a body would (hers, or the
Minotaur's). A bridge that sinks takes what stands on it: her (start again), the Minotaur (gone for good). Thread lying
on a sinking bridge is cut there: the stretch between the pin and the cut stays where it lies for good (a wall, a
weight), and she can no longer wind back past the cut.

The gate: the ring G. If the board has a heart (H), the gate stays shut until she has stood in the heart (Theseus: in
to the heart of the labyrinth and back out).

cells: 'o' slab, 'S' her start (the pin), 'G' the gate's ring, 'H' the heart's ring, '~' water, '#' column,
'M' the Minotaur (on a slab), 'a' 'b' plates, 'A' 'B' bridges (up while a plate of their letter is held).

usage: python3 -I thread_trial.py [board id ...] [v]     (proves the boards in boards.json; v prints each way step by step)
(build.py proves boards_src.json and writes boards.json and the page; proofs.py adds what each rule does for a board)"""
import json, os, random, sys
from collections import deque

DV = {'U': (0, -1), 'R': (1, 0), 'D': (0, 1), 'L': (-1, 0)}
def add(p, v): return (p[0] + v[0], p[1] + v[1])
def sgn(a): return (a > 0) - (a < 0)


class Board:
    def __init__(s, rows, name=''):
        s.fence = True; s.weight = True; s.bullweight = True      # rule switches, only for testing what a board needs
        s.name = name; s.rows = rows; s.W = len(rows[0]); s.H = len(rows)
        s.kind = {}; s.plate = {}; s.bridge = {}; s.M = None; s.Hrt = None; s.G = None
        for y, r in enumerate(rows):
            assert len(r) == s.W, (name, r)
            for x, c in enumerate(r):
                q = (x, y); s.kind[q] = c
                if c == 'S': s.S = q
                if c == 'G': s.G = q
                if c == 'H': s.Hrt = q
                if c == 'M': s.M = q
                if c in 'ab': s.plate[q] = c.upper()
                if c in 'AB': s.bridge[q] = c
        if s.G is None: s.G = s.S      # no ring: the gate is at the pin (Theseus: in to the heart, back out by the thread)

    def start(s):      # (live path from its root to her, loose thread, the Minotaur or None, the heart reached)
        return ((s.S,), frozenset(), s.M, s.Hrt is None)

    def ups(s, path, loose, m):
        held = (set(path) | loose) if s.weight else {path[-1]}
        if m is not None and s.bullweight: held.add(m)
        return {s.plate[q] for q in held if q in s.plate}

    def ground(s, q, up):      # a place feet can stand on (thread and bodies aside)
        c = s.kind.get(q)
        if c is None or c in '~#': return False
        if c in 'AB': return c in up
        return True

    def sink(s, path, loose, m):
        """bridges whose plates are no longer held: what stands on them goes down, thread on them is cut.
        returns (fell, path, loose, m, events)"""
        up = s.ups(path, loose, m); ev = []
        down = {q for q in s.bridge if s.bridge[q] not in up}
        if not down: return False, path, loose, m, ev
        if path[-1] in down: return True, path, loose, m, [('fell', path[-1])]
        if m is not None and m in down: ev.append(('drown', m)); m = None
        cut = [i for i, q in enumerate(path) if q in down]
        if cut:
            i = max(cut)
            ev.append(('cut', path[i]))
            loose = frozenset((set(loose) | set(path[:i])) - down)
            path = path[i + 1:]
        if loose & down:
            ev.append(('lost', tuple(sorted(loose & down)))); loose = frozenset(loose - down)
        # nothing a sinking bridge does changes what holds a plate (plates are not bridges, and thread stays on them)
        return False, path, loose, m, ev

    def step(s, st, d):
        """one swipe. returns (kind, new state, events): kind in none | step | wind | win | caught | fell"""
        path, loose, m, heart = st
        h = path[-1]; q = add(h, DV[d]); ev = []
        up = s.ups(path, loose, m)
        if len(path) > 1 and q == path[-2] and q != m:
            path = path[:-1]; kind = 'wind'
        elif q in path or q in loose or q == m or not s.ground(q, up):
            return 'none', None, []
        else:
            path = path + (q,); kind = 'step'
        fell, path, loose, m, e = s.sink(path, loose, m); ev += e
        if fell: return 'fell', None, ev
        h = path[-1]
        if h == s.Hrt and not heart: heart = True; ev.append(('heart', h))
        if h == s.G and heart: return 'win', None, ev
        # the Minotaur: two steps toward her
        if m is not None:
            trail = [m]
            for _ in range(2):
                dx, dy = h[0] - m[0], h[1] - m[1]
                tries = [(sgn(dx), 0), (0, sgn(dy))] if abs(dx) >= abs(dy) else [(0, sgn(dy)), (sgn(dx), 0)]
                up = s.ups(path, loose, m); moved = False
                for t in tries:
                    if t == (0, 0): continue
                    n = add(m, t)
                    if n == h: ev.append(('bull', tuple(trail + [n]))); return 'caught', None, ev
                    if s.fence and (n in path or n in loose): ev.append(('fenced', n)); continue
                    if not s.ground(n, up): continue
                    m = n; trail.append(n); moved = True
                    fell, path, loose, m, e = s.sink(path, loose, m)
                    if fell: ev.append(('bull', tuple(trail))); ev += e; return 'fell', None, ev
                    ev += e
                    break
                if not moved or m is None: break
            if len(trail) > 1: ev.insert(0, ('bull', tuple(trail)))
        return kind, (path, loose, m, heart), ev


def sig(st):
    path, loose, m, heart = st
    k = lambda p: '%d,%d' % p
    return ' '.join([';'.join(k(p) for p in path), ';'.join(sorted(k(p) for p in loose)) or '-', k(m) if m else '-', '1' if heart else '0'])


def simulate(b, moves):
    st = b.start()
    for n, d in enumerate(moves):
        kind, nst, ev = b.step(st, d)
        if kind in ('win', 'caught', 'fell'): return '%s %d' % (kind, n)
        if nst is not None: st = nst
    return sig(st)


def solve(b, limit=4_000_000):
    """BFS over every state: the shortest way, how many shortest ways, the states and the dead ones"""
    s0 = b.start(); dist = {s0: 0}; ways = {s0: 1}; par = {s0: None}; order = [s0]; edges = {}
    q = deque([s0]); win_d = None; win_n = 0; win_par = []
    while q:
        st = q.popleft(); d0 = dist[st]
        if win_d is not None and d0 >= win_d: continue
        out = []
        for dn in 'URDL':
            kind, nst, ev = b.step(st, dn)
            if kind == 'none': continue
            if kind == 'win':
                out.append(('W', dn))
                if win_d is None: win_d = d0 + 1
                if d0 + 1 == win_d: win_n += ways[st]; win_par.append((st, dn))
                continue
            if kind in ('caught', 'fell'): out.append(('X', dn)); continue
            out.append((nst, dn))
            if nst not in dist:
                dist[nst] = d0 + 1; ways[nst] = ways[st]; par[nst] = (st, dn); order.append(nst); q.append(nst)
                if len(dist) > limit: raise RuntimeError('too many states')
            elif dist[nst] == d0 + 1: ways[nst] += ways[st]
        edges[st] = out
    if win_d is None: return None
    st, dn = win_par[0]; way = [dn]
    while par[st] is not None: st, d = par[st]; way.append(d)
    return dict(way=''.join(reversed(way)), n=win_d, ways=win_n)


def explore(b, limit=4_000_000):
    """every state reachable, and which of them can still win (dead = cannot)"""
    s0 = b.start(); seen = {s0}; q = deque([s0]); succ = {}; wins = set(); losses = 0
    while q:
        st = q.popleft(); out = []
        for dn in 'URDL':
            kind, nst, ev = b.step(st, dn)
            if kind == 'win': wins.add(st); continue
            if kind in ('caught', 'fell'): losses += 1; continue
            if kind == 'none': continue
            out.append(nst)
            if nst not in seen:
                seen.add(nst); q.append(nst)
                if len(seen) > limit: raise RuntimeError('too many states')
        succ[st] = out
    pred = {}
    for a, outs in succ.items():
        for c in outs: pred.setdefault(c, []).append(a)
    good = set(wins); q = deque(wins)
    while q:
        c = q.popleft()
        for a in pred.get(c, []):
            if a not in good: good.add(a); q.append(a)
    return dict(states=len(seen), alive=len(good), dead=len(seen) - len(good), drown=sum(1 for s in seen if s[2] is None and b.M),
                cuts=sum(1 for s in seen if s[1]))


def random_player(b, tries=400, swipes=200, seed=1):
    rnd = random.Random(seed); won = 0
    for _ in range(tries):
        st = b.start()
        for _ in range(swipes):
            kind, nst, ev = b.step(st, rnd.choice('URDL'))
            if kind == 'win': won += 1; break
            if kind in ('caught', 'fell'): break
            if nst is not None: st = nst
    return won


def show(b, st):
    path, loose, m, heart = st; out = []
    for y in range(b.H):
        r = ''
        for x in range(b.W):
            q = (x, y); c = b.kind[q]
            if q == path[-1]: r += '@'
            elif q == m: r += 'M'
            elif q in path: r += '+'
            elif q in loose: r += 'x'
            elif c == 'M': r += 'o'
            elif c in 'AB' and c not in b.ups(path, loose, m): r += '_'
            else: r += c
        out.append(r)
    return out


def trace(b, way):
    st = b.start(); frames = [show(b, st)]
    for d in way:
        kind, st2, ev = b.step(st, d)
        if st2 is not None: st = st2
        frames.append(show(b, st) if st2 else ['  %s' % kind])
    return frames


BOARDS = json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'boards.json'))) if __name__ == '__main__' else None


if __name__ == '__main__':
    import os
    names = sys.argv[1:]
    for bd in BOARDS:
        if names and bd['id'] not in names: continue
        b = Board(bd['rows'], bd['name'])
        r = solve(b); e = explore(b)
        print('%s (%s): %s' % (bd['id'], bd['name'], r))
        print('   states %(states)d, alive %(alive)d, dead %(dead)d, Minotaur drowned in %(drown)d, cut in %(cuts)d' % e)
        print('   random player (200 swipes): %d / 400' % random_player(b))
        if r and 'v' in names:
            for i, fr in enumerate(trace(b, r['way'])):
                print('   ', i, r['way'][i - 1] if i else ' ', ' '.join(fr))
