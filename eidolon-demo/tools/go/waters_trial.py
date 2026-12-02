"""The waters (2/12; the owner, of six ideas of water travelling from floor to floor in a tower: "a demo for all").
One engine for six small towers, each showing one way the water goes from floor to floor; the cistern's rules
(tools/go/cistern_trial.py) are its ground:
 - The floors are stacked straight up the picture, each 3 places back along the eye's line (as the cistern's); every
   stair climbs from a floor's back corner to the next one's landing; a floor's places stand at heights in measures.
 - A floor holds one or more basins ('bas' rows give a place its basin; otherwise the floor's own). A basin's water
   stands at a level from 0 to the floor's brim. Floating slabs ('r') stand at the level of their basin's water;
   pillars ('1', '2') at their own height, under the water when it stands higher; the rim ('#') at the brim; a basin's
   floor ('_', and the gate 'g') is walked only when it is empty; deep water ('.') never.
 - She steps only between things of one height on her floor, and from floor to floor only by a stair.
 - Devices: a swipe into one works it, she does not move; it will not work if the water would rise over the stone
   she stands on (on a slab she rides it):
     spout [a, b]       one measure falls from basin a into basin b ('sea' at either end: the screw, the sluice);
     lever [n]          turns gate n of the stream (the cascade): the stream goes the other way;
     pipe [a, b]        opens the pipe between a and b: the water seeks one height in both (communicating vessels),
                        a measure at a time from the higher surface while they stand two or more apart;
     jar [a]            fills her jar with a measure of a's water, or pours the jar's measure into a;
     hero [a, b, c, s]  Hero's fountain: a measure falls from a into b's sealed vessel, and the air it drives pushes a
                        measure from c up the pipe into s.
 - The cascade (`flow`): a spring feeds a basin; each basin runs on into another, or by a gate into one of two, or into
   the sea; the basins the stream runs through are full, every other one of the stream's is empty.
 - Mills (`wheels`): a wheel of spokes over a basin (its hub 'O', the places its spokes sweep '+'), at the rim's height;
   after each of her swipes, while its basin is full (the stream runs through it), it turns a quarter clockwise, and
   she rides it if she stands on a spoke.
 - Siphons (`siphon`, the cup of Pythagoras): a basin filled to its brim empties all at once into its siphon's basin
   (what does not fit runs into the sea), which may fill and empty in turn.
 - She reaches the gate: done.
usage: python3 -I tools/go/waters_trial.py [name]      (proves the towers and prints their ways)"""
from collections import deque
import random
D4 = {(1, 0): 'R', (-1, 0): 'L', (0, 1): 'D', (0, -1): 'U'}
DV = {v: k for k, v in D4.items()}


def cw(v, k):
    for _ in range(k % 4): v = (-v[1], v[0])
    return v


