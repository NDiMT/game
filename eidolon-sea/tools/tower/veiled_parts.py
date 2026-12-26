"""veiled_parts.py : which of the veiled woman's faces are veil (0), robe (1), skin (2): L in tools/tower/veiled.npz.   python3 tools/tower/veiled_parts.py   (after veiled.py, or to change it)
A few faces of each are named by where they lie; from them each part grows over the figure, a hollow between two faces being a long way, so that it stops at the edge of the cloth."""
import numpy as np, heapq, os
f = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'veiled.npz'); q = dict(np.load(f)); P, N, F = q['P'].astype(float), q['N'].astype(float), q['F']
c = P[F].mean(1); n = np.cross(P[F[:, 1]] - P[F[:, 0]], P[F[:, 2]] - P[F[:, 0]]); n /= np.linalg.norm(n, axis=1, keepdims=True) + 1e-12; n *= np.sign((n * N[F].sum(1)).sum(1).mean()); x, y, z = c.T; m = np.abs(x); E = {}; near = [[] for _ in F]
for i, t in enumerate(F):
    for a, b in ((0, 1), (1, 2), (2, 0)): E.setdefault(tuple(sorted((t[a], t[b]))), []).append(i)
for v in E.values():
    for i in v:
        for j in v:
            if i != j: d = c[j] - c[i]; l = np.linalg.norm(d); k = (n[j] - n[i]) @ d / (l + 1e-9); near[i].append((j, l * (1 + (k if k > 0 else -14 * k))))
S = np.full(len(F), -1); front = n[:, 2]
for part, w in ((0, front < -.35), (0, y > .955), (0, (y < .62) & (m > .084)), (0, (y >= .62) & (y < .80) & ((x < -.076) | (x > .074))), (0, (y > .80) & (y < .88) & (m > .05)),
                (1, (m < .045) & (y > .66) & (y < .79) & (front > .2)), (1, (m < .065) & (y > .555) & (y < .62) & (z > 0) & (front > 0)), (1, (m < .070) & (y < .43) & (z > .02) & (front > 0)), (1, (m > .055) & (m < .076) & (y > .42) & (y < .50) & (z > .02) & (z < .15) & (front > .3)),
                (2, (m < .035) & (y > .835) & (y < .93) & (z > .02) & (front > -.3)), (2, (m < .05) & (y > .44) & (y < .535) & (z > .15))): S[w] = part
D = np.full(len(F), 1e9); L = S.copy(); h = [(0., i, S[i]) for i in np.nonzero(S >= 0)[0]]; heapq.heapify(h)
while h:
    d, i, p = heapq.heappop(h)
    if d < D[i]: D[i] = d; L[i] = p; [heapq.heappush(h, (d + w, j, p)) for j, w in near[i] if d + w < D[j] and S[j] < 0]
np.savez_compressed(f, **{**q, 'L': L.astype('i1')}); print('veil, robe, skin:', np.bincount(L))
