# rocks.py <models dir> <set file, e.g. tools/rocks_woman.py> [name] : the rocks and the water lilies round the great one (or a building). Only numpy; seconds; always the same.
# Writes rocks.glb (tall stones, each cut by a few planes, flat faces with soft edges, their shade in their points), lilies.glb (every pad with its flower round
# its own middle, an index in UV.x) and rocks.bin (the planes of every stone, from which the foam's rings are drawn at any height of the sea; and for every
# lily where it floats at each height, so that it is never on a rock, on her, under her hands or before her).
# WHERE: a place is given as it is seen from one of the four corners the eye rests at (0 the usual one, +x/+z, then 1, 2, 3, each a quarter on): sx metres to
# the right in the picture, sy how high in the picture its TOP stands (0 the middle of the world; the picture goes from about -11 to 11.6), t the top's true
# height. So on the screen nothing moves; the sea alone covers it. What stands far toward the eye at one corner is lost in the haze from the opposite one.
import sys, json, struct, math, numpy as np
M, SET = sys.argv[1:3]; NAME = '_' + sys.argv[3] if len(sys.argv) > 3 else ''      # (with a name: rocks_name.glb, ...; round.gd make(self, "_name"))
BOT = -11.3; KP = 12; NH = 40; LO, HI = -6.0, 8.6                              # how deep the stones go; at how many heights of the sea the lilies' places are kept, from which to which. A set may say others: then APART too (see the end)
SPLIT = (0.7, 1.8, 3.4, 5.6, 8.6); APART = None; DRIFT = lambda gi, Y: 0.0                                       # (a set's own: a group of lilies may wander a little as the sea rises: metres in x and z for every height)
def axes(k): a = math.radians(45 + 90 * k); return np.array([math.cos(a), -math.sin(a)]), np.array([math.sin(a), math.cos(a)])      # to the right, toward the eye (x, z)
def spot(k, sx, v): r, f = axes(k); return r * sx + f * v
def vat(sy, t): return (0.866 * t - sy) * 2.0

