# rocks.py <models dir> <set file, e.g. tools/rocks_woman.py> [name] : the stones and ruins round the great one (or a building). Only numpy; seconds; always the same.
# Writes rocks.glb: stones and ruins of her own pale stone, few planes, soft edges, their shade in their points.
# AFTER IT: tools/shore.py (the foam finds the stones by the same map as her), then godot --headless --path . --import.
# STEADY: every one stands on the sea's floor, in its one place, and is drawn whole from every side and at every height of the sea. Nothing fades, comes or goes as the eye turns: only the water covers it.
# The picture is 10.4 m wide: what lies within 4.95 m of the middle is never cut by the picture's side. (There were water lilies: over the drowned walls they seemed to fly, and faded out there they came and went. The owner, 26/12: "annoying; it wants steadier things".)
import sys, json, struct, math, numpy as np
M, SET = sys.argv[1:3]; NAME = '_' + sys.argv[3] if len(sys.argv) > 3 else ''      # (with a name: rocks_name.glb, ...; round.gd make(self, "_name"))
def by(b): a = math.radians(b); return np.array([math.sin(a), math.cos(a)]), np.array([math.cos(a), -math.sin(a)])      # a bearing (0 +z, 90 +x): outward, and to the right as one looks at it from outside

# ---- the meshes
class Mesh:
    def __init__(s): s.P, s.N, s.U, s.C, s.F, s.n = [], [], [], [], [], 0
    def tris(s, V, N, C, F, U): k = len(V); s.P += list(V); s.N += list(N); s.U += [U] * k if np.ndim(U) == 1 else list(U); s.C += list(C) if np.ndim(C) == 2 else [C] * k; s.F += [tuple(int(i) + s.n for i in f) for f in F]; s.n += k
    def arrays(s):
        P, N, U, C, F = np.array(s.P, '<f4'), np.array(s.N, float), np.array(s.U, '<f4'), np.array(s.C, float), np.array(s.F, int)
        a, b, c = P[F[:, 0]], P[F[:, 1]], P[F[:, 2]]; g = np.cross(b - a, c - a); f = (g * N[F].sum(1)).sum(-1) < 0; F[f] = F[f][:, ::-1]; F = F[np.linalg.norm(g, axis=1) > 1e-7]
        K = np.concatenate([np.round(P * 2000), np.round(N * 500), np.round(U * 1000), np.round(C * 255)], 1).astype(int); _, ix, inv = np.unique(K, axis=0, return_index=True, return_inverse=True); inv = inv.reshape(-1); P, N, U, C, F = P[ix], N[ix], U[ix], C[ix], inv[F]; assert len(P) < 65536
        return ((P, 5126, 'VEC3', 34962, 0), ((N / np.linalg.norm(N, axis=1)[:, None]).astype('<f4'), 5126, 'VEC3', 34962, 0), (U, 5126, 'VEC2', 34962, 0), (np.round(np.clip(C, 0, 1) * 255).astype('u1'), 5121, 'VEC4', 34962, 1), (F.astype('<u2'), 5123, 'SCALAR', 34963, 0))
