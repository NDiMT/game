# gate.py great.glb out.glb : the gate on her head, a thick arch under one red curved roof, on a round drum with two low steps sunk in her veil, light baked into its
# points (COLOR_0; UV.x how much of the door's own light falls there; alpha 1 stone, 0 the light itself, and between them the way in, whose floor and walls go over into
# the light with no line: the light's colour is the shader's, by where a point is seen in the opening). Whole from every side, for the eye goes round her: behind, the hollow of
# light stands in a small round apse of its own under a red half dome, with three narrow windows its light shows in. Sizes in the game's units, in the gate's own axes:
# w across (to its left as it looks out), h up from the floor, n out of the door.
import numpy as np, sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); import glb
GREAT, OUT = sys.argv[1:3]; TURN = np.radians(18)      # (turned 18 degrees from the way she faces toward the eye, so the door is seen open)
SH = .09; BASE = np.array([-.90, 8.47, -.06]); R2, H1 = .960, -.78                                   # the base: its middle, on its floor; how wide, how deep in her veil; the gate stands so far before its middle
HALF, SPR = .49, 1.20; NF, NB, NR, NL = .17, -.385, -.36, -.78                                       # the opening: half its width, where its arch springs; the front, the back, where the straight walls of the way in end, the deepest of the round hollow behind them
AW, AN = .605, .525                                                                                 # the apse behind: half its width, how far it goes back from NR
D = .056                                                                                            # how far apart the points lie
N_, U_, W_ = np.array([np.cos(TURN), 0, np.sin(TURN)]), np.array([0, 1., 0]), np.array([-np.sin(TURN), 0, np.cos(TURN)])
C = BASE + SH * N_; parts = []                                                                      # (points in w,h,n ; normals ; faces ; what: 0 stone 1 terracotta 2 light)
def add(P, N, F, what):
    P, N = np.asarray(P, float), np.asarray(N, float); N = N / np.linalg.norm(N, axis=1)[:, None].clip(1e-9); F = np.asarray(F); a = P[F]; f = np.cross(a[:, 1] - a[:, 0], a[:, 2] - a[:, 0]); ok = np.linalg.norm(f, axis=1) > 1e-9; F, f = F[ok], f[ok]
    s = (f * N[F].sum(1)).sum(1) < 0; F = F.copy(); F[s] = F[s][:, ::-1]; parts.append((P, N, F, np.full(len(P), what)))
def quads(a, b, wrap=False):                                                                        # a grid of a x b points
    i = np.arange(a * b).reshape(a, b); i = np.r_[i, i[:1]] if wrap else i; return np.r_[np.c_[i[:-1, :-1].ravel(), i[1:, :-1].ravel(), i[:-1, 1:].ravel()], np.c_[i[:-1, 1:].ravel(), i[1:, :-1].ravel(), i[1:, 1:].ravel()]]
def soft(pts, r, closed=False, d=D, seg=3):                                                         # a line of corners -> its corners rounded, its straights cut in short pieces; with normals (to the right of the way it runs)
    pts = np.asarray(pts, float); n = len(pts); r = np.broadcast_to(np.asarray(r, float), n); P, N = [], []
    ends = []
    for i in range(n):
        if not closed and i in (0, n - 1): ends.append((pts[i], pts[i], None)); continue
        a, b, c = pts[i - 1], pts[i], pts[(i + 1) % n]; u, v = (a - b) / np.linalg.norm(a - b), (c - b) / np.linalg.norm(c - b); h = np.arccos(np.clip(u @ v, -1, 1)) / 2; t = min(r[i] / np.tan(h), .49 * np.linalg.norm(a - b), .49 * np.linalg.norm(c - b)) if h < 1.56 else 0
        if t < 1e-6: ends.append((b, b, None)); continue
        rr = t * np.tan(h); m = b + (u + v) / np.linalg.norm(u + v) * rr / np.sin(h); ends.append((b + u * t, b + v * t, (m, rr)))
    def nor(a, b): q = (b - a) / np.linalg.norm(b - a); return np.array([q[1], -q[0]])
    for i in range(n):
        a, b, arc = ends[i]; pv, nx = ends[i - 1][1], ends[(i + 1) % n][0]
        if arc is not None:
            n0, n1 = nor(pv, a), nor(b, nx); m, rr = arc; sg = 1 if (a - m) @ n0 > 0 else -1; k = np.linspace(0, 1, seg + 1); t0, t1 = np.arctan2(*n0[::-1]), np.arctan2(*n1[::-1]); dt = (t1 - t0 + np.pi) % (2 * np.pi) - np.pi; q = np.c_[np.cos(t0 + dt * k), np.sin(t0 + dt * k)]; P += list(m + sg * rr * q); N += list(q)
        else:                                                                                       # a hard corner or an end: a point for each side
            if closed or i > 0: P.append(a); N.append(nor(pv, a))
            if closed or i < n - 1: P.append(a); N.append(nor(a, nx))
        if closed or i < n - 1:
            L = np.linalg.norm(nx - b); k = int(np.ceil(L / d))
            for j in range(1, k): P.append(b + (nx - b) * j / k); N.append(nor(b, nx))
    return np.array(P), np.array(N)
