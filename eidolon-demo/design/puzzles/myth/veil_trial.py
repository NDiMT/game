"""Leucothea's veil (Odyssey 5: Ino gives the drowning Odysseus her veil; "when you touch land, throw it back into the
sea, and turn your face away").

Rules
- She walks on land. The sea will not bear her, except where the veil floats: she steps from land onto the veil and
  puts it on.
- Wearing the veil she swims: every sea cell is open to her (rocks stop her).
- When she steps from the sea onto land, the veil goes back to the sea behind her: it drifts from the sea cell she
  left, straight back the way she came (the opposite of her last stroke), until the next cell is not water.
- An arch 'A' is a bridge: land to her (she walks over it, she lands on it from the sea), water to the veil (it drifts
  under it). So the veil can pass from one basin to the next only under an arch, and only as it drifts.
- The veil that drifts off the board is gone (Ino takes it back): no way on.
- Win: she stands on the ring 'G'.

cells: '.' land, '~' sea, '#' rock, 'A' arch, 'S' start (land), 'G' ring (land), 'V' the veil (on the sea)

usage: python3 -I veil_trial.py        (proves the boards, prints their ways)"""
from collections import deque, defaultdict

DIRS = {'U': (0, -1), 'D': (0, 1), 'L': (-1, 0), 'R': (1, 0)}
LAND = set('.SGA')
WATER_V = set('~VA')          # what the veil drifts through
SEA_H = set('~V')             # what she swims through


class Board:
    def __init__(s, name, rows):
        s.name = name; s.rows = rows; s.H = len(rows); s.W = len(rows[0])
        for y, r in enumerate(rows):
            assert len(r) == s.W, (name, y)
            for x, c in enumerate(r):
                if c == 'S': s.S = (x, y)
                if c == 'G': s.G = (x, y)
                if c == 'V': s.V = (x, y)

    def at(s, q):
        x, y = q
        if 0 <= x < s.W and 0 <= y < s.H: return s.rows[y][x]
        return None


def drift(b, p, e):
    """the veil goes back into the sea at p and drifts along e until the next cell is not water"""
    c = p
    while True:
        n = (c[0] + e[0], c[1] + e[1]); t = b.at(n)
        if t is None: return 'lost'
        if t not in WATER_V: return c
        c = n


def move(b, st, d):
    """st = (pos, wearing, veil); returns ('blocked'|'move'|'win', new state, landing info)"""
    p, wear, veil = st
    dx, dy = DIRS[d]; q = (p[0] + dx, p[1] + dy); t = b.at(q)
    if t is None or t == '#': return 'blocked', None, None
    if not wear:
        if t in LAND:
            return ('win' if q == b.G else 'move'), (q, False, veil), None
        if q == veil: return 'move', (q, True, None), None          # puts the veil on
        return 'blocked', None, None
    if t in SEA_H: return 'move', (q, True, None), None             # swims
    nv = drift(b, p, (-dx, -dy))                                    # ashore: the veil goes back behind her
    return ('win' if q == b.G else 'move'), (q, False, nv), (p, q, d, nv)


def analyse(b):
    s0 = (b.S, False, b.V)
    dist = {s0: 0}; order = [s0]; dq = deque([s0]); succ = defaultdict(list); wins = set()
    while dq:
        s = dq.popleft()
        for d in DIRS:
            k, n, info = move(b, s, d)
            if k == 'blocked': continue
            if k == 'win': wins.add(s); succ[s].append((d, 'WIN', info)); continue
            succ[s].append((d, n, info))
            if n not in dist: dist[n] = dist[s] + 1; dq.append(n); order.append(n)
    if not wins: return None
    # states that can still win (reverse reachability)
    pred = defaultdict(set)
    for s, lst in succ.items():
        for d, n, _ in lst:
            if n != 'WIN': pred[n].add(s)
    good = set(wins); stack = list(wins)
    while stack:
        s = stack.pop()
        for p in pred[s]:
            if p not in good: good.add(p); stack.append(p)
    dead = [s for s in dist if s not in good]
    best = min(dist[s] for s in wins) + 1
    # number of shortest swipe sequences (count paths in the BFS layers)
    ways = defaultdict(int); ways[s0] = 1
    for s in order:
        for d, n, _ in succ[s]:
            if n != 'WIN' and dist.get(n) == dist[s] + 1: ways[n] += ways[s]
    nshort = sum(ways[s] for s in wins if dist[s] + 1 == best)
    # one shortest way, written out
    par = {s0: None}; dq = deque([s0]); end = None
    while dq and end is None:
        s = dq.popleft()
        for d, n, info in succ[s]:
            if n == 'WIN': end = (s, d, info); break
            if n not in par: par[n] = (s, d, info); dq.append(n)
    path = []; s, d, info = end; path.append((d, info))
    while par[s] is not None:
        ps, pd, pinfo = par[s]; path.append((pd, pinfo)); s = ps
    path.reverse()
    return dict(states=len(dist), dead=len(dead), best=best, nshort=nshort, path=path, dead_list=dead, good=good,
                dist=dist, succ=succ, wins=wins)


