# rocks.py <models dir> <set file, e.g. tools/rocks_woman.py> [name] : the stones and the water lilies round the great one (or a building). Only numpy; seconds; always the same.
# Writes rocks.glb (stones and ruins of her own pale stone: few planes, soft edges, their shade in their points), lilies.glb (leaves, flowers and buds, each round its own
# middle) and rocks.bin (where each of these floats at every height of the sea: never on a stone, on her, or under her hands).
# AFTER IT: tools/shore.py (the foam finds the stones by the same map as her), then godot --headless --path . --import.
# THE GARDEN IS RIGHT FROM EVERY SIDE BY ITS PLACES ALONE; nothing in it comes or goes as the eye turns. The picture is 10.4 m wide and the sea is clear water only to some 5 m
# behind the axis. So: NEAR things lie within 4.95 m of the middle (never cut by the picture's side, never in the pale air), FAR ones at 9.5 m and more, before the eye only: from
# the side and from behind they are outside the picture. Between the two the water is empty: what lay there would be seen hanging in the pale air behind her.
import sys, json, struct, math, numpy as np
M, SET = sys.argv[1:3]; NAME = '_' + sys.argv[3] if len(sys.argv) > 3 else ''      # (with a name: rocks_name.glb, ...; round.gd make(self, "_name"))
NH = 40; LO, HI = -6.0, 8.6                                                    # at how many heights of the sea the lilies' places are kept, from which to which (a set may say others)
def axes(b): a = math.radians(b); return np.array([math.cos(a), -math.sin(a)]), np.array([math.sin(a), math.cos(a)])      # as seen by an eye at the bearing b (level 1 rests at 45, 135, 225, 315): to the right, toward the eye (x, z)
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
def draw(c, sec, r, turn, bands, top, num, kind=0, cap=True):                 # bands from the top down: (y0, s0, up0, y1, s1, up1, dark, paint); y a number, or one for every point of the section; s: how broad, up: how much its light looks up
    P, N = sec; ca, sa = math.cos(turn), math.sin(turn); R = np.array([[ca, sa], [-sa, ca]]); P = P @ R * r; N = N @ R; k = len(P); V, W, C, F, U = [], [], [], [], []
    for y0, s0, u0, y1, s1, u1, dark, paint in bands:
        o = len(V)
        for y, s, u in ((y0, s0, u0), (y1, s1, u1)):
            y = np.broadcast_to(y, k); V += [(c[0] + p[0] * s, h, c[1] + p[1] * s) for p, h in zip(P, y)]; W += [(n[0] * math.sqrt(1 - u * u), u, n[1] * math.sqrt(1 - u * u)) for n in N]; U += [(num, top - h) for h in y]
        C += [(dark, paint, 0, kind / 3)] * (2 * k)
        for i in range(k): j = (i + 1) % k; F += [(o + i, o + j, o + k + j), (o + i, o + k + j, o + k + i)]
    if cap:
        y0, s0, u0 = bands[0][:3]; y = np.broadcast_to(y0, k); q = np.array([(c[0] + p[0] * s0, h, c[1] + p[1] * s0) for p, h in zip(P, y)]); m = q.mean(0); n = sum(np.cross(q[(i + 1) % k] - m, q[i] - m) for i in range(k)); n = n / np.linalg.norm(n) * (1 if n[1] > 0 else -1); o = len(V)
        V += [m] + list(q); W += [n] * (k + 1); C += [(1, bands[0][7], 0, kind / 3)] * (k + 1); U += [(num, 0.0)] * (k + 1); F += [(o, o + 1 + (i + 1) % k, o + 1 + i) for i in range(k)]
    _w.append((V, W, C, F, U))
