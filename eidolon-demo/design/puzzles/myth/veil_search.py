"""random search for a harder veil board (three basins, two moles with arches); scratch tool"""
import random, sys
from veil_trial import Board, analyse, plans

def make(rng):
    W, H = 11, 10
    g = [['~'] * W for _ in range(H)]
    for x in range(W): g[0][x] = g[H - 1][x] = '#'
    for y in range(H): g[y][0] = g[y][W - 1] = '#'
    # moles at y=3 and y=6, quay at y=8
    for x in range(1, W - 1): g[3][x] = '.'; g[6][x] = '.'; g[8][x] = '.'
    # gaps in moles become rock or arch or sea mouths
    for y in (3, 6):
        a = rng.randrange(1, W - 1); g[y][a] = 'A'
        for _ in range(rng.randrange(0, 3)):
            x = rng.randrange(1, W - 1)
            if g[y][x] == '.': g[y][x] = '#'
    # land link between moles (a pier on the side), random
    side = rng.choice([1, W - 2])
    for y in (4, 5): g[y][side] = '.' if rng.random() < 0.5 else g[y][side]
    side2 = rng.choice([1, W - 2]); g[7][side2] = '.'
    # rocks and islets in basins
    for _ in range(rng.randrange(3, 9)):
        y = rng.choice([1, 2, 4, 5, 7]); x = rng.randrange(1, W - 1)
        g[y][x] = rng.choice('##.')
    # ring islet in north basin
    gx, gy = rng.randrange(1, W - 1), rng.choice([1, 2])
    g[gy][gx] = 'G'
    # start on a mole/quay, veil in south basin
    land = [(x, y) for y in range(H) for x in range(W) if g[y][x] == '.']
    sx, sy = rng.choice(land); g[sy][sx] = 'S'
    vy = rng.choice([7, 4, 5]); vx = rng.randrange(1, W - 1)
    if g[vy][vx] != '~': return None
    g[vy][vx] = 'V'
    return [''.join(r) for r in g]

def score(rows):
    b = Board('x', rows)
    r = analyse(b)
    if not r: return None
    P = plans(b)
    if P['fewest'] is None: return None
    if P['nfewest'] != 1 or P['fewest'] < 3: return None
    if not (16 <= r['best'] <= 45): return None
    return (P['fewest'], len(P['must']), P['dead'], -r['best']), r, P

rng = random.Random(int(sys.argv[1]) if len(sys.argv) > 1 else 1)
best = []
for i in range(int(sys.argv[2]) if len(sys.argv) > 2 else 20000):
    rows = make(rng)
    if rows is None: continue
    try:
        sc = score(rows)
    except AssertionError:
        continue
    if sc is None: continue
    best.append((sc[0], rows))
best.sort(reverse=True)
seen = set()
for s, rows in best[:12]:
    if tuple(rows) in seen: continue
    seen.add(tuple(rows))
    print(s); print('\n'.join(rows)); print()
