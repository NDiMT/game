import sys, os; sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../../../tools/go")); sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
# random move strings and the solver's answer for each, for check_tower.js
import json, random, sys, importlib
from faces_tower import Tower, CW
mod, var, n = sys.argv[1], sys.argv[2], int(sys.argv[3])
T = getattr(importlib.import_module(mod), var); tw = Tower(T)
VDS = {(0, -1): 'U', (1, 0): 'R', (0, 1): 'D', (-1, 0): 'L'}
key = lambda p: '%d,%d' % p
def sig(st):
    h, hf, hface, sts, stones = st
    return ' '.join([key(h), VDS[hf], hface, ';'.join(sorted('%s:%s:%s' % (key(p), f, VDS[w]) for p, f, w in sts)), ';'.join(sorted(key(p) for p in stones))])
def sim(s):
    st = tw.start()
    for i, dn in enumerate(s):
        k, nx, ev = tw.step(st, dn)
        if k in ('win', 'caught', 'fell'): return '%s %d' % (k, i)
        if nx is not None: st = nx
    return sig(st)
proof = json.load(open(sys.argv[4]))
rnd = random.Random(11); cases = []
way = proof['path']
for i in range(len(way) + 1): cases.append([way[:i], sim(way[:i])])
while len(cases) < n:
    # random strings, some starting from a prefix of the way so the later floors are reached
    pre = way[:rnd.randint(0, len(way))] if rnd.random() < 0.6 else ''
    s = pre + ''.join(rnd.choice(CW) for _ in range(rnd.randint(1, 40)))
    cases.append([s, sim(s)])
json.dump(cases, open('cases_tower.json', 'w'))
print(len(cases), 'cases;', sum(1 for c in cases if c[1].split()[0] in ('win', 'caught', 'fell')), 'ended')
