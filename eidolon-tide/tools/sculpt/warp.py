"""Small shifts that bring the picture onto the sculpted forms: the body is drawn from the picture's side in the picture's own
light (from its normals), and the picture is laid on that drawing by optical flow, softly. usage: warp.py body.ply marble.png turn.json out.npy [sheet.jpg living.png]"""
import sys, json, numpy as np, trimesh, cv2
from PIL import Image
from scipy import ndimage as nd
m = trimesh.load(sys.argv[1], process=False); R = m.ray; t = json.load(open(sys.argv[3])); r, u, f = (np.array(t[k]) for k in 'ruf'); N = 640
x = np.asarray(Image.open(sys.argv[2]).convert('RGB').resize((N, N), Image.LANCZOS)).astype(np.float32); g = x[..., 1] - np.maximum(x[..., 0], x[..., 2]); a = g < 45; L = x[..., 0].copy()
U, V = np.meshgrid((np.arange(N) + .5) / N, (np.arange(N) + .5) / N); q0 = t['lo'][0] + (U - t['x0']) / (t['x1'] - t['x0']) * (t['hi'][0] - t['lo'][0]); q1 = t['hi'][1] - (V - t['y0']) / (t['y1'] - t['y0']) * (t['hi'][1] - t['lo'][1])
o = (q0[..., None] * r + q1[..., None] * u + f * 2.5).reshape(-1, 3); p, i, tr = R.intersects_location(o, np.tile(-f, (len(o), 1)), multiple_hits=False); hit = np.zeros(N * N, bool); hit[i] = True
fn = m.face_normals; nn = np.zeros((N * N, 3)); nn[i] = fn[tr] @ np.stack([r, u, f], 1); nn = np.stack([nd.gaussian_filter(nn[:, k].reshape(N, N), 1.2) for k in range(3)], -1); hit = hit.reshape(N, N)
def basis(n): X, Y, Z = n[..., 0], n[..., 1], n[..., 2]; return np.stack([np.ones_like(X), X, Y, Z, X * X, Y * Y, X * Y, X * Z, Y * Z], -1)
flow = np.zeros((N, N, 2), np.float32); Bs = basis(nn); yy, xx = np.mgrid[0:N, 0:N].astype(np.float32); both = hit & a
for it in range(3):
    Lw = cv2.remap(nd.gaussian_filter(L, 1.0), xx + flow[..., 0], yy + flow[..., 1], cv2.INTER_LINEAR); c, *_ = np.linalg.lstsq(Bs[both], Lw[both], rcond=None); D = Bs @ c; D[~hit] = 90; P = nd.gaussian_filter(L, 1.0); P[~a] = 90
    n8 = lambda I: np.clip((I - I[both].mean()) / (I[both].std() + 1e-6) * 45 + 128, 0, 255).astype(np.uint8)
    ds = cv2.DISOpticalFlow_create(cv2.DISOPTICAL_FLOW_PRESET_MEDIUM); ds.setVariationalRefinementAlpha(60.0); fl = ds.calc(n8(D), n8(P), flow.copy()); w = nd.gaussian_filter(both.astype(np.float32), 9) + 1e-3
    flow = np.stack([nd.gaussian_filter(np.clip(fl[..., k], -28, 28) * both, 9) / w for k in range(2)], -1).astype(np.float32); print('pass', it, 'mean shift px', np.abs(flow[both]).mean().round(2), 'max', np.abs(flow[both]).max().round(1), 'corr', np.corrcoef(D[both], cv2.remap(P.astype(np.float32), xx + flow[..., 0], yy + flow[..., 1], cv2.INTER_LINEAR)[both])[0, 1].round(3))
np.save(sys.argv[4], flow / N)
if len(sys.argv) > 5:
    al = np.asarray(Image.open(sys.argv[6]).convert('RGB').resize((N, N))); sh = (n8(D)[..., None] / 150.0); w0 = np.where(hit[..., None], al * sh, 60); w1 = np.where(hit[..., None], cv2.remap(al, xx + flow[..., 0], yy + flow[..., 1], cv2.INTER_LINEAR) * sh, 60)
    Image.fromarray(np.hstack([np.repeat(n8(P)[..., None], 3, 2), np.repeat(n8(D)[..., None], 3, 2), w0.clip(0, 255).astype(np.uint8), w1.clip(0, 255).astype(np.uint8)])).crop((0, 0, 4 * N, N)).save(sys.argv[5], quality=88)
