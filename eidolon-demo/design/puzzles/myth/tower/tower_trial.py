"""Leucothea's veil as a whole sanctuary: the White Goddess's basins climbing a hill in tiers (4/12, the owner: "I'd like
them as whole towers and great structures, and the floors to be played in combination with each other").

The rules of one basin are the veil's (veil_trial.py):
- She walks on land. The sea does not bear her, except where the veil floats: she steps from land onto it and puts it
  on; wearing it she swims every water place of her tier.
- When she steps from the water onto land, the veil goes back into the water behind her: it drifts from the place she
  left, straight back the way she came (opposite her last stroke), until the next place is not water.
- An arch 'A' is a bridge: land to her, water to the veil (it drifts under it).
What carries the veil from tier to tier (the links):
- A spout 'F' is an opening in a basin's front wall, its water falling to the basin below: a veil that drifts into it
  falls with the water and rests in the pool at the fall's foot. So the veil goes down by itself, never up.
- Arethusa's springs 'o': two still pools, one water (a cup thrown in at Olympia rose in Syracuse; the script's own
  law, only still water lets things pass between worlds). A veil that drifts into a spring, or is let go in one,
  sinks and rises in its twin, and rests there.
- Stairs join land on one tier to land on the next (one swipe up, one down). She never takes the veil up a stair.
Win: she stands on the ring 'G'. A tier: (name, title, (x, y) of its first place in the tower's grid, its water's height,
rows). The tower's grid as the cistern tower's: x to the screen's lower right, y to its lower left, every higher tier
further back along every line the eye looks along (so it never hides her).

usage: python3 tower_trial.py           (proves the tower: its way, its plans, each link cut, the obvious moves)
       python3 tower_trial.py sig FILE  (the solver's state after each move string in FILE, for the page's check)"""
from collections import deque, defaultdict
import json, random, sys

DIRS = {'U': (0, -1), 'D': (0, 1), 'L': (-1, 0), 'R': (1, 0)}
LAND = set('.SGA')
SWIM = set('~Vo')            # where she swims
WATER_V = set('~VAoF')       # where the veil drifts


class Tower:
    def __init__(s, tiers, stairs, spouts, springs, cut=()):
        s.tiers = tiers; s.kind = {}; s.tier = {}
        for t, (name, title, (ox, oy), z, rows) in enumerate(tiers):
            W = len(rows[0])
            for y, r in enumerate(rows):
                assert len(r) == W, (name, y)
                for x, c in enumerate(r):
                    q = (ox + x, oy + y)
                    assert q not in s.kind, ('tiers overlap', name, q)
                    s.kind[q] = c; s.tier[q] = t
                    if c == 'S': s.S = q
                    if c == 'G': s.G = q
                    if c == 'V': s.V = q
        # stairs: (foot, way up, head), neighbours in the grid, foot and head on land, the head one tier up
        s.stair = {}
        for foot, d, head in stairs:
            v = DIRS[d]
            assert (foot[0] + v[0], foot[1] + v[1]) == head, ('a stair between places not side by side', foot, head)
            assert s.kind[foot] in LAND and s.kind[head] in LAND and s.tier[head] == s.tier[foot] + 1, ('a bad stair', foot, head)
            s.stair[(foot, d)] = head; s.stair[(head, {'U': 'D', 'D': 'U', 'L': 'R', 'R': 'L'}[d])] = foot
        s.spout = {}; s.twin = {}
        for sp, foot in spouts:
            assert s.kind[sp] == 'F' and s.kind[foot] in SWIM and s.tier[foot] == s.tier[sp] - 1, ('a bad spout', sp)
            if ('spout', sp) not in cut: s.spout[sp] = foot
        for a, c in springs:
            assert s.kind[a] == 'o' and s.kind[c] == 'o' and s.tier[a] != s.tier[c], ('a bad spring pair', a, c)
            if ('spring', a) not in cut: s.twin[a] = c; s.twin[c] = a
        for q, c in s.kind.items():
            if c == 'F': assert q in s.spout or ('spout', q) in cut, ('a spout with no foot', q)
            if c == 'o' and not cut: assert q in s.twin, ('a lone spring', q)
        s.check_eye()

    def check_eye(s):
        """on every line the eye looks along (x - y the same), a higher tier lies further back (smaller x + y)"""
        by = defaultdict(list)
        for q, t in s.tier.items(): by[q[0] - q[1]].append((q[0] + q[1], t))
        for line in by.values():
            for a, ta in line:
                for c, tc in line:
                    if tc > ta: assert c < a, ('a higher tier in front of a lower one on an eye line', line)

    def at(s, q): return s.kind.get(q)


