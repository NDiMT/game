# labyrinth-like candidates by mode: python3 -I gen3.py <seed> <seconds> <W> <H> <mode>
# modes: fence (no plates; the thread must fence the bull), drown (her winding drowns it), three (the plate's thread
# fences the bull), theseus (a heart; the gate beside her start)
import sys, os, random, json, time
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from thread_trial import *
from gen2 import feats, need, connected

def walks(rnd, W, H, n, L):
    land = set(); p = (rnd.randrange(W), rnd.randrange(H)); land.add(p)
    for _ in range(n):
        p = rnd.choice(sorted(land))
        for _ in range(rnd.randrange(3, L)):
            v = rnd.choice(list(DV.values())); q = add(p, v)
            if 0 <= q[0] < W and 0 <= q[1] < H: p = q; land.add(p)
    return land

def make(rnd, W, H, mode):
    land = walks(rnd, W, H, rnd.randint(3, 7), 10)
    if not (int(os.environ.get('LMIN', 12)) <= len(land) <= int(os.environ.get('LMAX', 99))): return None
    g = {q: 'o' for q in land}
    S = rnd.choice(sorted(land))
    def free(): return [q for q in sorted(land) if g[q] == 'o' and q != S]
    def deg(q): return sum(1 for v in DV.values() if add(q, v) in land)
    if mode in ('pin', 'cut'):
        pass
    elif mode == 'theseus':
        nb = [add(S, v) for v in DV.values() if add(S, v) in land]
        if not nb: return None
        G = rnd.choice(nb); g[G] = 'G'
    else:
        ends = [q for q in free() if deg(q) == 1 and abs(q[0] - S[0]) + abs(q[1] - S[1]) >= 3]
        if not ends: return None
        G = rnd.choice(ends); g[G] = 'G'
        if mode not in ('fence', 'pin', 'cut'):
            nb = [add(G, v) for v in DV.values() if add(G, v) in land][0]
            if nb == S: return None
            g[nb] = 'A'
    if mode != 'fence':
        fr = free()
        if not fr: return None
        g[rnd.choice(fr)] = 'a'
        if mode == 'cut':
            fr = free(); g[rnd.choice(fr)] = 'b'; fr = free(); g[rnd.choice(fr)] = 'B'
        if rnd.random() < 0.4 or mode == 'pin':
            fr = free(); g[rnd.choice(fr)] = 'A'
        if mode == 'pin' and rnd.random() < 0.4:
            fr = free(); g[rnd.choice(fr)] = 'A'
    fr = [q for q in free() if abs(q[0] - S[0]) + abs(q[1] - S[1]) >= 3]
    if not fr: return None
    g[rnd.choice(fr)] = 'M'
    if mode in ('theseus', 'pin', 'cut'):
        fr = [q for q in free() if abs(q[0] - S[0]) + abs(q[1] - S[1]) >= 3]
        if not fr: return None
        g[rnd.choice(fr)] = 'H'
    for q in rnd.sample(free(), min(len(free()), rnd.choice([0, 0, 1]))): g[q] = '#'
    g[S] = 'S'
    return [''.join(g.get((x, y), '~') for x in range(W)) for y in range(H)]

if __name__ == '__main__':
    seed, secs, W, H = map(int, sys.argv[1:5]); mode = sys.argv[5]
    rnd = random.Random(seed); out = []; t0 = time.time()
    while time.time() - t0 < secs:
        rows = make(rnd, W, H, mode)
        if not rows: continue
        b = Board(rows)
        try: r = solve(b, 200000)
        except RuntimeError: continue
        if not r or r['ways'] != 1 or r['n'] < 8: continue
        f = feats(b, r['way'])
        nf = need(rows, fence=False)
        if nf is not None: continue
        if mode == 'drown' and not f['drown']: continue
        if mode == 'three' and not f['pfence']: continue
        if mode == 'cut':
            nbw = need(rows, bullweight=False)
            if nbw is not None and nbw == r['n'] and not f['cut']: continue
        if mode == 'pin' and os.environ.get('LATE') and not (f['drown_at'] > f['heart_at'] >= 0): continue
        nb = need([row.replace('M', 'o') for row in rows])
        try: e = explore(b, 200000)
        except RuntimeError: continue
        land = sum(c != '~' for row in rows for c in row)
        out.append(dict(rows=rows, n=r['n'], way=r['way'], nobull=nb, land=land, **f, dead=e['dead'], states=e['states'],
                        rnd=random_player(b, 200)))
    print(json.dumps(out))