def path(arch=True, h0=0.0, half=HALF, spr=SPR, a0=0.0, a1=np.pi):                                 # the way round the opening: up one side, over, down the other: (cos, sin, height of the middle)
    k = int(np.ceil((spr - h0) / D)); m = 2 * int(np.ceil((a1 - a0) * (half + .2) / D / 2)); a = np.linspace(a0, a1, m + 1); y = np.linspace(h0, spr, k + 1)[:-1]; arc = np.c_[np.cos(a), np.sin(a), np.full(len(a), spr)]
    return np.r_[np.c_[np.ones(k), np.zeros(k), y], arc, np.c_[-np.ones(k), np.zeros(k), y[::-1]]] if arch else arc
def sweep(prof, nor, way, what, half=HALF, closed=False):                                           # profile (o out from the opening's edge, n) carried along the way
    A, B = len(way), len(prof); o, n = prof.T; c, s, y = way.T; P = np.stack([(half + o)[None] * c[:, None], y[:, None] + (half + o)[None] * s[:, None], np.repeat(n[None], A, 0)], -1); N = np.stack([nor[:, 0][None] * c[:, None], nor[:, 0][None] * s[:, None], np.repeat(nor[:, 1][None], A, 0)], -1)
    F = quads(A, B); 
    if closed: i = np.arange(A) * B; F = np.r_[F, np.c_[i[:-1] + B - 1, i[1:] + B - 1, i[:-1]], np.c_[i[:-1], i[1:] + B - 1, i[1:]]]
    add(P.reshape(-1, 3), N.reshape(-1, 3), F, what)
def lathe(prof, r, what, m, c=(0, 0), d=D, seg=3):                                                  # profile (radius, h) from the top's middle down
    P, N = soft(prof, r, d=d, seg=seg); N = -N; a = np.linspace(0, 2 * np.pi, m, endpoint=False); X = np.stack([c[0] + P[:, 0][None] * np.cos(a)[:, None], np.repeat(P[:, 1][None], m, 0), c[1] + P[:, 0][None] * np.sin(a)[:, None]], -1); Y = np.stack([N[:, 0][None] * np.cos(a)[:, None], np.repeat(N[:, 1][None], m, 0), N[:, 0][None] * np.sin(a)[:, None]], -1); add(X.reshape(-1, 3), Y.reshape(-1, 3), quads(m, len(P), True), what)
def prism(poly, r, n0, n1, b, what, d=D, seg=2, caps=(True, True), to=None, rr=None):              # a flat shape (w,h; corners rounded by r) drawn out from n0 to n1, its ends' edges rounded by b
    P, N = soft(poly, r, True, d, seg); mid = P.mean(0) if to is None else np.asarray(to)
    k = np.linspace(0, np.pi / 2, seg + 1); L = [(b * (1 - np.sin(t)), n0 + b * (1 - np.cos(t)), np.sin(t), -np.cos(t)) for t in k]; m = max(1, int(np.ceil((n1 - n0 - 2 * b) / d))); L += [(0, n0 + b + (n1 - n0 - 2 * b) * j / m, 1, 0) for j in range(1, m)]; L += [(b * (1 - np.sin(t)), n1 - b * (1 - np.cos(t)), np.sin(t), np.cos(t)) for t in k[::-1]]
    X = np.stack([np.c_[P - N * i, np.full(len(P), z)] for i, z, _, _ in L], 1); Y = np.stack([np.c_[N * u, np.full(len(P), v)] for _, _, u, v in L], 1); add(X.reshape(-1, 3), Y.reshape(-1, 3), quads(len(P), len(L), True), what)
    for on, z, s in ((caps[0], n0, -1.), (caps[1], n1, 1.)):
        if not on: continue
        Q = P - N * b; m = max(2, int(np.ceil(np.linalg.norm(Q - mid, axis=1).max() / d / 1.3))); t = np.linspace(1, 0, m + 1)[:-1]; X = np.concatenate([np.stack([mid + (Q - mid) * i for i in t], 1).reshape(-1, 2), mid[None]]); F = quads(len(Q), len(t), True); i = np.arange(len(Q)) * len(t) + len(t) - 1; F = np.r_[F, np.c_[i, np.roll(i, -1), np.full(len(i), len(X) - 1)]]
        add(np.c_[X, np.full(len(X), z)], np.tile([0, 0, s], (len(X), 1)), F, what)
