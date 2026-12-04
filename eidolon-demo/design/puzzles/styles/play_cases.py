"""random move strings for the play pages, with the solver's own state after them, in the pages' signature form:
  wake:  'x,y|<broken water cells, sorted, ;-joined>'                     or 'win n' (n = the index of the winning move)
  veils: 'x,y|v:<veiled statues sorted>|h:<0|1>|s:<sunk slabs sorted>'    or 'win n'
usage: python3 play_cases.py wake|veils N seed > cases.json"""
import sys, json, random
import wake_trial as wt, veils_trial as vt
from wake_prove import BOARDS as WB
from veils_prove import BOARDS as VB
K = lambda q: '%d,%d' % q

def wake_sig(rows, moves):
    b = wt.Board(rows); st = (b.S, b.rough0)
    for n, ch in enumerate(moves):
        k, nx, _ = wt.move(b, st, wt.DV[ch])
        if k == 'win': return 'win %d' % n
        if k != 'blocked': st = nx
    p, rough = st
    cells = sorted(K(q) for q, i in b.water.items() if (rough >> i) & 1)
    return K(p) + '|' + ';'.join(cells)

def veils_sig(rows, moves):
    b = vt.Board(rows); st = vt.start(b)
    DV = {v: k for k, v in vt.D4.items()}
    for n, ch in enumerate(moves):
        k, nx, _ = vt.move(b, st, DV[ch])
        if k == 'win': return 'win %d' % n
        if k == 'move': st = nx
    p, veils, hold, up = st
    v = sorted(K(q) for q, i in b.stat.items() if (veils >> i) & 1)
    s = sorted(K(q) for q, i in b.slab.items() if not (up >> i) & 1)
    return '%s|v:%s|h:%d|s:%s' % (K(p), ';'.join(v), hold, ';'.join(s))

if __name__ == '__main__':
    idea, N, seed = sys.argv[1], int(sys.argv[2]), int(sys.argv[3])
    rnd = random.Random(seed)
    boards = WB if idea == 'wake' else VB
    sigf = wake_sig if idea == 'wake' else veils_sig
    ways = {}
    for i, (name, rows) in enumerate(boards):
        r = (wt.analyse(wt.Board(rows)) if idea == 'wake' else vt.analyse(vt.Board(rows)))
        ways[i] = ''.join((wt.D4 if idea == 'wake' else vt.D4)[d] for d in r['path'])
    cases = []
    for c in range(N):
        i = rnd.randrange(len(boards)); rows = boards[i][1]
        if c % 4 == 0:      # a quarter start along the solution and wander off it, so deep states are tried too
            w = ways[i]; m = w[:rnd.randrange(len(w))] + ''.join(rnd.choice('UDLR') for _ in range(rnd.randint(1, 20)))
        else:
            m = ''.join(rnd.choice('UDLR') for _ in range(rnd.randint(1, 40)))
        cases.append({'i': i, 'm': m, 'want': sigf(rows, m)})
    print(json.dumps({'rows': [r for _, r in boards], 'ways': [ways[i] for i in range(len(boards))], 'cases': cases}))