def drift(b, p, e):
    """the veil let go at p drifts along e. returns (where it rests, the places it passed, what took it: None, 'spout'
    or 'spring', and from where)"""
    path = [p]
    if p in b.twin: return b.twin[p], path, ('spring', p)
    c = p
    while True:
        n = (c[0] + e[0], c[1] + e[1])
        if b.tier.get(n) != b.tier[p] or b.kind[n] not in WATER_V: return c, path, None
        path.append(n)
        if n in b.twin: return b.twin[n], path, ('spring', n)
        if b.kind[n] == 'F':
            if n in b.spout: return b.spout[n], path, ('spout', n)
            return c, path[:-1], None        # a spout cut: a wall
        c = n


def move(b, st, d):
    """st = (her place, wearing the veil, the veil's place or None); returns (kind, new state, what happened):
    kind blocked | move | stair | win"""
    p, wear, veil = st
    v = DIRS[d]
    if not wear and (p, d) in b.stair:
        return 'stair', (b.stair[(p, d)], False, veil), None
    q = (p[0] + v[0], p[1] + v[1]); t = b.kind.get(q)
    if t is None or b.tier[q] != b.tier[p]: return 'blocked', None, None
    if not wear:
        if t in LAND: return ('win' if q == b.G else 'move'), (q, False, veil), None
        if q == veil: return 'move', (q, True, None), 'wear'
        return 'blocked', None, None
    if t in SWIM: return 'move', (q, True, None), None
    if t in LAND:
        rest, path, how = drift(b, p, (-v[0], -v[1]))
        return ('win' if q == b.G else 'move'), (q, False, rest), ('land', p, path, how)
    return 'blocked', None, None


def start(b): return (b.S, False, b.V)


def explore(b):
    s0 = start(b); dist = {s0: 0}; order = [s0]; dq = deque([s0]); succ = defaultdict(list); wins = set()
    while dq:
        s = dq.popleft()
        for d in DIRS:
            k, n, ev = move(b, s, d)
            if k == 'blocked': continue
            if k == 'win': wins.add(s); succ[s].append((d, 'WIN')); continue
            succ[s].append((d, n))
            if n not in dist: dist[n] = dist[s] + 1; dq.append(n); order.append(n)
    return s0, dist, order, succ, wins


def analyse(b):
    s0, dist, order, succ, wins = explore(b)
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
    # one shortest way
    par = {s0: None}; dq = deque([s0]); end = None
    while dq and end is None:
        s = dq.popleft()
        for d, n in succ[s]:
            if n == 'WIN': end = (s, d); break
            if n not in par: par[n] = (s, d); dq.append(n)
    path = [end[1]]; s = end[0]
    while par[s] is not None: s, d = par[s]; path.append(d)
    path.reverse()
    return dict(states=len(dist), dead=len(set(dist) - good), best=best, nshort=nshort, way=''.join(path), good=good,
                dist=dist, s0=s0)


def regions(b):
    """the land she can walk to from each land place (stairs included)"""
    reg = {}
    for q, c in b.kind.items():
        if c not in LAND or q in reg: continue
        rid = len(set(reg.values())); stack = [q]; reg[q] = rid
        while stack:
            u = stack.pop()
            nb = [w for w in ((u[0] + v[0], u[1] + v[1]) for v in DIRS.values()) if b.tier.get(w) == b.tier[u]]
            nb += [b.stair[(u, d)] for d in DIRS if (u, d) in b.stair]
            for w in nb:
                if b.kind.get(w) in LAND and w not in reg: reg[w] = rid; stack.append(w)
    return reg


def plans(b):
    """the decisions only: a plan node is (the land she can walk to, where the veil rests); an edge, a landing"""
    reg = regions(b)
    def basin(v):
        seen = {v}; stack = [v]
        while stack:
            u = stack.pop()
            for dv in DIRS.values():
                w = (u[0] + dv[0], u[1] + dv[1])
                if b.tier.get(w) == b.tier[v] and b.kind[w] in SWIM and w not in seen: seen.add(w); stack.append(w)
        return seen
    def nexts(node):
        r, v = node
        if not any(reg.get((v[0] + dv[0], v[1] + dv[1])) == r and b.tier[(v[0] + dv[0], v[1] + dv[1])] == b.tier[v]
                   for dv in DIRS.values()): return []
        out = {}
        for p in basin(v):
            for dn, dv in DIRS.items():
                q = (p[0] + dv[0], p[1] + dv[1])
                if b.tier.get(q) == b.tier[p] and b.kind[q] in LAND:
                    rest, path, how = drift(b, p, (-dv[0], -dv[1]))
                    out.setdefault((reg[q], rest), (p, q, dn, how))
        return list(out.items())
    gr = reg[b.G]; start_ = (reg[b.S], b.V); WIN = ('WIN',)
    reach = {start_}; stack = [start_]; edges = defaultdict(dict)
    while stack:
        u = stack.pop()
        for nn, land in nexts(u):
            if nn[0] == gr and land[1] == b.G: nn = WIN
            elif nn[0] == gr: pass
            edges[u].setdefault(nn, land)
            if nn != WIN and nn not in reach: reach.add(nn); stack.append(nn)
    canwin = {WIN}; ch = True
    while ch:
        ch = False
        for u in reach:
            if u not in canwin and set(edges[u]) & canwin: canwin.add(u); ch = True
    dist = {start_: 0}; cnt = {start_: 1}; dq = deque([start_])
    while dq:
        u = dq.popleft()
        if u == WIN: continue
        for nn in edges[u]:
            if nn not in dist: dist[nn] = dist[u] + 1; cnt[nn] = 0; dq.append(nn)
            if dist[nn] == dist[u] + 1: cnt[nn] += cnt[u]
    par = {start_: None}; dq = deque([start_])
    while dq:
        u = dq.popleft()
        if u == WIN: break
        for nn, land in edges[u].items():
            if nn not in par: par[nn] = (u, land); dq.append(nn)
    plan = []; u = WIN
    while u in par and par[u] is not None: pu, land = par[u]; plan.append((land, u)); u = pu
    plan.reverse()
    return dict(fewest=dist.get(WIN), nfewest=cnt.get(WIN, 0), nodes=len(reach), dead=len(reach - canwin), plan=plan)