def box(w, h, n, b, what=0, d=D): prism([(w[0], h[0]), (w[1], h[0]), (w[1], h[1]), (w[0], h[1])], b, n[0], n[1], b, what, d)

def bud(p, h, n, m=22):                                                                             # a small turned thing on the gate's middle
    from scipy.interpolate import PchipInterpolator as I
    p = np.array(p); t = np.r_[0, np.cumsum(np.linalg.norm(np.diff(p, axis=0), axis=1))]; u = np.linspace(0, t[-1], 22); q = np.c_[I(t, p[:, 0])(u), I(t, p[:, 1])(u)]; g = np.gradient(q, axis=0); g = np.c_[-g[:, 1], g[:, 0]]; a = np.linspace(0, 2 * np.pi, m, endpoint=False)
    X = np.stack([q[:, 0][None] * np.cos(a)[:, None], np.repeat(h + q[:, 1][None], m, 0), n + q[:, 0][None] * np.sin(a)[:, None]], -1); Y = np.stack([g[:, 0][None] * np.cos(a)[:, None], np.repeat(g[:, 1][None], m, 0), g[:, 0][None] * np.sin(a)[:, None]], -1); add(X.reshape(-1, 3), Y.reshape(-1, 3), quads(m, len(q), True), 0)
# ---- her head under it: it shades the base's foot, and the base shades it (great.gdshader, the line marked GATE)
import json, struct
from embreex import rtcore_scene as rs; from embreex.mesh_construction import TriangleMesh
b = open(GREAT, 'rb').read(); n = struct.unpack('<I', b[12:16])[0]; J = json.loads(b[20:20 + n]); B = b[28 + n:]; pr = J['meshes'][0]['primitives'][0]
def get(i, t, c): q = J['accessors'][i]; return np.frombuffer(B, t, q['count'] * (1 if q['type'] == 'SCALAR' else c), J['bufferViews'][q['bufferView']]['byteOffset']).reshape(-1, c)
hv, hf = get(pr['attributes']['POSITION'], '<f4', 3), get(pr['indices'], '<u4', 3); hk = hf[(hv[hf][:, :, 1] > 6).all(1)]
# ---- the base: three low round steps, straight, the last sunk in her veil. The second step's tread lies over all that rises of her veil and band there; where the sea stands at the
# end (8.31) it meets the plain wall of the second, so the white line round it is whole
lathe([(0, 0), (R2, 0), (R2, -.11), (R2 + .055, -.11), (R2 + .055, -.26), (R2 + .11, -.26), (R2 + .11, H1)], [0, .028, 0, .028, 0, .028, 0], 0, 104, c=(0, -SH), d=.048)
# ---- the opening's frame, in two steps, the straight way in behind it, and the round hollow full of light where that ends
def frame(out, n_in=NF - .11, w_in=.12, back=NB):
    P, N = soft([(0, NR), (0, n_in), (w_in, n_in), (w_in, NF), (out, NF), (out, back), (.05, back)], [0, .022, .012, .022, .03, .03, 0]); return P, -N
