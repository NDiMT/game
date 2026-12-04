import sys, random
from others_check import canon
W, H, seed, iters = map(int, sys.argv[1:5]); rnd = random.Random(seed)
def sc(rows):
    r, n = canon(rows)
    if r is None: return -1e9, None
    s = (40 if r['ways'] == 1 else -10 * min(r['ways'], 5)) + 3 * min(r['L'], 16) + 0.5 * min(r['dead'], 30)
    nC = sum(x.count('C') for x in rows); nD = sum(x.count('D') + x.count('w') for x in rows)
    s -= 3 * max(0, nC - 3) + 2 * max(0, nD - 2) + 0.3 * sum(x.count('o') for x in rows)
    if nD == 0: s -= 30
    return s, r
g = [['~'] * W for _ in range(H)]; g[H // 2][0] = 'S'; g[H // 2][W - 1] = 'G'
rows = [''.join(r) for r in g]; cur, info = sc(rows); best = (cur, rows, info); T = 15
for it in range(iters):
    gg = [list(r) for r in rows]
    for _ in range(rnd.randint(1, 2)):
        x, y = rnd.randrange(W), rnd.randrange(H)
        if gg[y][x] in 'SG': continue
        gg[y][x] = rnd.choice('~~ooooCDw#')
    nr = [''.join(r) for r in gg]; s, inf = sc(nr)
    if s > cur or rnd.random() < pow(2.718, (s - cur) / max(T, .01)):
        rows, cur, info = nr, s, inf
        if s > best[0]: best = (s, nr, inf)
    T *= 0.999
print(best[0]); [print('   ', r) for r in best[1]]; print(best[2]); print(repr(best[1]))
