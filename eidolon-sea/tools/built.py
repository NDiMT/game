# built.py great.glb great.glb : what is built on her, whole from every side: the balcony, its door, the small door at her right hip and the stair, each in the place, the size and the count of the model's own. The
# balcony's side toward her left hand was torn open and patched when it was set higher (tools/thin.py), the stair's edge was a row of splinters, and the picture was too small to hold
# their edges. Their colours lie on their points, not in the pictures (great.gdshader: COLOR_0 alpha 0, its rgb over the sea; UV and UV2.y under it). Toward her left hand the rail is
# open: there Ione steps out onto the palm. It may be run again on its own work. python3.11, for embreex.
import numpy as np, sys, os, json, struct; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); import glb
from scipy.sparse import coo_matrix; from scipy.sparse.csgraph import connected_components; from PIL import Image
OPEN = (1.02, 1.505)                                                             # the way out toward her left hand, along x
XF, ZR, ZL, XB = 1.567, .415, -.645, .55; FL = .272                              # the rail's middle: in front, on her right, on her left; where it goes into the skirt; the floor
H = os.path.dirname(os.path.abspath(__file__)); b = open(sys.argv[1], 'rb').read(); n = struct.unpack('<I', b[12:16])[0]; j = json.loads(b[20:20 + n]); B = b[28 + n:]; pr = j['meshes'][0]['primitives'][0]; at = pr['attributes']
def arr(i, t, k): a = j['accessors'][i]; v = j['bufferViews'][a['bufferView']]; return np.frombuffer(B, t, a['count'] * k, v['byteOffset']).reshape(-1, k)
P, N, U, U2 = (arr(at[k], '<f4', c).astype(float) for k, c in (('POSITION', 3), ('NORMAL', 3), ('TEXCOORD_0', 2), ('TEXCOORD_1', 2))); C = arr(at['COLOR_0'], 'u1', 4) / 255.; F = arr(pr['indices'], '<u4', 1).reshape(-1, 3).astype(int)
F = F[C[F[:, 0], 3] > .5]; u, g = np.unique(np.round(P, 4), axis=0, return_inverse=True); g = g.ravel()[F]; e = np.r_[g[:, [0, 1]], g[:, [1, 2]]]; l = connected_components(coo_matrix((np.ones(len(e)), (e[:, 0], e[:, 1])), (len(u),) * 2), False)[1][g[:, 0]]
gone = np.zeros(len(F), bool)
for c in np.unique(l): q = P[F[l == c]].reshape(-1, 3); a, z = q.min(0), q.max(0); gone |= (l == c) & (a[0] > .25) & (a[1] > .05) & (z[1] < 1.65) & (np.abs(q[:, 2] + .14).max() < .7)
back = np.zeros((0, 3), int)
for c in np.unique(l):                                                           # the patch where the balcony first stood leaves pinholes along its edge: the same again a little larger behind it
    q = P[F[l == c]].reshape(-1, 3); a, z = q.min(0), q.max(0)
    if a[0] > .7 and a[1] > -2.3 and z[1] < -.4: gone |= (l == c) & (a[1] < -1.905); back = F[l == c] if a[1] > -1.905 else back