way = path(h0=-.05); u = np.linspace(0, np.pi / 2, 9); sweep(np.c_[-HALF * (1 - np.cos(u)), NR + (NL - NR) * np.sin(u)], np.c_[-np.cos(u), np.sin(u)], way, 2)
PIER, ROOF = .300, .405; P, N = frame(PIER); sweep(P, N, way, 0); arc = path(False)
P, N = soft([(.25, NF + .055), (.335, NF + .055), (.335, NB - .02), (.25, NB - .02)], [.015, .025, .025, .02], True); sweep(P, -N, arc, 0, closed=True)      # the stone hood over the arch
P, N = soft([(.308, NF + .085), (ROOF, NF + .085), (ROOF, NB - .06), (.308, NB - .06)], [.03, .04, .05, .02], True); sweep(P, -N, arc, 1, closed=True)      # its roof, one red curve
for s in (1, -1):
    w = sorted((s * (HALF + .075), s * (HALF + ROOF + .015))); box(w, (SPR - .115, SPR), (NB - .07, NF + .10), .022)                                    # what the arch springs from
    w = sorted((s * (HALF + .055), s * (HALF + PIER + .032))); box(w, (-.02, .13), (NB - .03, NF + .05), .022)                                             # the feet
T = SPR + HALF
bud([(0, .236), (.015, .222), (.036, .188), (.070, .146), (.080, .106), (.066, .064), (.042, .042), (.042, .028), (.090, .019), (.090, -.03)], T + ROOF - .004, -.12, m=20)      # one small pale ball with a tip on its crown breaks the skyline
# at both sides a shallow blind arch
wa, hp = path(h0=.24, half=.115, spr=.74), .115; Q, K = soft([(0, 0), (0, .026), (.045, .026), (.045, 0)], [0, .012, .012, 0], d=.03); sweep(Q, K, wa, 0, half=hp); p, n_, f, w = parts.pop(); m0 = (NF + NB) / 2 + .01; THIN = []
for s in (1, -1):
    THIN += [len(parts), len(parts) + 1]
    add(np.c_[s * (HALF + PIER + p[:, 2] - .002), p[:, 1], m0 - p[:, 0]], np.c_[s * n_[:, 2], n_[:, 1], -n_[:, 0]], f, 0)
    P = np.concatenate([np.c_[np.full(len(wa), s * (HALF + PIER + .003)), wa[:, 2] + (hp + .01) * wa[:, 1] * t, m0 - (hp + .01) * wa[:, 0] * t] for t in (1, .6, 0)]); add(P, np.tile([s * 1., 0, 0], (len(P), 1)), quads(3, len(wa)), 0)
# ---- behind: the apse, half an egg round, its mouldings the piers' own running on round it; what is added from here on lies behind the gate and never touches the light and shade of its front
BACK = len(parts); q = np.linspace(0, np.pi, 2001); q = np.c_[AW * np.cos(q), -AN * np.sin(q)]; ql = np.r_[0, np.cumsum(np.linalg.norm(np.diff(q, axis=0), axis=1))]
def curve(s):                                                                                       # so far along the wall's foot -> its place (w, n), and which way is out
    P = np.stack([np.interp(s, ql, q[:, 0]), np.interp(s, ql, q[:, 1])], -1); N = P / np.array([AW, AN]) ** 2; return P + [0, NR], N / np.linalg.norm(N, axis=-1, keepdims=True)
cs = np.linspace(0, ql[-1], int(np.ceil(ql[-1] / D)) + 1); cp, cn = curve(cs)
def band(prof, r, what):                                                                            # a profile (out, h), from below up, carried round the wall
    P, N = soft(prof, r); X = np.stack([cp[:, 0, None] + cn[:, 0, None] * P[None, :, 0], np.repeat(P[None, :, 1], len(cs), 0), cp[:, 1, None] + cn[:, 1, None] * P[None, :, 0]], -1); Y = np.stack([cn[:, 0, None] * N[None, :, 0], np.repeat(N[None, :, 1], len(cs), 0), cn[:, 1, None] * N[None, :, 0]], -1); add(X.reshape(-1, 3), Y.reshape(-1, 3), quads(len(cs), len(P)), what)
