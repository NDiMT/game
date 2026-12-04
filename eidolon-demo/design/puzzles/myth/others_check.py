"""Quick BFS checks of the small example boards of the other ideas (not full proofs: each board is only shown to be
solvable, with its fewest swipes and how many shortest ways). Scratch."""
from collections import deque

DIRS = {'U': (0, -1), 'D': (0, 1), 'L': (-1, 0), 'R': (1, 0)}


def at(rows, q):
    x, y = q
    return rows[y][x] if 0 <= y < len(rows) and 0 <= x < len(rows[0]) else '#'


def find(rows, c):
    return next((x, y) for y, r in enumerate(rows) for x, ch in enumerate(r) if ch == c)


def bfs(s0, step, label):
    """step(state, d) -> ('win'|'move'|'no', new state)"""
    dq = deque([(s0, '')]); seen = {s0}; best = None; sols = []
    while dq:
        s, path = dq.popleft()
        if best is not None and len(path) >= best: continue
        for d in DIRS:
            k, n = step(s, d)
            if k == 'win':
                if best is None or len(path) + 1 < best: best = len(path) + 1; sols = []
                sols.append(path + d)
            elif k == 'move' and n not in seen: seen.add(n); dq.append((n, path + d))
    print(f'  {label}: fewest swipes {best}, shortest ways {len(sols)}: {sols[:5]}  (states {len(seen)})')
    return best, sols


# ---- 3. The pool that keeps: ending a step beside still water and facing it, she is kept (start again) ----------
POOL = ['#######',
        '#S.o.G#',
        '#.o...#',
        '#.....#',
        '#######']


def pool_step(s, d):
    p, f = s
    dx, dy = DIRS[d]; q = (p[0] + dx, p[1] + dy); t = at(POOL, q)
    if t in '#o': return 'no', None
    ahead = at(POOL, (q[0] + dx, q[1] + dy))
    if ahead == 'o': return 'no', None                     # she looks into the pool: kept (start again)
    if t == 'G': return 'win', None
    return 'move', (q, d)


# ---- 4. The seabed: down anywhere, up only by what stands in the sea; islands are walls below ----------------------
SEABED = ['##########',
          '#S.~~.~~.#',
          '#..~P.~QG#',
          '#..~~.~~.#',
          '##########']
LAND = set('.SG')


def seabed_step(s, d):
    p, low = s                                             # low: she is on the seabed
    dx, dy = DIRS[d]; q = (p[0] + dx, p[1] + dy); t = at(SEABED, q)
    if t == '#': return 'no', None
    if not low:
        if t in LAND: return ('win' if t == 'G' else 'move'), (q, False)
        if t in 'PQ': return 'move', (q, False)            # from land or a top onto a top
        return 'move', (q, True)                           # off the edge: she sinks to the seabed there
    if t == '~': return 'move', (q, True)
    if t in 'PQ': return 'move', (q, False)                # climbs what stands in the sea, to its top
    return 'no', None                                      # an island is a wall below


# ---- 5. The clashing rocks: they clash one swipe after something enters; shut 2, parting 2 (deaf), then open;
#         once she has passed through unharmed they stand open for ever ---------------------------------------------
ROCKS = ['#########',
         '##.######',
         '#S.XX..G#',
         '#########']


def rocks_step(s, d):
    p, phase, k, fixed = s                                 # phase: open|closing|shut|parting, k swipes left in it
    dx, dy = DIRS[d]; q = (p[0] + dx, p[1] + dy); t = at(ROCKS, q)
    if t == '#': return 'no', None
    if t == 'X' and phase == 'shut' and not fixed: return 'no', None
    if t == 'G': return 'win', None
    if fixed: return 'move', (q, 'open', 0, True)
    inside = t == 'X'
    if phase == 'open': nphase, nk = ('closing', 0) if inside else ('open', 0)
    elif phase == 'closing':
        if inside: return 'no', None                       # they clash on her: start again
        nphase, nk = 'shut', 2
    elif phase == 'shut': nphase, nk = ('shut', k - 1) if k > 1 else ('parting', 2)
    else:
        if k > 1: nphase, nk = 'parting', k - 1
        else: nphase, nk = ('closing', 0) if inside else ('open', 0)
    nfixed = at(ROCKS, p) == 'X' and q[0] > 4              # came out on the far side unharmed: fixed for ever
    return 'move', (q, nphase, nk, nfixed)


# ---- 6. Lethe's spring: cracked slabs sink when she steps off them; the plate opens the gate; the spring makes the
#         world forget everything (slabs rise, the gate shuts); she stays ------------------------------------------
LETHE = ['#########',
         '#S=====K#',
         '####=##L#',
         '####D####',
         '####G####',
         '#########']


def lethe_step(s, d):
    p, sunk, gate = s
    dx, dy = DIRS[d]; q = (p[0] + dx, p[1] + dy); t = at(LETHE, q)
    if t == '#' or q in sunk: return 'no', None
    if t == 'D' and not gate: return 'no', None
    if t == 'G': return 'win', None
    nsunk = set(sunk)
    if at(LETHE, p) == '=': nsunk.add(p)                   # the cracked slab she left sinks
    ngate = gate or t == 'K'
    if t == 'L': nsunk = set(); ngate = False              # the world forgets
    return 'move', (q, frozenset(nsunk), ngate)


# ---- 8. The Sirens: on a song line over water she is drawn toward the Siren until a mast beside her holds her;
#         drawn onto the Siren's rock: lost --------------------------------------------------------------------------
SIRENS = ['#########',
          '###.G####',
          '#S~~~~~Y#',
          '####|####',
          '#########']


def sirens_step(s, d):
    p = s
    dx, dy = DIRS[d]; q = (p[0] + dx, p[1] + dy); t = at(SIRENS, q)
    if t in '#|Y': return 'no', None
    if t == 'G': return 'win', None
    if t == '~':
        y = find(SIRENS, 'Y')
        if q[1] != y[1]: return 'no', None                 # plain water off the song: she sinks
        sx = 1 if y[0] > q[0] else -1; c = q
        while True:
            if any(at(SIRENS, (c[0] + ex, c[1] + ey)) == '|' for ex, ey in DIRS.values()): return 'move', c
            n = (c[0] + sx, c[1])
            if at(SIRENS, n) == 'Y': return 'no', None     # drawn onto her rock: lost
            c = n
    return 'move', q


if __name__ == '__main__':
    print('3. the pool that keeps'); bfs((find(POOL, 'S'), 'D'), pool_step, 'pool')
    print('4. the seabed'); bfs((find(SEABED, 'S'), False), seabed_step, 'seabed')
    print('5. the clashing rocks'); bfs((find(ROCKS, 'S'), 'open', 0, False), rocks_step, 'rocks')
    print('6. Lethe'); bfs((find(LETHE, 'S'), frozenset(), False), lethe_step, 'lethe')
    print('8. the Sirens'); bfs(find(SIRENS, 'S'), sirens_step, 'sirens')
