"""The bust, sculpted closer and finer, set into the body: both are fields of distance (the generator's own), so they are
blended as one stone and meshed once. The bust is laid on the body by the pictures' places, then by its nearest points.
usage: python fuse.py <body name> <bust name> <crops.json> <out.ply> (names in the generator's folder)"""
import sys, os, types, json, time, copy, numpy as np, torch, trimesh
t = types.ModuleType('torch_cluster'); t.fps = None; sys.modules['torch_cluster'] = t
T = os.getcwd(); sys.path.insert(0, T + '/code'); torch.set_grad_enabled(False); torch.set_num_threads(4)
from midi.models.autoencoders.autoencoder_kl_triposg import TripoSGVAEModel
from skimage import measure; from scipy import ndimage as nd; from scipy.spatial import cKDTree
A, B, crops, OUT = sys.argv[1], sys.argv[2], json.load(open(sys.argv[3])), sys.argv[4]
vae = TripoSGVAEModel.from_pretrained(T + '/w/vae').eval(); vb = copy.deepcopy(vae).to(torch.bfloat16); C = {}
def field(nm, p, fine=False):
    if nm not in C: l = torch.load(nm + '.pt'); C[nm] = [vae.post_quant(l), None, vb.post_quant(l.to(torch.bfloat16)), None]
    c = C[nm]; r = []
    for i in range(0, len(p), 60000):
        e = vae.embedder(torch.from_numpy(np.ascontiguousarray(p[None, i:i + 60000])).float())
        if fine: s, c[1] = vae.decoder(c[0], e, c[1])
        else: s, c[3] = vb.decoder(c[2], e.to(torch.bfloat16), c[3])
        r.append(s[0, :, 0].float().numpy())
    return np.concatenate(r)
ma, mb = trimesh.load(A + '.ply', process=False), trimesh.load(B + '.ply', process=False)
ys = lambda m: (m.bounds[0], m.bounds[1])
# where each picture's figure lies in the whole painting -> a first scale and shift (x, y); z by the depth of the faces' fronts
import PIL.Image as I
def box(png, crop):
    a = np.asarray(I.open(png).convert('L')) < 250; y, x = np.where(nd.binary_opening(a, iterations=2)); k = crop[2] / a.shape[0]; return crop[0] + x.min() * k, crop[0] + (x.max() + 1) * k, crop[1] + y.min() * k, crop[1] + (y.max() + 1) * k
pa, pb = box(A.split('_')[0] + '.png', crops['body']), box(B.split('_')[0] + '.png', crops['bust']); la, ha = ys(ma); lb, hb = ys(mb)
px = lambda u: la[0] + (u - pa[0]) / (pa[1] - pa[0]) * (ha[0] - la[0]); py = lambda v: ha[1] - (v - pa[2]) / (pa[3] - pa[2]) * (ha[1] - la[1])
k = (py(pb[2]) - py(pb[3])) / (hb[1] - lb[1]); s = np.array([px((pb[0] + pb[1]) / 2) - k * (lb[0] + hb[0]) / 2, py(pb[2]) - k * hb[1], 0.0])
fa = ma.vertices[(ma.vertices[:, 1] > ha[1] - 0.35)]; fb = mb.vertices[mb.vertices[:, 1] > hb[1] - 0.35 / k]; s[2] = np.percentile(fa[:, 2], 99) - k * np.percentile(fb[:, 2], 99); print('first', round(k, 4), s.round(3))
Rm = np.eye(3); rng = np.random.default_rng(1); Q = mb.vertices[rng.choice(len(mb.vertices), 30000)]; Q = Q[Q[:, 1] > lb[1] + 0.25]; tree = cKDTree(ma.vertices)
for it in range(40):      # similarity ICP on what lies close
    W = (Q @ Rm.T) * k + s; d, i = tree.query(W); ok = d < np.percentile(d, 70); X, Y = Q[ok], ma.vertices[i[ok]]; cx, cy = X.mean(0), Y.mean(0); U, D, Vt = np.linalg.svd((Y - cy).T @ (X - cx)); S = np.diag([1, 1, np.linalg.det(U @ Vt)]); Rm = U @ S @ Vt; k = np.trace(np.diag(D) @ S) / ((X - cx) ** 2).sum(); s = cy - k * Rm @ cx
print('laid', round(k, 4), s.round(3), 'mean gap', round(float(d[ok].mean()), 4), 'turn', round(float(np.degrees(np.arccos((np.trace(Rm) - 1) / 2))), 2))
yb = lb[1] * k + s[1]; y0, y1 = yb + 0.13, yb + 0.30; print('bust from', round(yb, 3), 'blend', round(y0, 3), round(y1, 3)); BB = 1.005
def both(p, fine=False):
    w = np.clip((p[:, 1] - y0) / (y1 - y0), 0, 1); w = w * w * (3 - 2 * w); V = np.zeros(len(p), np.float32); a = w < 1; b = w > 0
    if a.any(): V[a] += (1 - w[a]) * field(A, p[a], fine)
    if b.any(): q = ((p[b] - s) @ Rm) / k; inside = (np.abs(q) < 1.0).all(1); v = np.full(len(q), OUTV, np.float32); v[inside] = field(B, q[inside].astype(np.float32), fine) * k; V[b] += w[b] * v
    return V
OUTV = float(np.sign(field(A, np.array([[0.99, 0.99, 0.99]], np.float32))[0]) * 16)
t0 = time.time(); n = 65; ax = np.linspace(-BB, BB, n, dtype=np.float32); V = both(np.stack(np.meshgrid(ax, ax, ax, indexing='ij'), -1).reshape(-1, 3)).reshape(n, n, n); d = 6; TOP = 9
while d < TOP:
    d += 1; n2 = 2 ** d + 1; V2 = nd.zoom(V, n2 / n, order=1)[:n2, :n2, :n2]; o = V2 > 0; q = 2 if d < TOP else 1; N = nd.binary_dilation(o, iterations=q) & ~nd.binary_erosion(o, iterations=q, border_value=1); ax = np.linspace(-BB, BB, n2, dtype=np.float32); V2[N] = both(ax[np.argwhere(N)], d == TOP); V, n = V2, n2; print('level', d, int(N.sum()), round(time.time() - t0), flush=True)
V = np.where(np.abs(V) < 6, nd.gaussian_filter(np.clip(V, -8, 8), 0.7), V)
v, f, _, _ = measure.marching_cubes(V, 0.0); v = v / (n - 1) * 2 * BB - BB; m = trimesh.Trimesh(v, f, process=True); m = max(m.split(only_watertight=False), key=lambda c: len(c.faces))
if m.volume < 0: m.invert()
m.export(OUT); print('fused', len(m.faces), m.is_watertight, m.bounds.round(3).tolist())
