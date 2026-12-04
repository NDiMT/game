"""The Grey Sisters' eye (the Graeae: three sisters, grey from birth, who share one eye; Perseus took it from them as
they passed it from hand to hand, and would not give it back until they told him the way).

Rules
- Three veiled sisters sit on their pedestals (they never move). There is one eye between them.
- The sister who holds the eye looks straight ahead along her line, over floor and water, until a column or a pedestal.
- After each of your steps she hands the eye to the next sister (1 -> 2 -> 3 -> 1), and that one looks.
  You are seen if you stand on the giver's line or on the receiver's line once your step is done: back to the start.
- The eye flies straight from hand to hand. If you stand between the two as it passes, it lands in your hand, and all
  three are blind.
- The gate opens only to the eye: the ring lights when you stand on it holding the eye.
- (variant GROPE) Holding the eye, never step beside a sister: she gropes and takes it back, and looks.

cells: '.' floor, '~' sea (she cannot step on it; a look passes over it), '#' column, '1' '2' '3' the sisters,
'S' start, 'G' the ring.  Facings: a dict sister -> 'U' 'D' 'L' 'R'.

usage: python3 graeae_trial.py      (proves the boards, prints their ways)"""
from collections import deque, defaultdict

DIRS = {'U': (0, -1), 'D': (0, 1), 'L': (-1, 0), 'R': (1, 0)}
FLOOR = set('.SG')
HER = 3


class Board:
    def __init__(s, name, rows, facing, grope=False):
        s.name = name; s.rows = rows; s.H = len(rows); s.W = len(rows[0]); s.grope = grope
        s.sis = {}
        for y, r in enumerate(rows):
            assert len(r) == s.W
            for x, c in enumerate(r):
                if c == 'S': s.S = (x, y)
                if c == 'G': s.G = (x, y)
                if c in '123': s.sis[int(c) - 1] = (x, y)
        s.facing = {int(k) - 1: v for k, v in facing.items()}
        s.gaze = {k: s._line(k) for k in range(3)}
        s.seg = {k: s._seg(s.sis[k], s.sis[(k + 1) % 3]) for k in range(3)}

    def at(s, q):
        x, y = q
        return s.rows[y][x] if 0 <= x < s.W and 0 <= y < s.H else None

    def _line(s, k):
        dx, dy = DIRS[s.facing[k]]; c = s.sis[k]; out = set()
        while True:
            c = (c[0] + dx, c[1] + dy); t = s.at(c)
            if t is None or t == '#' or t in '123': return out
            out.add(c)

    def _seg(s, a, b):
        dx, dy = b[0] - a[0], b[1] - a[1]; n = max(abs(dx), abs(dy))
        assert dx == 0 or dy == 0 or abs(dx) == abs(dy), ('sisters not in line', a, b)
        sx, sy = (dx > 0) - (dx < 0), (dy > 0) - (dy < 0)
        cells = {(a[0] + sx * i, a[1] + sy * i) for i in range(1, n)}
        assert all(s.at(c) != '#' for c in cells), 'a column in the way of the eye'
        return cells


def move(b, st, d, only_take=None):
    """st = (pos, holder); holder 0..2 a sister, 3 her. returns (kind, state); kind blocked|move|seen|win.
    only_take: if given, the eye can be taken only on that cell (to measure each place apart)"""
    p, h = st
    dx, dy = DIRS[d]; q = (p[0] + dx, p[1] + dy)
    if b.at(q) not in FLOOR: return 'blocked', None
    if h == HER:
        if q == b.G: return 'win', None
        if b.grope:
            for k in range(3):
                sx, sy = b.sis[k]
                if abs(sx - q[0]) + abs(sy - q[1]) == 1:
                    return ('seen', None) if q in b.gaze[k] else ('move', (q, k))
        return 'move', (q, HER)
    if q in b.gaze[h]: return 'seen', None
    n = (h + 1) % 3
    if q in b.seg[h] and (only_take is None or q == only_take):
        return ('win', None) if q == b.G else ('move', (q, HER))
    if q in b.gaze[n]: return 'seen', None
    return 'move', (q, n)


