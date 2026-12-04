import sys, random
from beams_trial import Board, analyse, D4, trace, cells_between
W, H, seed, iters = map(int, sys.argv[1:5])
rnd = random.Random(seed)
def valid_beams(peds, rock):
    out = []
    P = sorted(peds)
    for i, a in enumerate(P):
        for b in P[i + 1:]:
            if a[0] != b[0] and a[1] != b[1]: continue
            mid = cells_between(a, b)
            if any(c in peds or c in rock for c in mid): continue
            out.append((a, b))
    return out
def mk(peds, S, G, beams):
    g = [['~'] * W for _ in range(H)]
    for (x, y) in peds: g[y][x] = 'P'
    g[S[1]][S[0]] = 'S'; g[G[1]][G[0]] = 'G'
    return [''.join(r) for r in g]
def score(peds, S, G, beams):
    if S not in peds or G not in peds or S == G: return -1e9, None
    vb = set(valid_beams(peds, set()))
    if any(b not in vb for b in beams): return -1e9, None
    # beams may not cross one another
    used = []
    for b in beams: used += cells_between(*b)
    if len(used) != len(set(used)): return -1e9, None
    try: bd = Board(mk(peds, S, G, beams), beams)
    except AssertionError: return -1e9, None
    r = analyse(bd)
    if r['L'] is None: return -1e8, None
    sc = (40 if r['ways'] == 1 else -8 * min(r['ways'], 6)) + 3 * min(r['L'], 20) + 0.1 * min(r['dead'], 300) - 1.5 * len(peds) - 2 * len(beams)
    return sc, r
peds = set(rnd.sample([(x, y) for x in range(W) for y in range(H)], 7)); S, G = rnd.sample(sorted(peds), 2); beams = []
cur, info = score(peds, S, G, beams); best = (cur, (set(peds), S, G, list(beams)), info); T = 20
for it in range(iters):
    p2, S2, G2, b2 = set(peds), S, G, list(beams); k = rnd.random()
    if k < 0.3:
        c = (rnd.randrange(W), rnd.randrange(H))
        if c in p2 and c not in (S2, G2): p2.discard(c); b2 = [b for b in b2 if c not in b]
        else: p2.add(c)
    elif k < 0.6:
        vb = valid_beams(p2, set())
        if vb: b2.append(rnd.choice(vb))
    elif k < 0.75 and b2: b2.pop(rnd.randrange(len(b2)))
    elif k < 0.87: S2 = rnd.choice(sorted(p2))
    else: G2 = rnd.choice(sorted(p2))
    b2 = list(dict.fromkeys(tuple(sorted(b)) for b in b2))
    sc, inf = score(p2, S2, G2, b2)
    if sc > cur or rnd.random() < pow(2.718, (sc - cur) / max(T, .01)):
        peds, S, G, beams, cur, info = p2, S2, G2, b2, sc, inf
        if sc > best[0]: best = (sc, (set(p2), S2, G2, list(b2)), inf)
    T *= 0.999
sc, (peds, S, G, beams), info = best
rows = mk(peds, S, G, beams)
print('score', round(sc, 1)); [print('   ', r) for r in rows]; print('beams', beams)
if info: print('L', info['L'], ''.join(D4[d] for d in info['path']), 'ways', info['ways'], 'states', info['states'], 'dead', info['dead'])
