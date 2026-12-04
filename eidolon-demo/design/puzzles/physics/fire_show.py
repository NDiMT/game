import sys; sys.path.insert(0, '.')
from fire_trial import *
rows = sys.argv[1].split('/'); b = Board(rows); r = analyse(b)
def show(st):
    p, burn, out = st; o = []
    for y in range(b.H):
        s = ''
        for x in range(b.W):
            q = (x, y); c = rows[y][x]
            if q == p: ch = '@'
            elif q in burn: ch = '*'
            elif q in out: ch = '~' if q in b.plank else ','
            elif c == '@': ch = '.'
            else: ch = c
            s += ch + ' '
        o.append(s)
    return '\n'.join(o)
st = (b.S, frozenset(), frozenset()); print(show(st)); print()
for i, d in enumerate(r['path']):
    k, n = move(b, st, d); print(i + 1, D4[d], k)
    if n is None: break
    st = n; print(show(st)); print()
