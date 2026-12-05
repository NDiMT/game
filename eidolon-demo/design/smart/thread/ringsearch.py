# ring boards that do not lean on the tie rule
import sys, os, itertools
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import thread_trial as T
src = open(T.__file__).read().replace("if abs(dx) >= abs(dy) else", "if abs(dx) > abs(dy) else")
ns = {}; exec(compile(src.replace("BOARDS = json.load", "BOARDS = None and json.load"), 'tieY', 'exec'), ns)
from gen2 import feats
res = []
for W, H in [(3, 4), (4, 4), (3, 5), (4, 5), (5, 4)]:
    ring = {(x, y) for x in range(W) for y in range(H) if x in (0, W - 1) or y in (0, H - 1)}
    for S in ring:
        for M in ring | {(x, H) for x in range(W)} | {(W, y) for y in range(H)}:
            if M == S: continue
            for G in [(x, H + 1) for x in range(W)] + [(x, H) for x in range(W)] + [(W + 1, y) for y in range(H)] + [(W, y) for y in range(H)]:
                if G == M: continue
                cells = set(ring) | {M, G}
                # the gate must hang off the ring through the bull's cell or directly
                Wt, Ht = max(c[0] for c in cells) + 1, max(c[1] for c in cells) + 1
                g = [['~'] * Wt for _ in range(Ht)]
                for c in cells: g[c[1]][c[0]] = 'o'
                g[S[1]][S[0]] = 'S'; g[M[1]][M[0]] = 'M'; g[G[1]][G[0]] = 'G'
                rows = [''.join(r) for r in g]
                b = T.Board(rows)
                # connected?
                r = T.solve(b)
                if not r or r['ways'] != 1 or r['n'] < 8: continue
                r2 = ns['solve'](ns['Board'](rows))
                if not r2 or r2['way'] != r['way']: continue
                nb = T.solve(T.Board([x.replace('M', 'o') for x in rows]))
                if nb and nb['way'] == r['way']: continue
                f = feats(b, r['way'])
                res.append((r['n'], f['wind'], rows, r['way'], T.random_player(b), T.explore(b)['dead']))
res.sort(key=lambda t: (t[1], -t[0]))
seen = set()
for t in res[:40]:
    k = '/'.join(t[2])
    if k in seen: continue
    seen.add(k); print(t)
