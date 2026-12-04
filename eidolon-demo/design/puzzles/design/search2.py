"""annealing over objects (lamps, mirrors, Mourners, columns) on a fixed land template"""
import sys, random, math
sys.path.insert(0, '.')
from lamp_trial import *

def score2(rows):
    try: b = Board(rows)
    except Exception: return -1e9, None
    if b.S is None or b.G is None or not b.lamps: return -1e9, None
    s0 = b.start()
    if s0[2]: return -1e9, None
    r = analyse(b)
    if r['L'] is None: return -1e6 + r['states'], r
    L = r['L']; sc = 0
    sc += min(L, 18) * 2 - max(0, L - 18) * 5
    sc -= (min(r['ways'], 20) - 1) * 6
    sea, turns, sunk = path_stats(b, r['path'])
    sc += min(sea, 8) * 2 + min(turns, 4) * 6 + min(sunk, 2) * 12
    if turns == 0: sc -= 30
    if sunk == 0: sc -= 15
    sc += min(r['states'], 120) * 0.3 + min(r['dead'], 60) * 0.4
    for y, row in enumerate(rows):
        for x, c in enumerate(row):
            if c in 'M<>^v/\\':
                rr = [list(z) for z in rows]; rr[y][x] = '~' if c in 'M/\\' else '#'
                r2 = analyse(Board([''.join(z) for z in rr]), False)
                if r2['L'] is not None: sc -= 25 if r2['L'] <= L else 10
    n = sum(1 for row in rows for c in row if c in 'M<>^v/\\#')
    sc -= n * 2
    return sc, r

OBJ = 'M/\\#<>^v'
def mutate2(rows, tmpl, rnd):
    g = [list(r) for r in rows]; H = len(g); W = len(g[0])
    for _ in range(rnd.choice([1, 1, 2])):
        x, y = rnd.randrange(W), rnd.randrange(H)
        if g[y][x] in 'SG': continue
        base = tmpl[y][x]
        if g[y][x] in OBJ and rnd.random() < 0.5: g[y][x] = base
        else:
            c = rnd.choice(OBJ)
            if c == 'M' and base != '~': continue
            g[y][x] = c
    return [''.join(r) for r in g]

def anneal(tmpl, iters, seed):
    rnd = random.Random(seed)
    cur = list(tmpl); cs, _ = score2(cur); best = (cs, cur, None)
    T = 10.0
    for i in range(iters):
        nb = mutate2(cur, tmpl, rnd); ns, r = score2(nb)
        if ns >= cs or rnd.random() < math.exp((ns - cs) / max(T, 0.05)):
            cur, cs = nb, ns
            if cs > best[0]: best = (cs, cur, r)
        T = max(0.3, T * 0.999)
    return best

if __name__ == '__main__':
    name = sys.argv[1]; it = int(sys.argv[2]); seed = int(sys.argv[3])
    T = {
      'strait': ['~~~~~~~',
                 '~~~~~.G',
                 '~~~~~..',
                 '~~~~~~~',
                 '..~~~~~',
                 'S.~~~~~',
                 '~~~~~~~'],
      'three':  ['~~~~~.G',
                 '~~~~~..',
                 '~~..~~~',
                 '~~..~~~',
                 '..~~~~~',
                 'S.~~~~~'],
    }[name]
    sc, rows, r = anneal(T, it, seed)
    print('score', round(sc, 1), r)
    if r: print(path_stats(Board(rows), r['path']))
    for row in rows: print("'%s'," % row)
