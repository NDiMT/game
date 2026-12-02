"""The cistern (2/12; the owner, of five tower puzzles put to him, "make a demo": the first, the cistern). A tower of
cisterns out of the sea, each floor a basin of water; water flows only down.
 - Each floor holds a cistern; its water stands at a level, 0 (empty) to its brim (`cap`), in measures.
 - Floating slabs ('r') ride the water: they stand at its level. Stone pillars ('1', '2') stand at their own height and
   are under the water when it stands higher; the rim and its landings ('#') stand at the brim and are never under it.
   The cistern's own floor ('_') is walked only when the cistern is empty; deep water ('.') never.
 - She walks a place a swipe, only between things of one height on her floor: slab to pillar when the water stands at
   the pillar's top, slab to rim when the cistern is full.
 - A bronze wheel ('v') opens a spout (`spouts`: [wheel, from, to, its outlet, its inlet]): a swipe into it and one measure of water pours from
   its cistern down into the one below it ('sea' the sea at the foot), if there is water to pour and room below for it;
   she does not move, and if she stands on a slab she rides it up or down. The wheel will not turn if the water would
   rise over the stone she stands on.
 - A stair joins a place on one floor to one on the floor above (`stairs`: [foot, the way up, head]): one swipe the
   stair's way takes her up it, one swipe back down; both its ends must be above the water.
 - She reaches the gate ('G' on a rim, 'g' on a cistern's floor, reached when it is empty): the tower is done.
Heights are in measures, the whole tower in one scale: a floor's cistern has its floor at `base` and its rim at
base + brim (for the drawing: a cistern's water is held by its walls, so she never steps from one floor onto another
but by a stair).
A tower: floors [(name, (x, y) of its first row's first place in the tower's grid, base, brim, level at the start,
rows)], 'S' her start, stairs, spouts. The tower's grid as the gears tower's (x to the screen's lower right, y to its
lower left, floors higher toward the back).
usage: python3 -I tools/go/cistern_trial.py      (proves the tower and prints its way, floor by floor)"""
from collections import deque
import random
D4 = {(1, 0): 'R', (-1, 0): 'L', (0, 1): 'D', (0, -1): 'U'}
DV = {v: k for k, v in D4.items()}


class Tower:
    def __init__(s, floors, stairs=(), spouts=(), start=None):
        s.floors = floors; s.kind = {}; s.floor_of = {}; s.S = start; s.G = None; s.cap = []; s.lv0 = []
        s.base = []
        for f, (name, (ox, oy), base, cap, lv, rows) in enumerate(floors):
            W = len(rows[0]); s.cap.append(cap); s.lv0.append(lv); s.base.append(base)
            if not 0 <= lv <= cap: raise ValueError('%s: a level off its cistern' % name)
            for y, r in enumerate(rows):
                if len(r) != W: raise ValueError('%s: rows of other lengths' % name)
                for x, c in enumerate(r):
                    q = (ox + x, oy + y)
                    if q in s.floor_of: raise ValueError('%s: overlaps another floor at %s' % (name, q))
                    s.floor_of[q] = f; s.kind[q] = c
                    if c.isdigit() and not 0 < int(c) < cap: raise ValueError('%s: a pillar as high as the brim at %s' % (name, q))
                    if c == 'S' and s.S is None: s.S = q
                    if c in 'Gg': s.G = q
        s.up = {}; s.down = {}
        for foot, d, head in stairs:
            v = DV[d]; s.up[(foot, v)] = head; s.down[(head, (-v[0], -v[1]))] = foot
        s.spout = {}
        for sp in spouts:      # [wheel, from, to] and, for the drawing only, the spout's outlet and inlet places
            w, a, c = sp[:3]
            if s.kind.get(w) != 'v': raise ValueError('a spout without its wheel at %s' % (w,))
            s.spout[w] = (a, c)
        for q, c in s.kind.items():
            if c == 'v' and q not in s.spout: raise ValueError('a wheel with no spout at %s' % (q,))

    def height(s, q, lv):
        """the height she stands at on q with the water at these levels, or None"""
        c = s.kind.get(q)
        if c is None: return None
        f = s.floor_of[q]; L = lv[f]; B = s.base[f]
        if c in '#SG': return B + s.cap[f]
        if c == 'g': return B if L == 0 else None
        if c == 'r': return B + L
        if c.isdigit(): return B + int(c) if L <= int(c) else None
        if c == '_': return B if L == 0 else None
        return None


