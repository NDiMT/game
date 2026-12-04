"""search small boards for The Wake: annealing on a grid, scoring a clean, unique way that needs the wake as a stopper.
usage: python3 -I wake_search.py W H seed iters"""
import sys, random
from wake_trial import Board, analyse, move, D4, glide_kinds


def no_wake_solvable(rows):
    """classic ice (the glass never breaks): is it solvable? if so the wake is not needed"""
    import wake_trial as wt
    b = Board(rows)
    orig = wt.move
    def mv(b, st, d):
        k, n, i = orig(b, st, d)
        if n is not None: n = (n[0], b.rough0)
        return k, n, i
    wt_move = wt.move; wt.move = mv
    try: r = analyse(b)
    finally: wt.move = wt_move
    return r['L'] is not None


def score(rows):
    b = Board(rows); r = analyse(b)
    if r['L'] is None: return -1e9, None
    kinds = glide_kinds(b, r['path'])
    wake_stops = sum(1 for k in kinds if k == 'stopped by wake')
    glides = sum(1 for k in kinds if k and k.startswith(('stopped', 'onto')))
    sc = 0
    sc += 40 if r['ways'] == 1 else -15 * min(r['ways'], 6)
    sc += 25 * min(wake_stops, 3)
    sc += 3 * min(r['L'], 14)
    sc += 2 * min(glides, 8)
    sc += 0.3 * min(r['dead'], 60)
    nrock = sum(row.count('#') for row in rows); nslab = sum(row.count('o') for row in rows)
    sc -= 1.2 * nrock + 1.5 * nslab
    if wake_stops and no_wake_solvable(rows): sc -= 30
    return sc, dict(r, wake_stops=wake_stops, glides=glides)


def mutate(rows, rnd, W, H):
    g = [list(r) for r in rows]
    for _ in range(rnd.randint(1, 2)):
        x, y = rnd.randrange(W), rnd.randrange(H)
        if g[y][x] in 'SG':
            if rnd.random() < 0.5:     # move S or G
                c = g[y][x]; x2, y2 = rnd.randrange(W), rnd.randrange(H)
                if g[y2][x2] not in 'SG': g[y][x], g[y2][x2] = g[y2][x2], c
            continue
        g[y][x] = rnd.choice('~~~~##o')
    return [''.join(r) for r in g]


def main():
    W, H, seed, iters = map(int, sys.argv[1:5])
    rnd = random.Random(seed)
    g = [['~'] * W for _ in range(H)]
    g[rnd.randrange(H)][0] = 'S'
    g[rnd.randrange(H)][W - 1] = 'G'
    rows = [''.join(r) for r in g]
    cur, info = score(rows); best = (cur, rows, info)
    T = 20.0
    for it in range(iters):
        nr = mutate(rows, rnd, W, H)
        sc, inf = score(nr)
        if sc > cur or rnd.random() < pow(2.718, (sc - cur) / max(T, 0.01)):
            rows, cur, info = nr, sc, inf
            if sc > best[0]: best = (sc, nr, inf)
        T *= 0.9995
    sc, rows, info = best
    print('score %.1f' % sc)
    for r in rows: print('   ', r)
    if info:
        print('L', info['L'], ''.join(D4[d] for d in info['path']), 'ways', info['ways'], 'states', info['states'],
              'dead', info['dead'], 'wake stops', info['wake_stops'])
    print(repr(rows))


if __name__ == '__main__':
    main()
