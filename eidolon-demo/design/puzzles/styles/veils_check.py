"""how much of a board is the veils and how much is the one-stroke routing: count the one-stroke walks to the ring
that ignore the veils, against the walks that turn every veil over."""
from veils_trial import Board, analyse, move, start, D4, trace, random_player
import sys

def walks_ignoring(b):
    tgt = b.target; b.target = None
    import veils_trial as vt
    n = [0]
    def rec(s):
        for d in D4:
            p = s[0]; q = (p[0] + d[0], p[1] + d[1])
            if q == b.G and q in b.slab: n[0] += 1; continue
            k, nx, _ = move(b, s, d)
            if k == 'move': rec(nx)
    rec(start(b)); b.target = tgt; return n[0]

def report(name, rows):
    b = Board(rows); r = analyse(b)
    w = walks_ignoring(Board(rows))
    print('%s: %s swipes (%s), shortest ways %s, all ways %s, %d states, %d dead, walks to the ring ignoring the veils %d, random player %.3f'
          % (name, r['L'], ''.join(D4[d] for d in r['path']) if r['L'] else '-', r.get('ways'), r.get('all_ways'), r['states'], r.get('dead', 0), w, random_player(b)))
    return b, r

if __name__ == '__main__':
    rows = eval(sys.argv[1]); b, r = report('board', rows)
    if len(sys.argv) > 2: print(trace(b, r['path']))
