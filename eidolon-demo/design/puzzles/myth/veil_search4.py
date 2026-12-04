"""search: like veil_search3 but with islets, and the plan must need a parked veil; scratch tool"""
import random, sys
from veil_trial import Board, analyse, plans
from veil_search2 import kinds
from veil_search3 import make as make3

def make(rng):
    rows = make3(rng)
    if rows is None: return None
    g = [list(r) for r in rows]
    for _ in range(rng.randrange(1, 4)):             # islets
        y = rng.choice([1, 2, 4, 5, 7]); x = rng.randrange(2, 8)
        if g[y][x] == '~': g[y][x] = '.'
    return [''.join(r) for r in g]

def score(rows):
    b = Board('x', rows)
    r = analyse(b)
    if not r: return None
    P = plans(b)
    if P['fewest'] is None or P['nfewest'] != 1 or P['fewest'] < 3: return None
    if not (16 <= r['best'] <= 40): return None
    ks = kinds(b, P)
    if 'park' not in ks or 'pass' not in ks: return None
    return (P['fewest'], len(P['must']), min(P['dead'], 12), -r['best']), ks, r['best'], P['dead']

seed = int(sys.argv[1]); rng = random.Random(seed); best = []
for i in range(int(sys.argv[2])):
    rows = make(rng)
    if rows is None: continue
    sc = score(rows)
    if sc: best.append((sc[0], sc[1:], rows))
best.sort(key=lambda t: t[0], reverse=True)
for s, extra, rows in best[:4]:
    print(s, extra); print('\n'.join(rows)); print()
