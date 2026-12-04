"""annealing for Leander's Lamp boards: one way, every thing needed, Mourners sunk, mirrors turned, a mirror turned
while standing on another beam, one-way trips (dead states), few things"""
import sys, random, math
sys.path.insert(0, '.')
from lamp_trial import *

def feats(b, path):
    st = b.start(); sea = turns = turn_on_sea = body_sinks = walk_run = maxrun = stone_used = 0
    for dn in path:
        k, n = b.move(st, dn)
        if k == 'win': break
        if k == 'turn':
            turns += 1; walk_run = 0
            if not b.floor(st[0], st[2]): turn_on_sea += 1
        if k == 'move':
            if n[0] in b.M and n[2] >> b.M.index(n[0]) & 1: stone_used = 1
            if n[2] != st[2]: body_sinks += 1
            if not b.floor(n[0], n[2]): sea += 1; walk_run = 0
            else: walk_run += 1; maxrun = max(maxrun, walk_run)
        st = n
    return dict(sea=sea, turns=turns, turn_on_sea=turn_on_sea, body_sinks=body_sinks, maxrun=maxrun,
                sunk=bin(st[2]).count('1'), stone_used=stone_used)

def score3(rows):
    try: b = Board(rows)
    except Exception: return -1e9, None, None
    if b.S is None or b.G is None or not b.lamps: return -1e9, None, None
    if b.start()[2]: return -1e9, None, None
    r = analyse(b)
    if r['L'] is None: return -1e6 + r['states'], r, None
    L = r['L']; f = feats(b, r['path']); sc = 0
    sc += min(L, 20) * 2 - max(0, L - 20) * 4 - max(0, 9 - L) * 4
    sc -= (min(r['ways'], 20) - 1) * 8
    sc += min(f['sea'], 8) * 1.5 + min(f['turns'], 3) * 6 + min(f['sunk'], 2) * 10
    sc += min(f['turn_on_sea'], 1) * (40 if '--z' in sys.argv else 14) + min(f['body_sinks'], 1) * 10
    sc -= max(0, f['maxrun'] - 3) * 5
    if f['turns'] == 0: sc -= 40
    if f['sunk'] == 0: sc -= 20
    if not f['stone_used']: sc -= 15
    sc += min(r['dead'], 40) * 0.8 + (12 if r['dead'] >= 3 else 0)
    for y, row in enumerate(rows):
        for x, c in enumerate(row):
            if c in 'M<>^v/\\':
                rr = [list(z) for z in rows]; rr[y][x] = '~' if c in 'M/\\' else '#'
                r2 = analyse(Board([''.join(z) for z in rr]), False)
                if r2['L'] is not None: sc -= 30 if r2['L'] <= L else 12
    n = sum(1 for row in rows for c in row if c in 'M<>^v/\\#')
    sc -= n * 3 + max(0, n - 6) * 8
    sc -= sum(1 for row in rows for c in row if c == '.') * 1.2
    return sc, r, f

OBJ = 'M/\\<>^v#'
def mutate3(rows, rnd):
    g = [list(r) for r in rows]; H = len(g); W = len(g[0])
    for _ in range(rnd.choice([1, 1, 2])):
        x, y = rnd.randrange(W), rnd.randrange(H); c = g[y][x]
        if c in 'SG':
            if rnd.random() < 0.3:
                x2, y2 = rnd.randrange(W), rnd.randrange(H)
                if g[y2][x2] == '.': g[y2][x2], g[y][x] = c, '.'
            continue
        p = rnd.random()
        if c in OBJ and p < 0.45: g[y][x] = '~' if c == 'M' else rnd.choice('~.')
        elif p < 0.7: g[y][x] = '.' if c == '~' else '~'
        else:
            n = rnd.choice(OBJ)
            if n == 'M' and c != '~': continue
            g[y][x] = n
    return [''.join(r) for r in g]

def anneal(tmpl, iters, seed):
    rnd = random.Random(seed)
    cur = list(tmpl); cs, r, f = score3(cur); best = (cs, cur, r, f)
    T = 12.0
    for i in range(iters):
        nb = mutate3(cur, rnd); ns, r, f = score3(nb)
        if ns >= cs or rnd.random() < math.exp((ns - cs) / max(T, 0.05)):
            cur, cs = nb, ns
            if cs > best[0]: best = (cs, cur, r, f)
        T = max(0.4, T * 0.9985)
    return best

TM = {
  'crop': ['>~~G', '.\\~~', '.^.~', 'M~~<', '~S~~'],
  'q5': ['~~~~G', '~~~~~', '~~~~~', '.~~~~', 'S~~~~'],
  'q6': ['~~~~~G', '~~~~~~', '~~~~~~', '~~~~~~', '.~~~~~', 'S.~~~~'],
  's': ['~~~~~G', '~~~~~~', '~~~~~~', '~~~~~~', '.~~~~~', 'S.~~~~'],
  't': ['~~~G~~', '~~~~~~', '~~~~~~', '~~~~~~', '~~~~~~', 'S.~~~~'],
  'h': ['~~~~~~G', '~~~~~..', '~~~~~~~', '~~~.~~~', '~~~~~~~', '..~~~~~', 'S.~~~~~'],
  'w': ['~~~~~~~~', '~~~~~~.G', '~~~~~~..', '..~~~~~~', 'S.~~~~~~'],
  'a': ['~~~~~~~', '~~~~~.G', '~~~~~..', '~~~~~~~', '..~~~~~', 'S.~~~~~', '~~~~~~~'],
  'b': ['~~~~~~', '~~~~.G', '~~..~~', '~~..~~', '..~~~~', 'S.~~~~'],
  'c': ['~~~~~G', '~~~~~.', '~.~~~~', '~~~~.~', '.~~~~~', 'S.~~~~'],
}
if __name__ == '__main__':
    name, it, seed = sys.argv[1], int(sys.argv[2]), int(sys.argv[3])
    sc, rows, r, f = anneal(TM[name], it, seed)
    print(name, seed, 'score', round(sc, 1), r, f)
    for row in rows: print("  '%s'," % row)
