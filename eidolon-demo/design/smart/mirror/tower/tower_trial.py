#!/usr/bin/env python3
"""The tower of the mirror (Ο πύργος του καθρέφτη): the mirror-in-the-mirror game as one whole structure.

The island is a tower of four floors stepping back out of the sea; the tower is itself a world inside its own bronze
mirror (Ν, the goddess's), and the small worlds α and β are inside theirs. The rules (as the five boards'), one swipe each:
  1. Walk one place on the floor you are on (floors join only as below).
  2. Swipe into a mirror from the step in front of it: you go into its world, at its threshold, with whatever you hold.
  3. Step out over a world's threshold: you come out on the front step of that world's mirror, wherever it stands now
     (if it is in your hands, nowhere). The tower's threshold is its sea-door, on the quay.
  4. Swipe into a mirror from behind or from the side: you take it (one at a time). With a mirror in your hands, swipe
     into an empty stand from any side: you set it there.
  The one small rule the floors need: 5. A chute (a bronze-rimmed hole in a terrace) drops you to the quay, beside the
     sea-door; nothing goes back up it.
A stand on a terrace's lip (a ledge) is reached from the terrace below too: from below you are behind it (take, set),
from above in front of it or at its side. A ledge with walls at both its sides is one-way from above: up there you can
only go through what stands on it; it is taken only from below. The wells are the only move that cannot be walked back.
Win: step onto the white ring in the sanctum at the summit.

Usage: python3 -I tower_trial.py           the proof (shortest way, plans, states, dead states, each link cut, random)
       python3 -I tower_trial.py json      the tower for the page (tower.json)
       python3 -I tower_trial.py cases N   N random move strings with their signatures (cases.json)
"""
import json, random, sys
from collections import deque

DIRS = {'U': (0, -1), 'R': (1, 0), 'D': (0, 1), 'L': (-1, 0)}
FACE = {'^': 'U', '>': 'R', 'v': 'D', '<': 'L'}
WALK = '.SGTo'

# the tower: floors from the quay up (global grid; each higher floor further back along the eye's line), the worlds,
# the chutes (mouth -> landing on the quay) and where each mirror stands at the start: [world, x, y] (world 0 = the
# tower, global coords; 1 = α, 2 = β)
TOWER = {
    'name': 'Ο πύργος του καθρέφτη',
    'floors': [
        {'name': 'Η αποβάθρα', 'in': 'στην αποβάθρα', 'at': [1, 8], 'h': 0.0, 'rows': ["T..",
                                                               "~S~"]},
        {'name': 'Το πρώτο δώμα', 'in': 'στο πρώτο δώμα', 'at': [1, 6], 'h': 1.2, 'rows': ["o..",
                                                                  "~.^"]},
        {'name': 'Το δεύτερο δώμα', 'in': 'στο δεύτερο δώμα', 'at': [1, 3], 'h': 2.4, 'rows': ["~..o",
                                                                    "~.<~",
                                                                    "#^#~"]},
        {'name': 'Η κορυφή', 'in': 'στην κορυφή', 'at': [0, 1], 'h': 3.6, 'rows': ["G.<.o",
                                                            "~~#^#"]},
    ],
    'out': 'L',
    'chutes': [[[1, 6], [2, 8]], [[4, 3], [2, 8]], [[4, 1], [2, 8]]],
    'worlds': [
        {'name': 'α', 'rows': ["Tv",
                               ".."], 'out': 'L'},
        {'name': 'β', 'rows': ["T<",
                               ".."], 'out': 'L'},
    ],
    'mirrors': [[1, 1, 0], [0, 3, 7], [0, 3, 4]],      # Ν in α; α on the first ledge; β on the second terrace
}


