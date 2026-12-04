"""pick, for each chisel board, the turn or mirror of it that the game's eye sees best: the fewest moments along its
solution where a stack nearer the eye covers her (the puzzle is the same under any of the eight)."""
import sys
sys.path.insert(0, '.')
import chisel_trial as CT
BH = 0.3
def transforms(rows, S, E):
    H, W = len(rows), len(rows[0])
    g = {(x, y): rows[y][x] for y in range(H) for x in range(W)}
    out = []
    for k in range(8):
        def f(p, k=k):
            x, y = p
            for _ in range(k % 4): x, y = H0 - 1 - y, x
            return (x, y)
        # build by rotating step by step
        cur = dict(g); w, h = W, H; s, e = S, E
        for _ in range(k % 4):
            cur = {(h - 1 - y, x): c for (x, y), c in cur.items()}; s = (h - 1 - s[1], s[0]); e = (h - 1 - e[1], e[0]); w, h = h, w
        if k >= 4:
            cur = {(w - 1 - x, y): c for (x, y), c in cur.items()}; s = (w - 1 - s[0], s[1]); e = (w - 1 - e[0], e[1])
        rws = [''.join(cur[(x, y)] for x in range(w)) for y in range(h)]
        out.append((k, rws, s, e))
    return out
def covered(b, st):
    p, hs = st; zp = b.height(p, hs) * BH; foot = (p[0] + p[1] + 1) * 0.5 - zp; head = foot - 0.8; n = 0
    for (x, y) in b.h0:
        q = (x, y); du = (x - y) - (p[0] - p[1])
        if x + y <= p[0] + p[1] or abs(du) > 1: continue
        top = (x + y) * 0.5 - b.height(q, hs) * BH
        if (du == 0 and top < foot - 0.15) or (abs(du) == 1 and top < head + 0.2): n += 1
    return n > 0
for name, rows, S, E in CT.BOARDS:
    res = []
    for k, rws, s, e in transforms(rows, S, E):
        b = CT.Board(rws, s, e); r = CT.analyse(b)
        st = (b.S, tuple(b.h0[q] for q in b.carv)); cov = covered(b, st)
        for d in r['path'][:-1]:
            kk, st = CT.move(b, st, d); cov += covered(b, st)
        res.append((cov, k, rws, s, e, r['L'], r['ways'], r['states'], r['dead'], ''.join(CT.D4[d] for d in r['path'])))
    res.sort(key=lambda t: (t[0], t[1]))
    print(name, 'as it is: covered', [t for t in res if t[1] == 0][0][0], '| best', res[0][:5], res[0][5:])
