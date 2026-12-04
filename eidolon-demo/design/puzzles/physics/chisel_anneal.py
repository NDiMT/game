"""search boards for the Chisel by simulated annealing (scratch tool).
usage: python3 -I chisel_anneal.py <W> <H> <seconds> <seed> [Lmin]"""
import sys, random, time, math
sys.path.insert(0, __file__.rsplit('/', 1)[0])
from chisel_trial import Board, analyse, move, D4

W, H, SECS, SEED = (int(a) for a in sys.argv[1:5])
LMIN = int(sys.argv[5]) if len(sys.argv) > 5 else 12
rnd = random.Random(SEED)


def evaluate(g):
    rows, S, E = g
    if S == E or rows[S[1]][S[0]] == '~' or rows[E[1]][E[0]] == '~': return -1e9, None
    b = Board(rows, S, E)
    if len(b.carv) > 7: return -1e9, None
    r = analyse(b)
    if r['L'] is None: return -500 + 0.05 * r['states'], r
    L = r['L']; sc = 2.0 * min(L, 26)
    sc += 25 if r['ways'] == 1 else -8 * math.log(r['ways'])
    st = (b.S, tuple(b.h0[q] for q in b.carv)); strikes = backs = run = 0; maxrun = 0; last = None; struck = set()
    for d in r['path'][:-1]:
        k, n = move(b, st, d)
        if k == 'strike':
            strikes += 1; run += 1; maxrun = max(maxrun, run); struck.add((st[0][0] + d[0], st[0][1] + d[1]))
        else: run = 0
        if last is not None and k == 'move' and d == (-last[0], -last[1]): backs += 1
        last = d if k == 'move' else None
        st = n
    sc += 2.5 * min(strikes, 7) + 3 * len(struck) - 4 * backs - 5 * max(0, maxrun - 2)
    sc += 8 * min(r['dead'] / max(r['states'], 1), 0.6)
    if L < LMIN: sc -= 3 * (LMIN - L)
    if L > 16: sc -= 3 * (L - 16)
    if strikes > 6: sc -= 4 * (strikes - 6)
    sc -= 0.5 * sum(c != '~' for rw in rows for c in rw)
    r.update(backs=backs, strikes=strikes, struck=len(struck), maxrun=maxrun)
    return sc, r


def mutate(g):
    rows, S, E = g; rows = [list(r) for r in rows]
    k = rnd.random()
    if k < 0.1: S = (rnd.randrange(W), rnd.randrange(H))
    elif k < 0.2: E = (rnd.randrange(W), rnd.randrange(H))
    else:
        x, y = rnd.randrange(W), rnd.randrange(H)
        rows[y][x] = rnd.choice('~~1122334455')
    return ([''.join(r) for r in rows], S, E)


def rand_grid():
    rows = [''.join(rnd.choice('~1122345') for _ in range(W)) for _ in range(H)]
    return (rows, (rnd.randrange(W), rnd.randrange(H)), (rnd.randrange(W), rnd.randrange(H)))


best_all = []
t0 = time.time()
while time.time() - t0 < SECS:
    g = rand_grid(); sc, r = evaluate(g); T = 6.0; bestg, bests = g, sc
    for it in range(3000):
        if time.time() - t0 > SECS: break
        g2 = mutate(g); s2, r2 = evaluate(g2)
        if s2 == -1e9: continue
        if s2 > sc or rnd.random() < math.exp((s2 - sc) / T): g, sc = g2, s2
        if sc > bests: bestg, bests = g, sc
        T = max(0.3, T * 0.999)
    s, r = evaluate(bestg)
    if r and r['L']:
        best_all.append((s, bestg, r))
        print('run %.1f L %d ways %s strikes %d struck %d run %d dead %d/%d %s %s' % (s, r['L'], r['ways'], r['strikes'], r['struck'], r['maxrun'], r['dead'], r['states'], ''.join(D4[d] for d in r['path']), repr(bestg)), flush=True)
best_all.sort(key=lambda t: -t[0])
for s, g, r in best_all[:6]:
    print('score %.1f L %d ways %s strikes %d struck %d run %d backs %d states %d dead %d  %s' % (
        s, r['L'], r['ways'], r['strikes'], r['struck'], r['maxrun'], r['backs'], r['states'], r['dead'],
        ''.join(D4[d] for d in r['path'])))
    print('   ' + repr(g))
