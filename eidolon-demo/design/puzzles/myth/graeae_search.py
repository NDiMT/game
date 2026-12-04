"""random search for a tight Grey Sisters board; scratch tool"""
import random, sys
from graeae_trial import Board, analyse, blind_dist, FLOOR

TRI = [((2, 2), (6, 2), (4, 4)), ((2, 3), (6, 3), (4, 5)), ((2, 4), (6, 4), (4, 2))]

def make(rng, grope):
    W, H = 9, 8
    g = [['.'] * W for _ in range(H)]
    for x in range(W): g[0][x] = g[H - 1][x] = '#'
    for y in range(H): g[y][0] = g[y][W - 1] = '#'
    a, b, c = rng.choice(TRI)
    for k, (x, y) in enumerate((a, b, c)): g[y][x] = str(k + 1)
    segs = set()
    for p, q in ((a, b), (b, c), (c, a)):
        dx, dy = q[0] - p[0], q[1] - p[1]; n = max(abs(dx), abs(dy)); sx, sy = (dx > 0) - (dx < 0), (dy > 0) - (dy < 0)
        for i in range(1, n): segs.add((p[0] + sx * i, p[1] + sy * i))
    for _ in range(rng.randrange(2, 9)):
        x, y = rng.randrange(1, W - 1), rng.randrange(1, H - 1)
        if g[y][x] == '.' and (x, y) not in segs: g[y][x] = rng.choice('#~~')
    free = [(x, y) for y in range(1, H - 1) for x in range(1, W - 1) if g[y][x] == '.' and (x, y) not in segs]
    if len(free) < 2: return None
    s, t = rng.sample(free, 2)
    g[s[1]][s[0]] = 'S'; g[t[1]][t[0]] = 'G'
    fac = {k: rng.choice('UDLR') for k in '123'}
    return [''.join(r) for r in g], fac

def score(rows, fac, grope):
    try: b = Board('x', rows, fac, grope)
    except AssertionError: return None
    if b.S in set().union(*[b.gaze[k] for k in range(3)]): return None
    r = analyse(b)
    if not r or not (11 <= r['best'] <= 24) or r['nshort'] > 3: return None
    targets = set().union(*b.seg.values()) & {(x, y) for y in range(b.H) for x in range(b.W) if b.at((x, y)) in FLOOR}
    bd = blind_dist(b, targets)
    return (-r['nshort'], r['best'] - bd, r['best']), r

seed = int(sys.argv[1]); n = int(sys.argv[2]); grope = len(sys.argv) > 3
rng = random.Random(seed); res = []
for i in range(n):
    m = make(rng, grope)
    if not m: continue
    rows, fac = m
    sc = score(rows, fac, grope)
    if sc: res.append((sc[0], rows, fac))
res.sort(key=lambda t: t[0], reverse=True)
for s, rows, fac in res[:5]:
    print(s, fac); print('\n'.join(rows)); print()
