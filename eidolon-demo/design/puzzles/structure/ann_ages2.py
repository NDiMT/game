"""search towers for the four-ages rule: one plan, the ruin only grows with age, two gates; reward going back down
in time, swings that write an age above, one way."""
import random, sys
sys.path.insert(0, __file__.rsplit('/', 1)[0])
from ages_trial import Tower, analyse, move, D4

W, H, N, NG, SEED, ITER = [int(a) for a in sys.argv[1:7]]
rnd = random.Random(SEED)
def _foot(k): return (0, 0) if k % 2 == 0 else (W - 1, 0)
def _head(k): return (0, H - 1) if k % 2 == 1 else (W - 1, H - 1)
STAIRS = [(k, _foot(k), (0, -1), _head(k + 1)) for k in range(N - 1)]
S_AT = (W - 1, H - 1); G_AT = _foot(N - 1)
FIXED = {S_AT, G_AT} | {_foot(k) for k in range(N)} | {_head(k) for k in range(N)}


def build(plan, ruin, leaves):
    floors = []
    for k in range(N):
        rows = []
        for y in range(H):
            r = ''
            for x in range(W):
                q = (x, y)
                c = plan[y][x]
                if q in leaves: c = leaves[q]
                if ruin[q] <= k and q not in FIXED: c = '.' if plan[y][x] == '#' else '~'
                if k == 0 and q == S_AT: c = 'S'
                if k == N - 1 and q == G_AT: c = 'G'
                r += c
            rows.append(r)
        floors.append(rows)
    return floors


def score(st):
    plan, ruin, leaves = st
    floors = build(plan, ruin, leaves)
    try:
        t = Tower(floors, STAIRS)
    except AssertionError:
        return -1e9, None
    r = analyse(t)
    if r['L'] is None: return -1e9, None
    s = t.start(); downs = 0; swings = []; backs = 0; prev = None; above = 0
    for d in r['path']:
        k, n, ev = move(t, s, d)
        if k == 'stair' and ev == 'down': downs += 1
        if k == 'swing' and downs > 0: above += 1
        if k == 'swing':
            swings.append(ev)
        if k == 'move' and prev and d == (-prev[0], -prev[1]): backs += 1
        if k == 'move': prev = d
        s = n if n else s
    sc = r['L'] * 1.0 + 25 * min(downs, 2) + 10 * min(above, 2) + 4 * len(swings) + 10 * len(set(swings)) - 6 * backs
    if r['ways'] != 1: sc -= 40
    if len(set(swings)) < NG: sc -= 30
    if downs == 0: sc -= 25
    sc -= 0.3 * sum(row.count('.') for row in plan) - 0.02 * r['dead']
    return sc, r


def rand_state():
    plan = [[rnd.choice('..#') for x in range(W)] for y in range(H)]
    for q in FIXED: plan[q[1]][q[0]] = '.'
    ruin = {(x, y): rnd.choice([N, N, N, 1, 2]) for y in range(H) for x in range(W)}
    cells = [(x, y) for y in range(H) for x in range(W) if (x, y) not in FIXED]
    ls = rnd.sample(cells, 2 * NG); leaves = {}
    for i in range(NG):
        leaves[ls[2 * i]] = str(i + 1); leaves[ls[2 * i + 1]] = str(i + 1)
    return ([''.join(r) for r in plan], ruin, leaves)


def mutate(st):
    plan, ruin, leaves = st
    plan = [list(r) for r in plan]; ruin = dict(ruin); leaves = dict(leaves)
    k = rnd.random()
    cells = [(x, y) for y in range(H) for x in range(W) if (x, y) not in FIXED]
    if k < 0.4:
        x, y = rnd.choice(cells); plan[y][x] = rnd.choice('.#')
    elif k < 0.75:
        q = rnd.choice(cells); ruin[q] = rnd.choice([N, N, 1, 2, 1])
    else:
        q = rnd.choice(list(leaves)); fr = [c for c in cells if c not in leaves]
        nq = rnd.choice(fr); leaves[nq] = leaves.pop(q)
    return ([''.join(r) for r in plan], ruin, leaves)


best = None; bs = -1e9
for restart in range(5):
    st = rand_state(); s, r = score(st); T = 6.0
    for it in range(ITER):
        st2 = mutate(st); s2, r2 = score(st2)
        if s2 >= s or rnd.random() < pow(2.718, (s2 - s) / T):
            st, s, r = st2, s2, r2
            if s > bs and r is not None and r['ways'] == 1: bs = s; best = st
        T = max(0.3, T * 0.999)
print(bs)
if best:
    for k, rows in enumerate(build(*best)): print('age', k + 1, rows)
