#!/usr/bin/env python3
"""The mirror in the mirror: a solver for EIDOLON's nested-worlds puzzle (worlds inside worlds).

Every world is inside a round bronze hand-mirror, the island too. A mirror stands on a marble stand in some world
(or is in her hands). The rules (one swipe = one of these):
  1. Walk one place in the world you are in.
  2. Swipe into a mirror from its front (the step its face looks onto): you go into its world, at its threshold.
  3. Step out over a world's threshold: you come out on the front step of that world's mirror, wherever it stands
     now (if it is in your hands, there is nowhere to come out).
  4. Swipe into a mirror from behind or from the side: you take it in your hands (one at a time). With a mirror in
     your hands, swipe into an empty stand from any side: you set it there.
  Win: step onto the white ring.

A world is a few rows: '.' slab, '~' sea, 'S' her start, 'G' the ring, 'T' the threshold (its 'out' is the way off
it), '#' a column, and a stand '^' '>' 'v' '<' (its face looks that way: its front step is the place there).
Directions as the game's: U (y-1), R (x+1), D (y+1), L (x-1).

Usage: python3 -I mirror_trial.py            proofs of every board
       python3 -I mirror_trial.py json        the boards for the page (boards.json)
       python3 -I mirror_trial.py cases N     N random move strings and their signatures (cases.json)
"""
import json, random, sys
from collections import deque

DIRS = {'U': (0, -1), 'R': (1, 0), 'D': (0, 1), 'L': (-1, 0)}
FACE = {'^': 'U', '>': 'R', 'v': 'D', '<': 'L'}

# ---------------------------------------------------------------------------------------------------------------
# the boards (world 0 is the island; mirror k shows world k; 'mirrors' gives each mirror's stand at the start as
# (world, x, y), or None if it is in her hands)
BOARDS = []


class Board:
    def __init__(self, bd):
        self.bd = bd
        self.name = bd['name']
        self.W = []          # per world: dict(rows, w, h, T, out)
        self.stands = []     # (world, x, y, face dir)
        self.stand_at = {}   # (world, x, y) -> stand index
        self.start = None
        self.goal = None
        for wi, wd in enumerate(bd['worlds']):
            rows = wd['rows']
            info = {'rows': rows, 'w': len(rows[0]), 'h': len(rows), 'T': None, 'out': wd.get('out'), 'name': wd['name']}
            for y, r in enumerate(rows):
                assert len(r) == info['w'], (bd['name'], wd['name'], r)
                for x, c in enumerate(r):
                    if c == 'S':
                        self.start = (wi, x, y)
                    elif c == 'G':
                        self.goal = (wi, x, y)
                    elif c == 'T':
                        info['T'] = (x, y)
                    elif c in FACE:
                        self.stand_at[(wi, x, y)] = len(self.stands)
                        self.stands.append((wi, x, y, FACE[c]))
            assert info['T'] is not None, (bd['name'], wd['name'], 'no threshold')
            tx, ty = info['T']
            dx, dy = DIRS[info['out']]
            assert not self.floor(wi, tx + dx, ty + dy, info), (bd['name'], wd['name'], 'threshold must open off the island')
            self.W.append(info)
        assert self.start and self.goal
        for (wi, x, y, f) in self.stands:
            dx, dy = DIRS[f]
            assert self.floor(wi, x + dx, y + dy), (bd['name'], 'stand front must be a slab', wi, x, y)
        n = len(self.W)
        locs = []
        for k in range(n):
            m = bd['mirrors'][k]
            locs.append(-1 if m is None else self.stand_at[tuple(m)])
        self.locs0 = tuple(locs)
        self.held0 = next((k for k in range(n) if bd['mirrors'][k] is None), None)
        assert sum(1 for k in range(n) if bd['mirrors'][k] is None) <= 1

    def cell(self, wi, x, y, info=None):
        info = info or self.W[wi]
        if 0 <= x < info['w'] and 0 <= y < info['h']:
            return info['rows'][y][x]
        return '~'

    def floor(self, wi, x, y, info=None):
        return self.cell(wi, x, y, info) in '.SGT'

    def front(self, s):
        wi, x, y, f = self.stands[s]
        dx, dy = DIRS[f]
        return (wi, x + dx, y + dy)

    def start_state(self):
        wi, x, y = self.start
        return (wi, x, y, -1 if self.held0 is None else self.held0, self.locs0)

    # one swipe: (kind, new state); kind in none | walk | win | enter | exit | take | set
    def step(self, st, d):
        wi, x, y, held, locs = st
        dx, dy = DIRS[d]
        info = self.W[wi]
        if (x, y) == info['T'] and d == info['out']:
            loc = locs[wi]
            if loc < 0:
                return 'none', st
            nw, nx, ny = self.front(loc)
            return 'exit', (nw, nx, ny, held, locs)
        qx, qy = x + dx, y + dy
        s = self.stand_at.get((wi, qx, qy))
        if s is not None:
            m = next((k for k, l in enumerate(locs) if l == s), None)
            at_front = self.front(s) == (wi, x, y)
            if m is not None and at_front:
                tx, ty = self.W[m]['T']
                return 'enter', (m, tx, ty, held, locs)
            if m is not None and held < 0:
                nl = list(locs); nl[m] = -1
                return 'take', (wi, x, y, m, tuple(nl))
            if m is None and held >= 0:
                nl = list(locs); nl[held] = s
                return 'set', (wi, x, y, -1, tuple(nl))
            return 'none', st
        if self.floor(wi, qx, qy):
            ns = (wi, qx, qy, held, locs)
            if (wi, qx, qy) == self.goal:
                return 'win', ns
            return 'walk', ns
        return 'none', st

    def sig(self, st):
        wi, x, y, held, locs = st
        return '%d:%d,%d h%d m%s' % (wi, x, y, held, ','.join(str(l) for l in locs))


