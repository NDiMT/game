# shoulder.py : where her arms join her. form() is her robe as one even surface, as far as an arm may move over it: as it is seen from its middle, the flat place where the model's own right arm was cut
# away (tools/cut.py) filled round as her left side is, and led on under the veil. built.py brings her own points out to it (fill), arms.py lays the soft hollow between sleeve and robe on it.
import numpy as np, os
from scipy import ndimage as nd
from scipy.spatial import cKDTree
C0 = np.array([-.85, 3.2, -.14]); STEP = 2.; LO, HI = -46., 82.; ARM = (90., 38., 24.)      # the middle it is seen from; the place on her right side: round, up, how wide (degrees)
def red(U, F, tex):                                                              # which of her faces are robe, not veil nor skin: by the reds of the picture she has under the sea
    q = (U[F].mean(1) * 2048).astype(int).clip(0, 2047); c = tex[q[:, 1], q[:, 0]]; return c[:, 1] < .42 * c[:, 0]
class Form:
    def __init__(s, P, F, robe):
        from embreex import rtcore_scene as rs; from embreex.mesh_construction import TriangleMesh; from scipy.sparse import coo_matrix, diags; from scipy.sparse.linalg import spsolve
        z, e = np.radians(np.arange(0, 360, STEP)), np.radians(np.arange(LO, HI, STEP)); E, Z = np.meshgrid(e, z, indexing='ij'); d = np.stack([np.cos(E) * np.cos(Z), np.sin(E), np.cos(E) * np.sin(Z)], -1); q = d.reshape(-1, 3).astype(np.float32); R = []
        for w in (robe, np.ones(len(F), bool)): sc = rs.EmbreeScene(); TriangleMesh(sc, P[F[w]].astype(np.float32)); R.append(6 - sc.run((C0 + 6 * q).astype(np.float32), -q, output=1)['tfar'].reshape(E.shape))
        r, ra = R; arm = np.hypot((Z - np.radians(ARM[0])) * np.cos(E), E - np.radians(ARM[1])) < np.radians(ARM[2]); bad = (r < .8) | (r > 2.75) | arm; n = r.shape[1]; bad = nd.binary_dilation(np.concatenate([bad] * 3, 1), iterations=1)[:, n:2 * n]; bad[:1] = False; r[:1] = np.where(r[:1] > .8, r[:1], 1.6)
        i = np.arange(r.size).reshape(r.shape); a, b = (np.concatenate([q_.ravel() for q_ in x]) for x in ((i[1:], i[:-1], i, i), (i[:-1], i[1:], np.roll(i, 1, 1), np.roll(i, -1, 1)))); L = coo_matrix((np.ones(len(a)), (a, b)), (r.size,) * 2).tocsr(); L = diags(np.asarray(L.sum(1)).ravel()) - L; K = (L @ L + 1e-3 * L).tocsr()
        u, k = np.where(bad.ravel())[0], np.where(~bad.ravel())[0]; x = r.ravel().copy(); x[u] = spsolve(K[u][:, u], -K[u][:, k] @ x[k]); r = np.clip(x.reshape(r.shape), .8, 3); r = .5 * r + .125 * (np.roll(r, 1, 1) + np.roll(r, -1, 1)) + .25 * nd.uniform_filter1d(r, 3, axis=0, mode='nearest')
        V = C0 + d * r[..., None]; N = np.cross(np.gradient(V, axis=0), np.roll(V, -1, 1) - np.roll(V, 1, 1)); N /= np.linalg.norm(N, axis=2)[..., None]; N *= np.sign((N * d).sum()); s.r, s.n, s.ra = r, N, ra
        g = nd.gaussian_filter((((ra - r) > .05) & (E > np.radians(-10)) & ~arm).astype(float), 1.); m = V[..., 1] > 1.2; s.V, s.N, s.G = V[m], N[m], g[m]; s.t = cKDTree(s.V)      # G: how much of it is veil
    def at(s, p):                                                                # how far out it lies the way a point is seen, and how it faces there
        d = p - C0; l = np.linalg.norm(d, axis=1); e = (np.degrees(np.arcsin(d[:, 1] / l)) - LO) / STEP; z = np.degrees(np.arctan2(d[:, 2], d[:, 0])) % 360 / STEP; m = s.r.shape[1]; w = lambda q: nd.map_coordinates(np.concatenate([q, q[:, :2]], 1), [e, z % m], order=1, mode='nearest')
        n = np.stack([w(s.n[..., k]) for k in range(3)], 1); return w(s.r), n / np.linalg.norm(n, axis=1)[:, None], l, w(s.ra)
    def fill(s, P, N):                                                           # her own points where the arm was cut away, out to it; nothing goes in
        d = P - C0; e = np.arcsin((d[:, 1] / np.linalg.norm(d, axis=1)).clip(-1, 1)); z = np.arctan2(d[:, 2], d[:, 0]); k = np.where((np.hypot((z - np.radians(ARM[0])) * np.cos(e), e - np.radians(ARM[1])) < np.radians(ARM[2] + 3)) & (np.linalg.norm(d, axis=1) < 2.4))[0]
        r, n, l, _ = s.at(P[k]); g = np.clip(r - l, 0, 1); P, N = P.copy(), N.copy(); P[k] += d[k] / l[:, None] * g[:, None]; w = np.clip(g / .04, 0, 1)[:, None]; n = N[k] * (1 - w) + n * w; N[k] = n / np.linalg.norm(n, axis=1)[:, None]; return P, N, g