def move(b, st, d):
    """one swipe: (kind, new state, what happened); kind: blocked | move | stair | pour | win"""
    h, lv = st
    q = (h[0] + d[0], h[1] + d[1])
    if b.kind.get(q) == 'v' and b.floor_of[q] == b.floor_of[h]:
        a, c = b.spout[q]
        if a != 'sea' and lv[a] == 0: return 'blocked', None, ('empty', q)
        if c != 'sea' and lv[c] >= b.cap[c]: return 'blocked', None, ('full', q)
        nl = list(lv)
        if a != 'sea': nl[a] -= 1
        if c != 'sea': nl[c] += 1
        nl = tuple(nl)
        if b.height(h, nl) is None: return 'blocked', None, ('drown', q)
        return 'pour', (h, nl), (q, a, c)
    if (h, d) in b.up or (h, d) in b.down:
        q = b.up.get((h, d)) or b.down.get((h, d))
        if b.height(q, lv) is None: return 'blocked', None, None
        if q == b.G: return 'win', None, None
        return 'stair', (q, lv), None
    if b.floor_of.get(q) != b.floor_of.get(h): return 'blocked', None, None
    hq = b.height(q, lv)
    if hq is None or hq != b.height(h, lv): return 'blocked', None, None
    if q == b.G: return 'win', None, None
    return 'move', (q, lv), None


def start(b): return (b.S, tuple(b.lv0))


def analyse(b, count=True, cap=2000000):
    s0 = start(b); seen = {s0}; dq = deque([s0]); edges = {}; wins = set()
    while dq:
        s = dq.popleft(); edges[s] = []
        for d in D4:
            k, n, ev = move(b, s, d)
            if k == 'win': wins.add(s); edges[s].append((d, 'win'))
            elif k != 'blocked':
                edges[s].append((d, n))
                if n not in seen:
                    seen.add(n); dq.append(n)
                    if len(seen) > cap: return None
    if not wins: return None
    dist = {w: 1 for w in wins}; rev = {}
    for s, l in edges.items():
        for d, n in l:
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
        if dist[s] == 1: v = sum(1 for d, n in edges[s] if n == 'win')
        else: v = sum(cnt(n) for d, n in edges[s] if n != 'win' and dist.get(n, 10 ** 9) == dist[s] - 1)
        memo[s] = min(v, 99); return memo[s]
    path = []; s = s0; feats = dict(pours=0, rides=0, wheels=set(), stairs=0, downs=0, back=0, rep=0); last = None
    while True:
        if dist[s] == 1: path.append(next(d for d, n in edges[s] if n == 'win')); break
        for d, n in edges[s]:
            if n != 'win' and dist.get(n, 10 ** 9) == dist[s] - 1:
                k, _, ev = move(b, s, d)
                if k == 'pour':
                    feats['pours'] += 1; feats['wheels'].add(ev[0])
                    feats['rides'] += b.kind[s[0]] == 'r' and b.floor_of[s[0]] in (ev[1], ev[2])
                    if last and last[0] == 'pour' and last[1] == ev[0]: feats['rep'] += 1
                elif k == 'stair':
                    feats['stairs'] += 1; feats['downs'] += (s[0], d) in b.down
                elif last and last[0] == 'move' and last[1] == (-d[0], -d[1]): feats['back'] += 1
                last = (k, ev[0] if k == 'pour' else d)
                path.append(d); s = n; break
    feats['wheels'] = len(feats['wheels'])
    dead = sum(1 for x in seen if x not in dist)
    return dict(L=dist[s0], ways=cnt(s0) if count else None, states=len(seen), dead=dead, path=path, **feats)


