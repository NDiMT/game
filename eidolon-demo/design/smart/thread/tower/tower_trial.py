"""Ariadne's thread as one tower (5/12): the thread's rules over the floors of a labyrinth tower.

Her: one place a swipe; a stair is one swipe up or down between its foot and its head. Her thread is tied to the bronze
pin at the tower's foot and stays on every place she leaves, on every floor and on the stairs. She cannot step onto
thread, except back onto the place she just came from (winding it up, a swipe).

The thread is a wall for everything and a weight: lying on a plate it holds the bridges of the plate's letter up,
wherever they are in the tower. A bridge that sinks takes what stands on it; thread on it is cut there (the stretch
between the pin and the cut stays for good, and she can no longer wind back past the cut).

The Minotaur lives on one floor and never takes a stair. He moves only while she is on his floor (the one small rule
the tower adds): after each of her swipes there, two steps toward her, each the way he is farther first, the other if
that is shut (equal: along x first); never onto thread, water, a column or a sunk bridge. A step onto her takes her.
While she is on another floor he waits where she left him.

The heart (H) is at the summit; the gate is the pin itself, shut until she has stood in the heart: she leaves the tower
by winding the whole thread back down to the pin.

cells: 'o' slab, 'S' the pin, 'H' the heart, '~' nothing (sea or air), '#' column, 'M' the Minotaur (on a slab),
'a'-'d' plates, 'A'-'D' bridges (up while a plate of their letter is held).

usage: python3 -I tower_trial.py [v]     (proves the tower in tower.json; v prints the way step by step)"""
import json, os, random, sys
from collections import deque

DV = {'U': (0, -1), 'R': (1, 0), 'D': (0, 1), 'L': (-1, 0)}
VD = {v: k for k, v in DV.items()}
def add(p, v): return (p[0] + v[0], p[1] + v[1])
def sgn(a): return (a > 0) - (a < 0)


class Tower:
    def __init__(s, T):
        s.T = T; s.F = T['floors']; s.kind = {}; s.floorOf = {}; s.plate = {}; s.bridge = {}; s.M = None; s.Hrt = None
        for fi, F in enumerate(s.F):
            ox, oy = F['at']
            for y, r in enumerate(F['rows']):
                for x, c in enumerate(r):
                    if c == '~': continue
                    q = (ox + x, oy + y); assert q not in s.kind, ('two floors on', q)
                    s.kind[q] = c; s.floorOf[q] = fi
                    if c == 'S': s.S = q
                    if c == 'H': s.Hrt = q
                    if c == 'M': s.M = q
                    if c in 'abcd': s.plate[q] = c.upper()
                    if c in 'ABCD': s.bridge[q] = c
        s.stairs = {}
        for foot, d, head in T['stairs']:
            foot, head = tuple(foot), tuple(head); v = DV[d]
            assert s.floorOf[foot] != s.floorOf[head] and add(foot, v) == head, ('a stair joins two floors, side by side', foot, head)
            s.stairs[(foot, d)] = head; s.stairs[(head, VD[(-v[0], -v[1])])] = foot
        s.G = s.S
        s.fence = True; s.weight = True; s.cut_links = set(T.get('cut', []))      # switches, only for proving what a link does

    def start(s):      # (live path from its root to her, the cut stretch, the Minotaur or None, the heart reached)
        return ((s.S,), frozenset(), s.M, False)

    def ups(s, path, loose, m):
        held = (set(path) | loose) if s.weight else {path[-1]}
        if m is not None: held.add(m)
        u = set()
        for q in held:
            if q in s.plate:
                L = s.plate[q]
                if (s.floorOf[q], L) in s.cut_links: continue      # a link cut for a proof: this plate holds nothing
                u.add(L)
        return u

    def ground(s, q, up):
        c = s.kind.get(q)
        if c is None or c == '#': return False
        if c in 'ABCD': return c in up
        return True

    def target(s, h, d):      # where a swipe leads: up or down a stair, or a place on the same floor
        if (h, d) in s.stairs: return s.stairs[(h, d)]
        q = add(h, DV[d])
        return q if s.floorOf.get(q) == s.floorOf[h] else None

    def sink(s, path, loose, m):
        up = s.ups(path, loose, m); ev = []
        down = {q for q in s.bridge if s.bridge[q] not in up}
        if not down: return False, path, loose, m, ev
        if path[-1] in down: return True, path, loose, m, [('fell', path[-1])]
        if m is not None and m in down: ev.append(('drown', m)); m = None
        cut = [i for i, q in enumerate(path) if q in down]
        if cut:
            i = max(cut); ev.append(('cut', path[i]))
            loose = frozenset((set(loose) | set(path[:i])) - down); path = path[i + 1:]
        if loose & down: ev.append(('lost', tuple(sorted(loose & down)))); loose = frozenset(loose - down)
        return False, path, loose, m, ev

    def step(s, st, d):
        path, loose, m, heart = st
        h = path[-1]; q = s.target(h, d); ev = []
        if q is None: return 'none', None, []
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
        if m is not None and s.floorOf[m] == s.floorOf[h]:
            trail = [m]; fm = s.floorOf[m]
            for _ in range(2):
                dx, dy = h[0] - m[0], h[1] - m[1]
                tries = [(sgn(dx), 0), (0, sgn(dy))] if abs(dx) >= abs(dy) else [(0, sgn(dy)), (sgn(dx), 0)]
                up = s.ups(path, loose, m); moved = False
                for t in tries:
                    if t == (0, 0): continue
                    n = add(m, t)
                    if s.floorOf.get(n) != fm: continue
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


