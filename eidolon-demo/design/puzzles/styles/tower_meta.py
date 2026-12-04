"""The tower that remembers (meta, on the Veil Line's rules): floor 1's lit line is carved into floor 2 above it (same
plan): a carved groove cannot be walked, and it still parts the pools. Search: floor 1 with several good walks, floor 2
solvable for exactly one of them, and then in exactly one way."""
import random, sys
from others_check import veil_line, D4

def veil_line2(nx, ny, pools, S, G, carved):
    """as veil_line, with carved edges: not walkable, and parting the pools as her line does"""
    W, H = nx, ny
    def ok(path):
        lit = set(carved)
        for a, b in zip(path, path[1:]): lit.add(frozenset((a, b)))
        comp = {}
        cells = [(i, j) for j in range(H) for i in range(W)]
        for c in cells:
            if c in comp: continue
            st = [c]; comp[c] = c
            while st:
                i, j = st.pop()
                for (ni, nj), e in (((i + 1, j), ((i + 1, j), (i + 1, j + 1))), ((i - 1, j), ((i, j), (i, j + 1))),
                                    ((i, j + 1), ((i, j + 1), (i + 1, j + 1))), ((i, j - 1), ((i, j), (i + 1, j)))):
                    if 0 <= ni < W and 0 <= nj < H and (ni, nj) not in comp and frozenset(e) not in lit:
                        comp[(ni, nj)] = c; st.append((ni, nj))
        kinds = {}
        for c in cells:
            k = pools[c[1]][c[0]]
            if k != '.': kinds.setdefault(comp[c], set()).add(k)
        return all(len(v) == 1 for v in kinds.values())
    sols = []
    def rec(p, path, seen):
        if p == G:
            if ok(path): sols.append(path[:])
            return
        for d in D4:
            q = (p[0] + d[0], p[1] + d[1])
            if 0 <= q[0] <= W and 0 <= q[1] <= H and q not in seen and frozenset((p, q)) not in carved:
                seen.add(q); path.append(q); rec(q, path, seen); path.pop(); seen.discard(q)
    rec(S, [S], {S})
    return sols

if __name__ == '__main__':
    rnd = random.Random(int(sys.argv[1])); n = int(sys.argv[2]); found = 0
    S1, G1 = (0, 3), (3, 0); S2, G2 = (3, 3), (0, 0)
    for t in range(n):
        p1 = [''.join(rnd.choice('vu..') for _ in range(3)) for _ in range(3)]
        s1 = veil_line(3, 3, p1, S1, G1)
        if not 2 <= len(s1) <= 4: continue
        p2 = [''.join(rnd.choice('vu..') for _ in range(3)) for _ in range(3)]
        ok = []
        for s in s1:
            carved = {frozenset((a, b)) for a, b in zip(s, s[1:])}
            s2 = veil_line2(3, 3, p2, S2, G2, carved)
            ok.append(len(s2))
        if sum(1 for k in ok if k) == 1 and max(ok) == 1:
            found += 1
            print('floor1', p1, 'good walks', len(s1), 'floor2', p2, 'floor-2 ways for each floor-1 walk', ok)
            for s in s1: print('    floor-1 walk', ''.join(str(q) for q in s))
            if found >= 3: break
