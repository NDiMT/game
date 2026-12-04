"""search boards for the Singing Bronze by simulated annealing (scratch tool).
usage: python3 -I bronze_anneal.py <W> <H> <seconds> <seed> <damp 0|1> <knock 0|1> [Lmin]"""
import sys, random, time, math
sys.path.insert(0, __file__.rsplit('/', 1)[0])
from bronze_trial import Board, analyse, move, D4

W, H, SECS, SEED, DAMP, KNOCK = (int(a) for a in sys.argv[1:7])
LMIN = int(sys.argv[7]) if len(sys.argv) > 7 else 12
FOOT = len(sys.argv) > 8 and sys.argv[8] == '1'
MAXB = int(sys.argv[9]) if len(sys.argv) > 9 else 8
NEEDHOLD = len(sys.argv) > 10 and sys.argv[10] == '1'
rnd = random.Random(SEED)
LET = 'abcdfhijklmnopqrtuvwxyz'


def letters(g):
    """single-cell bridges, each its own letter, in reading order"""
    out = []; i = 0
    for r in g:
        row = ''
        for c in r:
            if c in 'ud': row += LET[i] if c == 'd' else LET[i].upper(); i += 1
            else: row += c
        out.append(row)
    return out, i


def valid(g):
    cnt = sum(r.count('@') for r in g); cnt2 = sum(r.count('$') for r in g)
    if cnt != 1 or cnt2 != 1: return False
    nb = sum(r.count('u') + r.count('d') for r in g)
    if nb > MAXB or nb < 2: return False
    if sum(r.count('*') for r in g) > 2: return False
    for y in range(H):
        for x in range(W):
            if g[y][x] in 'ud':
                def solid(xx, yy): return 0 <= xx < W and 0 <= yy < H and g[yy][xx] not in '~'
                if not ((solid(x - 1, y) and solid(x + 1, y)) or (solid(x, y - 1) and solid(x, y + 1))): return False
    return True


def evaluate(g):
    rows, nb = letters(g)
    b = Board(rows, damp=bool(DAMP), knock=bool(KNOCK), foot=FOOT)
    r = analyse(b)
    if r['L'] is None: return -500 + 0.1 * r['states'], r, b
    L = r['L']; sc = 2.0 * min(L, 28)
    sc += 25 if r['ways'] == 1 else -8 * math.log(r['ways'])
    # walk the way: strikes, holds (a strike made standing on a bridge), steps straight back
    st = (b.S, b.down0); strikes = holds = backs = twice = 0; last = None; prevk = None
    for d in r['path'][:-1]:
        k, n, ev = move(b, st, d)
        if k == 'strike':
            strikes += 1
            if st[0] in b.cell_b or FOOT: holds += 1
            if prevk == 'strike': twice += 1
        prevk = k
        if last is not None and k == 'move' and (d[0] == -last[0] and d[1] == -last[1]): backs += 1
        if k == 'move': last = d
        else: last = None
        st = n
    sc += 3 * min(strikes, 7) + 9 * min(holds, 2) - 4 * backs - 7 * twice
    if L > 18: sc -= 3 * (L - 18)
    sc += 6 * min(r['dead'] / max(r['states'], 1), 0.5)
    if L < LMIN: sc -= 3 * (LMIN - L)
    if NEEDHOLD and holds:
        nh = analyse(Board(rows, damp=bool(DAMP), knock=bool(KNOCK), foot=FOOT, nohold=True))
        if nh['L'] is None: sc += 15
        elif nh['L'] > L + 2: sc += 6
        else: sc -= 10
    elif NEEDHOLD: sc -= 10
    ngong = sum(rw.count('*') for rw in g)
    sc -= 1.5 * max(0, ngong - 2) + 1.0 * max(0, nb - 6)
    sc -= 0.6 * sum(c not in '~' for rw in g for c in rw)
    r.update(holds=holds, backs=backs, strikes=strikes, twice=twice)
    return sc, r, b


def mutate(g):
    g = [list(r) for r in g]
    k = rnd.random()
    if k < 0.15:                                    # move start or gate
        ch = '@' if rnd.random() < 0.5 else '$'
        for y in range(H):
            for x in range(W):
                if g[y][x] == ch: g[y][x] = '.'
        x, y = rnd.randrange(W), rnd.randrange(H); g[y][x] = ch
    else:
        x, y = rnd.randrange(W), rnd.randrange(H)
        if g[y][x] in '@$': return [''.join(r) for r in g]
        g[y][x] = rnd.choice('..~~~uudd' + ('' if FOOT else '*') + ('#' if rnd.random() < 0.3 else ''))
    return [''.join(r) for r in g]


def rand_grid():
    while True:
        g = [[rnd.choice('..~~~ud') for _ in range(W)] for _ in range(H)]
        if not FOOT: g[rnd.randrange(H)][rnd.randrange(W)] = '*'
        x0, y0 = rnd.randrange(W), rnd.randrange(H); g[y0][x0] = '@'
        while True:
            x1, y1 = rnd.randrange(W), rnd.randrange(H)
            if (x1, y1) != (x0, y0): break
        g[y1][x1] = '$'
        g = [''.join(r) for r in g]
        if valid(g): return g


best_all = []
t0 = time.time()
while time.time() - t0 < SECS:
    g = rand_grid(); sc, r, b = evaluate(g); T = 6.0; bestg, bests = g, sc
    for it in range(4000):
        if time.time() - t0 > SECS: break
        g2 = mutate(g)
        if not valid(g2): continue
        s2, r2, b2 = evaluate(g2)
        if s2 > sc or rnd.random() < math.exp((s2 - sc) / T): g, sc = g2, s2
        if sc > bests: bestg, bests = g, sc
        T = max(0.3, T * 0.999)
    s, r, b = evaluate(bestg)
    if r['L']:
        best_all.append((s, bestg, r))
        rows, nb = letters(bestg)
        print('run score %.1f L %d ways %s strikes %d holds %d twice %d %s' % (s, r['L'], r['ways'], r['strikes'], r['holds'], r['twice'], repr(rows)), flush=True)
best_all.sort(key=lambda t: -t[0])
print('BEST')
for s, g, r in best_all[:6]:
    rows, nb = letters(g)
    print('score %.1f L %d ways %s strikes %d holds %d backs %d twice %d states %d dead %d  %s' % (
        s, r['L'], r['ways'], r['strikes'], r['holds'], r['backs'], r['twice'], r['states'], r['dead'], ''.join(D4[d] for d in r['path'])))
    print('   ' + repr(rows))
