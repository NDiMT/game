"""structured Sunwise boards: 2-3 beacons on rocks, stones only in their rings (some removed), few slabs"""
import sys, random, math
sys.path.insert(0, '.')
from sunwise_trial import *
from search_sun import feats

def build(W, H, S, G, fires, removed, land):
    g = [['~'] * W for _ in range(H)]
    for (x, y), c in fires:
        for dx in (-1, 0, 1):
            for dy in (-1, 0, 1):
                q = (x + dx, y + dy)
                if 0 <= q[0] < W and 0 <= q[1] < H: g[q[1]][q[0]] = 'o'
    for (x, y), c in fires: g[y][x] = c
    for x, y in removed:
        if g[y][x] == 'o': g[y][x] = '~'
    for x, y in land:
        if g[y][x] in '~o': g[y][x] = '.'
    g[S[1]][S[0]] = 'S'; g[G[1]][G[0]] = 'G'
    return [''.join(r) for r in g]

def score(rows):
    b = Board(rows); r = analyse(b)
    if r['L'] is None: return -1e6 + r['states'], r, None
    L = r['L']; f = feats(b, r['path']); sc = 0
    sc += min(L, 18) * 2 - max(0, L - 18) * 4 - max(0, 10 - L) * 5
    sc -= (min(r['ways'], 20) - 1) * 10
    sc += min(f['changes'], 5) * 4 + min(f['outs'], 3) * 5 + min(f['lights'], 3) * 5
    if f['lights'] == 0: sc -= 40
    sc += min(r['dead'], 40) * 0.5 + min(r['fall_moves'], 20) * 0.4
    for y, row in enumerate(rows):
        for x, c in enumerate(row):
            if c in 'Ff':
                for rep in ('~', 'F' if c == 'f' else 'f'):
                    rr = [list(z) for z in rows]; rr[y][x] = rep
                    r2 = analyse(Board([''.join(z) for z in rr]), False)
                    if r2['L'] is not None and r2['L'] <= L: sc -= 20
    sc -= sum(1 for row in rows for c in row if c == 'o') * 0.4
    sc -= sum(1 for row in rows for c in row if c == '.') * 1.0
    return sc, r, f

def anneal(W, H, S, G, nf, iters, seed):
    rnd = random.Random(seed)
    def rcell(): return (rnd.randrange(W), rnd.randrange(H))
    fires = [(rcell(), rnd.choice('Ff')) for _ in range(nf)]; removed = []; land = []
    def mk(): return build(W, H, S, G, fires, removed, land)
    cur = (list(fires), list(removed), list(land)); rows = mk(); cs, r, f = score(rows); best = (cs, rows, r, f); T = 10.0
    for i in range(iters):
        fires, removed, land = [list(z) for z in cur]
        k = rnd.random()
        if k < 0.3: j = rnd.randrange(nf); fires[j] = (rcell(), fires[j][1])
        elif k < 0.4: j = rnd.randrange(nf); fires[j] = (fires[j][0], 'F' if fires[j][1] == 'f' else 'f')
        elif k < 0.7:
            c = rcell()
            if c in removed: removed.remove(c)
            else: removed.append(c)
        else:
            c = rcell()
            if c in land: land.remove(c)
            else: land.append(c)
        if len({c for c, _ in fires} | {S, G}) < nf + 2: continue
        rows = build(W, H, S, G, fires, removed, land)
        ns, r, f = score(rows)
        if ns >= cs or rnd.random() < math.exp((ns - cs) / max(T, 0.05)):
            cur = (fires, removed, land); cs = ns
            if cs > best[0]: best = (cs, rows, r, f)
        T = max(0.3, T * 0.999)
    return best

if __name__ == '__main__':
    W, H, nf, it, seed = [int(a) for a in sys.argv[1:6]]
    sc, rows, r, f = anneal(W, H, (0, H - 1), (W - 1, 0), nf, it, seed)
    print(W, H, nf, seed, 'score', round(sc, 1), r, f)
    for row in rows: print("  '%s'," % row)