print('the model\'s own', gone.sum(), 'faces'); F = F[~gone]; bu, bk = np.unique(back, return_inverse=True); bc = P[bu].mean(0) if len(bu) else 0; bp = bc + (P[bu] - bc) * [1, 1.06, 1.07] - [.022, 0, 0]
F = np.r_[F, bk.reshape(-1, 3) + len(P)]; P, N, U, U2, C = np.r_[P, bp], np.r_[N, N[bu]], np.r_[U, U[bu]], np.r_[U2, U2[bu]], np.r_[C, C[bu]]; u, k = np.unique(F, return_inverse=True); P, N, U, U2, C, F = P[u], N[u], U[u], U2[u], C[u], k.reshape(-1, 3)
# --- made: (place, look, kind) of points, faces; kind 0 stone, 1 the dark of the door, 2 the door's frame
V_, X_, K_, T_, A_, B_ = [], [], [], [], [], []; nv = 0
def put(p, x, t, k=0, over=None, under=None):
    global nv
    p, x, t = np.asarray(p, float), np.asarray(x, float), np.asarray(t, int); f = np.cross(p[t[:, 1]] - p[t[:, 0]], p[t[:, 2]] - p[t[:, 0]]); a = np.linalg.norm(f, axis=1); t, f = t[a > 1e-9], f[a > 1e-9]; s = (f * x[t].sum(1)).sum(1) < 0; t = np.where(s[:, None], t[:, ::-1], t)
    A_.append(np.zeros((len(p), 3)) if over is None else np.asarray(over, float).reshape(-1, 3)); B_.append(np.zeros((len(p), 3)) if under is None else np.asarray(under, float).reshape(-1, 3)); V_.append(p); X_.append(x / np.linalg.norm(x, axis=1)[:, None]); K_.append(np.full(len(p), k)); T_.append(t + nv); nv += len(p)
def grid(G, X, k=0, *C_): n, m = G.shape[:2]; i = np.arange(n * m).reshape(n, m); a, b_, c, d = i[:-1, :-1].ravel(), i[1:, :-1].ravel(), i[:-1, 1:].ravel(), i[1:, 1:].ravel(); put(G.reshape(-1, 3), X.reshape(-1, 3), np.r_[np.c_[a, b_, c], np.c_[c, b_, d]], k, *C_)
def cut(a, b_, s): m = max(1, int(np.ceil(abs(b_ - a) / s))); return np.linspace(a, b_, m + 1)
def box(w, h, r, y):                                                             # a section, across and up, its edges eased by r: pieces of (across, height, look)
    a, t = w / 2, np.radians([0, 22.5, 45, 67.5, 90]); A = []
    for sx, sy, o in ((1, 1, 0), (-1, 1, 1), (-1, -1, 0), (1, -1, 1)):
        q = np.c_[np.cos(t), np.sin(t)][::-1 if o else 1]; A.append(np.c_[sx * (a - r + r * q[:, 0]), y + h / 2 + sy * (h / 2 - r + r * q[:, 1]), sx * q[:, 0], sy * q[:, 1]])
    return np.concatenate(A + [A[0][:1]])
def beam(way, sec, caps=(False, False)):                                         # a section led along a way on the ground, mitred at its corners
    w = np.array(way, float); d = np.diff(w, axis=0); d /= np.linalg.norm(d, axis=1)[:, None]; o = np.c_[d[:, 1], -d[:, 0]]; m = []
    for i in range(len(w)): a = o[max(i - 1, 0)]; c = o[min(i, len(o) - 1)]; m.append((a + c) / (1 + a @ c))
    for i in range(len(d)):
        s = cut(0, np.linalg.norm(w[i + 1] - w[i]), .07) / np.linalg.norm(w[i + 1] - w[i]); c = w[i] + (w[i + 1] - w[i]) * s[:, None]; e_ = m[i] * (1 - s)[:, None] + m[i + 1] * s[:, None]
        G = np.stack([np.c_[c[:, 0] + e_[:, 0] * q[0], np.full(len(s), q[1]), c[:, 1] + e_[:, 1] * q[0]] for q in sec], 1); X = np.stack([np.tile([o[i][0] * q[2], q[3], o[i][1] * q[2]], (len(s), 1)) for q in sec], 1); grid(G, X)
    for i, k in ((0, 0), (-1, 1)):
        if caps[k]:
            x = np.array([d[i][0], 0, d[i][1]]) * (1 if k else -1); r = .018; c = np.array([w[i][0], sec[:, 1].mean(), w[i][1]]); R = np.array([[w[i][0] + m[i][0] * q[0], q[1], w[i][1] + m[i][1] * q[0]] for q in sec]); L = [R, R + x * r * .7 + (c - R) * .03, R + x * r + (c - R) * .12, np.repeat(c[None] + x * r, len(R), 0)]; O = np.array([[o[i][0] * q[2], q[3], o[i][1] * q[2]] for q in sec])
            grid(np.stack(L), np.stack([O, O * .7 + x * .7, x + O * .05, np.tile(x, (len(R), 1))]))
