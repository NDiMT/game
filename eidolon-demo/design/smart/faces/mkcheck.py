# random move strings and the solver's answer for each, for check.js
import sys, os; sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../../tools/go"))
import json, random
from faces_trial import BOARDS, Board, step, CW
def key(p): return '%d,%d' % p
VDS = {(0, -1): 'U', (1, 0): 'R', (0, 1): 'D', (-1, 0): 'L'}
def sig(st):
    h, hf, hface, sts, stones = st
    return ' '.join([key(h), VDS[hf], hface, ';'.join(sorted('%s:%s:%s' % (key(p), f, VDS[w]) for p, f, w in sts)),
                     ';'.join(sorted(key(p) for p in stones))])
def sim(b, s):
    st = b.start()
    for n, dn in enumerate(s):
        k, nx, ev = step(b, st, dn)
        if k in ('win', 'caught', 'fell'): return '%s %d' % (k, n)
        if nx is not None: st = nx
    return sig(st)
rnd = random.Random(7); cases = []
for i, a in enumerate(BOARDS):
    b = Board(**a)
    for _ in range(1500):
        s = ''.join(rnd.choice(CW) for _ in range(rnd.randint(1, 40)))
        cases.append([i, s, sim(b, s)])
json.dump(cases, open('cases.json', 'w'))
print(len(cases), 'cases;', sum(1 for c in cases if not c[2][0].isdigit()), 'ended (win/caught/fell)')
