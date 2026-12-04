"""anneal small boards for The Veils (sink mode). usage: python3 veils_search.py W H seed iters nstat_max"""
import sys, random
from veils_trial import Board, analyse, move, start, D4


def passes(b, path):
    """count, along the way, the passes beside a statue where her hands kept it from changing (the clever bit)"""
    st = start(b); held = 0; acts = 0
    for d in path:
        k, n, ev = move(b, st, d)
        if k == 'win': break
        q = n[0]
        if b.beside[q] is not None:
            if ev: acts += 1
            else: held += 1
        st = n
    return held, acts


def score(rows, nmax):
    try: b = Board(rows)
    except AssertionError: return -1e9, None
    nv = sum(r.count('V') for r in rows); nb = sum(r.count('B') for r in rows)
    if nv == 0 or nv != nb: return -1e9, None
    r = analyse(b)
    if r['L'] is None: return -1e8 + r['states'], None
    held, acts = passes(b, r['path'])
    sc = 0
    sc += 45 if r['all_ways'] == 1 else (20 if r['ways'] == 1 else 0) - 6 * min(r['all_ways'], 8)
    sc += 2.5 * min(r['L'], 18) + 9 * min(held, 4) + 4 * min(acts, 8)
    sc += 0.05 * min(r['dead'], 400)
    nslab = sum(r.count('o') for r in rows); nst = nv + nb
    sc -= 0.8 * nslab + 6 * max(0, nst - nmax)
    return sc, dict(r, held=held, acts=acts)


def mutate(rows, rnd, W, H):
    g = [list(r) for r in rows]
    for _ in range(rnd.randint(1, 2)):
        x, y = rnd.randrange(W), rnd.randrange(H)
        if g[y][x] in 'SG':
            x2, y2 = rnd.randrange(W), rnd.randrange(H)
            if g[y2][x2] not in 'SG': g[y][x], g[y2][x2] = g[y2][x2], g[y][x]
            continue
        g[y][x] = rnd.choice('~~ooooVB')
    return [''.join(r) for r in g]


def main():
    W, H, seed, iters, nmax = map(int, sys.argv[1:6])
    rnd = random.Random(seed)
    g = [['o'] * W for _ in range(H)]
    g[H - 1][0] = 'S'; g[0][W - 1] = 'G'; g[0][0] = 'V'; g[H - 1][W - 1] = 'B'
    rows = [''.join(r) for r in g]
    cur, info = score(rows, nmax); best = (cur, rows, info); T = 25.0
    for it in range(iters):
        nr = mutate(rows, rnd, W, H); sc, inf = score(nr, nmax)
        if sc > cur or rnd.random() < pow(2.718, (sc - cur) / max(T, 0.01)):
            rows, cur, info = nr, sc, inf
            if sc > best[0]: best = (sc, nr, inf)
        T *= 0.9993
    sc, rows, info = best
    print('score %.1f' % sc)
    for r in rows: print('   ', r)
    if info: print('L', info['L'], ''.join(D4[d] for d in info['path']), 'shortest ways', info['ways'], 'all ways', info['all_ways'], 'states', info['states'], 'dead', info['dead'], 'held', info['held'], 'acts', info['acts'])
    print(repr(rows))


if __name__ == '__main__':
    main()