def solve(b):
    """BFS over every state she can reach: the shortest way, how many shortest ways, the dead states."""
    s0 = b.start_state()
    dist = {s0: 0}
    ways = {s0: 1}
    order = [s0]
    q = deque([s0])
    edges = {}
    wins = []   # (state, d, dist+1)
    while q:
        s = q.popleft()
        out = []
        for d in 'URDL':
            kind, ns = b.step(s, d)
            if kind == 'none':
                continue
            if kind == 'win':
                wins.append((s, d))
                out.append(('WIN', d))
                continue
            out.append((ns, d))
            if ns not in dist:
                dist[ns] = dist[s] + 1
                ways[ns] = 0
                order.append(ns)
                q.append(ns)
            if dist[ns] == dist[s] + 1:
                ways[ns] += ways[s]
        edges[s] = out
    if not wins:
        return {'solvable': False, 'states': len(dist)}
    best = min(dist[s] + 1 for s, d in wins)
    nways = sum(ways[s] for s, d in wins if dist[s] + 1 == best)
    # one shortest way, back from a winning state
    prev = {}
    for s in order:
        for ns, d in edges[s]:
            if ns != 'WIN' and dist.get(ns) == dist[s] + 1 and ns not in prev:
                prev[ns] = (s, d)
    sw, dw = next((s, d) for s, d in wins if dist[s] + 1 == best)
    path = [dw]
    s = sw
    while s != s0:
        s, d = prev[s]
        path.append(d)
    way = ''.join(reversed(path))
    # dead: reachable states from which the ring can no longer be reached
    good = set(s for s, d in wins)
    rev = {}
    for s, out in edges.items():
        for ns, d in out:
            if ns != 'WIN':
                rev.setdefault(ns, []).append(s)
    stack = list(good)
    while stack:
        s = stack.pop()
        for p in rev.get(s, []):
            if p not in good:
                good.add(p)
                stack.append(p)
    dead = [s for s in dist if s not in good]
    return {'solvable': True, 'states': len(dist), 'best': best, 'ways': nways, 'way': way, 'dead': len(dead),
            'dead_states': dead}


