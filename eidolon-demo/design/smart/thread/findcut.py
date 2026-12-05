import sys, os, random
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from thread_trial import *
rnd = random.Random(5); found = []
for it in range(40000):
    W, H = 5, 5
    cells = ['o'] * 14 + ['~'] * 9 + ['A', 'B', 'b', 'a', 'B', 'A']
    g = [[rnd.choice(cells) for _ in range(W)] for _ in range(H)]
    sx, sy = rnd.randrange(W), rnd.randrange(H); g[sy][sx] = 'S'
    while True:
        mx, my = rnd.randrange(W), rnd.randrange(H)
        if (mx, my) != (sx, sy): break
    g[my][mx] = 'M'
    if rnd.random() < 0.5:
        gx, gy = rnd.randrange(W), rnd.randrange(H)
        if g[gy][gx] not in 'SM': g[gy][gx] = rnd.choice('GH')
    rows = [''.join(r) for r in g]
    b = Board(rows)
    try: e = explore(b, 20000)
    except RuntimeError: continue
    if e['cuts'] >= 5:
        found.append((e['cuts'], rows)); print(e, rows, flush=True)
        if len(found) >= 6: break
