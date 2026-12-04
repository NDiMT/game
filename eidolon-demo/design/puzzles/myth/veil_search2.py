"""random search for a harder veil board with parking, an arch and islets; scratch tool"""
import random, sys
from veil_trial import Board, analyse, plans, drift, DIRS

def make(rng, W=10, H=9):
    g = [['~'] * W for _ in range(H)]
    for x in range(W): g[0][x] = g[H - 1][x] = '#'
    for y in range(H): g[y][0] = g[y][W - 1] = '#'
    # one mole across, with an arch, at a random row
    my = rng.randrange(3, H - 3)
    for x in range(1, W - 1): g[my][x] = '.'
    ax = rng.randrange(2, W - 2); g[my][ax] = 'A'
    for _ in range(rng.randrange(0, 3)):
        x = rng.randrange(1, W - 1)
        if g[my][x] == '.': g[my][x] = '#'
    # a quay along one side
    if rng.random() < 0.7:
        qy = rng.choice([1, H - 2])
        for x in range(1, W - 1):
            if rng.random() < 0.6: g[qy][x] = '.'
    # rocks and islets
    for _ in range(rng.randrange(4, 12)):
        y = rng.randrange(1, H - 1); x = rng.randrange(1, W - 1)
        if y == my: continue
        g[y][x] = rng.choice('##..')
    def free(c): return [(x, y) for y in range(H) for x in range(W) if g[y][x] == c]
    land = free('.'); sea = free('~')
    if len(land) < 3 or len(sea) < 3: return None
    gx, gy = rng.choice(land); g[gy][gx] = 'G'
    land = free('.'); sx, sy = rng.choice(land); g[sy][sx] = 'S'
    vx, vy = rng.choice(sea); g[vy][vx] = 'V'
    return [''.join(r) for r in g]

def kinds(b, P):
    ks = []
    for (p, q, d), nn in P['plan']:
        if nn == ('WIN',): ks.append('win'); continue
        nv = nn[1]
        if nv == p: ks.append('park'); continue
        dx, dy = DIRS[d]; c = p; passed = False
        while c != nv:
            c = (c[0] - dx, c[1] - dy)
            if b.at(c) == 'A': passed = True
        ks.append('pass' if passed else 'drift')
    return ks

def score(rows):
    b = Board('x', rows)
    r = analyse(b)
    if not r: return None
    P = plans(b)
    if P['fewest'] is None or P['nfewest'] != 1 or P['fewest'] < 3: return None
    if not (16 <= r['best'] <= 40): return None
    ks = kinds(b, P)
    if 'park' not in ks or 'pass' not in ks: return None
    land_cells = sum(row.count('.') + row.count('A') for row in rows)
    return (len(set(ks)), P['fewest'], len(P['must']), min(P['dead'], 8), -land_cells), ks, r['best']

if __name__ == '__main__':
    seed = int(sys.argv[1]) if len(sys.argv) > 1 else 1
    rng = random.Random(seed)
    best = []
    for i in range(int(sys.argv[2]) if len(sys.argv) > 2 else 20000):
        rows = make(rng)
        if rows is None: continue
        sc = score(rows)
        if sc is None: continue
        best.append((sc[0], sc[1], sc[2], rows))
    best.sort(key=lambda t: t[0], reverse=True)
    for s, ks, bst, rows in best[:6]:
        print(s, ks, bst); print('\n'.join(rows)); print()
