# placements on a hand-drawn skeleton: python3 -I gen4.py <seed> <seconds> <skeleton rows a/b/c> <mode pin|gate>
# the skeleton: 'o' land, '~' water, 'S' the pin (fixed), 'H' the heart (fixed, optional), 'G' the gate (fixed, optional)
import sys, os, random, json, time
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from thread_trial import *
from gen2 import feats, need

if __name__ == '__main__':
    seed, secs = int(sys.argv[1]), int(sys.argv[2]); sk = sys.argv[3].split('/'); mode = sys.argv[4]
    rnd = random.Random(seed); out = []; t0 = time.time(); seen = set()
    W, H = len(sk[0]), len(sk)
    base = {(x, y): sk[y][x] for y in range(H) for x in range(W)}
    while time.time() - t0 < secs:
        g = dict(base)
        free = [q for q in sorted(g) if g[q] == 'o']
        S = [q for q in g if g[q] == 'S'][0]
        def far(q, d): return abs(q[0] - S[0]) + abs(q[1] - S[1]) >= d
        if 'H' not in g.values() and os.environ.get('HEART', '1') == '1':
            h = rnd.choice([q for q in free if far(q, 5)]); g[h] = 'H'; free.remove(h)
        a = rnd.choice(free); g[a] = 'a'; free.remove(a)
        for _ in range(rnd.choice([1, 1, 2])):
            q = rnd.choice(free); g[q] = 'A'; free.remove(q)
        if rnd.random() < float(os.environ.get('PB', 0.35)):
            b = rnd.choice(free); g[b] = 'b'; free.remove(b)
            q = rnd.choice(free); g[q] = 'B'; free.remove(q)
        m = rnd.choice([q for q in free if far(q, 3)]); g[m] = 'M'; free.remove(m)
        for q in rnd.sample(free, rnd.choice([0, 0, 1])): g[q] = '#'
        rows = [''.join(g[(x, y)] for x in range(W)) for y in range(H)]
        key = '/'.join(rows)
        if key in seen: continue
        seen.add(key)
        b = Board(rows)
        try: r = solve(b, 300000)
        except RuntimeError: continue
        if not r or r['ways'] != 1 or r['n'] < int(os.environ.get('NMIN', 14)): continue
        f = feats(b, r['way'])
        if not f['fence']: continue
        try: e = explore(b, 300000)
        except RuntimeError: continue
        if os.environ.get('CUT') and not e['cuts']: continue
        if os.environ.get('BW'):
            nbw = need(rows, bullweight=False)
            if nbw is not None and nbw == r['n']: continue
        rp = random_player(b, 200)
        if rp > int(os.environ.get('RNDMAX', 400)): continue
        out.append(dict(rows=rows, n=r['n'], way=r['way'], **f, dead=e['dead'], states=e['states'], rnd=rp))
    print(json.dumps(out))