def solid(c, r, foot, top): SOLID.append((np.array(c, float), r, foot, top))
def hull(c, n, r, turn, y0, y1, long=1.0): a = turn + np.arange(n) * 2 * math.pi / n; HULL.append((np.array([(math.cos(b), 0, math.sin(b)) for b in a] + [(0, 1, 0), (0, -1, 0)]), np.array([r * (long if n == 4 and i % 2 == 0 else 1) + c[0] * math.cos(b) + c[1] * math.sin(b) for i, b in enumerate(a)] + [y1, -y0])))
HULL = []                                                                     # the same as spaces within planes, for the shade
def cuts(y0, y1, at): return sorted({y0, y1, *[h for t in at for h in (t + 0.05, t + 0.7, t + 1.8) if y1 + 0.05 < h < y0 - 0.05]}, reverse=True)      # where a side is cut, so that the shade by a lower neighbour can lie in its points
def prism(c, top, r, n=6, turn=0.0, foot=-9.9, wide=0.016, soft=0.07, tilt=(0, 0), num=0.0, at=(), long=1.0, e=0.13, kind=0):      # a standing stone: its sides a little aslant, its top's edge planed soft
    sec = gon(n, e, long); ca, sa = math.cos(turn), math.sin(turn); P = sec[0] @ np.array([[ca, sa], [-sa, ca]]) * r; t = top + P @ np.array(tilt); b = soft; s = lambda y: 1 + wide * (top - y) / r
    B = [(t, 1 - b / r, 0.94, t - b * 0.8, 1.0, 0.12, 1, 0)]; Y = cuts(top - b * 0.8, foot, at); B += [(t - b * 0.8 if i == 0 else Y[i], s(Y[i]), 0, Y[i + 1], s(Y[i + 1]), 0, 1, 0) for i in range(len(Y) - 1)]
    draw(c, sec, r, turn, B, top, num, kind); solid(c, r * 1.06 * max(long, 1), foot, top); hull(c, n, r, turn, foot, top, long)
def column(c, top, r, turn=0.0, foot=-9.9, num=0.0, broken=None, drum=1.9, n=14, at=(), base=True, slim=0.012):      # a fluted column of drums: whole, with its plain capital, or broken off aslant
    at = (*at, foot); sec = flute(n); s = lambda y: 1 + slim * (top - y) / r; B = []; t = top
    if broken is None:
        q = r * 1.42; draw(c, gon(4, 0.05), q, turn, [(top, 1 - 0.03 / q, 0.9, top - 0.03, 1, 0.1, 1, 0.5), (top - 0.03, 1, 0, top - 0.20, 1, 0, 1, 0.5), (top - 0.20, 1, -0.95, top - 0.202, 0.80, -0.95, 0.62, 0.5)], top, num, 1); rd = (gon(16, 0.5)[0], gon(16, 0.5)[1]); t = top - 0.42
        draw(c, rd, r, turn, [(top - 0.20, 1.30, -0.35, top - 0.32, 1.10, -0.75, 0.80, 1), (top - 0.32, 1.10, -0.6, t, 0.99, -0.2, 0.72, 1)], top, num, 1, cap=False); y = t
    else:
        ca, sa = math.cos(turn), math.sin(turn); P = sec[0] @ np.array([[ca, sa], [-sa, ca]]) * r; h = top - 0.22 + P @ np.array(broken); B.append((h, 0.95, 0.9, h - 0.04, 1, 0.1, 1, 0)); y = top - 0.6; B.append((h - 0.04, 1, 0, y, s(y), 0, 1, 0))
    if foot > -5: draw(c, (gon(20, 0.5)[0], gon(20, 0.5)[1]), r, turn, [(foot + 0.19, 1.14, 0.9, foot + 0.15, 1.24, 0.3, 1, 1), (foot + 0.15, 1.24, 0.2, foot + 0.05, 1.24, -0.2, 1, 1), (foot + 0.05, 1.24, -0.3, foot - 0.02, 1.18, -0.5, 0.9, 1)], top, num, 1)      # one that stands on a beam: its round base
    j = top - drum * 0.72 if broken is not None else t - drum
    J = []
    while j > foot + 0.4: J.append(j); j -= drum
    for j in J:
        Y = cuts(y, j, at); B += [(Y[i], s(Y[i]), 0, Y[i + 1], s(Y[i + 1]), 0, 1, 0) for i in range(len(Y) - 1)]; B += [(j, s(j), 0, j - 0.03, s(j) * 0.95, 0.4, 0.84, 0), (j - 0.03, s(j) * 0.95, -0.4, j - 0.06, s(j), 0, 0.84, 0)]; y = j - 0.06
    Y = cuts(y, foot, at); B += [(Y[i], s(Y[i]), 0, Y[i + 1], s(Y[i + 1]), 0, 1, 0) for i in range(len(Y) - 1)]
    draw(c, sec, r, turn, B, top, num, 1, cap=broken is not None); solid(c, r * 1.04, foot, top); broken is None and solid(c, r * 1.95, top - 0.45, top); hull(c, 8, r, turn, foot, top if broken is None else top - 0.5)
