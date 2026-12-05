# random move strings and what the solver says each ends in, for the pages' check
import json, random, sys
import sys, os; sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../../tools/go')); from metis_trial import *
T = json.load(open(__import__('os').path.join(__import__('os').path.dirname(__file__) or '.', 'towers.json')))
def k(p): return '%d,%d' % p
def sim(tw, moves):
    st = tw.start()
    for n, dn in enumerate(moves):
        kind, nst, ev = tw.step(st, dn)
        if kind in ('win', 'caught', 'fell'): return '%s %d' % (kind, n)
        if nst is not None: st = nst
    h, f, M, St, R, dead = st
    return ' '.join([k(h), VD[f], ';'.join(sorted(k(m) for m in M)), ';'.join(sorted(k(m) for m in St)), ''.join(map(str, R)), ';'.join(sorted(k(m) for m in dead))])
out = {}
for tid, t in T.items():
    tw = Tower({kk: vv for kk, vv in t.items() if kk not in ('meta', 'proof')})
    rnd = random.Random(7); cases = []
    way = t['way']
    for i in range(int(sys.argv[1]) if len(sys.argv) > 1 else 6000):
        r = rnd.random()
        if r < 0.3:      # wander off the solution at some point
            n = rnd.randrange(len(way)); s = way[:n] + ''.join(rnd.choice('URDL') for _ in range(rnd.randrange(1, 30)))
        else: s = ''.join(rnd.choice('URDL') for _ in range(rnd.randrange(1, 90)))
        cases.append([s, sim(tw, s)])
    cases.append([way, sim(tw, way)])
    out[tid] = cases
    from collections import Counter
    print(tid, Counter(c[1].split()[0] if c[1].split()[0] in ('win','caught','fell') else 'state' for c in cases))
json.dump(out, open('cases.json', 'w'))