def random_player(b, n=150, tries=400, seed=1):
    r = random.Random(seed); ok = 0; dirs = list(D4)
    for _ in range(tries):
        st = start(b)
        for _ in range(n):
            k, nx, ev = move(b, st, r.choice(dirs))
            if k == 'win': ok += 1; break
            if nx is not None: st = nx
    return ok / tries


def show(b, r, out=print):
    st = start(b); line = []; f = b.floor_of[st[0]]
    for d in r['path']:
        k, n, ev = move(b, st, d)
        line.append(D4[d] + ('*' if k == 'pour' else '^' if k == 'stair' else ''))
        if k == 'win': break
        if b.floor_of[n[0]] != f:
            out('  %s: %s   levels %s' % (b.floors[f][0], ' '.join(line), ''.join(map(str, n[1])))); line = []; f = b.floor_of[n[0]]
        st = n
    out('  %s: %s' % (b.floors[f][0], ' '.join(line)))


TOWER = dict(      # the tower stood up (the owner, of the first: "the stairs confuse as they are, and I'd like it all more
    # vertical, in a tower's logic"): floors of 5 x 3 stacked straight up the picture, each 3 places back along the eye's
    # line; every stair climbs from a floor's back corner (0, 0) to the next one's landing (3, 2), the same way (up, the
    # screen's upper right); every spout falls out of a floor's front wall at (4, 2) into the one below at (1, 0).
    # Laid by hand, one idea a floor; the water goes down the tower as she goes up it:
    # floor 1, the screw: lift the sea into the cistern, the slab rises to the stair; let a measure back out by the
    #   sluice beside it (the floor above will need the room);
    # floor 2, the pull: cross on the pillars, pull floor 3's water down to you: your slab rises to the stair, and floor
    #   3's landing comes out of the water; pass a measure down to floor 1 before you climb;
    # floor 3, room below: let its water down to floor 2 and walk its floor to the stair;
    # the top: let its water down to floor 3 and walk its floor to the gate.
    # 24 swipes, one way. (The first, laid out in a zigzag of floors with stairs between them, is in CLAUDE.md's notes.)
    floors=[
        ('floor 1', (9, 9), 0, 2, 1, ['#rv..', 'v1...', '.....']),
        ('floor 2', (6, 6), 3, 2, 1, ['#rv..', 'v1...', '.111.']),
        ('floor 3', (3, 3), 6, 2, 2, ['___..', '.vr..', '..11.']),
        ('top', (0, 0), 9, 1, 1, ['.....', '..v..', 'g_r#.']),
    ],
    stairs=[((9, 9), 'U', (9, 8)), ((6, 6), 'U', (6, 5)), ((3, 3), 'U', (3, 2))],
    spouts=[((11, 9), 'sea', 0, (1, 0), (13, 9)), ((9, 10), 0, 'sea', (9, 11), (0, 1)),      # the screw, the sluice
            ((6, 7), 1, 0, (10, 8), (10, 9)), ((8, 6), 2, 1, (7, 5), (7, 6)), ((4, 4), 2, 1, (7, 5), (7, 6)),
            ((2, 1), 3, 2, (4, 2), (4, 3))],
    start=(10, 10),
)

if __name__ == '__main__':
    import sys
    if TOWER is None: print('no tower yet'); sys.exit(0)
    b = Tower(**TOWER); r = analyse(b)
    if r is None: print('no way'); sys.exit(1)
    print('the cistern: %d swipes, ways %s, %d states (%d dead); pours %d (rides %d), wheels %d, stairs %d (down %d), back %d, '
          'same wheel twice running %d; a random player %.1f%%' % (
              r['L'], r['ways'], r['states'], r['dead'], r['pours'], r['rides'], r['wheels'], r['stairs'], r['downs'], r['back'],
              r['rep'], 100 * random_player(b)))
    show(b, r)