def slab(c, top, thick, hx, hz, turn, num=0.0, paint=0.0, soft=0.05, kind=1, foot=None):      # a squared stone: a beam, a step (hx along its turn)
    P, N = gon(4, 0.04); Q = P * np.array([hx, hz]); e = soft
    draw(c, (Q, N), 1.0, turn, [(top, 1 - e / min(hx, hz), 0.94, top - e * 0.8, 1, 0.1, 1, paint), (top - e * 0.8, 1, 0, top - thick, 1, 0, 1, paint), (top - thick, 1, -0.98, top - thick - 0.001, 0.02, -0.98, 0.66, paint)], top, num, kind)
    ca, sa = math.cos(turn), math.sin(turn); w = min(hx, hz); m = max(0, max(hx, hz) - w); u = np.array([ca, sa]) if hx > hz else np.array([-sa, ca])
    for t in np.linspace(-m, m, max(1, 1 + round(2 * m / w))): solid(np.array(c) + u * t, w * 1.12, top - thick if foot is None else foot, top)
    A = np.array([(ca, 0, sa), (-ca, 0, -sa), (-sa, 0, ca), (sa, 0, -ca), (0, 1, 0), (0, -1, 0)]); HULL.append((A, np.array([hx, hx, hz, hz, top, thick - top]) + A[:, [0, 2]] @ np.array(c)))
def spot(b, a, o): u, w = by(b); return u * o + w * a                          # on the bearing b: a along the ring (to the right, seen from outside), o out from the middle
def hexes(b, *q):                                                             # a few slender six-sided stones set close: (along, out, top, half as wide)
    T = [t[2] for t in q]
    for n, (a, o, t, r) in enumerate(q): prism(spot(b, a, o), t, r, 6, -math.radians(b) + math.pi / 6, num=1 + (n * 0.618 + 0.2) % 1 * 0.98, at=T, tilt=(0.04 * math.sin(n * 2.1 + b), 0.04 * math.cos(n * 1.3 + b)))
def drift(b, x, v, *q): FAR.extend((w, r, b, x + a, v + c * 2) for w, r, a, c in q)      # a drift of lilies at the picture's foot, for an eye at the bearing b: x to the right, v toward it from LINE; each: what, how large, where in it (the last as seen, up and down the picture: twice as far on the water)
def shade(V, N, K=64, reach=3.2):                                             # how much of the open air each point sees past the stones
    g = np.random.default_rng(5); R = g.normal(size=(K, 3)); R /= np.linalg.norm(R, axis=1)[:, None]; D = N[:, None] + R[None] * 0.98; D /= np.linalg.norm(D, axis=2)[..., None] + 1e-9; O = V[:, None] + N[:, None] * 0.05; free = np.full(D.shape[:2], reach)
    for A, d in HULL:
        nd = D @ A.T; no = O @ A.T - d; t = -no / np.where(np.abs(nd) < 1e-9, 1e-9, nd); lo = np.where(nd < 0, t, -1e9).max(-1); hi = np.where(nd > 0, t, 1e9).min(-1); free = np.where(hi > np.maximum(lo, 0), np.minimum(free, np.maximum(lo, 0)), free)
    return ((free / reach) ** 0.7).mean(1)