def bar(x, z, r, y0, y1, n=12):
    t = np.linspace(0, 2 * np.pi, n + 1); y = cut(y0, y1, .06); s = (y - y0) / (y1 - y0); w = r * (1 + .10 * np.sin(np.pi * s) + .16 * np.exp(-s / .06) + .16 * np.exp(-(1 - s) / .06)); O = np.c_[np.cos(t), 0 * t, np.sin(t)]
    grid(np.stack([np.array([x, yy, z]) + O * [w_, 0, w_] for yy, w_ in zip(y, w)]), np.tile(O, (len(y), 1, 1)))
# the slab: its floor in squares, its edge eased, its under side
x0, x1, z0, z1, r = XB, 1.648, -.735, .487, .055; t = np.radians(np.linspace(0, 90, 7)); zs, xs = cut(z1, z0, .08), cut(x0, x1 - r, .08); O = np.r_[np.c_[xs, np.full(len(xs), z1)][:-1], np.c_[x1 - r + r * np.sin(t), z1 - r + r * np.cos(t)], np.c_[np.full(len(zs) - 4, x1), zs[2:-2]], np.c_[x1 - r + r * np.cos(t), z0 + r - r * np.sin(t)], np.c_[xs[::-1], np.full(len(xs), z0)][1:]]
D = np.gradient(O, axis=0); D = np.c_[-D[:, 1], D[:, 0]]; D /= np.linalg.norm(D, axis=1)[:, None]; S = [(0, FL, 1.), (.0, FL, 1.)]; e_ = .022; ed = [(e_ - e_ * np.sin(a), FL - e_ + e_ * np.cos(a), a) for a in np.radians([0, 30, 60, 90])] + [(0, y, np.pi / 2) for y in (.21, .17)] + [(e_ * 1.4 - e_ * 1.4 * np.sin(a), .085 + e_ * 1.4 + e_ * 1.4 * np.cos(a), a) for a in np.radians([90, 120, 150, 180])]
grid(np.stack([np.c_[O[:, 0] - D[:, 0] * q, np.full(len(O), y), O[:, 1] - D[:, 1] * q] for q, y, a in ed], 1), np.stack([np.c_[D[:, 0] * np.sin(a), np.full(len(O), np.cos(a)), D[:, 1] * np.sin(a)] for q, y, a in ed], 1))
for y, s, i_ in ((FL, 1., e_), (.085, -1., e_ * 1.4)):                            # floor and under side: from the eased rim in to a line along the middle
    R = np.c_[O[:, 0] - D[:, 0] * i_, O[:, 1] - D[:, 1] * i_]; c = np.c_[np.minimum(R[:, 0], x1 - .30), np.full(len(R), (z0 + z1) / 2) + (R[:, 1] - (z0 + z1) / 2) * .25]; G = np.stack([np.c_[(R * (1 - k) + c * k)[:, 0], np.full(len(R), y), (R * (1 - k) + c * k)[:, 1]] for k in np.linspace(0, 1, 9)], 1); grid(G, np.broadcast_to([0, s, 0], G.shape)); q = G[:, -1]; m = len(q) // 2; h = min(m, len(q) - m); grid(np.stack([q[:h], q[::-1][:h]], 1), np.broadcast_to([0, s, 0], (h, 2, 3)))
# curb and rail, their bars
U_ = [(XB, ZR), (XF, ZR), (XF, ZL)]; curb, rail = box(.130, .070, .014, .245), box(.124, .142, .030, .685)
for s in (curb, rail):
    if OPEN: beam(U_[:2] + [(XF, ZL - .060)], s, (False, True)); beam([(OPEN[0], ZL), (XB, ZL)], s, (True, False))
    else: beam(U_ + [(XB, ZL)], s)
