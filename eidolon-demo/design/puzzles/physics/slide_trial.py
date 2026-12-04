"""Thin marble (a check of the example board in the ideas file). Polished marble: she slides until something stops her;
cracked polished marble bears her sliding over it but breaks if she stops on it (she falls: that swipe is refused).
cells: '.' rough stone, '_' polished, 'x' cracked, '#' column, '~' sea, '@' start, '$' the gate's ring (rough)."""
from collections import deque
import sys
D4 = {(1, 0): 'R', (-1, 0): 'L', (0, 1): 'D', (0, -1): 'U'}
rows = sys.argv[1].split('/'); H = len(rows); W = len(rows[0])
def at(q): return rows[q[1]][q[0]] if 0 <= q[0] < W and 0 <= q[1] < H else '~'
S = next((x, y) for y in range(H) for x in range(W) if rows[y][x] == '@')
def move(p, d):
    q = (p[0] + d[0], p[1] + d[1]); c = at(q)
    if c in '~#': return None
    while c in '_x':
        n = (q[0] + d[0], q[1] + d[1]); cn = at(n)
        if cn in '~#': break
        q = n; c = cn
    if at(q) == 'x': return 'fell'
    return q
seen = {S: None}; dq = deque([S]); win = None
while dq:
    p = dq.popleft()
    for d in D4:
        q = move(p, d)
        if q in (None, 'fell'): continue
        if at(q) == '$' and win is None: win = (p, d)
        if q not in seen: seen[q] = (p, d); dq.append(q)
G = next((x, y) for y in range(H) for x in range(W) if rows[y][x] == '$')
path = []; q = G
while seen[q]: p, d = seen[q]; path.append(D4[d]); q = p
print('%d swipes %s, %d places reached' % (len(path), ''.join(reversed(path)), len(seen)))