band([(0, SPR - .115), (.052, SPR - .115), (.052, SPR), (-.03, SPR)], [0, .02, .02, 0], 0); band([(.032, -.02), (.032, .13), (-.02, .13)], [0, .022, 0], 0); band([(0, .12), (0, SPR - .10)], [0, 0], 0)
EA = .010
f_ = np.linspace(0, np.pi / 2, 15); th = np.linspace(0, np.pi, 37); a_, b_ = AW + EA, AN + EA; F_, T_ = np.meshgrid(f_, th, indexing='ij'); X = np.stack([a_ * np.cos(F_) * np.cos(T_), SPR - .01 + (a_ + .02) * np.sin(F_), NR - b_ * np.cos(F_) * np.sin(T_)], -1); Y = (X - [0, SPR - .01, NR]) / np.array([a_, a_ + .02, b_]) ** 2; add(X.reshape(-1, 3), Y.reshape(-1, 3), quads(15, 37), 1)      # its half dome
for i, s in enumerate((.20, .5, .80)):
    s = s * ql[-1]; k = .62; THIN += [len(parts), len(parts) + 1]; WIN = THIN[-6:]; wn_ = path(h0=.36, half=hp * k, spr=.80); sweep(Q * [k * 1.1, 1], K, wn_, 0, half=hp * k); p, n_, f, w = parts.pop(); c_, o_ = curve(s + p[:, 0]); tg = np.stack([o_[:, 1], -o_[:, 0]], -1) * -1; tg *= np.sign(((curve(s + p[:, 0] + .01)[0] - c_) * tg).sum(1))[:, None]
    add(np.c_[c_[:, 0] + o_[:, 0] * (p[:, 2] - .002), p[:, 1], c_[:, 1] + o_[:, 1] * (p[:, 2] - .002)], np.c_[o_[:, 0] * n_[:, 2] + tg[:, 0] * n_[:, 0], n_[:, 1], o_[:, 1] * n_[:, 2] + tg[:, 1] * n_[:, 0]], f, 0)
    x = np.concatenate([np.c_[(hp * k + .01) * wn_[:, 0] * t, wn_[:, 2] + (hp * k + .01) * wn_[:, 1] * t] for t in (1, .5, 0)]); c_, o_ = curve(s + x[:, 0]); add(np.c_[c_[:, 0] + o_[:, 0] * .004, x[:, 1], c_[:, 1] + o_[:, 1] * .004], np.c_[o_[:, 0], np.zeros(len(x)), o_[:, 1]], quads(3, len(wn_)), 3)      # a window: the light behind it shines in it (3: stone wholly in the light)

# ---- all in one, in the world
P, N, F, M = [], [], [], []; k = 0; BP = sum(len(q[0]) for q in parts[:BACK]); thin = np.concatenate([np.full(len(q[0]), i in THIN) for i, q in enumerate(parts)])
for p, n, f, m in parts: P.append(p); N.append(n); F.append(f + k); M.append(m); k += len(p)
P, N, F, M = map(np.concatenate, (P, N, F, M)); X = C + P[:, :1] * W_ + P[:, 1:2] * U_ + P[:, 2:] * N_; Y = N[:, :1] * W_ + N[:, 1:2] * U_ + N[:, 2:] * N_
a = X[F]; f = np.cross(a[:, 1] - a[:, 0], a[:, 2] - a[:, 0]); s = (f * Y[F].sum(1)).sum(1) < 0; F[s] = F[s][:, ::-1]
print('all the parts: points', len(P), 'faces', len(F), 'top %.2f' % P[:, 1].max())

