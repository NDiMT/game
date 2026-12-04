"""search: the ring in the middle of the three sisters; scratch tool"""
import random, sys
from graeae_trial import Board, analyse, blind_dist, FLOOR

def make(rng):
    W, H = 9, 9
    g = [['.'] * W for _ in range(H)]
    for x in range(W): g[0][x] = g[H - 1][x] = '#'
    for y in range(H): g[y][0] = g[y][W - 1] = '#'
    a, b, c = (2, 3), (6, 3), (4, 5)        # 1 and 2 on row 3, 3 at the apex below; the eye: row 3, diagonals
    for k, (x, y) in enumerate((a, b, c)): g[y][x] = str(k + 1)
    g[4][4] = 'G'                            # the ring in the middle of their triangle
    segs = {(3, 3), (4, 3), (5, 3), (5, 4), (3, 4)}
    for _ in range(rng.randrange(3, 12)):
        x, y = rng.randrange(1, W - 1), rng.randrange(1, H - 1)
        if g[y][x] == '.' and (x, y) not in segs: g[y][x] = rng.choice('#~~')
    sy = rng.choice([1, 7]); sx = rng.randrange(1, W - 1)
    if g[sy][sx] != '.': return None
    g[sy][sx] = 'S'
    fac = {k: rng.choice('UDLR') for k in '123'}
    return [''.join(r) for r in g], fac

if __name__ == '__main__':
    seed = int(sys.argv[1]); n = int(sys.argv[2]); grope = sys.argv[3] == '1'
    rng = random.Random(seed); res = []
    for i in range(n):
        m = make(rng)
        if not m: continue
        rows, fac = m
        try: b = Board('x', rows, fac, grope)
        except AssertionError: continue
        if any(len(b.gaze[k]) == 0 for k in range(3)): continue
        if b.S in set().union(*[b.gaze[k] for k in range(3)]): continue
        r = analyse(b)
        if not r or not (12 <= r['best'] <= 24) or r['nshort'] > 2: continue
        cols = sum(row.count('#') + row.count('~') for row in rows)
        res.append(((-r['nshort'], r['best'], -cols), rows, fac))
    res.sort(key=lambda t: t[0], reverse=True)
    for s, rows, fac in res[:6]:
        print(s, fac); print('\n'.join(rows)); print()
