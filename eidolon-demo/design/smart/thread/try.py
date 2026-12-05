# quick look at a candidate board: python3 -I try.py "row/row/row" [v]
import sys
import os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import sys
from thread_trial import *
rows = sys.argv[1].split('/')
b = Board(rows)
r = solve(b); e = explore(b)
print(r); print(e); print('random', random_player(b))
if r and len(sys.argv) > 2:
    for i, fr in enumerate(trace(b, r['way'])):
        print('%2d %s  %s' % (i, r['way'][i - 1] if i else ' ', '  '.join(fr)))
