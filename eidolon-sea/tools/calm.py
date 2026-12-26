# calm.py great.glb tex tex : her skirt's pictures made calm. Its pleats run straight up and down, and so must their colour: the model's own picture had dark specks along their edges,
# smears in their folds, frayed borders where two pieces of the picture meet, and a pale fleck at her hip. Each dot takes the colour of the dots over and under it on the same pleat,
# those that stand out from the rest left out. The wall with its windows, all over the belt, the hem, and what built.py makes stay as they are. python3.11 (a quarter of a minute).
import numpy as np, sys, json, struct, time; from PIL import Image; from scipy.spatial import cKDTree
t0 = time.time(); b = open(sys.argv[1], 'rb').read(); n = struct.unpack('<I', b[12:16])[0]; j = json.loads(b[20:20 + n]); B = b[28 + n:]; pr = j['meshes'][0]['primitives'][0]; at = pr['attributes']
def arr(i, t, k): a = j['accessors'][i]; v = j['bufferViews'][a['bufferView']]; return np.frombuffer(B, t, a['count'] * k, v['byteOffset']).reshape(-1, k)
P, N, U = (arr(at[k], '<f4', c).astype(float) for k, c in (('POSITION', 3), ('NORMAL', 3), ('TEXCOORD_0', 2))); C = arr(at['COLOR_0'], 'u1', 4); F = arr(pr['indices'], '<u4', 1).reshape(-1, 3).astype(int); F = F[C[F[:, 0], 3] > 127]
c = P[F].mean(1); F = F[(c[:, 1] < 1.95) & (c[:, 1] > -9.75)]; S = 2048; A = U[F] * S; pos = np.full((S, S, 3), np.nan, np.float32); nor = np.zeros((S, S, 3), np.float32)
for i in range(len(F)):
    q = A[i]; lo = np.floor(q.min(0) - 1).astype(int).clip(0, S - 1); hi = np.ceil(q.max(0) + 1).astype(int).clip(0, S - 1); gx, gy = np.meshgrid(np.arange(lo[0], hi[0] + 1), np.arange(lo[1], hi[1] + 1)); d = (q[1, 0] - q[0, 0]) * (q[2, 1] - q[0, 1]) - (q[1, 1] - q[0, 1]) * (q[2, 0] - q[0, 0])
    if abs(d) < 1e-9: continue
    ax, ay = gx + .5 - q[0, 0], gy + .5 - q[0, 1]; u = (ax * (q[2, 1] - q[0, 1]) - ay * (q[2, 0] - q[0, 0])) / d; v = ((q[1, 0] - q[0, 0]) * ay - (q[1, 1] - q[0, 1]) * ax) / d; e = -.9 / np.sqrt(abs(d) + 1e-6); k = (u >= e) & (v >= e) & (u + v <= 1 - e)
    if k.any(): u, v = u[k][:, None], v[k][:, None]; f = F[i]; pos[gy[k], gx[k]] = P[f[0]] * (1 - u - v) + P[f[1]] * u + P[f[2]] * v; nor[gy[k], gx[k]] = N[f[0]] * (1 - u - v) + N[f[1]] * u + N[f[2]] * v
on = ~np.isnan(pos[..., 0]); p = pos[on].astype(float); m = nor[on].astype(float); m /= np.linalg.norm(m, axis=1)[:, None] + 1e-9; print('dots', len(p), round(time.time() - t0), 's')
az = np.degrees(np.arctan2(p[:, 2] + .07, p[:, 0] + .86)) % 360; r = np.hypot(p[:, 0] + .86, p[:, 2] + .07)
st = np.interp(az, [17, 45, 58, 80, 120, 150, 180, 205, 231], [-3.36, -2.76, -2.33, -1.95, -1.15, -.55, .02, .52, .98]); wr = np.interp(az, [17, 45, 90, 135, 180, 231], [2.57, 2.54, 2.31, 2.10, 1.87, 1.78])      # the stair, and the wall under it; past its upper end its colour had run onto the pleats
pic = {n: np.asarray(Image.open(f'{sys.argv[2]}/{n}.webp').convert('RGB')).astype(np.float32) for n in ('stone', 'alive', 'open', 'shade')}; end = np.zeros(len(p), bool); k = np.where((az > 230.5) & (az < 246) & (p[:, 1] > .70) & (p[:, 1] < 1.30))[0]; end[k] = cKDTree(p[k][pic['alive'][on][k, 1] > 62]).query(p[k])[0] < .035
wall = (az > 15.5) & (az < 233) & ~end & (p[:, 1] < st + .22) & (r > wr - .62) | (az > 13) & (az < 236) & (p[:, 1] < st - .3); an = np.minimum(az, 360 - az)
belt = (p[:, 1] > np.interp(an, [0, 45, 62, 80, 180], [1.616, 1.616, 1.596, 1.52, 1.496]) - .05); door = (np.abs(p[:, 2] + .16) < .56) & (p[:, 0] > .3) & (p[:, 1] > -.05) & (p[:, 1] < 1.62)      # (the belt; about the balcony's door: no colour is taken from there)
hip = (p[:, 0] > -1.03) & (p[:, 0] < -.33) & (p[:, 1] > .18) & (p[:, 1] < 1.31) & (p[:, 2] > .9)      # (the small door at her right hip: no colour is taken from it)
q = ~wall & ~belt & (np.abs(m[:, 1]) < .80); print('the skirt', q.sum(), 'past the stair', end.sum())
feat = lambda i: np.c_[p[i, 0] * 1., p[i, 1] * .10, p[i, 2] * 1., m[i, 0] * .10, m[i, 2] * .10]; w_ = np.where(q)[0]; rng = np.random.default_rng(3); sub = rng.choice(w_[~(hip | door | end)[w_]], len(w_) // 7, replace=False); d, k = cKDTree(feat(sub)).query(feat(w_), k=40, workers=3); print('found', round(time.time() - t0), 's'); g = np.exp(-(d / .034) ** 2) + 1e-6
Z = np.concatenate([pic[n][on] for n in ('stone', 'alive', 'shade')], 1); col = Z[sub][k]; med = np.median(col[:, :14], 1); dev = np.abs(col - med[:, None])[..., :6].mean(2); g = (g * np.exp(-(dev / 9.) ** 2) + 1e-9); new = np.einsum('ij,ijk->ik', g, col) / g.sum(1)[:, None]
e = np.where(door[w_], np.clip((1.575 - p[w_, 1]) / .015, 0, 1), np.clip((1.52 - p[w_, 1]) / .10, 0, 1))[:, None] * np.clip((p[w_, 1] + 9.42) / .2, 0, 1)[:, None]; new = Z[w_] * (1 - e) + new * e; print('changed', np.abs(new - Z[w_]).mean(0).round(1)); Z[w_] = new
from scipy.ndimage import distance_transform_edt as edt
full = np.zeros((S, S), bool); full[on] = q; near = edt(~full, return_indices=True); ix = near[1]; rim = (near[0] > 0) & (near[0] < 5) & ~on      # the empty rim about each piece takes its colour with it
for n, a in (('stone', 0), ('alive', 3), ('open', 3), ('shade', 6)):
    I = pic[n].copy(); T = I[on]; T[q] = Z[q, a:a + 3]; I[on] = T; I[rim] = I[ix[0][rim], ix[1][rim]]; im = Image.fromarray((I + .5).clip(0, 255).astype(np.uint8)); im.save(f'{sys.argv[3]}/{n}.webp', quality=93, method=4)
print(round(time.time() - t0), 's')
