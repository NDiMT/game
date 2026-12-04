"""search small boards for the two-homes rule: long, one way, every stone called, few back-and-forth steps."""
import random, sys
sys.path.insert(0, __file__.rsplit('/', 1)[0])
from homes_trial import Board, analyse, move, D4

W, H = int(sys.argv[1]), int(sys.argv[2])
NST = int(sys.argv[3]); SEED = int(sys.argv[4]); ITER = int(sys.argv[5]) if len(sys.argv) > 5 else 3000
rnd = random.Random(SEED)


def score(rows):
    try:
        b = Board(rows)
    except AssertionError:
        return -1, None
    r = analyse(b)
    if r['L'] is None: return -1, None
    st = b.start(); calls = []; backs = 0; prev = None; under = 0
    for d in r['path']:
        k, n, ev = move(b, st, d)
        if k == 'call': calls.append(ev)
        if k == 'move' and prev is not None and (d[0] == -prev[0] and d[1] == -prev[1]): backs += 1
        if k == 'move': prev = d
        if n: st = n
    used = len(set(calls))
    floor = sum(r_.count('.') for r_ in rows)
    sc = r['L'] * 2 + 6 * len(calls) + 15 * used - (40 if r['ways'] != 1 else 0) - 6 * backs - 0.6 * floor
    if used < NST: sc -= 40
    sc += min(r['dead'], 30) * 0.3
    return sc, r


def rand_board():
    g = [['~'] * W for _ in range(H)]
    for y in range(H):
        for x in range(W):
            g[y][x] = rnd.choice('..~~~#')
    return g


def place(g):
    # start bottom row, gate top row, stones
    cells = [(x, y) for y in range(H) for x in range(W)]
    sx = rnd.randrange(W); gx = rnd.randrange(W)
    g[H - 1][sx] = 'S'; g[0][gx] = 'G'
    for i in range(NST):
        L = 'ABCDEF'[i]
        free = [c for c in cells if g[c[1]][c[0]] not in 'SG' and not g[c[1]][c[0]].isalpha()]
        a, bq = rnd.sample(free, 2)
        g[a[1]][a[0]] = L; g[bq[1]][bq[0]] = L.lower()
    return g


def mutate(g):
    g = [r[:] for r in g]
    k = rnd.random()
    cells = [(x, y) for y in range(H) for x in range(W)]
    if k < 0.55:
        x, y = rnd.choice(cells)
        if g[y][x] in '.~#': g[y][x] = rnd.choice('.~#~')
    elif k < 0.85:
        # move a home
        homes = [c for c in cells if g[c[1]][c[0]].isalpha() and g[c[1]][c[0]] not in 'SG']
        a = rnd.choice(homes); free = [c for c in cells if g[c[1]][c[0]] in '.~#']
        bq = rnd.choice(free)
        g[bq[1]][bq[0]] = g[a[1]][a[0]]; g[a[1]][a[0]] = rnd.choice('.~')
    else:
        # swap which home is full
        L = rnd.choice('ABCDEF'[:NST])
        for y in range(H):
            for x in range(W):
                if g[y][x] == L: g[y][x] = L.lower()
                elif g[y][x] == L.lower(): g[y][x] = L
    return g


best = None; bs = -1e9
for restart in range(6):
    g = place(rand_board()); s, r = score([''.join(x) for x in g])
    T = 6.0
    for it in range(ITER):
        g2 = mutate(g); s2, r2 = score([''.join(x) for x in g2])
        if s2 >= s or rnd.random() < pow(2.718, (s2 - s) / T):
            g, s, r = g2, s2, r2
            if s > bs and r is not None and r['ways'] == 1:
                bs = s; best = [''.join(x) for x in g]
        T = max(0.3, T * 0.999)
print(bs)
for row in best: print(repr(row) + ',')