def random_player(b, n=200, tries=1000, seed=1):
    r = random.Random(seed); ok = 0
    for _ in range(tries):
        st = start(b)
        for _ in range(n):
            k, nx, ev = move(b, st, r.choice('UDLR'))
            if k == 'win': ok += 1; break
            if nx is not None: st = nx
    return ok / tries


def sig(st):
    (x, y), w, v = st
    return f'{x},{y} {1 if w else 0} ' + ('-' if w else f'{v[0]},{v[1]}')


def simulate(b, moves):
    st = start(b)
    for n, d in enumerate(moves):
        k, nx, ev = move(b, st, d)
        if k == 'win': return f'win {n}'
        if nx is not None: st = nx
    return sig(st)


# ---- the sanctuary -----------------------------------------------------------------------------------------------
# '.' land, '~' water, '#' rock, 'A' an arch, 'F' a spout, 'o' a spring, 'S' her start, 'G' the ring, 'V' the veil.
# Each tier's rows: its back row first (toward the hill), its front row last (toward the sea and the eye).
T1 = ['.~o#..#',      # the harbour, at the sea: the spring-house at the back left (the pool at the spout's foot, the
      '...#.~~',      # spring Q), the back quay and its stair at the back right; the harbour; the front quay
      '####~~~',
      '#~V~~o~',      # the spring P in the harbour
      '...S...']
T2 = ['..~~~#',       # the fall: the long mole down the left (its stair up to the third tier, its stair down to the
      '.~~~~#',       # spring-house), the basin, the spring P's twin by the landing, the spout in the front wall
      '.~~~o.',
      '.F##..']
T3 = ['#~~~~#',       # the arch: a pool sealed behind a mole, the spring R in it under the arch; the spring Q's twin by
      '#~o~~#',       # the landing; the quay along the front to the stair up to the summit
      '##A##.',
      '#~~~o.',
      '......']
T4 = ['##....',       # the summit: the mole with its bridge, the ring on its rock in the far pool, the spring R's twin
      '#~~.~.',
      '#G~A~.',
      '#~~.o.',
      '#####.']
TIERS = [
    ('tier 1', 'το λιμάνι', (12, 5), 0.0, T1),
    ('tier 2', 'ο κρουνός', (12, 1), 1.0, T2),
    ('tier 3', 'η καμάρα', (6, 0), 2.0, T3),
    ('summit', 'η γέφυρα', (0, 0), 3.0, T4),
]
STAIRS = [((16, 5), 'U', (16, 4)),       # the harbour's back quay up to the fall's landing
          ((12, 5), 'U', (12, 4)),       # the spring-house up to the long mole (and down)
          ((12, 2), 'L', (11, 2)),       # the long mole up to the arch's landing
          ((6, 4), 'L', (5, 4))]         # the arch's quay up to the summit
SPOUTS = [((13, 4), (13, 5))]            # the fall: into the spring-house pool
SPRINGS = [((17, 8), (16, 3)),           # P: the harbour and the fall's basin
           ((14, 5), (10, 3)),           # Q: the spring-house and the arch's front pool
           ((8, 1), (4, 3))]             # R: the pool behind the arch and the summit
LINKS = [('spring', (17, 8), 'P: the harbour and the fall'), ('spout', (13, 4), 'the fall into the spring-house'),
         ('spring', (14, 5), 'Q: the spring-house and the arch'), ('spring', (8, 1), 'R: behind the arch and the summit')]