class Tower:
    def __init__(s, T):
        s.T = T
        s.cell = {}        # tower: (x, y) -> char
        s.floorOf = {}
        s.stands = []      # (world, x, y, face)
        s.stand_at = {}
        s.Wd = [None]      # worlds 1..: rows info
        s.start = s.goal = None
        s.T0 = None
        for fi, F in enumerate(T['floors']):
            ox, oy = F['at']
            for y, r in enumerate(F['rows']):
                for x, c in enumerate(r):
                    q = (ox + x, oy + y)
                    if c == '~':
                        continue
                    assert q not in s.cell, q
                    s.cell[q] = c
                    s.floorOf[q] = fi
                    if c == 'S': s.start = (0,) + q
                    if c == 'G': s.goal = q
                    if c == 'T': s.T0 = q
        for q, c in sorted(s.cell.items(), key=lambda t: (t[0][1], t[0][0])):
            if c in FACE:
                s.stand_at[(0,) + q] = len(s.stands)
                s.stands.append((0, q[0], q[1], FACE[c]))
        s.Th = [s.T0]
        s.out = [T['out']]
        for wi, W in enumerate(T['worlds'], 1):
            rows = W['rows']
            info = {'rows': rows, 'w': len(rows[0]), 'h': len(rows)}
            s.Wd.append(info)
            Tw = None
            for y, r in enumerate(rows):
                for x, c in enumerate(r):
                    if c == 'T': Tw = (x, y)
                    if c in FACE:
                        s.stand_at[(wi, x, y)] = len(s.stands)
                        s.stands.append((wi, x, y, FACE[c]))
            s.Th.append(Tw)
            s.out.append(W['out'])
        s.chute = {tuple(m): tuple(l) for m, l in T.get('chutes', [])}
        s.locs0 = tuple(-1 if m is None else s.stand_at[tuple(m)] for m in T['mirrors'])
        s.held0 = next((k for k, m in enumerate(T['mirrors']) if m is None), -1)
        for k, (w, x, y, f) in enumerate(s.stands):
            fr = s.front(k)
            assert s.walk(fr[0], fr[1], fr[2]), ('front not walkable', k, fr)
        assert not s.walk(0, s.T0[0] + DIRS[s.out[0]][0], s.T0[1] + DIRS[s.out[0]][1])

    def ch(s, w, x, y):
        if w == 0:
            return s.cell.get((x, y), '~')
        I = s.Wd[w]
        return I['rows'][y][x] if 0 <= x < I['w'] and 0 <= y < I['h'] else '~'

    def walk(s, w, x, y):
        return s.ch(w, x, y) in WALK

    def front(s, k):
        w, x, y, f = s.stands[k]
        d = DIRS[f]
        return (w, x + d[0], y + d[1])

    def start_state(s):
        return s.start + (s.held0, s.locs0)

    def step(s, st, d, cut=()):
        """one swipe: (kind, new state); kind none | walk | chute | win | enter | exit | take | set"""
        w, x, y, held, locs = st
        v = DIRS[d]
        if (x, y) == s.Th[w] and d == s.out[w]:
            loc = locs[w]
            if loc < 0:
                return 'none', st
            if 'door' in cut and w == 0:
                return 'none', st
            if 'carry' in cut and held >= 0:
                return 'none', st
            fw, fx, fy = s.front(loc)
            return 'exit', (fw, fx, fy, held, locs)
        qx, qy = x + v[0], y + v[1]
        k = s.stand_at.get((w, qx, qy))
        if k is not None:
            if w == 0 and s.floorOf[(qx, qy)] != s.floorOf[(x, y)] and 'ledge' in cut:
                return 'none', st
            m = locs.index(k) if k in locs else -1
            at_front = s.front(k) == (w, x, y)
            if m >= 0 and at_front:
                if 'carry' in cut and held >= 0:
                    return 'none', st
                tx, ty = s.Th[m]
                return 'enter', (m, tx, ty, held, locs)
            if m >= 0 and held < 0:
                nl = list(locs); nl[m] = -1
                return 'take', (w, x, y, m, tuple(nl))
            if m < 0 and held >= 0:
                if held == 0 and 'nest' in cut and w != 0:
                    return 'none', st
                if held == 0 and 'self' in cut and w == 0:
                    return 'none', st
                nl = list(locs); nl[held] = k
                return 'set', (w, x, y, -1, tuple(nl))
            return 'none', st
        if w == 0 and (qx, qy) in s.chute and s.floorOf.get((qx, qy)) == s.floorOf[(x, y)]:
            if 'chute' in cut:
                return 'none', st
            lx, ly = s.chute[(qx, qy)]
            return 'chute', (0, lx, ly, held, locs)
        if s.walk(w, qx, qy) and (w != 0 or s.floorOf[(qx, qy)] == s.floorOf[(x, y)]):
            ns = (w, qx, qy, held, locs)
            if w == 0 and (qx, qy) == s.goal:
                return 'win', ns
            return 'walk', ns
        return 'none', st

    def sig(s, st):
        w, x, y, held, locs = st
        return '%d:%d,%d h%d m%s' % (w, x, y, held, ','.join(str(l) for l in locs))


def bfs(t, cut=()):
    s0 = t.start_state()
    dist = {s0: 0}; ways = {s0: 1}; order = [s0]; q = deque([s0]); edges = {}; wins = []
    while q:
        s = q.popleft(); out = []
        for d in 'URDL':
            k, ns = t.step(s, d, cut)
            if k == 'none':
                continue
            if k == 'win':
                wins.append((s, d)); continue
            out.append((ns, d))
            if ns not in dist:
                dist[ns] = dist[s] + 1; ways[ns] = 0; order.append(ns); q.append(ns)
            if dist[ns] == dist[s] + 1:
                ways[ns] += ways[s]
        edges[s] = out
    return dist, ways, order, edges, wins


