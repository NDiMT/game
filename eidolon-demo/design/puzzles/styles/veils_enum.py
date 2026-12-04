"""enumerate small Veils boards (one V, one B, a few sea cells) and list those with a single walk, simplest first.
usage: python3 veils_enum.py W H maxsea"""
import sys, itertools
from veils_trial import Board, analyse, D4, random_player
from veils_check import walks_ignoring
W, H, MS = map(int, sys.argv[1:4])
cells = [(x, y) for y in range(H) for x in range(W)]
border = [c for c in cells if c[0] in (0, W - 1) or c[1] in (0, H - 1)]
out = []
S = (0, H - 1)
for G in border:
    if G == S: continue
    rest = [c for c in cells if c not in (S, G)]
    for V in rest:
        for B in rest:
            if B == V: continue
            rest2 = [c for c in rest if c not in (V, B)]
            for ns in range(MS + 1):
                for sea in itertools.combinations(rest2, ns):
                    g = [['o'] * W for _ in range(H)]
                    g[S[1]][S[0]] = 'S'; g[G[1]][G[0]] = 'G'; g[V[1]][V[0]] = 'V'; g[B[1]][B[0]] = 'B'
                    for c in sea: g[c[1]][c[0]] = '~'
                    rows = [''.join(r) for r in g]
                    try: b = Board(rows)
                    except AssertionError: continue
                    r = analyse(b)
                    if r['L'] is None or r['all_ways'] != 1: continue
                    out.append((r['L'], rows, r))
out.sort(key=lambda t: -t[0])
for L, rows, r in out[:12]:
    print(L, ''.join(D4[d] for d in r['path']), 'states', r['states'], 'dead', r['dead'], 'walks ignoring veils', walks_ignoring(Board(rows)), rows)
print(len(out), 'boards with one walk')
