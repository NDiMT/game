import sys
sys.path.insert(0, '.')
from lamp_trial import *
W, H, it, seed = int(sys.argv[1]), int(sys.argv[2]), int(sys.argv[3]), int(sys.argv[4])
best = search(it, W, H, seed)
sc, rows, r = best
print('score', round(sc, 1), r)
for row in rows: print(' '.join(row))