# ---- how open each point lies, and how much of the door's light it sees: rays over the gate and her head
w, h, n = P.T; within = (n > NB - .002) | ((w / (AW - .055)) ** 2 + ((n - NR) / (AN - .055)) ** 2 < 1); behind = (np.arange(len(P)) >= BP) | ~within | ((N[:, 2] < -.5) & (n < NB + .02))      # what stands before the gate, and in it, is lit as if nothing stood behind
st = M[F[:, 0]] != 2; fr = st & (F[:, 0] < BP); scn = lambda k: (lambda e: (TriangleMesh(e, np.r_[X[F[k]], hv[hk]].astype(np.float32)), e)[1])(rs.EmbreeScene()); tri = np.r_[X[F[fr & ~thin[F[:, 0]]]], hv[hk]].astype(np.float32); sc, sb, sf = scn(fr & ~thin[F[:, 0]]), scn(st & ~thin[F[:, 0]]), scn(st); light = X[F[~st]]
sl = rs.EmbreeScene(); TriangleMesh(sl, np.r_[tri, light].astype(np.float32)); REACH = 1.3; K = 260; inn = np.zeros(len(X)); sn = np.cross(X[F[st]][:, 1] - X[F[st]][:, 0], X[F[st]][:, 2] - X[F[st]][:, 0]); o = np.zeros(len(X)); lt = np.zeros(len(X)); nstone = len(tri)
i = np.arange(K) + .5; ph = np.pi * (1 + 5 ** .5) * i; z = np.sqrt(1 - i / K); rr = np.sqrt(i / K); base = np.c_[rr * np.cos(ph), rr * np.sin(ph), z]                                        # looks by the cosine, the same about every point
h_ = np.where(np.abs(Y[:, 1:2]) < .9, [[0, 1., 0]], [[1., 0, 0]]); tx = np.cross(h_, Y); tx /= np.linalg.norm(tx, axis=1)[:, None]; ty = np.cross(Y, tx)
_, w = np.unique((X * 1e4).round().astype(np.int64), axis=0, return_inverse=True); w = w.ravel(); a = np.zeros((w.max() + 1, 3)); np.add.at(a, w, Y); a = a[w]; l = np.linalg.norm(a, axis=1)[:, None]; at = (X + np.where(l > .5, a / l.clip(.1), Y) * .006).astype(np.float32)      # (in a hard corner a look begins off both its sides, or it would strike the other)
for q in base:
    r = (tx * q[0] + ty * q[1] + Y * q[2]).astype(np.float32); d = np.where(thin, np.asarray(sf.run(at, r, query='DISTANCE')), np.where(behind, np.asarray(sb.run(at, r, query='DISTANCE')), np.asarray(sc.run(at, r, query='DISTANCE'))));      # (the low mouldings of the small arches shade only themselves: on the wall's wide mesh their shade would be blots)
    o += np.clip(np.where(d > 1e3, REACH, d) / REACH, 0, 1) ** .8; hit = np.asarray(sl.run(at, r)); lt += (hit >= nstone) & (r @ N_ < -.02) & ~behind; j = np.asarray(sf.run(at, r)); ok = (j >= 0) & (j < len(sn)); inn[ok] += (sn[j[ok]] * r[ok]).sum(1) > 0
o /= K; lt /= K
# points buried in another part take what lies about them, so no dark line runs along a joint
g = rs.EmbreeScene(); TriangleMesh(g, X[F[fr]].astype(np.float32)); gn = np.cross(X[F[fr]][:, 1] - X[F[fr]][:, 0], X[F[fr]][:, 2] - X[F[fr]][:, 0])
def buried(p0):
    back = np.zeros(len(p0))
    for q in ((.31, .83, .46), (-.52, .31, -.8), (.7, -.2, -.68)):
        q = np.array(q); q /= np.linalg.norm(q); p = p0.astype(float); c = np.zeros(len(p)); alive = np.ones(len(p), bool)
        for _ in range(14):
            i = np.nonzero(alive)[0]
            if not len(i): break
            d = np.tile(q.astype(np.float32), (len(i), 1)); h = np.asarray(g.run(p[i].astype(np.float32), d)); t = np.asarray(g.run(p[i].astype(np.float32), d, query='DISTANCE')); hit = h >= 0; alive[i[~hit]] = False; j = i[hit]; c[j] += np.sign(gn[h[hit]] @ q); p[j] += q * (t[hit] + 1e-4)[:, None]
        back += c > .5
    return back >= 2
bur = np.where(behind, inn > .5 * K, buried(at)) & (M != 2); hid = bur[F].all(1) & (F[:, 0] < BP) & ~behind[F].any(1); hid[hid] = buried(X[F[hid]].mean(1) + Y[F[hid]].mean(1) * .004); print('buried points', int(bur.sum()), 'faces', int(hid.sum()))      # (a face goes only if its middle is buried too)
from scipy.sparse import coo_matrix
e = np.r_[F[:, :2], F[:, 1:], F[:, [2, 0]]]; e = np.r_[e, e[:, ::-1]]; A = coo_matrix((np.ones(len(e)), (e[:, 0], e[:, 1])), (len(X),) * 2).tocsr(); A.data[:] = 1; known = (~bur).astype(float)
for _ in range(6):
    s = A @ known; m = (known == 0) & (s > 0); o[m] = (A @ (o * known))[m] / s[m]; lt[m] = (A @ (lt * known))[m] / s[m]; known[m] = 1
