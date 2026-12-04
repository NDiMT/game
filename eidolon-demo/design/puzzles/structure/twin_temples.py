"""The Two Temples: one set of stones for two temples of the same plan. Every place of the plan has its stone in the
one temple or the other (the twin place a hole); a swipe into a hole calls the stone over from the same place in the
other temple, unless she stands on it. Encoded for homes_trial: each plan place a letter, capital where the stone is."""
import sys, random, itertools
sys.path.insert(0, __file__.rsplit('/', 1)[0])
from homes_trial import report, Board, analyse

def build(mask, causeway_row=1, plan_h=3, plan_w=3, gate_x=1, start_x=0, holes=()):
    """mask[i] True: the stone of place i stands in temple A (left), else in B (right)."""
    W = 2 * plan_w + 1; rows = []
    top = ['~'] * W; top[plan_w + 1 + gate_x] = 'G'; rows.append(''.join(top))
    for y in range(plan_h):
        r = ['~'] * W
        for x in range(plan_w):
            i = y * plan_w + x; L = 'ABCDEFHIJKLMNOPQ'[i]
            if i in holes: continue
            a, b = (L, L.lower()) if mask[i] else (L.lower(), L)
            r[x] = a; r[plan_w + 1 + x] = b
        if y == causeway_row: r[plan_w] = '.'
        rows.append(''.join(r))
    bot = ['~'] * W; bot[start_x] = 'S'; rows.append(''.join(bot))
    return rows

if __name__ == '__main__':
    rnd = random.Random(int(sys.argv[1]) if len(sys.argv) > 1 else 1)
    best = []
    for m in itertools.product([0, 1], repeat=9):
        rows = build(m)
        b = Board(rows); r = analyse(b)
        if r['L'] and r['ways'] == 1: best.append((r['L'], r['dead'], r['states'], rows))
    best.sort(key=lambda t: (-t[0], t[1]))
    for L, dead, st, rows in best[:5]: print(L, dead, st, rows)