def plans(b):
    """the decisions only: where she lands and where the veil comes to rest. A plan node is (the land she can walk to,
    the veil's place); returns every plan that wins without coming back to a plan node, and the dead plan nodes."""
    land_cells = [(x, y) for y in range(b.H) for x in range(b.W) if b.rows[y][x] in LAND]
    region = {}
    for c in land_cells:
        if c in region: continue
        rid = len(set(region.values())); stack = [c]; region[c] = rid
        while stack:
            u = stack.pop()
            for dx, dy in DIRS.values():
                v = (u[0] + dx, u[1] + dy)
                if b.at(v) in LAND and v not in region: region[v] = rid; stack.append(v)
    def basin(v):
        seen = {v}; stack = [v]
        while stack:
            u = stack.pop()
            for dx, dy in DIRS.values():
                w = (u[0] + dx, u[1] + dy)
                if b.at(w) in SEA_H and w not in seen: seen.add(w); stack.append(w)
        return seen
    def nexts(node):
        r, v = node
        if v == 'lost': return []
        if not any(region.get((v[0] + dx, v[1] + dy)) == r for dx, dy in DIRS.values()): return []
        out = set()
        for p in basin(v):
            for dn, (dx, dy) in DIRS.items():
                q = (p[0] + dx, p[1] + dy)
                if b.at(q) in LAND: out.add(((region[q], drift(b, p, (-dx, -dy))), (p, q, dn)))
        return sorted(out, key=str)
    gr = region[b.G]; start = (region[b.S], b.V)
    WIN = ('WIN',)
    if start[0] == gr: return dict(fewest=0, nfewest=1, nodes=1, dead=0, must=[], plan=[], region=region)
    reach = {start}; stack = [start]; edges = defaultdict(dict)
    while stack:
        u = stack.pop()
        for nn, land in nexts(u):
            if nn[0] == gr: nn = WIN
            edges[u].setdefault(nn, land)
            if nn != WIN and nn not in reach: reach.add(nn); stack.append(nn)
    canwin = {WIN}; ch = True
    while ch:
        ch = False
        for u in reach:
            if u not in canwin and set(edges[u]) & canwin: canwin.add(u); ch = True
    # fewest crossings, and how many plans of that length (by the nodes they pass)
    dist = {start: 0}; dq = deque([start]); cnt = {start: 1}; order = [start]
    while dq:
        u = dq.popleft()
        if u == WIN: continue
        for nn in edges[u]:
            if nn not in dist: dist[nn] = dist[u] + 1; cnt[nn] = 0; dq.append(nn); order.append(nn)
            if dist[nn] == dist[u] + 1: cnt[nn] += cnt[u]
    # nodes every winning plan must pass (take one out: can the start still win?)
    def wins_without(x):
        seen = {start}; st = [start]
        while st:
            u = st.pop()
            if u == WIN: return True
            for nn in edges.get(u, {}):
                if nn != x and nn not in seen: seen.add(nn); st.append(nn)
        return False
    must = [u for u in reach if u != start and not wins_without(u)]
    # one plan of fewest crossings
    par = {start: None}; dq = deque([start])
    while dq:
        u = dq.popleft()
        if u == WIN: break
        for nn, land in edges[u].items():
            if nn not in par: par[nn] = (u, land); dq.append(nn)
    plan = []; u = WIN
    if WIN not in par: return dict(fewest=None, nfewest=0, nodes=len(reach), dead=len(reach - canwin), must=[], plan=[],
                                   region=region)
    while par[u] is not None: pu, land = par[u]; plan.append((land, u)); u = pu
    plan.reverse()
    return dict(fewest=dist.get(WIN), nfewest=cnt.get(WIN, 0), nodes=len(reach), dead=len(reach - canwin),
                must=must, plan=plan, region=region)


def show(b):
    r = analyse(b)
    print(f'== {b.name}  ({b.W}x{b.H})')
    for row in b.rows: print('   ' + row)
    if r is None: print('   NO SOLUTION'); return None
    P = plans(b)
    print(f'   states {r["states"]}, dead states {r["dead"]} (reachable, cannot win any more)')
    print(f'   minimum swipes {r["best"]}, shortest swipe sequences {r["nshort"]}')
    print(f'   plans (a node = the land she can walk + where the veil rests): {P["nodes"]} reachable, '
          f'{P["dead"]} dead; fewest crossings {P["fewest"]}, plans of that length {P["nfewest"]}')
    print(f'   plan nodes every win must pass: ' + ', '.join(f'veil at {u[1]}' for u in P['must']))
    for (p, q, d), nn in P['plan']:
        print(f'     land {q} from {p} going {d} -> ' + ('the ring' if nn == ('WIN',) else f'veil rests {nn[1]}'))
    seq = ''.join(d for d, _ in r['path'])
    print(f'   one shortest way: {seq}')
    for d, info in r['path']:
        if info: print(f'     lands {info[1]} going {info[2]}: the veil drifts back to {info[3]}')
    return r


# ---- boards ------------------------------------------------------------------------------------------------------
# 1. Turn away. Two basins joined under an arch. The veil can reach the north basin only drifting north under the arch,
#    so she must swim AWAY from it: land on the south quay going south, her back to the arch.
FACE_AWAY = Board('face away', [
    '#########',
    '#~~~#~~~#',
    '#~G~#~~~#',
    '#~~~~~~~#',
    '#S..A...#',
    '#~~V~~~.#',
    '#.......#',
    '#########',
])

# 2. Two moles. Three basins, two moles, four arches. Pick the veil up and step straight back ashore: it drifts back
#    under the arch behind it and a rock stops it. Board it from the bridge, and send it on under the next mole the same
#    way, landing going south. The arch beside the first is a trap: through it the veil drifts under both moles at once
#    and out into open water, where no one can reach it.
TWO_MOLES = Board('two moles', [
    '#########',
    '#~G~~~~~#',
    '#~~~~~~~#',
    '#.A.A...#',
    '#.~#~~~~#',
    '#.~~~~#~#',
    '#..AA...#',
    '#.~V~~~~#',
    '#.S.....#',
    '#########',
])

BOARDS = [FACE_AWAY, TWO_MOLES]

if __name__ == '__main__':
    for b in BOARDS: show(b); print()