for x, z, r in [(XF, ZR, .052), (XF, ZL, .052)] + [(XF, z, .044) for z in np.linspace(ZR, ZL, 6)[1:-1]] + [(x, ZR, .044) for x in (.973, 1.171, 1.369)] + ([(OPEN[0] - .060, ZL, .052)] if OPEN else [(x, ZL, .044) for x in (.973, 1.171, 1.369)]): bar(x, z, r, .305, .700)
# the stair: its steps, 40, as they lie (measured from above on the model's own), each a slab a little over the wall; under them a band in the wall's own colours over its frayed edge
from embreex import rtcore_scene as rs; from embreex.mesh_construction import TriangleMesh
own = rs.EmbreeScene(); TriangleMesh(own, P[F].astype(np.float32)); C0 = np.array([-.86, -.07]); pic = {n: np.asarray(Image.open(f'{H}/../tex/{n}.webp').convert('RGB')).astype(float) for n in ('stone', 'alive', 'shade')}
def ray(o, d): r = own.run(o.astype(np.float32), np.broadcast_to(d, o.shape).astype(np.float32), output=1); return r['tfar'], r['primID'], r['u'], r['v']
def seen(i, u, v): q = U[F[i]]; q = q[:, 0] * (1 - u - v)[:, None] + q[:, 1] * u[:, None] + q[:, 2] * v[:, None]; t = (q * 2048).astype(int).clip(0, 2047); a, b, s = (pic[n][t[:, 1], t[:, 0]] for n in ('stone', 'alive', 'shade')); z = lambda lo, hi: (lambda w: w * w * (3 - 2 * w))(np.clip((s[:, :1] / 255 - lo) / (hi - lo), 0, 1)); w, y = z(.15, .85), z(.10, .80); return a * (np.array([.80, .70, .84]) * (1 - w) + w), b * (np.array([.72, .62, .74]) * (1 - y) + y)
az = lambda t, r: np.stack([C0[0] + r * np.cos(np.radians(t)), C0[1] + r * np.sin(np.radians(t))], -1)
def smooth(a, s, step=.5): k = np.arange(-int(4 * s / step), int(4 * s / step) + 1) * step; w = np.exp(-(k / s) ** 2 / 2); w /= w.sum(); m = len(k) // 2; q = np.concatenate([a[:1].repeat(m, 0), a, a[-1:].repeat(m, 0)]); return np.stack([np.convolve(c, w, 'valid') for c in q.reshape(len(q), -1).T], 1).reshape(a.shape)
ST = [(17.4, -3.30), (23.4, -3.20), (28.1, -3.09), (32.4, -2.98), (36.9, -2.87), (40.9, -2.76), (45.1, -2.65), (49.4, -2.54), (53.6, -2.43), (57.9, -2.33), (62.1, -2.26), (66.1, -2.19), (70.1, -2.10), (74.9, -2.02), (79.6, -1.91), (84.4, -1.80), (89.1, -1.70), (94.6, -1.58), (100.1, -1.47), (105.6, -1.36), (111.1, -1.25), (116.6, -1.15), (121.9, -1.04), (127.6, -.93), (133.4, -.82), (138.4, -.72), (143.6, -.62), (149.4, -.51), (155.6, -.40), (161.9, -.28), (167.6, -.17), (173.6, -.05), (179.4, .07), (185.4, .19), (191.4, .31), (197.6, .43), (204.1, .55), (210.9, .67), (217.6, .795), (224.6, .92), (230.8, 1.04)]
tg = np.arange(16, 233, .5); yg = np.interp(tg, [(a + b[0]) / 2 for (a, _), b in zip(ST, ST[1:])], [y for _, y in ST[:-1]])
def wall(t, y): o = az(t, np.full(len(t), 5.)); r, i, u, v = ray(np.c_[o[:, 0], y, o[:, 1]], -np.c_[np.cos(np.radians(t)), 0 * t, np.sin(np.radians(t))]); return 5. - r, i, u, v
on = tg.clip(19.5, 229.); RW = np.stack([smooth(wall(on, yg - d)[0], 1.2) for d in (.12, .20, .28, .36)], 1); g = np.polyfit([.12, .20, .28, .36], RW.T, 1); rw = lambda t, d: np.interp(t, tg, g[0]) * d + np.interp(t, tg, g[1])      # the wall, out from the middle, so far under the steps
q = [seen(*wall(on, yg - d)[1:]) for d in (.30, .34, .38, .42)]; WO, WU = (smooth(np.median([k[i] for k in q], 0), 2.) for i in (0, 1))
m = np.array([(a + b[0]) / 2 for (a, _), b in zip(ST, ST[1:])]); q = np.array([[t + e, r] for t in m for e in (-1, 0, 1) for r in (.12, .2, .28)]); rr = rw(q[:, 0], 0) - q[:, 1]; o = az(q[:, 0], rr); r, i, u, v = ray(np.c_[o[:, 0], np.interp(q[:, 0], m, [y for _, y in ST[:-1]]) + .3, o[:, 1]], np.array([[0, -1., 0]])); TO, TU = (np.median(k.reshape(len(m), 9, 3), 1) for k in seen(i, u, v)); print('the stair', TO.mean(0).round(), TU.mean(0).round())
ED = []                                                                          # each step's edge: its angle at the wall and how it turns inward, a hair before the model's own, so nothing of it shows through
for (_, y0), (a, y) in zip(ST, ST[1:-1]):
    Q = np.array([.04, .10, .18, .26, .34, .42]); t = a + np.arange(-4, 4, .1); T, R = np.meshgrid(t, Q, indexing='ij'); o = az(T, rw(T, 0) - R); r = ray(np.c_[o[..., 0].ravel(), np.full(T.size, y + .3), o[..., 1].ravel()], np.array([[0, -1., 0]]))[0].reshape(T.shape); up_ = y + .3 - r > (y0 + y) / 2; e = np.where(up_.any(0), t[up_.argmax(0)], np.nan); e[(np.abs(e - a) > 3.2)] = np.nan; g_ = ~np.isnan(e); c = np.polyfit(Q[g_], e[g_], 1); ED.append((c[1] + min(0, np.nanmin(e - np.polyval(c, Q))) - .28, c[0]))
