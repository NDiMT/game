import random, sys
from tower_meta import veil_line2
from others_check import veil_line, walks_between
rnd = random.Random(int(sys.argv[1])); n = int(sys.argv[2]); found = 0
S1, G1 = (0, 3), (3, 0); S2, G2 = (3, 3), (0, 0)
def reach(carved):
    seen = {S2}; st = [S2]
    while st:
        p = st.pop()
        for d in ((1,0),(-1,0),(0,1),(0,-1)):
            q = (p[0]+d[0], p[1]+d[1])
            if 0 <= q[0] <= 3 and 0 <= q[1] <= 3 and q not in seen and frozenset((p, q)) not in carved: seen.add(q); st.append(q)
    return G2 in seen
for t in range(n):
    p1 = [''.join(rnd.choice('vu..') for _ in range(3)) for _ in range(3)]
    s1 = veil_line(3, 3, p1, S1, G1)
    if not 2 <= len(s1) <= 4: continue
    p2 = [''.join(rnd.choice('vu.') for _ in range(3)) for _ in range(3)]
    if ''.join(p2).count('v') < 2 or ''.join(p2).count('u') < 2: continue
    ok = []; conn = []
    for s in s1:
        carved = {frozenset((a, b)) for a, b in zip(s, s[1:])}
        conn.append(reach(carved)); ok.append(len(veil_line2(3, 3, p2, S2, G2, carved)))
    if sum(1 for k in ok if k) == 1 and max(ok) == 1 and sum(conn) >= 2:
        found += 1
        print('floor1', p1, 'good walks', len(s1), 'floor2', p2, 'floor-2 ways after each floor-1 walk', ok, 'floor 2 still joined S-G', conn)
        if found >= 4: break
