"""her body: the relief read from the marble painting (Z.npz: px toward the eye, her mask, the sea's level) -> a light mesh, seen from the painting's own eye so every
point lies where it is painted. python3.11 -I tools/body.py Z.npz normals.npy models/body.glb <faces>. World: x right, y up from the lowest sea, z toward the eye; 100 px = 1"""
import bpy, sys, os, numpy as np, cv2
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); from glb import write
Z = np.load(sys.argv[1]); z, m, h0, TH = Z['z'].astype(float), Z['m'], float(Z['h0']), float(Z['TH']); H, W = m.shape; K0 = 1536 / W; f = 2
c, s = np.cos(TH), np.sin(TH)
zb = np.where(m, z, 0).astype(np.float32); mf = m.astype(np.float32); z2 = cv2.resize(zb, (W // f, H // f), interpolation=cv2.INTER_AREA) / np.maximum(cv2.resize(mf, (W // f, H // f), interpolation=cv2.INTER_AREA), 1e-3); m2 = cv2.resize(mf, (W // f, H // f), interpolation=cv2.INTER_AREA) > .5
H, W = m2.shape; K = 1536 / W; n = np.load(sys.argv[2]).astype(np.float32); n = cv2.resize(n, (W, H), interpolation=cv2.INTER_AREA); n[..., 0] *= -1; n = cv2.GaussianBlur(n, (0, 0), .8); n /= np.maximum(np.linalg.norm(n, axis=-1, keepdims=True), 1e-4)
def world(x, y, q): Y = 1376 - y; return np.stack([(x - 768), Y * c + q * s - h0, q * c - Y * s], -1) * .01
i = -np.ones((H, W), np.int64); i[m2] = np.arange(m2.sum()); q = m2[:-1, :-1] & m2[1:, :-1] & m2[:-1, 1:] & m2[1:, 1:]; r, cc = np.where(q); F = np.stack([i[r, cc], i[r + 1, cc], i[r + 1, cc + 1], i[r, cc + 1]], -1)
yy, xx = np.mgrid[0:H, 0:W]; v = np.stack([(xx[m2] + .5) * K, (yy[m2] + .5) * K, z2[m2]], -1); nn = n[m2]
Q = np.zeros((H + 1, W + 1), bool); Q[1:H, 1:W] = q; e = []
for (dy, dx, p, t) in ((-1, 0, (0, 1), (0, 0)), (1, 0, (1, 0), (1, 1)), (0, -1, (0, 0), (1, 0)), (0, 1, (1, 1), (0, 1))):
    k = ~Q[r + 1 + dy, cc + 1 + dx]; e.append(np.stack([i[r[k] + p[0], cc[k] + p[1]], i[r[k] + t[0], cc[k] + t[1]]], -1))
e = np.concatenate(e); n0 = len(v); A = np.concatenate([e, e[:, ::-1]]); cnt = np.bincount(A[:, 0], minlength=n0).astype(float); kk = cnt > 0
for _ in range(16):                                  # her outline drawn in one smooth line
    for cx in (0, 1): t = np.bincount(A[:, 0], weights=v[A[:, 1], cx], minlength=n0); v[kk, cx] = .5 * v[kk, cx] + .5 * t[kk] / cnt[kk]
used = np.unique(F); mp = -np.ones(n0, np.int64); mp[used] = np.arange(len(used)); v, nn, F, e = v[used], nn[used], mp[F], mp[e]
me = bpy.data.meshes.new('b'); bpy.ops.wm.read_factory_settings(use_empty=True); me = bpy.data.meshes.new('b'); me.from_pydata(v.tolist(), [], F.tolist()); ob = bpy.data.objects.new('b', me); bpy.context.scene.collection.objects.link(ob); bpy.context.view_layer.objects.active = ob
g = ob.vertex_groups.new(name='rim'); rim = np.unique(e); g.add([int(a) for a in rim], 1.0, 'REPLACE')
d = ob.modifiers.new('d', 'DECIMATE'); d.ratio = int(sys.argv[4]) / (2 * len(F)); d.use_collapse_triangulate = True; dg = bpy.context.evaluated_depsgraph_get(); M = ob.evaluated_get(dg).to_mesh()
V = np.zeros(len(M.vertices) * 3); M.vertices.foreach_get('co', V); V = V.reshape(-1, 3); M.calc_loop_triangles(); T = np.zeros(len(M.loop_triangles) * 3, np.int32); M.loop_triangles.foreach_get('vertices', T); T = T.reshape(-1, 3)
a = np.concatenate([T[:, [0, 1]], T[:, [1, 2]], T[:, [2, 0]]]); key = a[:, 0].astype(np.int64) * len(V) + a[:, 1]; rev = a[:, 1].astype(np.int64) * len(V) + a[:, 0]; ed = a[~np.isin(key, rev)]          # the open edge: from it her sides go back
smp = lambda img, p: cv2.remap(img, (p[:, 0] / K - .5).astype(np.float32)[None], (p[:, 1] / K - .5).astype(np.float32)[None], cv2.INTER_LINEAR, borderMode=cv2.BORDER_REPLICATE)[0]
_, lab = cv2.distanceTransformWithLabels((~m2).astype(np.uint8), cv2.DIST_L2, 5, labelType=cv2.DIST_LABEL_PIXEL); lut = np.zeros((lab.max() + 1, 3), np.float32); lut[lab[m2]] = n[m2]; Nn = smp(lut[lab], V)
# from the open edge her sides turn back and in, round, so the eye may go a little about her
u = np.unique(ed); di = cv2.GaussianBlur(cv2.distanceTransform(m2.astype(np.uint8), cv2.DIST_L2, 5), (0, 0), 6); gy, gx = np.gradient(di); g2 = np.stack([gx, gy], -1); inn = smp(g2.astype(np.float32), V)[u]; inn /= np.maximum(np.linalg.norm(inn, axis=1, keepdims=True), 1e-6)
RN = 6; n0 = len(V); V2, N2, U2, sk, prev = [V], [Nn], [V[:, :2]], [], np.arange(n0)
for k in range(1, RN + 1):
    th = k / RN * np.pi / 2; mp = -np.ones(n0, np.int64); mp[u] = np.arange(len(u)) + n0 + (k - 1) * len(u); q = V[u].copy(); q[:, :2] += inn * 70 * (1 - np.cos(th)); q[:, 2] -= 170 * np.sin(th); V2.append(q); U2.append(V[u][:, :2] + inn * 95 * th / (np.pi / 2)); N2.append(np.c_[-inn[:, 0] * np.cos(th * .8), inn[:, 1] * np.cos(th * .8), np.full(len(u), .25)])
    a0, a1, b0, b1 = prev[ed[:, 0]], prev[ed[:, 1]], mp[ed[:, 0]], mp[ed[:, 1]]; sk += [np.stack([a1, a0, b0], -1), np.stack([a1, b0, b1], -1)]; prev = mp
V2, Nn, U2 = np.concatenate(V2), np.concatenate(N2), np.concatenate(U2); T = np.concatenate([T] + sk)
P = world(V2[:, 0], V2[:, 1], V2[:, 2]); tri = np.cross(P[T[:, 1]] - P[T[:, 0]], P[T[:, 2]] - P[T[:, 0]]); front = tri @ np.array([0, s, c]); print('facing the eye', (front > 0).mean())
if (front > 0).mean() < .5: T = T[:, ::-1]
N = np.stack([Nn[:, 0], Nn[:, 1] * c + Nn[:, 2] * s, Nn[:, 2] * c - Nn[:, 1] * s], -1); N /= np.maximum(np.linalg.norm(N, axis=1, keepdims=True), 1e-5)
UV = np.stack([U2[:, 0] / 1536, U2[:, 1] / 2752], -1); C = np.ones((len(P), 4)); C[len(V):, 0] = 0; print('height', P[:, 1].min().round(2), P[:, 1].max().round(2)); write(sys.argv[3], P, N, UV, UV * 0, C, T)