def simulate(t, moves):
    st = t.start()
    for n, d in enumerate(moves):
        kind, nst, ev = t.step(st, d)
        if kind in ('win', 'caught', 'fell'): return '%s %d' % (kind, n)
        if nst is not None: st = nst
    return sig(st)


def solve(t, limit=3_000_000):
    s0 = t.start(); dist = {s0: 0}; ways = {s0: 1}; par = {s0: None}; q = deque([s0]); win_d = None; win_n = 0; win_par = []
    while q:
        st = q.popleft(); d0 = dist[st]
        if win_d is not None and d0 >= win_d: continue
        for dn in 'URDL':
            kind, nst, ev = t.step(st, dn)
            if kind == 'win':
                if win_d is None: win_d = d0 + 1
                if d0 + 1 == win_d: win_n += ways[st]; win_par.append((st, dn))
                continue
            if nst is None: continue
            if nst not in dist:
                dist[nst] = d0 + 1; ways[nst] = ways[st]; par[nst] = (st, dn); q.append(nst)
                if len(dist) > limit: raise RuntimeError('too many states')
            elif dist[nst] == d0 + 1: ways[nst] += ways[st]
    if win_d is None: return None
    st, dn = win_par[0]; way = [dn]
    while par[st] is not None: st, d = par[st]; way.append(d)
    return dict(way=''.join(reversed(way)), n=win_d, ways=win_n)


def explore(t, limit=3_000_000):
    s0 = t.start(); seen = {s0}; q = deque([s0]); succ = {}; wins = set(); losses = 0
    while q:
        st = q.popleft(); out = []
        for dn in 'URDL':
            kind, nst, ev = t.step(st, dn)
            if kind == 'win': wins.add(st); continue
            if kind in ('caught', 'fell'): losses += 1; continue
            if nst is None: continue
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
    return dict(states=len(seen), alive=len(good), dead=len(seen) - len(good), losing_moves=losses, cuts=sum(1 for x in seen if x[1]))


def random_player(t, tries=400, swipes=200, seed=1):
    rnd = random.Random(seed); won = 0
    for _ in range(tries):
        st = t.start()
        for _ in range(swipes):
            kind, nst, ev = t.step(st, rnd.choice('URDL'))
            if kind == 'win': won += 1; break
            if kind in ('caught', 'fell'): break
            if nst is not None: st = nst
    return won


def show(t, st):
    path, loose, m, heart = st; out = []
    for fi, F in enumerate(t.F):
        ox, oy = F['at']; rows = []
        for y, r in enumerate(F['rows']):
            line = ''
            for x, c in enumerate(r):
                q = (ox + x, oy + y)
                if c == '~': line += ' '; continue
                if q == path[-1]: line += '@'
                elif q == m: line += 'M'
                elif q in path: line += '+'
                elif q in loose: line += 'x'
                elif c == 'M': line += 'o'
                elif c in 'ABCD' and c not in t.ups(path, loose, m): line += '_'
                else: line += c
            rows.append(line)
        out.append('|'.join(rows))
    return '   '.join('F%d %s' % (i + 1, r) for i, r in enumerate(out))


def trace(t, way):
    st = t.start(); print('  0   ', show(t, st))
    for i, d in enumerate(way):
        kind, st2, ev = t.step(st, d)
        if st2: st = st2
        print('%3d %s %s %s' % (i + 1, d, show(t, st) if st2 else kind, ' '.join(e[0] for e in ev if e[0] in ('drown', 'cut', 'heart', 'fenced'))))


if __name__ == '__main__':
    T = json.load(open(sys.argv[1] if len(sys.argv) > 1 and sys.argv[1].endswith('.json') else os.path.join(os.path.dirname(os.path.abspath(__file__)), 'tower.json')))
    t = Tower(T); r = solve(t); e = explore(t)
    print(r); print(e); print('random player (200 swipes): %d / 400' % random_player(t))
    if r and 'v' in sys.argv: trace(t, r['way'])
