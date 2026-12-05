# random move strings and what the solver says each ends in, for the page's check: python3 -I mkcases.py [count]
import sys, os, json, random
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
import tower_trial as TT
from collections import Counter
N = int(sys.argv[1]) if len(sys.argv) > 1 else 7000
T = json.load(open(os.path.join(HERE, 'tower.json'))); t = TT.Tower(T); way = T['way']
rnd = random.Random(2024); cases = []
for i in range(N):
    r = rnd.random()
    if r < 0.45: k = rnd.randrange(len(way)); s = way[:k] + ''.join(rnd.choice('URDL') for _ in range(rnd.randrange(1, 40)))
    else: s = ''.join(rnd.choice('URDL') for _ in range(rnd.randrange(1, 120)))
    cases.append([s, TT.simulate(t, s)])
cases.append([way, TT.simulate(t, way)])
assert cases[-1][1] == 'win %d' % (len(way) - 1)
c = Counter(x[1].split()[0] if x[1].split()[0] in ('win', 'caught', 'fell') else 'state' for x in cases)
deep = sum(1 for x in cases if x[1].split()[0] not in ('win', 'caught', 'fell') and x[1].count(';') >= 15)
print(len(cases), dict(c), 'states with 16 or more places of thread:', deep)
json.dump(cases, open(os.path.join(HERE, 'cases.json'), 'w'))
