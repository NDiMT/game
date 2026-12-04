"""enumerate every small walled lagoon (interior W x H, at most k rocks/slabs inside, start and ring in the wall) and
list the ones whose only way needs the wake, simplest first. usage: python3 wake_enum.py W H k"""
import sys, itertools
from wake_trial import Board, analyse, D4, glide_kinds, all_wins
from wake_frame import build, frame_cells
from wake_search import no_wake_solvable
W, H, K = map(int, sys.argv[1:4])
fc = [c for c in frame_cells(W, H)]
inner = [(x, y) for y in range(1, H + 1) for x in range(1, W + 1)]
res = []
for k in range(K + 1):
    for cells in itertools.combinations(inner, k):
        for kinds in itertools.product('#o', repeat=k):
            for S in fc:
                for G in fc:
                    if G <= S and False: pass
                    if G == S: continue
                    rows = build(W, H, S, G, dict(zip(cells, kinds)))
                    b = Board(rows); r = analyse(b)
                    if r['L'] is None or r['ways'] != 1: continue
                    ks = glide_kinds(b, r['path']); ws = sum(1 for x in ks if x == 'stopped by wake')
                    if ws < 1 or no_wake_solvable(rows): continue
                    w, capped = all_wins(b, cap=20000)
                    res.append((r['L'], len(w), k, ws, rows, ''.join(D4[d] for d in r['path']), r['states'], r['dead']))
res.sort(key=lambda t: (t[2], t[0]))
seen = set()
for L, nw, k, ws, rows, p, st, dd in res:
    key = tuple(rows)
    if key in seen: continue
    seen.add(key)
    if nw == 1: print(L, 'allways', nw, 'inner', k, 'wakestops', ws, p, 'states', st, 'dead', dd, rows)
