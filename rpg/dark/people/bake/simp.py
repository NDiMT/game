# Fewer triangles by letting one corner fall into its neighbour: corners are never made or moved, so every shape (face, age, expression) stays valid on what is left.
import heapq
import numpy as np
def simplify(shapes, tri, wedge, goal, cost, keep=None):
    """shapes: [k, n, 3], tri: corners by place, wedge: the same corners by picture place; cost: n weights. -> tri, wedge of what is left"""
    P = [np.asarray(s) for s in shapes]; n = len(P[0]); S = np.stack(P); tri = tri.copy(); wedge = wedge.copy(); alive = np.ones(len(tri), bool); at = [set() for _ in range(n)]
    for i, t in enumerate(tri):
        for a in t: at[a].add(i)
    Q = np.zeros((len(P), n, 4, 4))
    for k, p in enumerate(P):
        a, b, c = p[tri[:, 0]], p[tri[:, 1]], p[tri[:, 2]]; m = np.cross(b - a, c - a); l = np.linalg.norm(m, axis=1) + 1e-12; m = m / l[:, None]; pl = np.concatenate([m, -(m * a).sum(1)[:, None]], 1); q = pl[:, :, None] * pl[:, None, :] * l[:, None, None]
        for j in range(3): np.add.at(Q[k], tri[:, j], q)
    from collections import defaultdict
    def nb(a): return {x for i in at[a] for x in tri[i]} - {a}
    # borders of the mesh and of its picture
    edge = defaultdict(list)
    for i, t in enumerate(tri):
        for j in range(3): edge[tuple(sorted((t[j], t[(j + 1) % 3])))].append((i, j))
    bord = np.zeros(n, bool); seam = np.zeros(n, bool); fixed = np.zeros(n, bool) if keep is None else keep.copy()
    for e, l in edge.items():
        if len(l) == 1: bord[list(e)] = True
        elif len(l) == 2:
            def we(i, a): return wedge[i][list(tri[i]).index(a)]
            if any(we(l[0][0], a) != we(l[1][0], a) for a in e): seam[list(e)] = True
        else: fixed[list(e)] = True
    for e, l in edge.items():
        if len(l) == 1:                                       # a wall along the border
            for k, p in enumerate(P):
                t = tri[l[0][0]]; m = np.cross(p[t[1]] - p[t[0]], p[t[2]] - p[t[0]]); d = p[e[1]] - p[e[0]]; w = np.cross(m, d); w /= np.linalg.norm(w) + 1e-12; pl = np.append(w, -w @ p[e[0]]); q = np.outer(pl, pl) * (d @ d) * 8
                Q[k, e[0]] += q; Q[k, e[1]] += q
    ver = np.zeros(n, int); heap = []
    def price(a, b):                                          # a falls into b
        h = np.append(S[:, b], np.ones((len(P), 1)), 1); d = S[:, a] - S[:, b]; e = np.einsum('ki,kij,kj->k', h, Q[:, a] + Q[:, b], h).max(); return (abs(e) + 1e-6 * (d * d).sum(1).max()) * cost[a]
    def allowed(a, b):
        if fixed[a]: return None
        s = [i for i in at[a] if b in tri[i]]
        if not s: return None
        if (bord[a] and len(s) != 1) or (not bord[a] and len(s) != 2): return None
        if seam[a] and not seam[b]: return None
        if len(nb(a) & nb(b)) > len(s): return None
        m = {}                                                 # picture place of a -> the one of b on the same side
        for i in s:
            t = list(tri[i]); wa, wb = wedge[i][t.index(a)], wedge[i][t.index(b)]
            if m.get(wa, wb) != wb: return None
            m[wa] = wb
        for i in at[a]:
            if i in s: continue
            t = list(tri[i]); j = t.index(a)
            if wedge[i][j] not in m: return None
            q = np.array([b if x == a else x for x in t]); o = S[:, t]; w = S[:, q]; m0 = np.cross(o[:, 1] - o[:, 0], o[:, 2] - o[:, 0]); m1 = np.cross(w[:, 1] - w[:, 0], w[:, 2] - w[:, 0])
            if ((m0 * m1).sum(1) < .25 * np.linalg.norm(m0, axis=1) * np.linalg.norm(m1, axis=1)).any(): return None
            l = [np.linalg.norm(w[0, x] - w[0, (x + 1) % 3]) for x in range(3)]
            if np.linalg.norm(m1[0]) < .06 * max(l) ** 2: return None
        return m
    def push(a):
        for b in nb(a): heapq.heappush(heap, (price(a, b), a, b, ver[a] + ver[b]))
    for a in range(n):
        if at[a]: push(a)
    left = len(tri)
    while left > goal and heap:
        c, a, b, vv = heapq.heappop(heap)
        if not at[a] or not at[b] or ver[a] + ver[b] != vv or b not in nb(a): continue
        m = allowed(a, b)
        if m is None: continue
        for i in list(at[a]):
            if b in tri[i]:
                alive[i] = False; left -= 1
                for x in tri[i]: at[x].discard(i)
            else:
                j = list(tri[i]).index(a); tri[i][j] = b; wedge[i][j] = m[wedge[i][j]]; at[b].add(i)
        at[a] = set(); Q[:, b] += Q[:, a]; ver[b] += 1; ver[a] += 1; near = nb(b)
        for x in near: ver[x] += 1
        for x in near | {b}: push(x)
    return tri[alive], wedge[alive]