def needed(b, need):
    """True if no way wins once the named move is forbidden (so every winning way makes it)."""
    kind = need[0]
    def banned(st, k, ns):
        if kind == 'enter':
            return k == 'enter' and ns[0] == need[1] and st[0] == need[2]
        if kind == 'exit':
            loc = st[4][st[0]]
            return k == 'exit' and st[0] == need[1] and loc >= 0 and b.stands[loc][0] == need[2]
    s0 = b.start_state()
    seen = {s0}
    q = deque([s0])
    while q:
        s = q.popleft()
        for d in 'URDL':
            k, ns = b.step(s, d)
            if k == 'none' or banned(s, k, ns):
                continue
            if k == 'win':
                return False
            if ns not in seen:
                seen.add(ns)
                q.append(ns)
    return True


def play(b, moves):
    st = b.start_state()
    for n, d in enumerate(moves):
        kind, ns = b.step(st, d)
        if kind == 'win':
            return 'win %d' % n, kind
        st = ns
    return b.sig(st), None


def random_player(b, tries=400, swipes=200, seed=1):
    rnd = random.Random(seed)
    won = 0
    for _ in range(tries):
        st = b.start_state()
        for _ in range(swipes):
            kind, ns = b.step(st, rnd.choice('URDL'))
            if kind == 'win':
                won += 1
                break
            st = ns
    return won


def show(b):
    out = []
    for wi, info in enumerate(b.W):
        out.append('  world %d %s (threshold %s out %s)' % (wi, info['name'], info['T'], info['out']))
        for r in info['rows']:
            out.append('     ' + ' '.join(r))
    return '\n'.join(out)


def proof(bd, verbose=True):
    b = Board(bd)
    r = solve(b)
    if verbose:
        print('==', b.name)
        print(show(b))
    if not r['solvable']:
        print('  UNSOLVABLE, states', r['states'])
        return b, r
    rw = random_player(b)
    r['random'] = rw
    r['needed'] = needed(b, bd['needs']) if bd.get('needs') else None
    if verbose:
        print('  shortest %d swipes, %d shortest way(s), %d states, %d dead, random player %d/400' % (
            r['best'], r['ways'], r['states'], r['dead'], rw))
        print('  every winning way needs', bd.get('needs'), ':', r['needed'])
        print('  way', r['way'], '| given', bd.get('way'), 'OK' if bd.get('way') in (None, r['way']) or
              play(b, bd['way'])[0].startswith('win') and len(bd['way']) == r['best'] else 'DIFFERS')
    return b, r


def load_boards():
    from boards import BOARDS as B
    return B


if __name__ == '__main__':
    sys.path.insert(0, __import__('os').path.dirname(__import__('os').path.abspath(__file__)))
    boards = load_boards()
    arg = sys.argv[1] if len(sys.argv) > 1 else 'proof'
    if arg == 'proof':
        for bd in boards:
            proof(bd)
    elif arg == 'json':
        out = []
        for bd in boards:
            b, r = proof(bd, verbose=False)
            assert r['solvable'] and r['ways'] == 1 and bd['way'] == r['way'], bd['name']
            out.append({k: bd[k] for k in ('name', 'idea', 'idea_el', 'worlds', 'mirrors', 'way')})
        json.dump(out, open('boards.json', 'w'), ensure_ascii=False, indent=1)
        print('boards.json', len(out))
    elif arg == 'cases':
        n = int(sys.argv[2]) if len(sys.argv) > 2 else 6000
        rnd = random.Random(7)
        cases = []
        for i in range(n):
            bi = i % len(boards)
            b = Board(boards[bi])
            L = rnd.randint(1, 60)
            s = ''.join(rnd.choice('URDL') for _ in range(L))
            cases.append([bi, s, play(b, s)[0]])
        # and each solution, and each solution's prefixes
        for bi, bd in enumerate(boards):
            b = Board(bd)
            for k in range(len(bd['way']) + 1):
                cases.append([bi, bd['way'][:k], play(b, bd['way'][:k])[0]])
        json.dump(cases, open('cases.json', 'w'))
        print('cases.json', len(cases))