def analyse(b, only_take=None):
    s0 = (b.S, 0)
    dist = {s0: 0}; order = [s0]; dq = deque([s0]); succ = defaultdict(list); wins = set(); seen_edges = 0
    while dq:
        s = dq.popleft()
        for d in DIRS:
            k, n = move(b, s, d, only_take)
            if k == 'blocked': continue
            if k == 'seen': seen_edges += 1; continue
            if k == 'win': wins.add(s); succ[s].append((d, 'WIN')); continue
            succ[s].append((d, n))
            if n not in dist: dist[n] = dist[s] + 1; dq.append(n); order.append(n)
    if not wins: return None
    pred = defaultdict(set)
    for s, lst in succ.items():
        for d, n in lst:
            if n != 'WIN': pred[n].add(s)
    good = set(wins); stack = list(wins)
    while stack:
        s = stack.pop()
        for p in pred[s]:
            if p not in good: good.add(p); stack.append(p)
    best = min(dist[s] for s in wins) + 1
    ways = defaultdict(int); ways[s0] = 1
    for s in order:
        for d, n in succ[s]:
            if n != 'WIN' and dist.get(n) == dist[s] + 1: ways[n] += ways[s]
    nshort = sum(ways[s] for s in wins if dist[s] + 1 == best)
    # all shortest sequences, written out (few)
    seqs = []
    def walk(s, acc):
        if len(seqs) > 20: return
        for d, n in succ[s]:
            if n == 'WIN':
                if len(acc) + 1 == best: seqs.append(acc + d)
            elif dist.get(n) == dist[s] + 1 and len(acc) + 1 < best: walk(n, acc + d)
    walk(s0, '')
    # where she takes the eye on the shortest ways
    takes = set()
    for sq in seqs:
        st = s0
        for d in sq:
            k, n = move(b, st, d)
            if k == 'move' and n[1] == HER and st[1] != HER: takes.add((n[0], st[1] + 1, (st[1] + 1) % 3 + 1))
            if k == 'move': st = n
    # the shortest way if she could not take the eye: can she reach the ring at all? (she cannot: it stays dark)
    # the fewest steps to stand on an interception cell, ignoring the sisters' looks (to show the waiting)
    return dict(states=len(dist), dead=len(set(dist) - good), best=best, nshort=nshort, seqs=seqs, takes=takes,
                seen_edges=seen_edges)


def blind_dist(b, targets):
    """fewest steps from the start to any target, ignoring the looks"""
    dq = deque([(b.S, 0)]); seen = {b.S}
    while dq:
        p, k = dq.popleft()
        if p in targets: return k
        for dx, dy in DIRS.values():
            q = (p[0] + dx, p[1] + dy)
            if b.at(q) in FLOOR and q not in seen: seen.add(q); dq.append((q, k + 1))
    return None


def show(b):
    r = analyse(b)
    print(f'== {b.name}  ({b.W}x{b.H}){"  [grope]" if b.grope else ""}')
    lines = [list(row) for row in b.rows]
    for k in range(3):
        for (x, y) in b.gaze[k]:
            if lines[y][x] == '.': lines[y][x] = 'abc'[k]
    for k in range(3):
        for (x, y) in b.seg[k]:
            if lines[y][x] in '.abc': lines[y][x] = '*'
    for row, lr in zip(b.rows, lines): print('   ' + row + '     ' + ''.join(lr))
    print('   facings: ' + ', '.join(f'{k + 1} looks {b.facing[k]}' for k in range(3))
          + "   (right: a/b/c each sister's line, * where the eye passes)")
    if r is None: print('   NO SOLUTION'); return None
    alltargets = set().union(*b.seg.values()) & {(x, y) for y in range(b.H) for x in range(b.W) if b.at((x, y)) in FLOOR}
    print(f'   states {r["states"]}, dead states {r["dead"]}; minimum swipes {r["best"]}, '
          f'shortest swipe sequences {r["nshort"]}')
    print(f'   the nearest place the eye passes is {blind_dist(b, alltargets)} steps away if no one looked')
    for sq in r['seqs'][:6]: print(f'   shortest: {sq}')
    for (c, a, z) in sorted(r['takes']): print(f'   takes the eye at {c} as it passes from sister {a} to sister {z}')
    per = []
    for c in sorted(alltargets):
        rc = analyse(b, only_take=c)
        per.append(f'{c}: ' + (f'{rc["best"]} swipes' if rc else 'never'))
    print('   fewest swipes if the eye is taken only at ...  ' + '; '.join(per))
    return r


# ---- boards ------------------------------------------------------------------------------------------------------
# 1. The hand-over (teaching): all three look outward, the court between them is safe; the eye can be taken only as it
#    flies, so she waits a beat to stand between 1 and 2 when 1 hands it on.
HANDOVER = Board('the hand-over', [
    '#########',
    '#...S...#',
    '#.......#',
    '#.1...2.#',
    '#...G...#',
    '#...3...#',
    '#.......#',
    '#########',
], {'1': 'L', '2': 'R', '3': 'D'})

# 2. The court: 1 and 2 look at each other as they pass the eye along their row (it can never be taken there), 3 looks
#    away down the court. The ring lies in the middle of the three. The eye must be taken on a diagonal, at its beat.
COURT = Board('the court', [
    '#########',
    '#.S~....#',
    '#~......#',
    '#.1...2.#',
    '#...G...#',
    '#..~3...#',
    '#.......#',
    '#.......#',
    '#########',
], {'1': 'R', '2': 'L', '3': 'D'})

BOARDS = [HANDOVER, COURT]

if __name__ == '__main__':
    for b in BOARDS: show(b); print()