def solve(t, cut=()):
    dist, ways, order, edges, wins = bfs(t, cut)
    if not wins:
        return {'solvable': False, 'states': len(dist)}
    best = min(dist[s] + 1 for s, d in wins)
    nways = sum(ways[s] for s, d in wins if dist[s] + 1 == best)
    prev = {}
    for s in order:
        for ns, d in edges[s]:
            if dist.get(ns) == dist[s] + 1 and ns not in prev:
                prev[ns] = (s, d)
    sw, dw = next((s, d) for s, d in wins if dist[s] + 1 == best)
    path = [dw]; s = sw; s0 = t.start_state()
    while s != s0:
        s, d = prev[s]; path.append(d)
    good = set(s for s, d in wins); rev = {}
    for s, out in edges.items():
        for ns, d in out:
            rev.setdefault(ns, []).append(s)
    stack = list(good)
    while stack:
        s = stack.pop()
        for p in rev.get(s, []):
            if p not in good:
                good.add(p); stack.append(p)
    return {'solvable': True, 'best': best, 'ways': nways, 'way': ''.join(reversed(path)), 'states': len(dist),
            'dead': sum(1 for s in dist if s not in good)}


def play(t, moves):
    st = t.start_state()
    for n, d in enumerate(moves):
        k, ns = t.step(st, d)
        if k == 'win':
            return 'win %d' % n
        st = ns
    return t.sig(st)


def random_player(t, tries=400, swipes=200, seed=1):
    rnd = random.Random(seed); won = 0
    for _ in range(tries):
        st = t.start_state()
        for _ in range(swipes):
            k, ns = t.step(st, rnd.choice('URDL'))
            if k == 'win':
                won += 1; break
            st = ns
    return won


def trace(t, way):
    """the way, move by move: what each swipe did"""
    st = t.start_state(); out = []
    names = ['Ν', 'α', 'β']
    for n, d in enumerate(way):
        k, ns = t.step(st, d)
        w = ['tower', 'α', 'β'][ns[0]]
        fl = (' F%d' % (t.floorOf[(ns[1], ns[2])] + 1)) if ns[0] == 0 else ''
        out.append('%2d %s %-5s -> %s%s (%d,%d) holding %s' % (n + 1, d, k, w, fl, ns[1], ns[2], names[ns[3]] if ns[3] >= 0 else '-'))
        st = ns
    return out


CUTS = [
    ('door', 'the sea-door: stepping out of the tower (the only way up)'),
    ('ledge', 'the ledges: reaching a mirror on the terrace above from the terrace below'),
    ('chute', 'the chutes: back down to the sea-door'),
    ('carry', 'carrying: going through a mirror with a mirror in your hands'),
    ('nest', 'the tower inside a small world (the tower\'s mirror set in α or β)'),
    ('self', 'the tower inside itself (the tower\'s mirror set on the tower)'),
]


def proof(T=TOWER, verbose=True):
    t = Tower(T)
    r = solve(t)
    if verbose:
        print('==', T['name'])
        if not r['solvable']:
            print('  UNSOLVABLE, states', r['states']); return t, r
        print('  shortest %d swipes, %d shortest way(s), %d states, %d dead' % (r['best'], r['ways'], r['states'], r['dead']))
        print('  way', r['way'])
        for line in trace(t, r['way']):
            print('   ', line)
        for c, what in CUTS:
            rc = solve(t, (c,))
            print('  cut %-6s (%s): %s' % (c, what, 'NO WAY' if not rc['solvable'] else 'still a way, %d swipes' % rc['best']))
        print('  random player (200 swipes): %d/400, %d/4000' % (random_player(t), random_player(t, 4000, 200, 11)))
    return t, r


if __name__ == '__main__':
    arg = sys.argv[1] if len(sys.argv) > 1 else 'proof'
    if arg == 'proof':
        proof()
    elif arg == 'json':
        t, r = proof(verbose=False)
        assert r['solvable'] and r['ways'] == 1
        out = dict(TOWER); out['way'] = r['way']
        json.dump(out, open('tower.json', 'w'), ensure_ascii=False, indent=1)
        print('tower.json', r['best'])
    elif arg == 'cases':
        n = int(sys.argv[2]) if len(sys.argv) > 2 else 6000
        t = Tower(TOWER); r = solve(t); rnd = random.Random(7); cases = []
        for i in range(n):
            L = rnd.randint(1, 90)
            s = ''.join(rnd.choice('URDL') for _ in range(L))
            cases.append([s, play(t, s)])
        for k in range(len(r['way']) + 1):      # the way, and the way left at each of its points for a random walk
            cases.append([r['way'][:k], play(t, r['way'][:k])])
            for _ in range(60):
                s = r['way'][:k] + ''.join(rnd.choice('URDL') for _ in range(rnd.randint(1, 40)))
                cases.append([s, play(t, s)])
        json.dump(cases, open('cases.json', 'w'))
        print('cases.json', len(cases))
