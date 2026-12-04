"""search tidy archipelago boards for the Singing Bronze (scratch tool): islets on the even cells, bridges between them,
gongs hung where four bridges meet (the odd-odd cells), so every strike is made standing on a bridge.
usage: bronze_lattice.py <islets across> <islets down> <secs> <seed> <damp 0|1> [maxL]"""
import sys, random, time, math
sys.path.insert(0, __file__.rsplit('/', 1)[0])
from bronze_trial import Board, analyse, move, D4

NX, NY, SECS, SEED, DAMP = (int(a) for a in sys.argv[1:6])
MAXL = int(sys.argv[6]) if len(sys.argv) > 6 else 18
NBMAX = int(sys.argv[7]) if len(sys.argv) > 7 else 9
W, H = 2 * NX - 1, 2 * NY - 1
rnd = random.Random(SEED)
LET = 'abcdfhijklmnopqrtuvwxyz'


def render(g):
    """g: dict cell -> one of '.', '~', 'u', 'd', '*', '@', '$'"""
    rows = []; i = 0
    for y in range(H):
        r = ''
        for x in range(W):
            c = g[(x, y)]
            if c in 'ud': r += LET[i] if c == 'd' else LET[i].upper(); i += 1
            else: r += c
        rows.append(r)
    return rows


def kind(x, y):
    if x % 2 == 0 and y % 2 == 0: return 'islet'
    if x % 2 == 1 and y % 2 == 1: return 'corner'
    return 'bridge'


def tidy(g):
    """a bridge needs islets at both its ends"""
    for (x, y), c in g.items():
        if kind(x, y) == 'bridge' and c in 'ud':
            ends = [(x - 1, y), (x + 1, y)] if x % 2 == 1 else [(x, y - 1), (x, y + 1)]
            if any(g.get(e, '~') == '~' for e in ends): return False
    return sum(c == '@' for c in g.values()) == 1 and sum(c == '$' for c in g.values()) == 1


def evaluate(g):
    if not tidy(g): return -1e9, None
    nb = sum(c in 'ud' for c in g.values()); ng = sum(c == '*' for c in g.values())
    if nb > NBMAX or ng < 1 or ng > 2: return -1e9, None
    rows = render(g); b = Board(rows, damp=bool(DAMP))
    r = analyse(b)
    if r['L'] is None: return -400 + 0.1 * r['states'], r
    L = r['L']; sc = 2.0 * min(L, MAXL)
    sc += 25 if r['ways'] == 1 else -8 * math.log(r['ways'])
    st = (b.S, b.down0); strikes = twice = backs = 0; prevk = None; last = None; gongs = set()
    for d in r['path'][:-1]:
        k, n, ev = move(b, st, d)
        if k == 'strike':
            strikes += 1; gongs.add((st[0][0] + d[0], st[0][1] + d[1]))
            if prevk == 'strike': twice += 1
        if k == 'move':
            if last is not None and d == (-last[0], -last[1]): backs += 1
            last = d
        prevk = k; st = n
    sc += 4 * min(strikes, 5) - 8 * twice - 4 * backs + 4 * len(gongs)
    sc += 8 * min(r['dead'] / max(r['states'], 1), 0.5)
    if L > MAXL: sc -= 4 * (L - MAXL)
    sc -= 0.7 * nb - 0.0
    sc -= 0.4 * sum(c != '~' for (x, y), c in g.items() if kind(x, y) == 'islet')
    r.update(strikes=strikes, twice=twice, backs=backs, gongs=len(gongs))
    return sc, r


def mutate(g):
    g = dict(g); k = rnd.random()
    cells = list(g)
    if k < 0.12:
        ch = rnd.choice('@$')
        for q in cells:
            if g[q] == ch: g[q] = '.'
        q = rnd.choice([q for q in cells if kind(*q) == 'islet']); g[q] = ch
        return g
    q = rnd.choice(cells); kd = kind(*q)
    if g[q] in '@$': return g
    if kd == 'islet': g[q] = rnd.choice('..~')
    elif kd == 'bridge': g[q] = rnd.choice('~uud')
    else: g[q] = rnd.choice('~~*')
    return g


def rand_g():
    while True:
        g = {}
        for y in range(H):
            for x in range(W):
                kd = kind(x, y)
                g[(x, y)] = rnd.choice('..~') if kd == 'islet' else rnd.choice('~ud') if kd == 'bridge' else rnd.choice('~~~*')
        isl = [q for q in g if kind(*q) == 'islet']
        a, b = rnd.sample(isl, 2); g[a] = '@'; g[b] = '$'
        for q in list(g):
            if kind(*q) == 'bridge' and g[q] in 'ud':
                x, y = q
                ends = [(x - 1, y), (x + 1, y)] if x % 2 == 1 else [(x, y - 1), (x, y + 1)]
                if any(g[e] == '~' for e in ends): g[q] = '~'
        if tidy(g) and any(c == '*' for c in g.values()): return g


t0 = time.time()
while time.time() - t0 < SECS:
    g = rand_g(); sc, r = evaluate(g)
    if sc == -1e9: continue
    T = 5.0; bg, bs = g, sc
    for it in range(2500):
        if time.time() - t0 > SECS: break
        g2 = mutate(g); s2, r2 = evaluate(g2)
        if s2 == -1e9: continue
        if s2 > sc or rnd.random() < math.exp((s2 - sc) / T): g, sc = g2, s2
        if sc > bs: bg, bs = g, sc
        T = max(0.3, T * 0.998)
    s, r = evaluate(bg)
    if r and r['L']:
        nh = analyse(Board(render(bg), damp=bool(DAMP), nohold=True))
        print('run %.1f L %d ways %d strikes %d gongs %d twice %d backs %d dead %d/%d nohold %s %s %s' % (
            s, r['L'], r['ways'], r['strikes'], r['gongs'], r['twice'], r['backs'], r['dead'], r['states'], nh['L'],
            ''.join(D4[d] for d in r['path']), render(bg)), flush=True)