def build(cut=()): return Tower(TIERS, STAIRS, SPOUTS, SPRINGS, cut)


def tower_json():
    return dict(tiers=[dict(name=n, title=t, at=list(at), z=z, rows=rows) for n, t, at, z, rows in TIERS],
                stairs=[[list(a), d, list(c)] for a, d, c in STAIRS], spouts=[[list(a), list(c)] for a, c in SPOUTS],
                springs=[[list(a), list(c)] for a, c in SPRINGS])


def tell(b, way, out=print):
    st = start(b); line = []; t = b.tier[st[0]]
    for d in way:
        k, n, ev = move(b, st, d)
        mark = ''
        if ev == 'wear': mark = '+'
        if isinstance(ev, tuple):
            how = ev[3]
            mark = '*' + ('' if how is None else ('v' if how[0] == 'spout' else '^' if b.tier[n[2]] > b.tier[st[0]] else '_'))
        if k == 'stair': mark = '/'
        line.append(d + mark)
        if k == 'win': break
        if b.tier[n[0]] != t:
            out('  %s: %s' % (b.tiers[t][0], ' '.join(line))); line = []; t = b.tier[n[0]]
        st = n
    out('  %s: %s' % (b.tiers[t][0], ' '.join(line)))


def obvious(b, a):
    """the obvious local move on each tier: from where the solution comes onto a tier, the fewest swipes on that tier to
    the stair the solution leaves it by; does the state it leaves still win?"""
    good, s0, way = a['good'], a['s0'], a['way']
    visits = []; st = s0; t0 = b.tier[st[0]]; arrive = st
    for d in way:
        k, n, ev = move(b, st, d)
        if k == 'win': break
        if b.tier[n[0]] != t0: visits.append((t0, arrive, st[0])); t0 = b.tier[n[0]]; arrive = n
        st = n
    out = []
    for t, s1, exit_ in visits:
        dq = deque([(s1, '')]); seen = {s1}; found = None
        while dq and not found:
            s, p = dq.popleft()
            for d in DIRS:
                k, n, ev = move(b, s, d)
                if n is None or n in seen or k == 'stair' or b.tier[n[0]] != t: continue
                seen.add(n)
                if n[0] == exit_ and not n[1]: found = (p + d, n); break
                dq.append((n, p + d))
        if found:
            way_t = next(w for w in [found[0]])
            out.append((t, way_t, found[1], found[1] in good, s1 in good))
    return out


if __name__ == '__main__':
    if len(sys.argv) > 2 and sys.argv[1] == 'sig':
        b = build(); cases = json.load(open(sys.argv[2]))
        print(json.dumps([simulate(b, m) for m in cases])); sys.exit(0)
    if len(sys.argv) > 2 and sys.argv[1] == 'dead':
        b = build(); a = analyse(b); cases = json.load(open(sys.argv[2])); out = []
        for m in cases:
            st = start(b); won = False
            for d in m:
                k, nx, ev = move(b, st, d)
                if k == 'win': won = True; break
                if nx is not None: st = nx
            out.append(False if won else st not in a['good'])
        print(json.dumps(out)); sys.exit(0)
    if len(sys.argv) > 1 and sys.argv[1] == 'json':
        print(json.dumps(tower_json())); sys.exit(0)
    b = build(); a = analyse(b)
    if a is None: print('NO WAY'); sys.exit(1)
    P = plans(b)
    print(f'the sanctuary of the White Goddess: {a["best"]} swipes, shortest swipe sequences {a["nshort"]}, '
          f'{a["states"]} states ({a["dead"]} dead)')
    print(f'plans (the land she can walk + where the veil rests): {P["nodes"]} nodes, {P["dead"]} dead; '
          f'fewest landings {P["fewest"]}, plans of that length {P["nfewest"]}')
    for (p, q, d, how), nn in P['plan']:
        print(f'   land {q} from {p} going {d}' + (f' -> the veil {how[0]} at {how[1]} ->' if how else ' ->')
              + (' the ring' if nn == ('WIN',) else f' rests {nn[1]} (tier {b.tier[nn[1]] + 1})'))
    print('the way:', a['way']); tell(b, a['way'])
    print(f'a random player: {100 * random_player(b):.1f}% of 1000 tries of 200 swipes')
    for kind, at, name in LINKS:
        c = build(cut=[(kind, at)]); ca = analyse(c)
        print(f'cut {name}: ' + ('NO WAY' if ca is None else f'still a way in {ca["best"]}'))
    print('the obvious move on each tier (the fewest swipes from coming onto it to the stair the way leaves it by):')
    for t, p, s, ok, was in obvious(b, a):
        print(f'   {b.tiers[t][0]}: {p} ({len(p)} swipes) -> ' + ('still wins' if ok else 'can never win (a dead state)'))