for _ in range(1): s = A @ known; q = (A @ (o * known)) / s.clip(1); o = np.where((known > 0) & (s > 0), .6 * o + .4 * q, o); q = (A @ (lt * known)) / s.clip(1); lt = np.where((known > 0) & (s > 0), .6 * lt + .4 * q, lt)

# ---- colours: the stone as her own robe is coloured by the way it faces, the roof the red of the band on her brow, lilac where little sky is seen
from PIL import Image
ball = np.asarray(Image.open(os.path.join(os.path.dirname(os.path.abspath(__file__)), '../tex/ball.png')).convert('RGB')).astype(float)[:48] / 255
def look(n):
    u = (np.arctan2(n[:, 2], n[:, 0]) / 2 / np.pi) % 1 * 96 - .5; v = np.clip(np.arccos(np.clip(n[:, 1], -1, 1)) / np.pi * 48 - .5, 0, 47); i, j = np.floor(u).astype(int), np.floor(v).astype(int); a, b = (u - i)[:, None], (v - j)[:, None]; j1 = np.minimum(j + 1, 47)
    return (ball[j, i % 96] * (1 - a) + ball[j, (i + 1) % 96] * a) * (1 - b) + (ball[j1, i % 96] * (1 - a) + ball[j1, (i + 1) % 96] * a) * b
S = lambda a, b, x: (lambda t: t * t * (3 - 2 * t))(np.clip((x - a) / (b - a), 0, 1))
Z = Y + np.array([0, .38, 0]); Z /= np.linalg.norm(Z, axis=1)[:, None].clip(1e-6); c = look(Z); lum = c @ [.3, .55, .15]; ter = np.stack([np.interp(lum, [.55, .70, .84], [a, b, d]) for a, b, d in ((.655, .790, .905), (.345, .420, .565), (.330, .335, .465))], 1)
L = M == 2; w, h, n = P.T; inw = (np.abs(w) < HALF + .10) & (n < NF) & (N[:, 1] > .5) & (h < .01) & within                                   # the floor of the way in
ro = np.where(h < SPR, np.abs(w), np.hypot(w, h - SPR)) - HALF; lt = np.maximum(lt, .16 * np.exp(-ro.clip(0) / .11) * (N[:, 2] > .5) * (n > NR) * (h > .02))      # (and a breath of it on the faces about the opening)
lt = np.where(np.isin(np.repeat(np.arange(len(parts)), [len(q[0]) for q in parts]), WIN), np.maximum(lt, .10), np.where(ro > .04, lt * S(NB, NB + .12, n), lt))      # (none of it comes round to the back; the windows' own frames have a little)
pool = np.exp(-((np.abs(w - .05) - .20).clip(0) / .25) ** 2 - ((n - NF).clip(0) / .40) ** 2) * (N[:, 1] > .9) * (np.abs(h) < .01) * within; lt = np.maximum(lt, .44 * pool)      # (and a soft pool of it on the floor before the door)
ao = S(.05, .95, o)[:, None]; stone = c * 1.03; stone = stone * np.array([.72, .60, .76]) * (1 - ao) + stone * ao; ter = ter * np.array([.68, .52, .66]) * (1 - ao) + ter * ao
tone = np.ones((len(P), 3)); a = S(.15, .50, -w) * ((N[:, 2] > .3) & (h > .10) & (M == 0)) * S(.10, .33, ro); tone *= 1 - a[:, None] * np.array([.13, .20, .13])                 # the right pier, deeper toward its outer edge: the pale sun stands behind it
a = (N[:, 0] > .5) * (w > HALF + PIER - .03) * (h > .02); tone *= 1 + (a * (S(0, SPR, h) * .16 - .03))[:, None] * np.array([1., .9, .75])                                    # the side toward the eye, lighter as it rises
a = a * (np.abs(w - HALF - PIER - .003) < 1e-6); tone *= 1 - a[:, None] * np.array([.13, .17, .10]); stone = np.clip(stone * tone, 0, 1)
rgb = np.where((M == 1)[:, None], ter, np.where((M == 3)[:, None], [1., .93, .80], stone))
from scipy.spatial import cKDTree; near = np.exp(-np.asarray(cKDTree(np.r_[hv[hk].reshape(-1, 3), hv[hk].mean(1)]).query(X)[0]) / .10) * (h < -.02); rgb *= 1 - near[:, None] * np.array([.24, .36, .20])      # where the base sinks in her veil: a soft shade, and by UV.y the gold of the veil under the water
al = np.where(L, 0, np.where(inw, 1 - (1 - S(-.34, .13, n)) * (1 - S(HALF, HALF + .10, np.abs(w))), np.where((ro < .02) & (n < NF - .10) & ((h > .001) | ((N[:, 1] < .5) & (h > -.06) & within)) & (np.arange(len(P)) < BP), S(NR + .02, NF - .10, n), 1)))      # how far each point has gone over into the light
UV = np.stack([np.where(M == 3, 1 - .30 * S(.45, .90, h), np.where(L, 1, np.clip((lt * 2) ** .65, 0, 1))), near], 1); print('sees the light, most %.2f' % lt[~L].max(), 'sky, middle %.2f' % np.median(o[~bur]))
for sd in (1, -1):                                                                                 # the roof's under side takes the colour of its lip, before and behind: a steep change across a sliver would speckle
    e = (M == 1) & (np.arange(len(P)) < BP) & (h > SPR - .001); i = np.nonzero(e & (ro < ROOF - .06) & (N[:, 2] * sd < .5) & ((n - (NF + NB) / 2) * sd >= 0))[0]; j = np.nonzero(e & (N[:, 2] * sd > .8) & (ro < ROOF - .02))[0]; j = j[cKDTree(np.c_[w, h][j]).query(np.c_[w, h][i])[1]]; rgb[i], UV[i] = rgb[j], UV[j]