class Tower:
    def __init__(s, T):
        s.T = T; s.kind = {}; s.floor_of = {}; s.basin_of = {}; s.G = None; s.S = tuple(T['start'])
        s.bids = list(T['basins']); s.bix = {b: i for i, b in enumerate(s.bids)}
        s.bfloor = [T['basins'][b]['floor'] for b in s.bids]; s.lv0 = [T['basins'][b].get('lv', 0) for b in s.bids]
        s.base = [f['base'] for f in T['floors']]; s.cap = [f['cap'] for f in T['floors']]
        for fi, f in enumerate(T['floors']):
            ox, oy = f['at']; W = len(f['rows'][0])
            for y, r in enumerate(f['rows']):
                if len(r) != W: raise ValueError('%s: rows of other lengths' % f['name'])
                for x, c in enumerate(r):
                    q = (ox + x, oy + y)
                    if q in s.floor_of: raise ValueError('%s overlaps at %s' % (f['name'], q))
                    s.floor_of[q] = fi; s.kind[q] = c
                    if c in 'Gg': s.G = q
                    if c in 'r_g.123+O':
                        bc = f['bas'][y][x] if 'bas' in f else f['basin']
                        if bc != ' ': s.basin_of[q] = s.bix[bc]
        s.up = {}; s.down = {}
        for foot, d, head in T.get('stairs', []):
            v = DV[d]; s.up[(tuple(foot), v)] = tuple(head); s.down[(tuple(head), (-v[0], -v[1]))] = tuple(foot)
        s.dev = {}
        for dv in T.get('devices', []):
            q = tuple(dv[0])
            if s.kind.get(q) != 'v': raise ValueError('a device without its place at %s' % (q,))
            s.dev[q] = (dv[1],) + tuple(s.bix.get(a, a) if isinstance(a, str) else a for a in dv[2:])
        for q, c in s.kind.items():
            if c == 'v' and q not in s.dev: raise ValueError('a place for a device with none at %s' % (q,))
        fl = T.get('flow')
        s.flow = None
        if fl:
            out = {}
            for b, t in fl['out'].items():
                out[s.bix[b]] = ('gate', t[1], s.bix.get(t[2], t[2]), s.bix.get(t[3], t[3])) if isinstance(t, list) else s.bix.get(t, t)
            s.flow = (s.bix[fl['source']], out); s.sw0 = tuple(T.get('switches', []))
        else: s.sw0 = ()
        s.siphon = {s.bix[a]: s.bix.get(t, t) for a, t in T.get('siphon', {}).items()}
        s.wheels = []
        for w in T.get('wheels', []):
            s.wheels.append((tuple(w['hub']), [tuple(a) for a in w['arms']], s.bix[w['basin']]))
        s.wheel_at = {}
        for i, (h, arms, b) in enumerate(s.wheels):
            for d in [(0, -1), (1, 0), (0, 1), (-1, 0)]: s.wheel_at[(h[0] + d[0], h[1] + d[1])] = (i, d)
        s.jar = T.get('jar', False)

    def capb(s, b): return s.cap[s.bfloor[b]]

    def height(s, q, st):
        c = s.kind.get(q)
        if c is None: return None
        f = s.floor_of[q]; B = s.base[f]
        if c in '#SG': return B + s.cap[f]
        if c == 'O': return B + s.cap[f]
        if c == '+':
            i, d = s.wheel_at[q]; h, arms, b = s.wheels[i]
            return B + s.cap[f] if cw(d, -st[4][i]) in arms else None
        if q not in s.basin_of: return None
        L = st[1][s.basin_of[q]]
        if c == 'r': return B + L
        if c.isdigit(): return B + int(c) if L <= int(c) else None
        if c in '_g': return B if L == 0 else None
        return None

    def flowed(s, lv, sw):
        """the levels with the stream's basins full and the rest of the stream's empty"""
        if not s.flow: return lv
        src, out = s.flow; nl = list(lv); on = set(); b = src
        while b not in ('sea', None) and b not in on:
            on.add(b); t = out.get(b, 'sea')
            b = (t[2] if sw[t[1]] == 0 else t[3]) if isinstance(t, tuple) else t
        for x in set(out) | {src} | {t for t in out.values() if isinstance(t, int)}:
            if isinstance(x, int): nl[x] = s.capb(x) if x in on else 0
        for t in out.values():
            if isinstance(t, tuple):
                for x in t[2:]:
                    if isinstance(x, int): nl[x] = s.capb(x) if x in on else 0
        return tuple(nl)

    def on_stream(s, lv, sw):
        if not s.flow: return set()
        src, out = s.flow; on = set(); b = src
        while b not in ('sea', None) and b not in on:
            on.add(b); t = out.get(b, 'sea')
            b = (t[2] if sw[t[1]] == 0 else t[3]) if isinstance(t, tuple) else t
        return on

    def siphons(s, lv):
        lv = list(lv); n = 0
        while True:
            hit = [a for a, t in s.siphon.items() if lv[a] >= s.capb(a)]
            if not hit or n > 20: return tuple(lv)
            for a in hit:
                amt = lv[a]; lv[a] = 0; t = s.siphon[a]
                if t != 'sea': lv[t] = min(s.capb(t), lv[t] + amt)
            n += 1


def start(b):
    sw = b.sw0
    return (b.S, b.flowed(tuple(b.lv0), sw), sw, 0, tuple(0 for _ in b.wheels))


