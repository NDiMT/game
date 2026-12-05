# random move strings and what the solver says each ends in, for the page's check: python3 -I mkcases.py [per board]
import sys, os, json, random
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
from thread_trial import Board, simulate, explore
from collections import Counter
N = int(sys.argv[1]) if len(sys.argv) > 1 else 1500
boards = json.load(open(os.path.join(HERE, 'boards.json')))
# boards for the rules no shown board reaches (a thread cut by a sinking bridge, the Minotaur holding a plate, a fall):
# not shown, only run through the page's rules and the solver's
COVER = [['A~~M~', '~oSoo', 'BAobB', 'aaoAo', 'oaBoA'], ['SoHoo', '~b~~o', 'a~~Ao', 'Maooo', 'a~~oo'], ['oooMo', 'aSA~~', 'obHBo', 'oAooo', '~oBoo'], ['aoooM', 'ooooo', 'aS~oo', 'ooBoo', 'oAooH']]
out = {'boards': [], 'cover': []}
def cases(b, way, rnd, n):
    cs = []
    for i in range(n):
        r = rnd.random()
        if way and r < 0.35: k = rnd.randrange(len(way)); s = way[:k] + ''.join(rnd.choice('URDL') for _ in range(rnd.randrange(1, 30)))
        else: s = ''.join(rnd.choice('URDL') for _ in range(rnd.randrange(1, 80)))
        cs.append([s, simulate(b, s)])
    return cs
tot = Counter()
for i, bd in enumerate(boards):
    b = Board(bd['rows']); rnd = random.Random(100 + i)
    cs = cases(b, bd['way'], rnd, N); cs.append([bd['way'], simulate(b, bd['way'])])
    assert cs[-1][1] == 'win %d' % (len(bd['way']) - 1), cs[-1]
    out['boards'].append(cs)
    c = Counter(x[1].split()[0] if x[1].split()[0] in ('win', 'caught', 'fell') else 'state' for x in cs); tot.update(c)
    cut = sum(1 for x in cs if x[1].split()[0] not in ('win', 'caught', 'fell') and x[1].split()[1] != '-')
    print(bd['id'], len(cs), dict(c), 'cut', cut)
for j, rows in enumerate(COVER):
    b = Board(rows); rnd = random.Random(900 + j); e = explore(b)
    cs = cases(b, '', rnd, N // 2)
    out['cover'].append([rows, cs])
    c = Counter(x[1].split()[0] if x[1].split()[0] in ('win', 'caught', 'fell') else 'state' for x in cs); tot.update(c)
    cut = sum(1 for x in cs if x[1].split()[0] not in ('win', 'caught', 'fell') and x[1].split()[1] != '-')
    print('cover', j, len(cs), dict(c), 'states with a cut', cut, 'explore', e)
print('total', sum(tot.values()), dict(tot))
json.dump(out, open(os.path.join(HERE, 'cases.json'), 'w'))
