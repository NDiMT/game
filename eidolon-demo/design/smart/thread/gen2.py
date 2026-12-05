# richer candidates: python3 -I gen2.py <seed> <count> <W> <H> <plates 1|2> <heart 0|1> <minlen>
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

def make(rnd, W, H, plates, heart):
    land = {(x, y) for y in range(H) for x in range(W) if rnd.random() < rnd.uniform(0.55, 0.8)}
    if len(land) < 12: return None
    S = rnd.choice(sorted(land)); land = connected(land, S)
    if len(land) < 12: return None
    g = {q: 'o' for q in land}
    def free(): return [q for q in sorted(land) if g[q] == 'o' and q != S]
    # the gate: next to the start (heart boards) or at the end of a bridge
    if heart:
        nbS = [add(S, v) for v in DV.values() if add(S, v) not in land and 0 <= add(S, v)[0] < W and 0 <= add(S, v)[1] < H]
        if not nbS: return None
        G = rnd.choice(nbS); g[G] = 'G'
    else:
        cand = []
        for x in range(W):
            for y in range(H):
                q = (x, y)
                if q in land: continue
                nb = [add(q, v) for v in DV.values() if add(q, v) in land and add(q, v) != S]
                if len(nb) == 1: cand.append(q)
        if not cand: return None
        G = rnd.choice(cand); g[G] = 'G'
    letters = 'AB'[:plates]
    for L in letters:
        fr = free()
        if len(fr) < 4: return None
        a = rnd.choice(fr); g[a] = L.lower()
        # bridges: 1-2 land cells that are cut-points-ish; just random land cells
        for _ in range(rnd.choice([1, 1, 2])):
            fr = free()
            if not fr: return None
            q = rnd.choice(fr); g[q] = L
    fr = [q for q in free() if abs(q[0] - S[0]) + abs(q[1] - S[1]) >= 3]
    if not fr: return None
    M = rnd.choice(fr); g[M] = 'M'
    if heart:
        fr = [q for q in free() if abs(q[0] - S[0]) + abs(q[1] - S[1]) >= 4]
        if not fr: return None
        g[rnd.choice(fr)] = 'H'
    for q in rnd.sample(free(), min(len(free()), rnd.choice([0, 0, 1, 2]))): g[q] = '#'
    g[S] = 'S'
    return [''.join(g.get((x, y), '~') for x in range(W)) for y in range(H)]

def feats(b, way):
    st = b.start(); f = dict(fence=0, wind=0, drown=0, cut=0, pfence=0, heart_at=-1, drown_at=-1)
    for i, d in enumerate(way):
        kind, st2, ev = b.step(st, d)
        if kind == 'wind': f['wind'] += 1
        for e in ev:
            if e[0] == 'fenced':
                f['fence'] += 1
                if e[1] in b.plate: f['pfence'] += 1
            if e[0] == 'drown': f['drown'] += 1; f['drown_at'] = i
            if e[0] == 'heart': f['heart_at'] = i
            if e[0] == 'cut': f['cut'] += 1
        if st2: st = st2
    return f

def need(rows, **kw):
    b = Board(rows)
    for k, v in kw.items(): setattr(b, k, v)
    try: r = solve(b, 400000)
    except RuntimeError: return '?'
    return r['n'] if r else None

if __name__ == '__main__':
    seed, count, W, H, plates, heart, minlen = map(int, sys.argv[1:8])
    rnd = random.Random(seed); out = []
    for i in range(count):
        rows = make(rnd, W, H, plates, heart)
        if not rows: continue
        b = Board(rows)
        try: r = solve(b, 400000)
        except RuntimeError: continue
        if not r or r['ways'] != 1 or r['n'] < minlen: continue
        f = feats(b, r['way'])
        nf = need(rows, fence=False); nw = need(rows, weight=False)
        nb = need([row.replace('M', 'o') for row in rows])
        try: e = explore(b, 400000)
        except RuntimeError: continue
        out.append(dict(rows=rows, n=r['n'], way=r['way'], nofence=nf, noweight=nw, nobull=nb, **f, dead=e['dead'], states=e['states'],
                        rnd=random_player(b, 200)))
    print(json.dumps(out))