def turn_mills(b, st):
    """after a swipe: each mill whose basin is full turns a quarter, and carries her if she is on a spoke"""
    h, lv, sw, jar, rot = st
    if not b.wheels: return st
    nr = list(rot)
    for i, (hub, arms, bs) in enumerate(b.wheels):
        if lv[bs] >= b.capb(bs):
            nr[i] = (nr[i] + 1) % 4
            if h in b.wheel_at and b.wheel_at[h][0] == i:
                d = b.wheel_at[h][1]; d2 = cw(d, 1); h = (hub[0] + d2[0], hub[1] + d2[1])
    return (h, lv, sw, jar, tuple(nr))


def act(b, st, dv):
    """a device worked: the new levels, switches and jar, or (None, why)"""
    h, lv, sw, jar, rot = st; kind = dv[0]; nl = list(lv); nsw = sw; nj = jar
    room = lambda x: x == 'sea' or nl[x] < b.capb(x)
    has = lambda x: x == 'sea' or nl[x] > 0
    if kind == 'spout':
        a, c = dv[1], dv[2]
        if not has(a): return None, 'empty'
        if not room(c): return None, 'full'
        if a != 'sea': nl[a] -= 1
        if c != 'sea': nl[c] += 1
    elif kind == 'lever':
        n = dv[1]; nsw = tuple((x ^ 1) if i == n else x for i, x in enumerate(sw))
    elif kind == 'pipe':
        a, c = dv[1], dv[2]; moved = 0
        while True:
            sa, sc = b.base[b.bfloor[a]] + nl[a], b.base[b.bfloor[c]] + nl[c]
            hi, lo = (a, c) if sa >= sc else (c, a)
            if abs(sa - sc) >= 2 and nl[hi] > 0 and nl[lo] < b.capb(lo): nl[hi] -= 1; nl[lo] += 1; moved += 1
            else: break
        if not moved: return None, 'still'
    elif kind == 'jar':
        a = dv[1]
        if jar == 0:
            if nl[a] == 0: return None, 'empty'
            nl[a] -= 1; nj = 1
        else:
            if nl[a] >= b.capb(a): return None, 'full'
            nl[a] += 1; nj = 0
    elif kind == 'hero':
        a, c2, c, s2 = dv[1:5]
        if not has(a) or not has(c): return None, 'empty'
        if not room(c2) or not room(s2): return None, 'full'
        for x, dd in ((a, -1), (c2, 1), (c, -1), (s2, 1)):
            if x != 'sea': nl[x] += dd
    nl = b.siphons(nl); nl = b.flowed(tuple(nl), nsw)
    return (tuple(nl), nsw, nj), None


def move(b, st, d):
    """one swipe: (kind, new state, what happened); kind: blocked | move | stair | work | win"""
    h, lv, sw, jar, rot = st
    q = (h[0] + d[0], h[1] + d[1])
    if b.kind.get(q) == 'v' and b.floor_of[q] == b.floor_of[h]:
        r, why = act(b, st, b.dev[q])
        if r is None: return 'blocked', None, (why, q)
        n = (h,) + r + (rot,)
        if b.height(h, n) is None: return 'blocked', None, ('drown', q)
        return 'work', turn_mills(b, n), (q,)
    if (h, d) in b.up or (h, d) in b.down:
        q = b.up.get((h, d)) or b.down.get((h, d))
        if b.height(q, st) is None: return 'blocked', None, None
        if q == b.G: return 'win', None, None
        return 'stair', turn_mills(b, (q, lv, sw, jar, rot)), None
    if b.floor_of.get(q) != b.floor_of.get(h): return 'blocked', None, None
    hq = b.height(q, st)
    if hq is None or hq != b.height(h, st): return 'blocked', None, None
    if q == b.G: return 'win', None, None
    return 'move', turn_mills(b, (q, lv, sw, jar, rot)), None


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
    path = []; s = s0; works = 0; downs = 0
    while True:
        if dist[s] == 1: path.append(next(d for d, n in edges[s] if n == 'win')); break
        for d, n in edges[s]:
            if n != 'win' and dist.get(n, 10 ** 9) == dist[s] - 1:
                k, _, ev = move(b, s, d)
                works += k == 'work'; downs += k == 'stair' and (s[0], d) in b.down
                path.append(d); s = n; break
    return dict(L=dist[s0], ways=cnt(s0) if count else None, states=len(seen), dead=sum(1 for x in seen if x not in dist),
                path=path, works=works, downs=downs)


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
        line.append(D4[d] + ('*' if k == 'work' else '^' if k == 'stair' else ''))
        if k == 'win': break
        if b.floor_of[n[0]] != f: out('    %s: %s' % (b.T['floors'][f]['name'], ' '.join(line))); line = []; f = b.floor_of[n[0]]
        st = n
    out('    %s: %s' % (b.T['floors'][f]['name'], ' '.join(line)))