ED = np.array([(ST[0][0], ED[0][1])] + ED + [(ST[-1][0], ED[-1][1])]); ED[:, 1] = smooth(ED[:, 1:], 1.5, 1)[:, 0]; ED[0] = (17.0, .6); print('edges', np.abs(ED[:, 0] - [a for a, _ in ST]).max().round(2), 'lean', ED[::8, 1].round(1))
def tone(t, x, wall_=False): n = x / np.linalg.norm(x, axis=1)[:, None]; pick = lambda A, B: np.stack([np.interp(t, m, c) for c in smooth(A, 2., 1).T], 1) if not wall_ else np.stack([np.interp(t, tg, c) for c in B.T], 1); return pick(TO, WO), pick(TU, WU), n
def lay(t, r, y, X, k):                                                          # a piece of it: by angle, way out and height, on a grid
    q = az(t, r); G = np.stack([q[..., 0], np.broadcast_to(y, t.shape), q[..., 1]], -1); a, b, n = tone(t.ravel(), X.reshape(-1, 3), k == 4); grid(G, X, k, a, b)
out_ = lambda t: np.stack([np.cos(np.radians(t)), 0 * t, np.sin(np.radians(t))], -1); along = lambda t: np.stack([-np.sin(np.radians(t)), 0 * t, np.cos(np.radians(t))], -1); upw = lambda t: np.broadcast_to([0, 1., 0], t.shape + (3,))
TH, OV, UP = .060, .030, .026
for k, ((a, y), (b, y2)) in enumerate(zip(ST, ST[1:])):
    last = k == len(ST) - 2; y = y + UP; n = max(3, int(np.ceil((b - a) / 1.4)) + 1); s = np.linspace(0, 1, n)[:, None]; R0 = np.interp((a + b) / 2, tg, g[1]) + OV; Rr = np.array([-.78, -.55, -.40, -.28, -.18, -.09, -.012, 0.])[None]; f = -.35                       # (each slab's lip stands .35 degrees out over the riser under it)
    (a, la), (b, lb) = ED[k], ED[k + 1]; e0, e1 = a + f - la * Rr, b - lb * Rr + (0 if last else .4); T = e0 * (1 - s) + e1 * s; Rw = rw(T, 0) + OV + Rr; yy = np.where(Rr > -.006, y - .012, y) * np.ones_like(T); X = upw(T).copy(); X[:, -2:] += out_(T[:, -2:]) * np.array([.25, 1.4])[None, :, None]
    lay(T, Rw, yy, X, 3); t = T[:, -1]; r = Rw[:, -1]                             # the tread, its outer edge eased; then its outer side, its under side, its lip
    lay(np.stack([t, t], 1), np.stack([r, r], 1), np.array([[y - .012, y - TH]]), np.stack([out_(t)] * 2, 1), 3); lay(np.stack([t, t], 1), np.stack([r, r - .10], 1), y - TH, -np.stack([upw(t)] * 2, 1), 3)
    t, r = T[0], Rw[0]; lay(np.stack([t, t], 1), np.stack([r, r], 1), np.stack([yy[0], np.full(8, y - TH)], 1), -np.stack([along(t)] * 2, 1), 3); lay(np.stack([t, t - f * 2], 1), np.stack([r, r], 1), y - TH, -np.stack([upw(t)] * 2, 1), 3)
    if last: t, r = T[-1], Rw[-1]; lay(np.stack([t, t], 1), np.stack([r, r], 1), np.stack([yy[-1], np.full(8, y - TH)], 1), np.stack([along(t)] * 2, 1), 3)
    lo = (ST[k - 1][1] if k else y - .50); t = a - la * Rr; r = rw(t, 0) + .012 + np.minimum(Rr, 0); lay(np.repeat(t, 2, 0).T, np.repeat(r, 2, 0).T, np.array([[y - TH + .01, lo]]), -np.stack([along(t[0])] * 2, 1), 5 if k else 4)      # the riser
    t = np.linspace(a - .1, b + .1, n + 1); D = np.array([0., .06, .12, .18]); w = np.stack([t] * 4, 1); mid = np.interp(t, tg, yg); Y = (y - TH + .01) * (1 - D / .18) + (mid - .24)[:, None] * (D / .18); lay(w, rw(w, np.maximum(np.interp(w, tg, yg) - Y, 0)) + .012 * (1 - D / .18) + .001, Y, out_(w), 4)      # the band
