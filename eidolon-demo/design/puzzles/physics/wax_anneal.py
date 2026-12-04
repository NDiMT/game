"""search small boards for Lost wax (scratch tool). usage: wax_anneal.py W H secs seed"""
import sys, random, time, math
sys.path.insert(0, __file__.rsplit('/', 1)[0])
from wax_trial import solve
W, H, SECS, SEED = (int(a) for a in sys.argv[1:5])
rnd = random.Random(SEED)
def evaluate(rows):
    if sum(r.count('@') for r in rows) != 1 or sum(r.count('$') for r in rows) != 1: return -1e9, None
    nw = sum(r.count('w') for r in rows)
    if nw > 6 or nw < 1: return -1e9, None
    r, n = solve(rows)
    if r is None: return -200 + 0.05 * n, None
    L = r['L']; sc = 2.0 * min(L, 18) + (25 if r['ways'] == 1 else -8 * math.log(r['ways']))
    backs = sum(1 for i in range(1, len(r['path'])) if {r['path'][i - 1], r['path'][i]} in ({'L', 'R'}, {'U', 'D'}))
    sc -= 2.5 * backs
    sc += 6 * min(r['dead'] / max(r['states'], 1), 0.5)
    if L > 18: sc -= 3 * (L - 18)
    sc -= 0.6 * sum(c != '~' for rw in rows for c in rw)
    r['backs'] = backs
    return sc, r
def mutate(rows):
    g = [list(r) for r in rows]
    if rnd.random() < 0.15:
        ch = rnd.choice('@$')
        for y in range(H):
            for x in range(W):
                if g[y][x] == ch: g[y][x] = '.'
        g[rnd.randrange(H)][rnd.randrange(W)] = ch
    else:
        x, y = rnd.randrange(W), rnd.randrange(H)
        if g[y][x] not in '@$': g[y][x] = rnd.choice('..~~~ww')
    return [''.join(r) for r in g]
t0 = time.time()
while time.time() - t0 < SECS:
    g = [''.join(rnd.choice('..~~w') for _ in range(W)) for _ in range(H)]
    g = mutate(mutate(g)); g[0] = '@' + g[0][1:]; g[-1] = g[-1][:-1] + '$'
    sc, r = evaluate(g); T = 5.0; bg, bs = g, sc
    for it in range(3000):
        if time.time() - t0 > SECS: break
        g2 = mutate(g); s2, r2 = evaluate(g2)
        if s2 == -1e9: continue
        if s2 > sc or rnd.random() < math.exp((s2 - sc) / T): g, sc = g2, s2
        if sc > bs: bg, bs = g, sc
        T = max(0.3, T * 0.998)
    s, r = evaluate(bg)
    if r: print('run %.1f L %d ways %d backs %d dead %d/%d %s %s' % (s, r['L'], r['ways'], r['backs'], r['dead'], r['states'], r['path'], '/'.join(bg)), flush=True)