class Edge:                                                                      # the line between her veil and her robe, evened: by the gold and the red of the picture she has under the sea
    LINE = .045
    def __init__(s, P, U, F, pic):
        rng = np.random.default_rng(1); w = np.linalg.norm(np.cross(P[F[:, 1]] - P[F[:, 0]], P[F[:, 2]] - P[F[:, 0]]), axis=1); m = int(w.sum() / 2 / 7e-5); i = rng.choice(len(F), m, p=w / w.sum()); u, v = rng.random((2, m)); k = u + v > 1; u[k], v[k] = 1 - u[k], 1 - v[k]; u, v = u[:, None], v[:, None]      # places spread evenly over her, whatever the picture's scale there
        s.Q = P[F[i, 0]] * (1 - u - v) + P[F[i, 1]] * u + P[F[i, 2]] * v; t = ((U[F[i, 0]] * (1 - u - v) + U[F[i, 1]] * u + U[F[i, 2]] * v) * 2048).astype(int).clip(0, 2047); s.Z = np.concatenate([pic[n][t[:, 1], t[:, 0]] for n in pic], 1); r, g, b = pic['alive'][t[:, 1], t[:, 0]].T
        s.gold = (g > .42 * r) & (b < .32 * r); s.robe = (g <= .42 * r) & (r > 80); I = s.gold | s.robe; s.T, s.g = cKDTree(s.Q[I]), s.gold[I]
    def out(s, p):                                                               # nought at her neck and within the veil beside her face: there all stays as it was made
        z = lambda a, b, x: (lambda t: t * t * (3 - 2 * t))(np.clip((x - a) / (b - a), 0, 1)); return 1 - z(-1.05, -.9, p[:, 0]) * z(.93, .80, np.abs(p[:, 2] + .14)) * z(4.7, 4.85, p[:, 1])
    def side(s, p):                                                              # how far a place lies from it, veil over nought (as a straight edge seen through a soft round window would have it)
        from scipy.special import ndtri
        d, k = s.T.query(p, k=420, distance_upper_bound=3 * s.LINE, workers=3); ok = k < len(s.g); k[~ok] = 0; w = np.exp(-d ** 2 / (2 * s.LINE ** 2)) * ok; t = w.sum(1); return np.where(t > 5, s.LINE * ndtri(((w * s.g[k]).sum(1) / np.maximum(t, 1e-9)).clip(1e-4, 1 - 1e-4)), 9.)
    def even(s, P, N, form):                                                     # how her points face, evened along the line, never across it; and on her shoulders the strip of robe left between veil and arm is lit as the round of the shoulder is
        k = np.where((P[:, 1] > 2.4) & (P[:, 1] < 6.2))[0]; d = s.side(P[k]); k, d = k[np.abs(d) < .3], d[np.abs(d) < .3]; q, n = P[k], N[k]; D, i = cKDTree(q).query(q, k=64); w = np.exp(-(D / .15) ** 2 - ((d[i] - d[:, None]) / .035) ** 2) * (np.einsum('ijk,ik->ij', n[i], n) > .3); m = np.einsum('ij,ijk->ik', w, n[i]); m /= np.linalg.norm(m, axis=1)[:, None]
        o = s.out(q)[:, None]; f = np.clip((.16 - np.abs(d)) / .08, 0, 1)[:, None] * o; m = n * (1 - f) + m * f; m /= np.linalg.norm(m, axis=1)[:, None]; z = lambda a, b, x: (lambda t: t * t * (3 - 2 * t))(np.clip((x - a) / (b - a), 0, 1))
        h = form.at(q)[1]; g = (z(.36, .20, -d) * z(-.02, .02, -d) * z(3.7, 4.3, q[:, 1]) * z(-.55, -.85, q[:, 0]) * .85)[:, None] * o; m = m * (1 - g) + h * g; N = N.copy(); N[k] = m / np.linalg.norm(m, axis=1)[:, None]; return N, int((f > 0).sum())
