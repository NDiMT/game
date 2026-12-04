"""The Wake: search clean boards = a lagoon walled by rock, her start and the ring set in its wall, a few rocks or slabs
inside. usage: python3 wake_frame.py W H seed iters maxinner"""
import sys, random
from wake_search import score as score0, no_wake_solvable
from wake_trial import Board, analyse, D4, glide_kinds


def build(W, H, S, G, inner):
    g = [['#'] * (W + 2) for _ in range(H + 2)]
    for y in range(1, H + 1):
        for x in range(1, W + 1): g[y][x] = '~'
    for (x, y), c in inner.items(): g[y][x] = c
    g[S[1]][S[0]] = 'S'; g[G[1]][G[0]] = 'G'
    return [''.join(r) for r in g]


def frame_cells(W, H):
    out = []
    for x in range(1, W + 1): out += [(x, 0), (x, H + 1)]
    for y in range(1, H + 1): out += [(0, y), (W + 1, y)]
    return out


def score(rows, maxinner):
    b = Board(rows); r = analyse(b)
    if r['L'] is None: return -1e9, None
    kinds = glide_kinds(b, r['path'])
    ws = sum(1 for k in kinds if k == 'stopped by wake')
    sc = (40 if r['ways'] == 1 else -12 * min(r['ways'], 6)) + 22 * min(ws, 4) + 2.5 * min(r['L'], 16) + 0.15 * min(r['dead'], 150)
    inner = sum(1 for row in rows[1:-1] for c in row[1:-1] if c in '#o')
    sc -= 6 * max(0, inner - maxinner) + 1.0 * inner
    if ws and no_wake_solvable(rows): sc -= 40
    return sc, dict(r, ws=ws)


def main():
    W, H, seed, iters, maxinner = map(int, sys.argv[1:6])
    rnd = random.Random(seed); fc = frame_cells(W, H)
    S = rnd.choice(fc); G = rnd.choice([c for c in fc if c != S]); inner = {}
    def rows_of(S, G, inner): return build(W, H, S, G, inner)
    cur, info = score(rows_of(S, G, inner), maxinner); best = (cur, rows_of(S, G, inner), info); T = 15.0
    for it in range(iters):
        S2, G2, in2 = S, G, dict(inner)
        k = rnd.random()
        if k < 0.15: S2 = rnd.choice([c for c in fc if c != G])
        elif k < 0.3: G2 = rnd.choice([c for c in fc if c != S])
        else:
            q = (rnd.randint(1, W), rnd.randint(1, H))
            if q in in2: del in2[q]
            else: in2[q] = rnd.choice('##o')
        rows = rows_of(S2, G2, in2); sc, inf = score(rows, maxinner)
        if sc > cur or rnd.random() < pow(2.718, (sc - cur) / max(T, 0.01)):
            S, G, inner, cur, info = S2, G2, in2, sc, inf
            if sc > best[0]: best = (sc, rows, inf)
        T *= 0.999
    sc, rows, info = best
    print('score %.1f' % sc)
    for r in rows: print('   ', r)
    if info: print('L', info['L'], ''.join(D4[d] for d in info['path']), 'ways', info['ways'], 'states', info['states'], 'dead', info['dead'], 'wake stops', info['ws'])
    print(repr(rows))


if __name__ == '__main__':
    main()
