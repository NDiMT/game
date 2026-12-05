# candidate boards for a hand to choose from: python3 -I gen.py <seed> <count> <W> <H> [heart]
import sys, os, random, json
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from thread_trial import *

def connected(cells, a):
    seen = {a}; st = [a]
    while st:
        p = st.pop()
        for v in DV.values():
            q = add(p, v)
            if q in cells and q not in seen: seen.add(q); st.append(q)
    return seen

def make(rnd, W, H, heart):
    g = [['~'] * W for _ in range(H)]
    land = set()
    dens = rnd.uniform(0.5, 0.75)
    for y in range(H):
        for x in range(W):
            if rnd.random() < dens: land.add((x, y))
    if len(land) < 10: return None
    S = rnd.choice(sorted(land))
    comp = connected(land, S)
    land = comp
    if len(land) < 10: return None
    # G on the edge of the land with a single land neighbour, which becomes the bridge
    cand = []
    for x in range(W):
        for y in range(H):
            q = (x, y)
            if q in land: continue
            nb = [add(q, v) for v in DV.values() if add(q, v) in land]
            if len(nb) == 1: cand.append((q, nb[0]))
    if not cand: return None
    G, A = rnd.choice(cand)
    if A == S: return None
    # the bridge: either a land cell that becomes A, or G itself joined through a cell
    rest = sorted(land - {S, A})
    if len(rest) < 6: return None
    a = rnd.choice(rest)
    rest2 = [q for q in rest if q != a and abs(q[0] - S[0]) + abs(q[1] - S[1]) >= 3]
    if not rest2: return None
    M = rnd.choice(rest2)
    cols = [q for q in rest if q not in (a, M)]
    for q in rnd.sample(cols, min(len(cols), rnd.choice([0, 0, 1, 2]))):
        g[q[1]][q[0]] = '#'
    for q in land:
        if g[q[1]][q[0]] == '~': g[q[1]][q[0]] = 'o'
    g[S[1]][S[0]] = 'S'; g[G[1]][G[0]] = 'G'; g[A[1]][A[0]] = 'A'; g[a[1]][a[0]] = 'a'; g[M[1]][M[0]] = 'M'
    if heart:
        hs = [q for q in rest if g[q[1]][q[0]] == 'o' and abs(q[0] - S[0]) + abs(q[1] - S[1]) >= 4]
        if not hs: return None
        hq = rnd.choice(hs); g[hq[1]][hq[0]] = 'H'
    return [''.join(r) for r in g]

def feats(b, way):
    st = b.start(); f = dict(fence=0, wind=0, drown=0, cut=0)
    for d in way:
        kind, st2, ev = b.step(st, d)
        if kind == 'wind': f['wind'] += 1
        for e in ev:
            if e[0] == 'fenced': f['fence'] += 1
            if e[0] == 'drown': f['drown'] += 1
            if e[0] == 'cut': f['cut'] += 1
        if st2: st = st2
    return f

if __name__ == '__main__':
    seed, count, W, H = map(int, sys.argv[1:5]); heart = len(sys.argv) > 5
    rnd = random.Random(seed); out = []
    for i in range(count):
        rows = make(rnd, W, H, heart)
        if not rows: continue
        b = Board(rows)
        try: r = solve(b, 300000)
        except RuntimeError: continue
        if not r or r['ways'] != 1 or r['n'] < 9: continue
        nb = Board([row.replace('M', 'o') for row in rows]); r0 = solve(nb)
        if r0 and r0['way'] == r['way']: continue
        f = feats(b, r['way'])
        if f['fence'] < 1: continue
        try: e = explore(b, 300000)
        except RuntimeError: continue
        out.append(dict(rows=rows, n=r['n'], way=r['way'], n0=r0['n'] if r0 else None, **f, dead=e['dead'], states=e['states']))
    print(json.dumps(out))