def stack(n):
    """the places of n floors of 5 x 3 stacked straight up the picture, and the stairs between them"""
    at = [(3 * (n - 1 - i), 3 * (n - 1 - i)) for i in range(n)]
    stairs = [(at[i], 'U', (at[i][0], at[i][1] - 1)) for i in range(n - 1)]
    return at, stairs


# Six small towers, laid by hand and proven, one way each: the cascade (21 swipes), the mill (14), the cup of Pythagoras
# (15), communicating vessels (8), the jar (9, one trip back down), Hero's fountain (12).
TOWERS = {
    'cascade': {'floors': [{'name': 'floor 1',
                 'base': 0,
                 'cap': 1,
                 'rows': ['#r#r.', '..vr.', '...#.'],
                 'bas': ['aa bb', 'aa bb', 'aa bb'],
                 'basin': 'a',
                 'at': [6, 6]},
                {'name': 'floor 2',
                 'base': 3,
                 'cap': 1,
                 'rows': ['#r...', '.rvr.', '.r##.'],
                 'bas': ['cc dd', 'cc dd', 'cc dd'],
                 'basin': 'c',
                 'at': [3, 3]},
                {'name': 'top',
                 'base': 6,
                 'cap': 1,
                 'rows': ['.....', '..v#.', 'g_r#.'],
                 'bas': ['wweee', 'ff  e', 'fff e'],
                 'basin': 'e',
                 'at': [0, 0]}],
     'stairs': [[[6, 6], 'U', [6, 5]], [[3, 3], 'U', [3, 2]]],
     'devices': [[[8, 7], 'lever', 2], [[5, 4], 'lever', 1], [[2, 1], 'lever', 0]],
     'start': [9, 8],
     'basins': {'a': {'floor': 0},
                'b': {'floor': 0},
                'c': {'floor': 1},
                'd': {'floor': 1},
                'e': {'floor': 2},
                'f': {'floor': 2},
                'w': {'floor': 2, 'lv': 1}},
     'flow': {'source': 'w',
              'out': {'w': ['gate', 0, 'f', 'e'],
                      'f': 'sea',
                      'e': ['gate', 1, 'c', 'd'],
                      'c': 'sea',
                      'd': ['gate', 2, 'a', 'b'],
                      'a': 'sea',
                      'b': 'sea'}},
     'switches': [1, 1, 1]},  
    'mill': {'floors': [{'name': 'floor 1',
                 'base': 0,
                 'cap': 1,
                 'rows': ['##+..', '#+O+#', '..+.v'],
                 'bas': ['  mmm', ' mmm ', ' mmm '],
                 'basin': 'm',
                 'at': [3, 3]},
                {'name': 'top',
                 'base': 4,
                 'cap': 1,
                 'rows': ['.....', '..v#.', 'g_r#.'],
                 'bas': ['wweee', 'ff  e', 'fff e'],
                 'basin': 'e',
                 'at': [0, 0]}],
     'stairs': [[[3, 3], 'U', [3, 2]]],
     'devices': [[[7, 5], 'lever', 1], [[2, 1], 'lever', 0]],
     'start': [7, 4],
     'basins': {'m': {'floor': 0}, 'e': {'floor': 1}, 'f': {'floor': 1}, 'w': {'floor': 1, 'lv': 1}},
     'flow': {'source': 'w',
              'out': {'w': ['gate', 0, 'f', 'e'], 'f': 'sea', 'e': ['gate', 1, 'sea', 'm'], 'm': 'sea'}},
     'switches': [1, 0],
     'wheels': [{'hub': [5, 4], 'arms': [[0, 1], [0, -1]], 'basin': 'm'}]},  
    'siphon': {'floors': [{'name': 'floor 1',
                 'base': 0,
                 'cap': 2,
                 'rows': ['_rv..', '.1...', '.....'],
                 'basin': 'a',
                 'at': [6, 6]},
                {'name': 'floor 2',
                 'base': 3,
                 'cap': 3,
                 'rows': ['___..', '.vr..', '..11.'],
                 'basin': 'b',
                 'at': [3, 3]},
                {'name': 'top',
                 'base': 7,
                 'cap': 2,
                 'rows': ['.....', '.....', 'g___.'],
                 'basin': 'c',
                 'at': [0, 0]}],
     'stairs': [[[6, 6], 'U', [6, 5]], [[3, 3], 'U', [3, 2]]],
     'devices': [[[8, 6], 'spout', 'b', 'a'], [[4, 4], 'spout', 'c', 'b']],
     'start': [7, 7],
     'basins': {'a': {'floor': 0, 'lv': 1}, 'b': {'floor': 1, 'lv': 2}, 'c': {'floor': 2, 'lv': 2}},
     'siphon': {'a': 'sea', 'b': 'a'}},  
    'vessels': {'floors': [{'name': 'floor 1',
                 'base': 0,
                 'cap': 2,
                 'rows': ['#rv..', '.rr1v', '.....'],
                 'bas': ['aabbb', 'aabbb', 'aabbb'],
                 'basin': 'a',
                 'at': [3, 3]},
                {'name': 'top',
                 'base': 3,
                 'cap': 2,
                 'rows': ['.....', '.....', '..G#.'],
                 'basin': 'c',
                 'at': [0, 0]}],
     'stairs': [[[3, 3], 'U', [3, 2]]],
     'devices': [[[5, 3], 'spout', 'c', 'a'], [[7, 4], 'pipe', 'a', 'b']],
     'start': [6, 4],
     'basins': {'a': {'floor': 0, 'lv': 2}, 'b': {'floor': 0, 'lv': 0}, 'c': {'floor': 1, 'lv': 2}}},  
    'jar': {'floors': [{'name': 'floor 1',
                 'base': 0,
                 'cap': 2,
                 'rows': ['#....', 'v....', '.....'],
                 'basin': 'a',
                 'at': [3, 3]},
                {'name': 'top',
                 'base': 3,
                 'cap': 2,
                 'rows': ['.....', '...v.', '.Gr#.'],
                 'basin': 'c',
                 'at': [0, 0]}],
     'stairs': [[[3, 3], 'U', [3, 2]]],
     'devices': [[[3, 4], 'jar', 'a'], [[3, 1], 'jar', 'c']],
     'start': [3, 3],
     'basins': {'a': {'floor': 0, 'lv': 2}, 'c': {'floor': 1, 'lv': 0}},
     'jar': True},  
    'hero': {'floors': [{'name': 'floor 1',
                 'base': 0,
                 'cap': 2,
                 'rows': ['#....', '#....', '.....'],
                 'bas': [' vvv ', ' vvv ', 'kkkk '],
                 'basin': 'k',
                 'at': [6, 6]},
                {'name': 'floor 2',
                 'base': 3,
                 'cap': 2,
                 'rows': ['1r...', '.1v..', '.1r#.'],
                 'basin': 'x',
                 'at': [3, 3]},
                {'name': 'top',
                 'base': 6,
                 'cap': 2,
                 'rows': ['.....', '..v..', '.Gr1.'],
                 'basin': 's',
                 'at': [0, 0]}],
     'stairs': [[[6, 6], 'U', [6, 5]], [[3, 3], 'U', [3, 2]]],
     'devices': [[[5, 4], 'hero', 'x', 'v', 'k', 's'], [[2, 1], 'hero', 'x', 'v', 'k', 's']],
     'start': [6, 7],
     'basins': {'k': {'floor': 0, 'lv': 2},
                'v': {'floor': 0, 'lv': 0},
                'x': {'floor': 1, 'lv': 2},
                's': {'floor': 2, 'lv': 0}}},  
}

if __name__ == '__main__':
    import sys
    names = sys.argv[1:] or list(TOWERS)
    for nm in names:
        b = Tower(TOWERS[nm]); r = analyse(b)
        if r is None: print(nm, 'no way'); continue
        print('%s: %d swipes, ways %s, %d states (%d dead), works %d, down %d; a random player %.1f%%' % (
            nm, r['L'], r['ways'], r['states'], r['dead'], r['works'], r['downs'], 100 * random_player(b)))
        show(b, r)
