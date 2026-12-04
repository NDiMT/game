"""search small boards for the Salamander (scratch tool). usage: fire_anneal.py W H secs seed"""
import sys, random, time, math
sys.path.insert(0, __file__.rsplit('/', 1)[0])
from fire_trial import Board, analyse, move, D4

W, H, SECS, SEED = (int(a) for a in sys.argv[1:5])
rnd = random.Random(SEED)


def evaluate(rows):
    if sum(r.count('@') for r in rows) != 1 or sum(r.count('$') for r in rows) != 1: return -1e9, None
    if sum(r.count('=') + r.count('%') for r in rows) > 9: return -1e9, None
    b = Board(rows); r = analyse(b)
    if r['L'] is None: return -300 + 0.01 * r['states'], r
    L = r['L']; sc = 2.0 * min(L, 16)
    sc += 25 if r['ways'] == 1 else -8 * math.log(r['ways'])
    st = (b.S, frozenset(), frozenset()); lights = rides = ash = backs = 0; last = None
    for d in r['path'][:-1]:
        k, n = move(b, st, d)
        if k == 'light': lights += 1
        if k == 'move':
            q = n[0]
            if q in b.plank and q in st[1]: rides += 1
            if q in b.reed: ash += 1
            if last is not None and d == (-last[0], -last[1]): backs += 1
            last = d
        st = n
    sc += 4 * min(lights, 2) + 7 * min(rides, 3) + 6 * min(ash, 2) - 5 * backs
    sc += 6 * min(r['dead'] / max(r['states'], 1), 0.6)
    if L > 16: sc -= 3 * (L - 16)
    sc -= 0.5 * sum(c != '~' for rw in rows for c in rw)
    r.update(lights=lights, rides=rides, ash=ash, backs=backs)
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
        if g[y][x] not in '@$': g[y][x] = rnd.choice('..~~~==%')
    return [''.join(r) for r in g]


def rand_rows():
    g = [[rnd.choice('..~~==%') for _ in range(W)] for _ in range(H)]
    g[0][0] = '@'; g[H - 1][W - 1] = '$'
    return [''.join(r) for r in g]


t0 = time.time(); best = []
while time.time() - t0 < SECS:
    g = rand_rows(); sc, r = evaluate(g); T = 5.0; bg, bs = g, sc
    for it in range(2500):
        if time.time() - t0 > SECS: break
        g2 = mutate(g); s2, r2 = evaluate(g2)
        if s2 == -1e9: continue
        if s2 > sc or rnd.random() < math.exp((s2 - sc) / T): g, sc = g2, s2
        if sc > bs: bg, bs = g, sc
        T = max(0.3, T * 0.998)
    s, r = evaluate(bg)
    if r and r['L']:
        print('run %.1f L %d ways %d lights %d rides %d ash %d backs %d dead %d/%d %s %s' % (
            s, r['L'], r['ways'], r['lights'], r['rides'], r['ash'], r['backs'], r['dead'], r['states'],
            ''.join(D4[d] for d in r['path']), '/'.join(bg)), flush=True)
