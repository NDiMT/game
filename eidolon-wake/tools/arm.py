"""her arm for the game: python3.11 -I tools/arm.py arm1.npz models/  -> arm_l.glb, arm_r.glb, arm.json. The hand a little larger, as painted; the shade of its folds in the points."""
import bpy, sys, os, json, numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); from glb import write
from mathutils import Vector; from mathutils.bvhtree import BVHTree
HAND = 1.16; d = np.load(sys.argv[1]); v, f, w, h, t, par = (d[k].copy() for k in ('v', 'f', 'w', 'head', 'tail', 'par')); names = [x[:-2] for x in d['names']]
to = lambda a: np.stack([a[..., 0], a[..., 2], -a[..., 1]], -1)            # x her left, y up, z toward the eye
v, h, t = to(v), to(h), to(t); hw = w[:, 4:].sum(1); W0 = h[4].copy(); v = W0 + (v - W0) * (1 + (HAND - 1) * hw[:, None])
for a in (h, t): a[4:] = W0 + (a[4:] - W0) * HAND
nz = lambda a: a / np.maximum(np.linalg.norm(a, axis=-1, keepdims=True), 1e-9)
def normals(P): T = P[f]; n = np.cross(T[:, 2] - T[:, 0], T[:, 3] - T[:, 1]); o = np.zeros_like(P); [np.add.at(o, f[:, i], n) for i in range(4)]; return nz(o)
def rot(ax, a): ax = nz(ax); K = np.array([[0, -ax[2], ax[1]], [ax[2], 0, -ax[0]], [-ax[1], ax[0], 0]]); return np.eye(3) + np.sin(a) * K + (1 - np.cos(a)) * K @ K
i = names.index; f0 = nz(h[i('finger3-1')] - W0); p0 = nz(np.cross(f0, h[i('finger2-1')] - h[i('finger5-1')])); c = nz(np.cross(f0, p0))
def posed(cu):                                                             # the fingers a little bent, for the shade between them
    R, Hh = {}, {}
    for j, n in enumerate(names): pa = par[j]; R[j] = np.eye(3) if pa < 0 else R[pa] @ (rot(c, cu) if n[:6] == 'finger' and n[6] != '1' else np.eye(3)); Hh[j] = h[j] if pa < 0 else R[pa] @ (h[j] - h[pa]) + Hh[pa]
    o = np.zeros_like(v)
    for j in range(len(names)): k = w[:, j]; q = k > 0; o[q] += k[q, None] * ((v[q] - h[j]) @ R[j].T + Hh[j])
    return o
P = posed(.16); N = normals(P); bvh = BVHTree.FromPolygons(P.tolist(), f.tolist()); rng = np.random.default_rng(3); D = nz(rng.normal(size=(56, 3))); ao = np.zeros(len(P)); s = np.linalg.norm(h[2] - h[0])
for k in range(len(P)):
    n = Vector(N[k]); q = Vector(P[k]) + n * .008 * s; hit = tot = 0.
    for a in D:
        r = Vector(a); z = r.dot(n)
        if z < 0: r = -r; z = -z
        x = bvh.ray_cast(q, r, .32 * s); tot += z; hit += z * (1 - x[3] / (.32 * s)) if x[0] else 0
    ao[k] = 1 - hit / tot
sg = nz(h[2] - h[0]); L1 = np.linalg.norm(h[2] - h[0]); L2 = np.linalg.norm(h[4] - h[2]); fo = nz(h[4] - h[2]); al = w[:, :2].sum(1) * np.clip((v - h[0]) @ sg / L1, 0, 1) + w[:, 2:4].sum(1) * (1 + np.clip((v - h[2]) @ fo / L2, 0, 1)) + hw * 2.2
palm = np.clip((normals(v) @ p0) * 1.3, 0, 1) * np.clip(hw, 0, 1); N0 = normals(v); T = np.concatenate([f[:, [0, 1, 2]], f[:, [0, 2, 3]]])
J = np.argsort(-w, 1)[:, :4]; Wt = np.take_along_axis(w, J, 1); Wt /= Wt.sum(1, keepdims=True); C = np.stack([ao, palm, np.clip(al / 2.2, 0, 1), np.ones(len(v))], -1)
if np.einsum('ij,ij->i', np.cross(v[T[:, 1]] - v[T[:, 0]], v[T[:, 2]] - v[T[:, 0]]), N0[T[:, 0]]).mean() < 0: T = T[:, ::-1]
for side, sx in (('l', 1), ('r', -1)):
    M = np.array([sx, 1, 1]); write(sys.argv[2] + f'arm_{side}.glb', v * M, N0 * M, np.stack([v[:, 0], v[:, 1]], -1), np.stack([v[:, 2], al], -1), C, T if sx > 0 else T[:, ::-1], bones=[(names[j], h[j] * M) for j in range(len(names))], J=J, W=Wt, name='arm_' + side)
json.dump(dict(names=names, par=par.tolist(), head=np.round(h, 5).tolist(), tail=np.round(t, 5).tolist()), open(sys.argv[2] + 'arm.json', 'w')); print('shade', ao.min().round(2), ao.mean().round(2), 'L', L1, L2, 'palm', p0)
