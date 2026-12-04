import sys; sys.path.insert(0, '.')
from chisel_trial import *
def run(name, rows, S, E, show=False):
    b = Board(rows, S, E); r = analyse(b)
    if r['L'] is None: print(name, 'NO WAY', r['states']); return
    print('%-6s %2d swipes %-20s strikes %d ways %d states %d dead %d' % (name, r['L'], ''.join(D4[d] for d in r['path']), r['strikes'], r['ways'], r['states'], r['dead']))
    if show: trace(b, r['path'])
run('c1', ['133'], (0, 0), (2, 0))
run('c2', ['25~', '145'], (0, 1), (2, 1), True)