best = lambda f: .8660 * np.hypot(f[:, 0], f[:, 2]) + .5 * f[:, 1]                                    # the eye looks down at 30 degrees and goes all the way round: how squarely it sees a face at the best
own = np.repeat(np.arange(len(parts)), [len(q[0]) for q in parts]) * 9.; see = best(Y); away = (1 - S(.06, .34, see)) * ~L; nr = (see > .34) & ~L & ~bur & (away < .01); far = away > 0
d, k = cKDTree(np.c_[X, own][nr]).query(np.c_[X, own][far], k=6); k = np.nonzero(nr)[0][k]; g = d[:, 0] < .10; i = np.nonzero(far)[0][g]; t = 1 / (d[g] + .01); t /= t.sum(1)[:, None]; a = away[i][:, None]
rgb[i] = rgb[i] * (1 - a) + a * (rgb[k[g]] * t[..., None]).sum(1); UV[i] = UV[i] * (1 - a) + a * (UV[k[g]] * t[..., None]).sum(1)      # where an edge turns under, out of sight, its far side takes the near side's colour
fn = lambda F: (lambda f: f / np.linalg.norm(f, axis=1)[:, None].clip(1e-12))(np.cross(X[F[:, 1]] - X[F[:, 0]], X[F[:, 2]] - X[F[:, 0]]))
F = F[~hid & (best(fn(F)) > -.02)]; i = np.nonzero((best(fn(F)) < .20) & ~L[F[:, 0]])[0]; T = F[i].copy(); n = len(X); three = lambda a: np.repeat(a[T].mean(1), 3, 0)      # (what looks down out of every sight is left out)
rgb, UV, al, L = np.r_[rgb, three(rgb)], np.r_[UV, three(UV)], np.r_[al, three(al)], np.r_[L, np.repeat(L[T[:, 0]], 3)]; X, Y = np.r_[X, X[T].reshape(-1, 3)], np.r_[Y, Y[T].reshape(-1, 3)]; F[i] = n + np.arange(3 * len(i)).reshape(-1, 3); print('only ever seen edge on', len(i))      # (each of these of one colour: run on past its edge a change of colour is a dark speck)
u, j = np.unique(F, return_inverse=True); F = j.reshape(-1, 3)
glb.write(OUT, X[u], Y[u], UV[u], np.zeros((len(u), 2)), np.c_[rgb, al][u], F, name='gate')
at = lambda w, n, h=0: [round(float(v), 3) for v in C + W_ * w + N_ * n + U_ * h]
print('floor %.2f' % C[1], '| GATE_ON', at(-.48, .52), '| GATE_AT', at(0, .52), '| GATE_IN', at(0, -.48))
v = lambda a: 'vec3(%.4f, %.4f, %.4f)' % tuple(a)
print('for door() in gate.gdshader and hero.gdshader: out of the door', v(N_), 'across', v(W_), 'the opening\'s foot', v(C + N_ * NF))