# the doors: the balcony's as tools/door.py has it, and the small one at her right hip over the model's own, whose edges were frayed; each an arched frame, a dark opening
def door(w, ys, b_, f, back, at, turn):                                          # half its width, where its arch springs, its foot; the frame's section (over the opening's edge, out); the dark's depth
    a = np.linspace(0, np.pi, 33); L = np.r_[np.c_[np.full(10, 1.), np.linspace(b_, ys, 11)[:-1]], np.c_[np.cos(a), np.full(33, ys)], np.c_[np.full(10, -1.), np.linspace(ys, b_, 11)[1:]]]; s = np.r_[np.zeros(10), np.sin(a), np.zeros(10)]; M = np.array(turn, float)
    G = np.array([[(x, yy + (w + o) * si, (w + o) * co) for o, x in f] for (co, yy), si in zip(L, s)]); t = np.array([90, 90, 78, 45, 14, 0, -14, -45, -78, -90]) * np.pi / 180; X = np.stack([np.c_[np.full(len(L), np.cos(q)), s * np.sin(q), L[:, 0] * np.sin(q)] for q in t], 1); grid(G @ M + at, X @ M, 2)
    R = G[:, -1]; q = np.c_[np.full(len(R), back), R[:, 1], R[:, 2]]; h = len(q) // 2; m = np.stack([q[:h + 1], q[::-1][:h + 1]], 1); grid(m @ M + at, np.broadcast_to([1., 0, 0], m.shape) @ M, 1)