FAR = []; NEAR = []                                                          # the lilies: what ('p' a leaf, 'w' 'c' 'r' a flower, white, cream, rose, 'b' 'B' a bud), how large; where (NEAR: a place, which it keeps to; FAR: see drift)
def LINE(Y): return np.maximum(9.8, 0 * Y)                                    # how far toward the eye the drifts at the picture's foot lie, for every height of the sea
exec(open(SET).read())                                                       # the gardener's part: the stones, FAR, NEAR, LINE, KEEP (what the lilies keep away from)

for V, W, C, F, U in _w:
    V, W, C = np.array(V, float), np.array(W, float), np.array(C, float); C[:, 0] *= np.clip((shade(V, W) - 0.10) / 0.72, 0.0, 1.0); S.tris(V, W, C, F, U)
nf = write(f'{M}/rocks{NAME}.glb', stones=S)

# ---- the lilies. Every one is made twice: what lies in the water under and round it (its soft dark touch, its image, the rings), kind 0 and 1, and itself. Points: P round its own middle, UV (which, how large), colour (hue or how far out, along, shade, what: 0 touch, 0.2 image of a leaf, 0.4 image of a petal, 0.6 leaf, 0.8 petal, 1 heart)
WIDE = []; HUES = (0.30, 0.95, 0.55, 0.05, 0.75)                              # how wide each one's notch is (half of it, by its angle); their greens
def leaf(r, g):                                                               # a round leaf, its notch toward +x, its rim at the water: here a hair under it, there curled up a little
    n = 17 if r < 0.3 else 27 if r < 0.7 else 39; w = g.uniform(0.15, 0.24); WIDE.append(w); A = np.linspace(w, 2 * math.pi - w, n); hue = HUES[len(WIDE) % 5]; c, d = g.uniform(1.2, 5.0), g.uniform(0, 6.28); curl = g.uniform(0.01, 0.035) if g.uniform() < 0.45 and r > 0.3 else 0.0; dip = g.uniform(0.02, 0.05); V, N, C = [(0.13 * r, 0.02, 0.0)], [(0, 1, 0)], [(hue, 0.13, 1, 0.6)]
    end = np.minimum(1, np.minimum(A - w, 2 * math.pi - w - A) / 0.22); lip = 1 - 0.16 * (1 - end) ** 2                                        # the notch's two lips, rounded
    H = lambda k: 0.016 + 0.010 * r * np.sin(3 * A + d) * k + curl * r * max(k - 0.72, 0) / 0.28 * np.maximum(np.cos(A - c), 0) ** 2 - dip * k * k * np.maximum(np.cos(A - c - 2.6), 0) ** 1.5
    for k in (0.42, 0.78, 0.93, 1.0):
        q = r * k * (1 + 0.02 * np.sin(2 * A + d) * k) * (lip if k > 0.8 else 1); y = H(k); tilt = -0.5 * curl * np.maximum(np.cos(A - c), 0) ** 2 * (k > 0.9) * 8
        V += [(math.cos(a) * u, h, math.sin(a) * u) for a, u, h in zip(A, q, y)]; N += [(math.cos(a) * t + 0.05 * math.cos(a), 1, math.sin(a) * t + 0.05 * math.sin(a)) for a, t in zip(A, tilt)]; C += [(hue, k, 1, 0.6)] * n
    F = [(0, 1 + i, 2 + i) for i in range(n - 1)] + [q for j in range(3) for i in range(n - 1) for o in (1 + j * n,) for q in ((o + i, o + i + 1, o + i + 1 + n), (o + i, o + i + 1 + n, o + i + n))]
    return np.array(V), np.array(N, float), np.array(C), F
def petal(d, s, R, root, out, up, wide, col, sh, cup):                         # one petal, hollow as a spoon: from its root out and up to its tip
    y = np.array([0, 1.0, 0]); V, N, C = [], [], []
    for u, w in ((0.0, 0.30), (0.34, 0.86), (0.66, 1.0), (0.87, 0.60), (1.0, 0.0)):
        m = d * R * (root + (out - root) * u) + y * R * up * (u ** 1.6 if up > 0.25 else u ** 2.2); q = 1 if w == 0 else 3
        for e in ((0,) if q == 1 else (-1, 0, 1)): V.append(m + s * e * w * wide * R + y * cup * R * w * abs(e)); N.append(y * 0.8 - d * 0.55 * min(up * 1.3, 1) - s * e * 0.55); C.append((col, u, sh * (1.0 if e == 0 else 0.95), 0.8))
    F = [q for j in range(3) for o in (3 * j,) for q in ((o, o + 1, o + 4), (o, o + 4, o + 3), (o + 1, o + 2, o + 5), (o + 1, o + 5, o + 4))] + [(9, 10, 12), (10, 11, 12)]; return V, N, C, F
