"""From which side was the picture painted, on the sculpted body? Turns the body, and keeps the turn at which the light and dark
of the marble picture are best told by the body's own normals (and its outline fits). usage: turn.py body.ply marble.png out.json"""
import sys, json, numpy as np, trimesh
from PIL import Image
from scipy import ndimage as nd
m = trimesh.load(sys.argv[1], process=False); m = trimesh.Trimesh(m.vertices, m.faces, process=False); R = m.ray; V = np.asarray(m.vertices)[::7]
x = np.asarray(Image.open(sys.argv[2]).convert('RGB').resize((1024, 1024))).astype(np.float32); g = x[..., 1] - np.maximum(x[..., 0], x[..., 2]); a = g < 45; lab, n = nd.label(a); a = lab == 1 + int(np.argmax(nd.sum(a, lab, range(1, n + 1)))); L = nd.gaussian_filter(x[..., 0], 2)
ys, xs = np.where(a); X0, X1, Y0, Y1 = xs.min(), xs.max() + 1, ys.min(), ys.max() + 1
def rot(yaw, pitch): cy, sy, cp, sp = np.cos(yaw), np.sin(yaw), np.cos(pitch), np.sin(pitch); return np.array([[cy, 0, -sy], [sy * sp * -1 * -1, cp, cy * sp * 1.0], [sy * cp, -sp, cy * cp]])   # rows: right, up, toward the eye
def score(yaw, pitch, N=110, box=None):
    M = np.array([[np.cos(yaw), 0, -np.sin(yaw)], [0, 1, 0], [np.sin(yaw), 0, np.cos(yaw)]]); f = M[2] * np.cos(pitch) + np.array([0, np.sin(pitch), 0]); r = M[0]; u = np.cross(f, r); P = np.c_[V @ r, V @ u]; lo, hi = P.min(0), P.max(0)
    gx, gy = np.meshgrid((np.arange(N) + .5) / N, (np.arange(N) + .5) / N); o = (lo[0] + gx * (hi[0] - lo[0]))[..., None] * r + (hi[1] - gy * (hi[1] - lo[1]))[..., None] * u + f * 2.5; o = o.reshape(-1, 3)
    p, i, t = R.intersects_location(o, np.tile(-f, (len(o), 1)), multiple_hits=False); hit = np.zeros(len(o), bool); hit[i] = True; nn = np.zeros((len(o), 3)); nn[i] = m.face_normals[t] @ np.stack([r, u, f], 1)
    px = (X0 + gx * (X1 - X0)).astype(int).clip(0, 1023).ravel(); py = (Y0 + gy * (Y1 - Y0)).astype(int).clip(0, 1023).ravel(); am = a[py, px]; lum = L[py, px]; both = hit & am; iou = both.sum() / (hit | am).sum()
    ns = np.stack([nd.gaussian_filter(nn[:, k].reshape(N, N), .8).ravel() for k in range(3)], 1); best = []
    for top in (0.0, 1.0):                                    # (the whole, and the head and breast alone)
        w = both & (gy.ravel() < (1.0 if top == 0 else 0.42)); A = np.c_[np.ones(w.sum()), ns[w], ns[w] ** 2, ns[w][:, 0] * ns[w][:, 1], ns[w][:, 0] * ns[w][:, 2], ns[w][:, 1] * ns[w][:, 2]]; c, *_ = np.linalg.lstsq(A, lum[w], rcond=None); best.append(1 - ((lum[w] - A @ c) ** 2).sum() / ((lum[w] - lum[w].mean()) ** 2).sum())
    return iou, best[0], best[1], dict(r=r.tolist(), u=u.tolist(), f=f.tolist(), lo=lo.tolist(), hi=hi.tolist())
B = None
for deg in range(-40, 41, 8):
    for pd in (0, 8): s = score(np.radians(deg), np.radians(pd)); t = s[0] + s[1] + s[2]; print(deg, pd, *[round(v, 3) for v in s[:3]]); B = max(B or (0,), (t, deg, pd), key=lambda q: q[0])
_, d0, p0 = B
for deg in range(d0 - 6, d0 + 7, 3):
    for pd in range(p0 - 4, p0 + 5, 4): s = score(np.radians(deg), np.radians(pd), 150); t = s[0] + s[1] + s[2]; B = max(B, (t, deg, pd), key=lambda q: q[0])
_, d, p = B; s = score(np.radians(d), np.radians(p), 150); print('turn', d, 'pitch', p, *[round(v, 3) for v in s[:3]]); json.dump(dict(s[3], turn=d, pitch=p, x0=X0 / 1024, x1=X1 / 1024, y0=Y0 / 1024, y1=Y1 / 1024), open(sys.argv[3], 'w'))