door(.364, 1.18, .256, np.array([[.056, .50], [.060, .74], [.060, .90], [.052, .921], [.032, .934], [.0, .937], [-.032, .934], [-.052, .921], [-.060, .900], [-.060, .866]]), .866, [0, 0, -.16], np.eye(3))
door(.245, .942, .33, np.array([[.050, 1.15], [.054, 1.30], [.054, 1.413], [.047, 1.430], [.028, 1.440], [.0, 1.442], [-.028, 1.440], [-.047, 1.430], [-.054, 1.413], [-.054, 1.403]]), 1.403, [-.676, 0, 0], [[0, 0, 1.], [0, 1., 0], [-1., 0, 0]]); beam([(-.985, 1.425), (-.367, 1.425)], box(.262, .148, .024, .248), (True, True))
p, x, k, t, ov, un = (np.concatenate(q) for q in (V_, X_, K_, T_, A_, B_))
# --- (under the sea the stair's own shade is halved: the sea's blur, four looks far apart, made a dotted pattern of its dark lines.) Its light: how open each point lies, and the light by where it looks, near what the model's own had
sc = rs.EmbreeScene(); TriangleMesh(sc, np.concatenate([P[F], p[t]]).astype(np.float32)); rng = np.random.default_rng(5); o = np.zeros(len(p)); M, RCH = 220, .75
for _ in range(M): d = rng.normal(size=p.shape); d /= np.linalg.norm(d, axis=1)[:, None]; d = d + x * 1.02; d /= np.linalg.norm(d, axis=1)[:, None]; h = np.asarray(sc.run((p + x * .012 + d * .004).astype(np.float32), d.astype(np.float32), query='DISTANCE')); o += np.clip(np.where(h > 1e3, RCH, h) / RCH, 0, 1) ** .7
o /= M; print('open', np.percentile(o, [1, 25, 50, 75, 99]).round(2))
u, i = np.unique(np.round(np.c_[p, x], 3), axis=0, return_inverse=True); i = i.ravel(); o = (np.bincount(i, o) / np.bincount(i))[i]
W = lambda s: np.clip((x * s).sum(1), 0, 1)[:, None] ** 2; side = lambda s, c: W(s) * np.array(c, float); c = side([0, 1, 0], (236, 205, 184)) + side([0, -1, 0], (190, 146, 144)) + side([1, 0, 0], (222, 182, 166)) + side([-1, 0, 0], (188, 147, 150)) + side([0, 0, 1], (199, 157, 152)) + side([0, 0, -1], (214, 172, 159))
f = k == 2; c[f] = c[f] * np.array([1.02, 1.0, .985]); a = np.clip((o - .12) / .70, 0, 1)[:, None]; st = (k == 3) | (k == 5); a[st] = a[st] ** .55; dim = np.array([.66, .56, .68]) * (1 - a) + a; under = c * np.array([1.08, 1.02, .76]) * dim; st = k == 3; l = (c / np.array([236, 205, 184])) ** .7; c[st], under[st] = ov[st] * l[st] * np.array([1.035, 1.045, 1.03]), un[st] * l[st] ** .5 * dim[st] ** .5; f = k == 5; c[f], under[f] = ov[f] * np.array([.94, .87, .885]), un[f] * np.array([.955, .905, .895]) * dim[f] ** .5; c = c * dim; f = k == 4; c[f], under[f] = ov[f], un[f]
c[k == 1] = (84, 58, 92); under[k == 1] = (26, 92, 112); c, under = c.clip(0, 255) / 255, under.clip(0, 255) / 255
q = np.concatenate([P, p]); col = np.concatenate([C, np.c_[c, np.zeros(len(p))]]); print('made', len(p), 'points', len(t), 'faces')
glb.write(sys.argv[2], q, np.concatenate([N, x]), np.concatenate([U, under[:, :2]]), np.concatenate([U2, np.c_[np.zeros(len(p)), under[:, 2]]]), col, np.r_[F, t + len(P)], name='great')