def bloom(R, g, col, rounds=((8, 1.0, 0.16, 0.235, 0.74, 0.05), (7, 0.80, 0.46, 0.22, 0.90, 0.09), (5, 0.50, 0.66, 0.19, 1.0, 0.10))):      # rounds: how many, how far out, how high the tips, how wide, how light, how hollow
    V, N, C, F = [], [], [], []; a0 = g.uniform(0, 6.28)
    for j, (n, out, up, wide, sh, cup) in enumerate(rounds):
        for i in range(n):
            a = a0 + (i + 0.5 * (j % 2)) * 2 * math.pi / n + g.uniform(-0.06, 0.06); d = np.array([math.cos(a), 0, math.sin(a)]); s = np.array([-d[2], 0, d[0]]); v, m, c, f = petal(d, s, R, 0.06, out * g.uniform(0.94, 1.04), up, wide, col, sh, cup); k = len(V); V += [p + np.array([0, 0.015 + 0.02 * j, 0]) for p in v]; N += m; C += c; F += [tuple(q + k for q in t) for t in f]
    k = len(V); q = 7; V += [np.array([0, R * 0.30, 0])] + [np.array([math.cos(b) * R * 0.15, R * 0.17, math.sin(b) * R * 0.15]) for b in np.arange(q) * 2 * math.pi / q]; N += [(0, 1, 0)] + [(math.cos(b), 0.6, math.sin(b)) for b in np.arange(q) * 2 * math.pi / q]; C += [(0, 0, 1, 1)] + [(0, 0, 0.88, 1)] * q; F += [(k, k + 1 + (i + 1) % q, k + 1 + i) for i in range(q)]; return np.array(V), np.array(N, float), np.array(C), F
def bud(R, g, col): return bloom(R, g, col, ((5, 0.30, 0.95, 0.30, 0.80, -0.02), (4, 0.20, 1.25, 0.26, 1.0, -0.02)))
g = np.random.default_rng(21); L = Mesh(); ALL = [(*q[:2], None, np.array(q[2], float)) for q in NEAR] + [(q[0], q[1], q[2], np.array(q[3:5], float)) for q in FAR]; NL = len(ALL); made = []
for what, r, *_ in ALL: made.append(leaf(r, g) if what == 'p' else bloom(r, g, {'w': 0.0, 'c': 0.5, 'r': 1.0}[what]) if what in 'wcr' else bud(r, g, 1.0 if what == 'B' else 0.2))
WIDE = iter(WIDE)
for i, (what, r, *_) in enumerate(ALL):                                       # its touch, on the water: from its middle (it is seen in the notch, and as wide as that: its second number) out to where its last ring goes
    n = 18 if r < 0.3 else 30; A = np.arange(n) * 2 * math.pi / n; O = (r * 0.55 if what in 'bB' else r); V, C = [], []; w = next(WIDE) if what == 'p' else 0
    for d in (-0.95 * O, 0.0, 0.10, 0.62): V += [(math.cos(a) * (O + d), 0.0, math.sin(a) * (O + d)) for a in A]; C += [((d + 0.4) / 1.6 if d >= 0 else 0.0, w * 2, 0, 0)] * n
    L.tris(V, [(0, 1, 0)] * len(V), C, [q for j in range(3) for k in range(n) for o in (j * n,) for q in ((o + k, o + (k + 1) % n, o + n + (k + 1) % n), (o + k, o + n + (k + 1) % n, o + n + k))], (i, O))
for i, (what, r, *_) in enumerate(ALL):
    if what == 'p': continue
    V, N, C, F = made[i]; C = C.copy(); C[:, 3] = 0.4; V = V * np.array([1, -1, 1]); L.tris(V, N * np.array([1, -1, 1]), C, F, (i, r))
