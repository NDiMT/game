"""search: three basins stacked, moles with one or two arches, rocks in the basins; scratch tool"""
import random, sys
from veil_trial import Board, analyse, plans, DIRS
from veil_search2 import kinds

def make(rng, W=9):
    H = 10
    g = [['~'] * W for _ in range(H)]
    for x in range(W): g[0][x] = g[H - 1][x] = '#'
    for y in range(H): g[y][0] = g[y][W - 1] = '#'
    # west causeway: land column x=1 from y=3 to y=8
    for y in range(3, 9): g[y][1] = '.'
    for x in range(1, W - 1): g[8][x] = '.'                   # south quay
    for my in (3, 6):                                         # moles
        for x in range(1, W - 1): g[my][x] = rng.choice('...#')
        for _ in range(rng.choice([1, 1, 2])):
            g[my][rng.randrange(2, W - 1)] = 'A'
    for _ in range(rng.randrange(2, 7)):                      # rocks in basins
        y = rng.choice([1, 2, 4, 5, 7]); x = rng.randrange(2, W - 1)
        g[y][x] = '#'
    gy = rng.choice([1, 2]); gx = rng.randrange(2, W - 1); g[gy][gx] = 'G'
    vx = rng.randrange(2, W - 1)
    if g[7][vx] != '~': return None
    g[7][vx] = 'V'
    sx = rng.randrange(1, W - 1); g[8][sx] = 'S'
    # arches must have water above and below, land/rock at the sides
    for y in (3, 6):
        for x in range(W):
            if g[y][x] == 'A' and (g[y - 1][x] not in '~V' or g[y + 1][x] not in '~V'): return None
    return [''.join(r) for r in g]

def score(rows):
    b = Board('x', rows)
    r = analyse(b)
    if not r: return None
    P = plans(b)
    if P['fewest'] is None or P['nfewest'] != 1 or P['fewest'] < 3: return None
    if not (16 <= r['best'] <= 36): return None
    ks = kinds(b, P)
    narch = sum(row.count('A') for row in rows)
    return (len(set(ks)), narch, len(P['must']), min(P['dead'], 10), -r['best']), ks, r['best'], P['dead']

if __name__ == '__main__':
    seed = int(sys.argv[1]) if len(sys.argv) > 1 else 1
    rng = random.Random(seed)
    best = []
    for i in range(int(sys.argv[2]) if len(sys.argv) > 2 else 20000):
        rows = make(rng)
        if rows is None: continue
        sc = score(rows)
        if sc is None: continue
        best.append((sc[0], sc[1:], rows))
    best.sort(key=lambda t: t[0], reverse=True)
    for s, extra, rows in best[:5]:
        print(s, extra); print('\n'.join(rows)); print()