def write(path, **parts):
    blob, V, A, G, nf, np_ = b'', [], [], [], 0, 0
    for name, m in parts.items():
        o = len(A)
        for d, comp, typ, tgt, nm in m.arrays():
            b = d.tobytes(); V.append(dict(buffer=0, byteOffset=len(blob), byteLength=len(b), target=tgt)); blob += b + b'\0' * (-len(b) % 4); q = dict(bufferView=len(V) - 1, componentType=comp, count=d.size if typ == 'SCALAR' else len(d), type=typ)
            if nm: q['normalized'] = True
            if len(A) == o: q['min'] = d.min(0).tolist(); q['max'] = d.max(0).tolist(); np_ += len(d)
            A.append(q)
        nf += d.size // 3; G.append(dict(name=name, primitives=[dict(attributes=dict(POSITION=o, NORMAL=o + 1, TEXCOORD_0=o + 2, COLOR_0=o + 3), indices=o + 4)]))
    g = json.dumps(dict(asset=dict(version='2.0'), scene=0, scenes=[dict(nodes=list(range(len(G))))], nodes=[dict(mesh=i, name=q['name']) for i, q in enumerate(G)], meshes=G, accessors=A, bufferViews=V, buffers=[dict(byteLength=len(blob))])).encode(); g += b' ' * (-len(g) % 4)
    open(path, 'wb').write(struct.pack('<III', 0x46546C67, 2, 28 + len(g) + len(blob)) + struct.pack('<II', len(g), 0x4E4F534A) + g + struct.pack('<II', len(blob), 0x004E4942) + blob); print(path, np_, 'points', nf, 'faces', (28 + len(g) + len(blob)) // 1000, 'KB'); return nf

# ---- a stone: a section seen from above, drawn down through bands. Every point: P, N, UV (a number of its own, how far under its own top), colour (shade, what it is painted under the water, -, kind)
S = Mesh(); SOLID = []; _w = []                                              # SOLID: what is in the way, as upright rounds: middle, reach, foot, top
def gon(n, e=0.13, long=1.0):                                                # n flat sides at 1 from the middle, each corner cut by e, the light turning softly over the cut
    P, N = [], []; h = math.tan(math.pi / n)
    for i in range(n): a = i * 2 * math.pi / n; d, t = np.array([math.cos(a), math.sin(a)]), np.array([-math.sin(a), math.cos(a)]); P += [d - t * h * (1 - e), d + t * h * (1 - e)]; N += [d, d]
    P, N = np.array(P), np.array(N); P[:, 0] *= long; return P, N
def flute(n=14, k=0.13):                                                     # a column's: shallow hollows between sharp ridges
    P, N = [], []
    for i in range(n):
        for u, r, w in ((0, 1, 0.62), (0.5, 1 - k, 0), (1, 1, -0.62)): a = (i + u) * 2 * math.pi / n; b = a + w; P.append((math.cos(a) * r, math.sin(a) * r)); N.append((math.cos(b), math.sin(b)))
    return np.array(P), np.array(N)
def draw(c, sec, r, turn, bands, top, num, kind=0, cap=True, low=0.0):                 # bands from the top down: (y0, s0, up0, y1, s1, up1, dark, paint); y a number, or one for every point of the section; s: how broad, up: how much its light looks up
    P, N = sec; ca, sa = math.cos(turn), math.sin(turn); R = np.array([[ca, sa], [-sa, ca]]); P = P @ R * r; N = N @ R; k = len(P); V, W, C, F, U = [], [], [], [], []
    for y0, s0, u0, y1, s1, u1, dark, paint in bands:
        o = len(V)
        for y, s, u in ((y0, s0, u0), (y1, s1, u1)):
            y = np.broadcast_to(y, k); V += [(c[0] + p[0] * s, h, c[1] + p[1] * s) for p, h in zip(P, y)]; W += [(n[0] * math.sqrt(1 - u * u), u, n[1] * math.sqrt(1 - u * u)) for n in N]; U += [(num, top - h) for h in y]
        C += [(dark, paint, 0, kind / 3)] * (2 * k)
        for i in range(k): j = (i + 1) % k; F += [(o + i, o + j, o + k + j), (o + i, o + k + j, o + k + i)]
    if cap:
        y0, s0, u0 = bands[0][:3]; y = np.broadcast_to(y0, k); q = np.array([(c[0] + p[0] * s0, h, c[1] + p[1] * s0) for p, h in zip(P, y)]); m = q.mean(0); n = sum(np.cross(q[(i + 1) % k] - m, q[i] - m) for i in range(k)); n = n / np.linalg.norm(n) * (1 if n[1] > 0 else -1); o = len(V)
        V += [m] + list(q); W += [n] * (k + 1); C += [(1, bands[0][7], 0, kind / 3)] * (k + 1); U += [(num, low)] * (k + 1); F += [(o, o + 1 + (i + 1) % k, o + 1 + i) for i in range(k)]
    _w.append((V, W, C, F, U))
def solid(c, r, foot, top): SOLID.append((np.array(c, float), r, foot, top))
def hull(c, n, r, turn, y0, y1, long=1.0): a = turn + np.arange(n) * 2 * math.pi / n; HULL.append((np.array([(math.cos(b), 0, math.sin(b)) for b in a] + [(0, 1, 0), (0, -1, 0)]), np.array([r * (long if n == 4 and i % 2 == 0 else 1) + c[0] * math.cos(b) + c[1] * math.sin(b) for i, b in enumerate(a)] + [y1, -y0])))
HULL = []                                                                     # the same as spaces within planes, for the shade
def cuts(y0, y1, at): return sorted({y0, y1, *[h for t in at for h in (t + 0.05, t + 0.7, t + 1.8) if y1 + 0.05 < h < y0 - 0.05]}, reverse=True)      # where a side is cut, so that the shade by a lower neighbour can lie in its points
def prism(c, top, r, n=6, turn=0.0, foot=-9.9, wide=0.016, soft=0.07, tilt=(0, 0), num=0.0, at=(), long=1.0, e=0.13, kind=0):      # a standing stone: its sides a little aslant, its top's edge planed soft
    sec = gon(n, e, long); ca, sa = math.cos(turn), math.sin(turn); P = sec[0] @ np.array([[ca, sa], [-sa, ca]]) * r; t = top + P @ np.array(tilt); b = soft; s = lambda y: 1 + wide * (top - y) / r
    B = [(t, 1 - b / r, 0.94, t - b * 0.8, 1.0, 0.12, 1, 0)]; Y = cuts(top - b * 0.8, foot, at); B += [(t - b * 0.8 if i == 0 else Y[i], s(Y[i]), 0, Y[i + 1], s(Y[i + 1]), 0, 1, 0) for i in range(len(Y) - 1)]
    draw(c, sec, r, turn, B, top, num, kind); solid(c, r * 1.06 * max(long, 1), foot, top); hull(c, n, r, turn, foot, top, long)
def column(c, top, r, turn=0.0, foot=-9.9, num=0.0, broken=None, drum=1.9, n=14, at=(), base=True, slim=0.012, crown=0.0):      # a fluted column of drums: whole, with its plain capital, or broken off aslant (crown: so much taller it once was: its colour goes by that, so that a stump is of one piece with the whole ones)
    at = (*at, foot); sec = flute(n); s = lambda y: 1 + slim * (top - y) / r; B = []; t = top
    if broken is None:
        q = r * 1.42; draw(c, gon(4, 0.05), q, turn, [(top, 1 - 0.03 / q, 0.9, top - 0.03, 1, 0.1, 1, 0.5), (top - 0.03, 1, 0, top - 0.20, 1, 0, 1, 0.5), (top - 0.20, 1, -0.95, top - 0.202, 0.80, -0.95, 0.62, 0.5)], top, num, 1); rd = (gon(16, 0.5)[0], gon(16, 0.5)[1]); t = top - 0.42
        draw(c, rd, r, turn, [(top - 0.20, 1.30, -0.35, top - 0.32, 1.10, -0.75, 0.80, 1), (top - 0.32, 1.10, -0.6, t, 0.99, -0.2, 0.72, 1)], top, num, 1, cap=False); y = t
    else:
        ca, sa = math.cos(turn), math.sin(turn); P = sec[0] @ np.array([[ca, sa], [-sa, ca]]) * r; h = top - 0.22 + P @ np.array(broken); B.append((h, 0.95, 0.9, h - 0.04, 1, 0.1, 1, 0)); y = top - 0.6; B.append((h - 0.04, 1, 0, y, s(y), 0, 1, 0))
    if base and foot > -5: draw(c, (gon(20, 0.5)[0], gon(20, 0.5)[1]), r, turn, [(foot + 0.19, 1.14, 0.9, foot + 0.15, 1.24, 0.3, 1, 1), (foot + 0.15, 1.24, 0.2, foot + 0.05, 1.24, -0.2, 1, 1), (foot + 0.05, 1.24, -0.3, foot - 0.02, 1.18, -0.5, 0.9, 1)], top, num, 1)      # one that stands on a beam: its round base
    j = top - drum * 0.72 if broken is not None else t - drum
    J = []
    while j > foot + 0.4: J.append(j); j -= drum
    for j in J:
        Y = cuts(y, j, at); B += [(Y[i], s(Y[i]), 0, Y[i + 1], s(Y[i + 1]), 0, 1, 0) for i in range(len(Y) - 1)]; B += [(j, s(j), 0, j - 0.03, s(j) * 0.95, 0.4, 0.84, 0), (j - 0.03, s(j) * 0.95, -0.4, j - 0.06, s(j), 0, 0.84, 0)]; y = j - 0.06
    Y = cuts(y, foot, at); B += [(Y[i], s(Y[i]), 0, Y[i + 1], s(Y[i + 1]), 0, 1, 0) for i in range(len(Y) - 1)]
    draw(c, sec, r, turn, B, top + crown, num, 1, cap=broken is not None, low=crown); solid(c, r * 1.04, foot, top); broken is None and solid(c, r * 1.95, top - 0.45, top); hull(c, 8, r, turn, foot, top if broken is None else top - 0.5)
def slab(c, top, thick, hx, hz, turn, num=0.0, paint=0.0, soft=0.05, kind=1, foot=None):      # a squared stone: a beam, a step (hx along its turn)
    P, N = gon(4, 0.04); Q = P * np.array([hx, hz]); e = soft
    draw(c, (Q, N), 1.0, turn, [(top, 1 - e / min(hx, hz), 0.94, top - e * 0.8, 1, 0.1, 1, paint), (top - e * 0.8, 1, 0, top - thick, 1, 0, 1, paint), (top - thick, 1, -0.98, top - thick - 0.001, 0.02, -0.98, 0.66, paint)], top, num, kind)
    ca, sa = math.cos(turn), math.sin(turn); w = min(hx, hz); m = max(0, max(hx, hz) - w); u = np.array([ca, sa]) if hx > hz else np.array([-sa, ca])
    for t in np.linspace(-m, m, max(1, 1 + round(2 * m / w))): solid(np.array(c) + u * t, w * 1.12, top - thick if foot is None else foot, top)
    A = np.array([(ca, 0, sa), (-ca, 0, -sa), (-sa, 0, ca), (sa, 0, -ca), (0, 1, 0), (0, -1, 0)]); HULL.append((A, np.array([hx, hx, hz, hz, top, thick - top]) + A[:, [0, 2]] @ np.array(c)))
STEP = 2 / 3                                                                  # (its kind: evenly lit all round, no shade in its points)
def step(top, out, inn, foot, soft=0.06, n=72):                    # a round step, its middle the axis the eye goes round: the same from every side. Its top from inn to out, its two sides down to foot
    a = np.arange(n) * 2 * math.pi / n; D = np.stack([np.cos(a), np.sin(a)], 1); h = top - soft * 0.8
    for y0, r0, u0, y1, r1, u1, o, dark in ((top, inn + soft, 1.0, top, out - soft, 1.0, 1, 1), (top, out - soft, 0.94, h, out, 0.12, 1, 1), (h, out, 0.0, foot, out, 0.0, 1, 0.9), (top, inn + soft, 0.94, h, inn, 0.12, -1, 1), (h, inn, 0.0, foot, inn, 0.0, -1, 0.9)):
        V, W = [], []
        for y, r, u in ((y0, r0, u0), (y1, r1, u1)): V += [(d[0] * r, y, d[1] * r) for d in D]; W += [(o * d[0] * math.sqrt(1 - u * u), u, o * d[1] * math.sqrt(1 - u * u)) for d in D]
        F = [f for i in range(n) for j in [(i + 1) % n] for f in ((i, j, n + j), (i, n + j, n + i))]; _w.append((V, W, [(dark, 0, 0, STEP)] * (2 * n), F, [(0.5, top - v[1]) for v in V]))
    for i in range(12): b = (i + 0.5) * math.pi / 6; c, w = math.cos(b), math.sin(b); r = (out + inn) / 2; A = np.array([(c, 0, w), (-c, 0, -w), (-w, 0, c), (w, 0, -c), (0, 1, 0), (0, -1, 0)]); HULL.append((A, np.array([out, -inn, r * 0.27, r * 0.27, top, -foot])))
class lay:                                                                    # what is made within it (about 0, 0, its top where it was cut) is laid down: turned over by R, set at c;  with lay(over(...), (x, y, z)): column(...)
    def __init__(s, R, c, crown=0.0): s.R, s.c, s.k = np.array(R, float), np.array(c, float), crown
    def __enter__(s): s.w, s.h, s.s = len(_w), len(HULL), len(SOLID)
    def __exit__(s, *_):
        for i in range(s.w, len(_w)): V, W, C, F, U = _w[i]; V = np.array(V, float) @ s.R.T + s.c; _w[i] = (V, np.array(W, float) @ s.R.T, C, F, U)
        t = max(V[:, 1].max() for V, *_ in _w[s.w:])
        for i in range(s.w, len(_w)): V, W, C, F, U = _w[i]; _w[i] = (V, W, C, F, [(u[0], t + s.k - v[1]) for u, v in zip(U, V)])
        for i in range(s.h, len(HULL)): A, d = HULL[i]; A = A @ s.R.T; HULL[i] = (A, d + A @ s.c)
        del SOLID[s.s:]
def over(b, tilt, roll=0.0):                                                  # its up led down toward the bearing b by tilt (degrees; 90 lies flat), rolled about itself
    b, t, r = map(math.radians, (b, tilt, roll)); f = np.array([math.sin(b), 0, math.cos(b)]); q = np.array([math.cos(b), 0, -math.sin(b)]); y = np.array([0, 1.0, 0]); up = y * math.cos(t) + f * math.sin(t); fw = f * math.cos(t) - y * math.sin(t); return np.stack([q * math.cos(r) + fw * math.sin(r), up, fw * math.cos(r) - q * math.sin(r)], 1)
def spot(b, a, o): u, w = by(b); return u * o + w * a                          # on the bearing b: a along the ring (to the right, seen from outside), o out from the middle
def hexes(b, *q):                                                             # a few slender six-sided stones set close: (along, out, top, half as wide)
    T = [t[2] for t in q]
    for n, (a, o, t, r) in enumerate(q): prism(spot(b, a, o), t, r, 6, -math.radians(b) + math.pi / 6, num=1 + (n * 0.618 + 0.2) % 1 * 0.98, at=T, tilt=(0.04 * math.sin(n * 2.1 + b), 0.04 * math.cos(n * 1.3 + b)))
def shade(V, N, K=64, reach=3.2):                                             # how much of the open air each point sees past the stones
    g = np.random.default_rng(5); R = g.normal(size=(K, 3)); R /= np.linalg.norm(R, axis=1)[:, None]; D = N[:, None] + R[None] * 0.98; D /= np.linalg.norm(D, axis=2)[..., None] + 1e-9; O = V[:, None] + N[:, None] * 0.05; free = np.full(D.shape[:2], reach)
    for A, d in HULL:
        nd = D @ A.T; no = O @ A.T - d; t = -no / np.where(np.abs(nd) < 1e-9, 1e-9, nd); lo = np.where(nd < 0, t, -1e9).max(-1); hi = np.where(nd > 0, t, 1e9).min(-1); free = np.where(hi > np.maximum(lo, 0), np.minimum(free, np.maximum(lo, 0)), free)
    return ((free / reach) ** 0.7).mean(1)

exec(open(SET).read())                                                       # the gardener's part: the stones

for V, W, C, F, U in _w:
    V, W, C = np.array(V, float), np.array(W, float), np.array(C, float); C[:, 0] *= 1 if C[0, 3] == STEP else np.clip((shade(V, W) - 0.10) / 0.72, 0.0, 1.0); S.tris(V, W, C, F, U)
nf = write(f'{M}/rocks{NAME}.glb', stones=S)