T = L; L = Mesh()
for i, (what, r, *_) in enumerate(ALL): V, N, C, F = made[i]; L.tris(V, N, C, F, (i, r))
nl = write(f'{M}/lilies{NAME}.glb', touch=T, lilies=L)

# ---- and where each floats, at every height of the sea. The drifts at the foot keep their form; those near her are pushed off whatever comes through the water there, a little, and back
Y = np.linspace(LO, HI, NH); W = np.zeros((NH, NL, 2)); rad = np.array([q[1] * (0.55 if q[0] in 'bB' else 1) for q in ALL]); nn = len(NEAR)
for i, (what, r, k, p) in enumerate(ALL):
    if k is None: W[:, i] = p
    else: R, T = axes(k); W[:, i] = R * p[0] + T * (LINE(Y) + p[1])[:, None]
home = W.copy()
def push(i, Q):                                                               # the nearest places that are free, for all heights at once
    for _ in range(3):
        for c, r, a, b in SOLID:
            w = Q - c; l = np.maximum(np.linalg.norm(w, axis=1), 1e-6); Q = Q + w / l[:, None] * (np.maximum(r + 0.016 * np.maximum(b - Y, 0) + rad[i] + 0.16 - l, 0) * np.clip((b + 0.9 - Y) / 0.6, 0, 1) * (Y > a - 0.5))[:, None]
        Q = KEEP(Q, Y, rad[i]); l = np.linalg.norm(Q, axis=1); Q = Q * np.minimum(1, (4.98 - rad[i]) / np.maximum(l, 1e-6))[:, None]
    return Q
for it in range(80):
    if it: W[1:-1, :nn] = 0.5 * W[1:-1, :nn] + 0.25 * (W[:-2, :nn] + W[2:, :nn]); W[:, :nn] += (home[:, :nn] - W[:, :nn]) * 0.04
    for _ in range(3):
        D = W[:, :nn, None] - W[:, None, :nn]; r = np.linalg.norm(D, axis=3) + np.eye(nn) * 99; W[:, :nn] += (D / np.maximum(r, 1e-6)[..., None] * (np.maximum(rad[:nn, None] + rad[None, :nn] + 0.06 - r, 0) * 0.5)[..., None]).sum(2)
        for i in range(nn): W[:, i] = push(i, W[:, i])
bad = {}
for i in range(nn):
    k = np.linalg.norm(KEEP(W[:, i].copy(), Y, rad[i]) - W[:, i], axis=1)
    for l in range(NH):
        d = 0.30 - k[l] if k[l] > 0.30 else min([np.linalg.norm(W[l, i] - c) - r - 0.016 * max(b - Y[l], 0) - rad[i] for c, r, a, b in SOLID if a - 0.3 < Y[l] < b + 0.1] + [9.0])
        if d < 0.02 or np.linalg.norm(W[l, i]) + rad[i] > 5.02: bad.setdefault(i, []).append((round(float(Y[l]), 1), round(float(d), 2)))
print('lilies', NL, 'near', nn, 'widest slip %.1f' % np.linalg.norm(W - home, axis=2)[:, :nn].max(initial=0), 'fastest %.2f a metre' % (np.linalg.norm(np.diff(W, axis=0), axis=2).max() / (Y[1] - Y[0])))
for i in bad: print('  in the way of a stone, or beyond the picture:', i, NEAR[i], bad[i][:4], len(bad[i]))
for i in range(NL):
    for j in range(i):
        d = np.linalg.norm(W[:, i] - W[:, j], axis=1) - rad[i] - rad[j]
        if d.min() < 0.0: print('  two of them lie over each other:', ALL[j], ALL[i], 'by %.2f with the sea at %.1f' % (-d.min(), Y[d.argmin()]))
open(f'{M}/rocks{NAME}.bin', 'wb').write(struct.pack('<2i2f', NL, NH, LO, HI) + W.astype('<f4').tobytes()); print('faces in all', nf + nl)
