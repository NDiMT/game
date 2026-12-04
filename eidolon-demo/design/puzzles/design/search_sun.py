import sys, random, math
sys.path.insert(0, '.')
from sunwise_trial import *

def feats(b, path):
    st = b.start(); ch = 0; stone_steps = 0; lights = outs = 0
    for dn in path:
        k, n = b.move(st, dn)
        if k == 'win': break
        if n[1] != st[1]:
            ch += 1
            lights += bin(n[1] & ~st[1]).count('1'); outs += bin(st[1] & ~n[1]).count('1')
        if n[0] in b.stoneset: stone_steps += 1
        st = n
    return dict(changes=ch, stone=stone_steps, lights=lights, outs=outs)

def score(rows):
    try: b = Board(rows)
    except Exception: return -1e9, None, None
    if b.S is None or b.G is None or not b.fires: return -1e9, None, None
    r = analyse(b)
    if r['L'] is None: return -1e6 + r['states'], r, None
    L = r['L']; f = feats(b, r['path']); sc = 0
    sc += min(L, 20) * 2 - max(0, L - 20) * 4 - max(0, 10 - L) * 4
    sc -= (min(r['ways'], 20) - 1) * 8
    sc += min(f['changes'], 6) * 4 + min(f['outs'], 3) * 5 + min(f['lights'], 3) * 3 + min(f['stone'], 10)
    if f['lights'] == 0: sc -= 40
    if f['outs'] == 0: sc -= 15
    sc += min(r['dead'], 40) * 0.6 + min(r['fall_moves'], 20) * 0.5
    for y, row in enumerate(rows):
        for x, c in enumerate(row):
            if c in 'Ff':
                for rep in ('~', 'F' if c == 'f' else 'f'):
                    rr = [list(z) for z in rows]; rr[y][x] = rep
                    r2 = analyse(Board([''.join(z) for z in rr]), False)
                    if r2['L'] is not None and r2['L'] <= L: sc -= 20
    nf = sum(1 for row in rows for c in row if c in 'Ff')
    sc -= nf * 3 + max(0, nf - 4) * 8
    sc -= sum(1 for row in rows for c in row if c == 'o') * 0.6
    sc -= sum(1 for row in rows for c in row if c == '.') * 0.6
    return sc, r, f

def mutate(rows, rnd):
    g = [list(r) for r in rows]; H = len(g); W = len(g[0])
    for _ in range(rnd.choice([1, 1, 2, 3])):
        x, y = rnd.randrange(W), rnd.randrange(H); c = g[y][x]
        if c in 'SG':
            if rnd.random() < 0.3:
                x2, y2 = rnd.randrange(W), rnd.randrange(H)
                if g[y2][x2] == '.': g[y2][x2], g[y][x] = c, '.'
            continue
        g[y][x] = rnd.choice('~~~ooo.Ff')
    return [''.join(r) for r in g]

def anneal(tmpl, iters, seed):
    rnd = random.Random(seed); cur = list(tmpl); cs, r, f = score(cur); best = (cs, cur, r, f); T = 12.0
    for i in range(iters):
        nb = mutate(cur, rnd); ns, r, f = score(nb)
        if ns >= cs or rnd.random() < math.exp((ns - cs) / max(T, 0.05)):
            cur, cs = nb, ns
            if cs > best[0]: best = (cs, cur, r, f)
        T = max(0.4, T * 0.9993)
    return best

TM = {'a': ['~~~~~~~', '~~~~~.G', '~~~~~~~', '~~~~~~~', '~~~~~~~', '..~~~~~', 'S.~~~~~'],
      'b': ['~~~~~~', '~~~~~G', '~~~~~~', '~~~~~~', '.~~~~~', 'S~~~~~']}
if __name__ == '__main__':
    name, it, seed = sys.argv[1], int(sys.argv[2]), int(sys.argv[3])
    sc, rows, r, f = anneal(TM[name], it, seed)
    print(name, seed, 'score', round(sc, 1), r, f)
    for row in rows: print("  '%s'," % row)