# ---- one stone: the space within a few planes; then every edge planed off (the soft edge), its points looking half way between the two faces
def solve(PL):                                                               # the faces of the space within the planes n.p <= d
    out = []
    for i, (n, d) in enumerate(PL):
        u = np.cross(n, [0, 1, 0] if abs(n[1]) < 0.9 else [1, 0, 0]); u /= np.linalg.norm(u); w = np.cross(n, u); c = n * d; q = [c + a * 60 * u + b * 60 * w for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
        for j, (m, e) in enumerate(PL):
            if j == i or not q: continue
            s = [p @ m - e for p in q]; r = []
            for a in range(len(q)):
                b = (a + 1) % len(q)
                if s[a] <= 1e-7: r.append(q[a])
                if (s[a] < -1e-7 and s[b] > 1e-7) or (s[a] > 1e-7 and s[b] < -1e-7): r.append(q[a] + (q[b] - q[a]) * s[a] / (s[a] - s[b]))
            q = r
        r = []
        for p in q:
            if not r or np.linalg.norm(p - r[-1]) > 2e-4: r.append(p)
        if len(r) > 1 and np.linalg.norm(r[0] - r[-1]) <= 2e-4: r.pop()
        out.append(np.array(r) if len(r) > 2 else None)
    return out
def stone(PL, w):                                                            # faces with their points' normals; the last plane is the bottom, left open
    F = solve(PL); key = lambda p: tuple(np.round(p, 3)); edge = {}
    for i, q in enumerate(F):
        if q is None: continue
        for a in range(len(q)):
            e = frozenset((key(q[a]), key(q[(a + 1) % len(q)])))
            if len(e) == 2: edge.setdefault(e, []).append((i, q[a]))
    Q = list(PL); src = [(i,) for i in range(len(PL))]; B = len(PL) - 1
    for e, l in edge.items():
        if len(l) == 2 and B not in (l[0][0], l[1][0]):
            a, b = l[0][0], l[1][0]; n = PL[a][0] + PL[b][0]; c = np.linalg.norm(n) / 2; n = n / np.linalg.norm(n); s = math.sqrt(max(1 - c * c, 0)); Q.append((n, l[0][1] @ n - w * s * 0.9)); src.append((a, b))
    out = []
    for i, q in enumerate(solve(Q)):
        if q is None or i == B: continue
        N = []
        for p in q:
            if i <= B: N.append(PL[i][0]); continue
            on = [f for f in range(B) if abs(p @ PL[f][0] - PL[f][1]) < 1e-4]; n = PL[on[0]][0] if on else sum(PL[f][0] for f in src[i]); N.append(n / np.linalg.norm(n))
        out.append((q, np.array(N), i if i <= B else -1))
    return out
def split(P, y):                                                             # every face cut at the height y, for the shade that lies in the points
    r = []
    for q, n, i in P:
        s = q[:, 1] - y
        if s.min() > -0.02 or s.max() < 0.02: r.append((q, n, i)); continue
        A, B = ([], []), ([], [])
        for a in range(len(q)):
            b = (a + 1) % len(q)
            for S, g in ((A, 1), (B, -1)):
                if s[a] * g >= 0: S[0].append(q[a]); S[1].append(n[a])
            if s[a] * s[b] < 0:
                t = s[a] / (s[a] - s[b]); p = q[a] + (q[b] - q[a]) * t; m = n[a] + (n[b] - n[a]) * t; m = m / np.linalg.norm(m)
                for S in (A, B): S[0].append(p); S[1].append(m)
        r += [(np.array(S[0]), np.array(S[1]), i) for S in (A, B) if len(S[0]) > 2]
    return r
class Piece:
    def __init__(s, c, t, r, seed, n=6, long=1.0, turn=0.0, lean=(6, 13), cham=2, tilt=5.0, top='', deep=(0.25, 0.60), steep=(0.8, 1.5), cut=0.0, at=0.0, fam=0.0):
        g = np.random.default_rng(seed); s.c, s.t, s.r, s.top, s.seed, s.fam = np.array(c, float), t, r, top, seed, fam; ph = turn + (np.arange(n) + g.uniform(-0.23, 0.23, n)) * 2 * math.pi / n; s.pl = []; s.side = []
        ext = lambda a: r * math.sqrt((long * math.cos(a - turn)) ** 2 + (math.sin(a - turn) / math.sqrt(long)) ** 2)
        def add(a, m, d, side=True):                                          # a face looking along a, going out by m for each metre down, d from the middle at the top's height
            v = np.array([math.cos(a), m, math.sin(a)]); l = np.linalg.norm(v); D = d + m * t + s.c @ v[[0, 2]]; s.pl.append((v / l, D / l)); s.side.append((v[0], v[2], m, d + m * t))
        inn = -s.c / (np.linalg.norm(s.c) + 1e-9)
        for a in ph: add(a, math.tan(math.radians(g.uniform(*lean) * (1 - 0.7 * max(0.0, inn @ [math.cos(a), math.sin(a)])))), ext(a) * g.uniform(0.86, 1.06))      # it widens toward its foot, less toward the middle
        if top == 'pool': cham, tilt, cut = 0, 0.0, 0.0
        if cut: a = turn + at; add(a, 2.1, ext(a) * (1 - cut))                   # one long slope struck down its side, facing at
        a0 = g.uniform(0, 6.28)
        for i in range(cham): a = a0 + i * 2 * math.pi / max(cham, 1) + g.uniform(-0.5, 0.5); add(a, g.uniform(*steep), ext(a) * (1 - g.uniform(*deep)))      # corners struck off the top
        a = g.uniform(0, 6.28); e = math.tan(math.radians(tilt * g.uniform(0.5, 1.2))); v = np.array([e * math.cos(a), 1, e * math.sin(a)]); l = np.linalg.norm(v); s.pl.append((v / l, (t + s.c @ v[[0, 2]]) / l)); s.pl.append((np.array([0, -1.0, 0]), -BOT)); s.it = len(s.pl) - 2
    def rho(s, y): return np.array([(d - m * y) for _, _, m, d in s.side])
    def dist(s, P, y):                                                        # how far places on the sea lie from it, the sea at the height y (P: ..., 2)
        if y > s.t + 0.02: return np.full(P.shape[:-1], 9.0)
        A = np.array([(a, b) for a, b, _, _ in s.side]); return ((P - s.c) @ A.T - s.rho(y)).max(-1)

exec(open(SET).read())                                                       # the gardener's part: PIECES, GROUPS of lilies, KEEP (what the lilies keep away from)

# ---- the stones as one mesh
class Mesh:
    def __init__(s): s.P, s.N, s.U, s.C, s.F, s.n = [], [], [], [], [], 0
    def poly(s, q, n, u, c):                                                  # a flat face as a fan; seen from where its corners go round against the clock
        k = len(q); s.P += list(q); s.N += list(n); s.U += [u] * k; s.C += list(c) if len(np.shape(c)) == 2 else [c] * k
        for i in range(1, k - 1): s.F.append((s.n, s.n + i, s.n + i + 1))
        s.n += k
    def tris(s, V, N, C, F, u): s.P += list(V); s.N += list(N); s.U += [u] * len(V); s.C += list(C); s.F += [tuple(int(i) + s.n for i in f) for f in F]; s.n += len(V)
    def write(s, path):
        P, N, U, C, F = np.array(s.P, '<f4'), np.array(s.N, float), np.array(s.U, '<f4'), np.array(s.C, float), np.array(s.F, int)
        a, b, c = P[F[:, 0]], P[F[:, 1]], P[F[:, 2]]; g = np.cross(b - a, c - a); f = (g * N[F].sum(1)).sum(-1) < 0; F[f] = F[f][:, ::-1]; F = F[np.linalg.norm(g, axis=1) > 1e-7]
        K = np.concatenate([np.round(P * 2000), np.round(N * 500), np.round(U * 1000), np.round(C * 255)], 1).astype(int); _, ix, inv = np.unique(K, axis=0, return_index=True, return_inverse=True); inv = inv.reshape(-1); P, N, U, C, F = P[ix], N[ix], U[ix], C[ix], inv[F]
        N8 = np.zeros((len(N), 4), 'i1'); N8[:, :3] = np.round(N / np.linalg.norm(N, axis=1)[:, None] * 127); C8 = np.round(np.clip(C, 0, 1) * 255).astype('u1'); assert len(P) < 65536
        blob, V, A = b'', [], []
        for d, comp, typ, tgt, st, nm in ((P, 5126, 'VEC3', 34962, 0, 0), ((N / np.linalg.norm(N, axis=1)[:, None]).astype('<f4'), 5126, 'VEC3', 34962, 0, 0), (U, 5126, 'VEC2', 34962, 0, 0), (C8, 5121, 'VEC4', 34962, 0, 1), (F.astype('<u2'), 5123, 'SCALAR', 34963, 0, 0)):
            b = d.tobytes(); V.append(dict(buffer=0, byteOffset=len(blob), byteLength=len(b), target=tgt)); blob += b + b'\0' * (-len(b) % 4); q = dict(bufferView=len(V) - 1, componentType=comp, count=d.size if typ == 'SCALAR' else len(d), type=typ)
            if nm: q['normalized'] = True
            if len(V) == 1: q['min'] = P.min(0).tolist(); q['max'] = P.max(0).tolist()
            A.append(q)
        g = json.dumps(dict(asset=dict(version='2.0'), scene=0, scenes=[dict(nodes=[0])], nodes=[dict(mesh=0)], meshes=[dict(primitives=[dict(attributes=dict(POSITION=0, NORMAL=1, TEXCOORD_0=2, COLOR_0=3), indices=4)])], accessors=A, bufferViews=V, buffers=[dict(byteLength=len(blob))])).encode(); g += b' ' * (-len(g) % 4)
        open(path, 'wb').write(struct.pack('<III', 0x46546C67, 2, 28 + len(g) + len(blob)) + struct.pack('<II', len(g), 0x4E4F534A) + g + struct.pack('<II', len(blob), 0x004E4942) + blob); print(path, len(P), 'points', len(F), 'faces', (28 + len(g) + len(blob)) // 1000, 'KB'); return len(F)

# ---- lilies: a pad with a notch, its rim a little raised; a flower of three rounds of petals; a bud
def pad(r, g, seg=13):
    a0 = g.uniform(0, 6.28); w = g.uniform(0.20, 0.30); A = a0 + w + np.linspace(0, 1, seg) * (2 * math.pi - 2 * w); rr = r * (1 + 0.035 * np.sin(3 * A + a0)); d = np.stack([np.cos(A), np.sin(A)], 1); hue = g.uniform(0, 1)
    V = [(0.10 * r * math.cos(a0), 0.012, 0.10 * r * math.sin(a0))]; N = [(0, 1, 0)]; C = [(hue, 0.0, 0.62, 0)]
    for k, h, n in ((0.80, 0.022, 0.15), (1.0, 0.022 + 0.055 * r, -0.55)): V += [(d[i, 0] * rr[i] * k, h + 0.012 * math.sin(2 * A[i] + a0), d[i, 1] * rr[i] * k) for i in range(seg)]; N += [(d[i, 0] * n, 1, d[i, 1] * n) for i in range(seg)]; C += [(hue, k, 1.0, 0)] * seg
    F = [(0, 1 + i + 1, 1 + i) for i in range(seg - 1)] + [q for i in range(seg - 1) for q in ((1 + i, 2 + i, 2 + i + seg), (1 + i, 2 + i + seg, 1 + i + seg))]
    return V, N, C, F
def petals(o, R, H, g, rounds, col, face=True):                               # rounds: (how many, how far out, how high the tip, how wide)
    V, N, C, F = [], [], [], []; a0 = g.uniform(0, 6.28)
    for j, (n, out, up, wide) in enumerate(rounds):
        for i in range(n):
            a = a0 + (i + 0.5 * (j % 2)) * 2 * math.pi / n + g.uniform(-0.05, 0.05); d = np.array([math.cos(a), 0, math.sin(a)]); s = np.array([-math.sin(a), 0, math.cos(a)]); y = np.array([0, 1.0, 0]); k = len(V)
            mid = o + d * R * out * 0.58 + y * H * up * 0.36; V += [o + d * R * 0.05 + y * 0.02, mid + s * R * wide + y * H * 0.10, mid - s * R * wide + y * H * 0.10, o + d * R * out + y * H * up, mid - y * H * 0.05]
            m = y * 0.75 - d * 0.35 + (0.25 * d if up < 0.5 else 0); N += [y, m + 0.5 * s, m - 0.5 * s, m + 0.3 * y, m]; sh = 0.70 + 0.30 * (j / max(len(rounds) - 1, 1)); C += [(col, 0.0, sh * 0.70, 0.5), (col, 0.55, sh, 0.5), (col, 0.55, sh * 0.90, 0.5), (col, 1.0, 1.0, 0.5), (col, 0.5, sh * 0.86, 0.5)]; F += [(k, k + 1, k + 4), (k + 1, k + 3, k + 4), (k + 3, k + 2, k + 4), (k + 2, k, k + 4)]
    if face:
        k = len(V); q = 6; V += [o + np.array([0, H * 0.34, 0])] + [o + np.array([math.cos(b) * R * 0.17, H * 0.20, math.sin(b) * R * 0.17]) for b in np.arange(q) * 2 * math.pi / q]; N += [(0, 1, 0)] + [(math.cos(b), 0.6, math.sin(b)) for b in np.arange(q) * 2 * math.pi / q]; C += [(0, 0, 1.0, 0.75)] + [(0, 0, 0.86, 0.75)] * q; F += [(k, k + 1 + (i + 1) % q, k + 1 + i) for i in range(q)]
    return V, N, C, F
def flower(o, R, g, col): return petals(np.array(o, float), R, R * 0.72, g, ((8, 1.0, 0.24, 0.20), (8, 0.84, 0.62, 0.17), (5, 0.50, 0.92, 0.13)), col)
def bud(o, R, g, col):
    o = np.array(o, float); V, N, C, F = [], [], [], []; q = 5; a0 = g.uniform(0, 6.28); H = R * 2.4; tip = o + np.array([0.12 * R, H, 0.05 * R])
    for j, (y, k) in enumerate(((0.0, 0.45), (0.34, 1.0), (0.66, 0.66))): V += [o + np.array([math.cos(a0 + i * 1.2566 + 0.63 * (j % 2)) * R * k * 0.62, H * y, math.sin(a0 + i * 1.2566 + 0.63 * (j % 2)) * R * k * 0.62]) for i in range(q)]; N += [(math.cos(a0 + i * 1.2566 + 0.63 * (j % 2)), 0.3 * j - 0.2, math.sin(a0 + i * 1.2566 + 0.63 * (j % 2))) for i in range(q)]; C += [(col, 0.15 + 0.4 * j, (0.72, 0.92, 1.0)[j], 0.5)] * q
    V.append(tip); N.append((0, 1, 0)); C.append((col, 1.0, 1.0, 0.5)); T = len(V) - 1
    for i in range(q):
        n = (i + 1) % q; F += [(i, n, q + i), (n, q + n, q + i), (q + i, q + n, 2 * q + n), (q + i, 2 * q + n, 2 * q + i), (2 * q + i, 2 * q + n, T)]
    return V, N, C, F

# ---- shade in the stones' points: how much of the open air each sees past the others
def shade(V, N, near, K=72, reach=4.0):
    if not near: return np.ones(len(V))
    g = np.random.default_rng(5); R = g.normal(size=(K, 3)); R /= np.linalg.norm(R, axis=1)[:, None]; D = N[:, None] + R[None] * 0.98; D /= np.linalg.norm(D, axis=2)[..., None] + 1e-9; O = V[:, None] + N[:, None] * 0.03; free = np.full(D.shape[:2], reach)
    for p in near:
        A = np.array([n for n, _ in p.pl]); d = np.array([e for _, e in p.pl]); nd = D @ A.T; no = O @ A.T - d; t = -no / np.where(np.abs(nd) < 1e-9, 1e-9, nd); lo = np.where(nd < 0, t, -1e9).max(-1); hi = np.where(nd > 0, t, 1e9).min(-1); hit = (hi > np.maximum(lo, 0)); free = np.where(hit, np.minimum(free, np.maximum(lo, 0)), free)
    return ((free / reach) ** 0.7).mean(1)

S = Mesh(); 
for i, p in enumerate(PIECES):
    f = stone(p.pl, min(0.085, 0.10 * p.r))
    for y in SPLIT: f = split(f, p.t - y)
    near = [q for q in PIECES if q is not p and np.linalg.norm(q.c - p.c) < q.r + p.r + 3.5]
    for q, n, k in f:
        sh = shade(q, n, near); u = (i, 0.0)
        if k == p.it and p.top == 'pool':                                      # a little basin in its top: a rim, a wall, still water with a lily of its own
            c = q.mean(0); a = q; b = c + np.array([0.05 * p.r, 0, -0.04 * p.r]) + (q - c) * (0.72 + 0.07 * np.sin(np.arange(len(q)) * 2.4 + p.seed))[:, None]; dn = np.array([0, -0.10, 0]); L = len(q)
            for j in range(L): m = (j + 1) % L; S.poly([a[j], a[m], b[m], b[j]], [n[0]] * 4, u, [(sh[j], 0, 0, 0)] * 4); w = c - (b[j] + b[m]) / 2; w /= np.linalg.norm(w); S.poly([b[j], b[m], b[m] + dn, b[j] + dn], [w] * 4, u, [(0.55, 0, 0, 0)] * 4)
            S.poly(b + dn * 0.8, [(0, 1, 0)] * L, u, [(1, 0, 0, 1 / 3)] * L); g = np.random.default_rng(p.seed + 9); R = p.r * 0.30
            for j in range(3): a = 2.1 * j + g.uniform(0, 1); o = c + np.array([math.cos(a) * p.r * 0.34, -0.075, math.sin(a) * p.r * 0.34]); V, N, C, F = pad(R * (1, 0.8, 0.62)[j], g, 9); S.tris(np.array(V) + o, N, [(c_[0], c_[1], c_[2], 2 / 3) for c_ in C], F, u)
            V, N, C, F = flower(c + np.array([0.02, -0.03, 0.02]), p.r * 0.34, g, 0.5); S.tris(V, N, [(c_[0], c_[1], c_[2], 1.0) for c_ in C], F, u)
        else: S.poly(q, n, u, [(v, 0, 0, 0) for v in sh])
    if p.top == 'tuft':                                                       # a tuft of soft leaves where a corner is struck off
        g = np.random.default_rng(p.seed + 3)
        for j in range(9):
            a = g.uniform(0, 6.28); o = np.array([p.c[0], p.t - 0.10, p.c[1]]) + np.array([math.cos(a), 0, math.sin(a)]) * p.r * g.uniform(0.05, 0.42); d = np.array([math.cos(a), 0, math.sin(a)]); s = np.array([-d[2], 0, d[0]]); h = g.uniform(0.34, 0.62) * (0.7 + 0.4 * p.r); w = 0.055; V = [o - s * w, o + s * w, o + d * h * 0.22 + [0, h * 0.62, 0] - s * w * 1.25, o + d * h * 0.22 + [0, h * 0.62, 0] + s * w * 1.25, o + d * h * 0.62 + [0, h, 0]]
            S.tris(V, [d * 0.3 + [0, 1, 0]] * 5, [(0.8, 0.0, 0.62, 2 / 3), (0.8, 0.0, 0.62, 2 / 3), (0.8, 0.7, 0.9, 2 / 3), (0.8, 0.7, 0.9, 2 / 3), (0.8, 1.0, 1.0, 2 / 3)], [(0, 1, 2), (1, 3, 2), (2, 3, 4)], u)
nf = S.write(f'{M}/rocks{NAME}.glb')

# ---- the lilies: who they are
g = np.random.default_rng(21); L = Mesh(); home, rad, who = [], [], []
for gi, (k, sx, v, sizes, fl) in enumerate(GROUPS):
    q = []; c = spot(k, sx, v)
    for j, r in enumerate(sizes):                                             # set down one beside the other, the largest first
        best = None
        for _ in range(60):
            if not q: p = c; break
            o = q[g.integers(len(q))]; a = g.uniform(0, 6.28); p = o[0] + np.array([math.cos(a), math.sin(a)]) * (o[1] + r) * g.uniform(1.0, 1.28)
            m = min(np.linalg.norm(p - z) - r - s for z, s in q); e = np.linalg.norm(p - c) + (0 if m > -0.04 * r else 9)
            if best is None or e < best[0]: best = (e, p)
        q.append((best[1] if q else c, r))
    for j, (p, r) in enumerate(q): home.append(p); rad.append(r); who.append((gi, fl[j] if j < len(fl) else ''))
home, rad = np.array(home), np.array(rad); NL = len(home)
for i in range(NL):
    r = rad[i]; f = who[i][1]; u = (i, r); s = 9                               # its soft shadow on the water, then the pad, then what blooms on it
    A = np.arange(s) * 2 * math.pi / s; V = [(0.0, 0.0, 0.0)] + [(math.cos(a) * r * 1.0, 0.0, math.sin(a) * r * 1.0) for a in A] + [(math.cos(a) * r * 1.42, 0.0, math.sin(a) * r * 1.42) for a in A]
    L.tris(V, [(0, 1, 0)] * len(V), [(0, 0, 1, 1)] * (1 + s) + [(0, 0, 0, 1)] * s, [(0, 1 + (j + 1) % s, 1 + j) for j in range(s)] + [q for j in range(s) for q in ((1 + j, 1 + (j + 1) % s, 1 + s + (j + 1) % s), (1 + j, 1 + s + (j + 1) % s, 1 + s + j))], u)
for i in range(NL):
    r = rad[i]; f = who[i][1]; u = (i, r); L.tris(*[(v, n, c, t) for v, n, c, t in [pad(r, g)]][0], u); a = g.uniform(0, 6.28); o = (math.cos(a) * r * 0.30, 0.03, math.sin(a) * r * 0.30)
    for ch in f:
        if ch in 'wcr': L.tris(*flower(o, (0.30 + 0.12 * min(r, 0.8) / 0.8) * (1.15 if ch == 'r' else 1.0), g, {'w': 0.0, 'c': 0.5, 'r': 1.0}[ch]), u)
        if ch in 'bB': a += 2.4; L.tris(*bud((math.cos(a) * r * 0.72, 0.03, math.sin(a) * r * 0.72), 0.15, g, 1.0 if ch == 'B' else 0.2), u)
nl = L.write(f'{M}/lilies{NAME}.glb')

# ---- and where each floats, at every height of the sea: pushed off whatever comes through the water there, a little, and back
Y = np.linspace(LO, HI, NH); home = np.repeat(home[None], NH, 0) + np.stack([DRIFT(w[0], Y) + np.zeros((NH, 2)) for w in who], 1); W = home.copy(); near = [[p for p in PIECES if np.linalg.norm(p.c - h) < p.r + r + 5.0] for h, r in zip(home[NH // 2], rad)]
def push(i, Q):                                                               # the nearest places that are free, for all heights at once
    for _ in range(3):
        for p in near[i]:
            y = np.minimum(Y, p.t - 0.05); A = np.array([(a, b) for a, b, _, _ in p.side]); R = np.array([d - m * y for _, _, m, d in p.side]).T; s = (Q - p.c) @ A.T - R; j = s.argmax(1); w = rad[i] + 0.28 - s[np.arange(NH), j]; Q = Q + A[j] * (np.maximum(w, 0) * (Y < p.t + 0.75))[:, None]
        Q = KEEP(Q, Y, rad[i])
    return Q
for it in range(60):
    if it: W[1:-1] = 0.5 * W[1:-1] + 0.25 * (W[:-2] + W[2:]); W += (home - W) * 0.04
    if it % 2 == 0:
        for l in range(NH):                                                   # the pads keep off one another
            D = W[l][:, None] - W[l][None]; r = np.linalg.norm(D, axis=2) + np.eye(NL) * 99; o = (rad[:, None] + rad[None]) * 0.99 - r; o[o < 0] = 0; W[l] += (D / r[..., None] * (o * 0.5)[..., None]).sum(1)
    for i in range(NL): W[:, i] = push(i, W[:, i])
bad = 0; worst = 9.0; hurt = set()
for i in range(NL):
    for l in range(NH):
        d = min([float(p.dist(W[l, i], Y[l])) for p in near[i]] + [9.0]) - rad[i]; worst = min(worst, d); bad += d < 0.03; hurt.add((who[i][0], GROUPS[who[i][0]][:3])) if d < 0.03 else None
print('on a stone:', sorted(hurt)) if hurt else None; print('lilies', NL, 'nearest to a stone %.2f' % worst, 'touching', bad, 'widest slip %.1f' % np.linalg.norm(W - home, axis=2).max(), 'fastest %.2f a metre' % (np.linalg.norm(np.diff(W, axis=0), axis=2).max() / (Y[1] - Y[0])))
def TAIL():                                                                  # what round.gd must know of a set with heights of its own: LO, HI, APART (beyond this from the middle there is only stone), CLEAR (how far to each side the building's front is kept free of tall stones), POSTS (its parts that no lily is seen before: x, z, half as broad, from which sea, up to which, how far toward the eye); for every stone its reach at its top, how much more each metre down, its group (GROUP); for every lily its group
    r = [LO, HI, APART, CLEAR, len(POSTS)] + [v for p in POSTS for v in p]; assert len(PIECES) <= 24 and len(GROUPS) <= 20 and NL <= 64      # (as many as the shaders have room for)
    for i, p in enumerate(PIECES):
        a = np.linspace(0, 2 * math.pi, 24, endpoint=False); D = np.stack([np.cos(a), np.sin(a)], 1); A = np.array([(x, z) for x, z, _, _ in p.side]); C = D @ A.T; e = [float(np.mean(np.min(np.where(C > 0.05, p.rho(y) / np.maximum(C, 0.05), 99.0), 1))) for y in (p.t - 1.5, p.t - 9.5)]; k = (e[1] - e[0]) / 8; r += [e[0] - 1.5 * k, k, GROUP[i]]
    return np.array(r + [w[0] for w in who], '<f4').tobytes()
PL = np.zeros((len(PIECES), KP + 1, 4), '<f4')
for i, p in enumerate(PIECES):
    PL[i, 0] = (*p.c, p.t, p.fam + 0.99 * (i * 0.618 % 1)); assert len(p.side) <= KP
    for j in range(KP): PL[i, 1 + j] = p.side[j] if j < len(p.side) else p.side[0]
open(f'{M}/rocks{NAME}.bin', 'wb').write(struct.pack('<4i', len(PIECES), KP + 1, NL, NH) + PL.tobytes() + W.astype('<f4').tobytes() + (b'' if APART is None else TAIL())); print('stones', len(PIECES), 'lilies', NL, 'faces in all', nf + nl)
