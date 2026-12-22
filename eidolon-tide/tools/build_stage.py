"""What is built on her, and where everything stands: the temple on her shoulder with its stair and landing, the terrace and
the little columns on her forearm, the islet on her crown; the path of her hand; the eye's places. Everything is found on the
sculpted body by rays, so another body only needs this run again.
usage: python build_stage.py <body.ply (normalised, front +z)> <out dir>"""
import sys, json, math, numpy as np, trimesh
SRC, OUT = sys.argv[1], sys.argv[2]
H = 40.0                                                    # her height, metres
m = trimesh.load(SRC, process=False); lo, hi = m.bounds; K = H / (hi[1] - lo[1]); Y0 = lo[1]
R = m.ray
W = lambda p: np.array([p[0] * K, (p[1] - Y0) * K, p[2] * K])           # normalised -> the stage
def down(x, z, y0=1.2):
    p, i, _ = R.intersects_location([[x, y0, z]], [[0, -1, 0]], multiple_hits=False); return float(p[0][1]) if len(p) else None
def front(x, y):
    p, i, _ = R.intersects_location([[x, y, 1.2]], [[0, 0, -1]], multiple_hits=False); return float(p[0][2]) if len(p) else None
parts, ledge, rnd = [], [], np.random.default_rng(5)
def rot(yaw=0.0, pitch=0.0, roll=0.0):
    return trimesh.transformations.euler_matrix(pitch, yaw, roll, 'rxyz')
def add(g, at, yaw=0.0, pitch=0.0, roll=0.0, shade=1.0, to=None):
    g = g.copy(); g.apply_transform(rot(yaw, pitch, roll)); g.apply_translation(at); g.unmerge_vertices()
    g.visual = trimesh.visual.ColorVisuals(g, vertex_colors=np.tile(np.array([int(205 * shade), int(198 * shade), int(206 * shade), 255], np.uint8), (len(g.vertices), 1))); (parts if to is None else to).append(g)
def slab(l, h, w, c=0.09, jitter=0.0):
    """a block with eased edges: l along x, h up, w along z; its top at y = 0"""
    a = []
    for sy, e in ((0, c), (-c, 0), (-h + c, 0), (-h, c)):
        x, z = l / 2 - e, w / 2 - e; q = c * 0.9
        for px, pz in ((x - q, z), (x, z - q), (x, -z + q), (x - q, -z), (-x + q, -z), (-x, -z + q), (-x, z - q), (-x + q, z)): a.append((px, sy, pz))
    v = np.array(a, float)
    if jitter: v[:, [0, 2]] += rnd.normal(0, jitter, (len(v), 2)); v[:8, 1] += 0
    f = []
    for k in range(3):
        for i in range(8):
            j = (i + 1) % 8; p, q, r, s = k * 8 + i, k * 8 + j, (k + 1) * 8 + j, (k + 1) * 8 + i; f += [(p, s, r), (p, r, q)]
    f += [(0, i, i + 1) for i in range(1, 7)] + [(24, 24 + i + 1, 24 + i) for i in range(1, 7)]
    g = trimesh.Trimesh(v, f, process=False); g.fix_normals(); return g
def column(h, r, broken=False, n=14):
    """a drum base, a shaft that swells a little, a plain capital"""
    prof = [(r * 1.42, 0), (r * 1.42, r * 0.35), (r * 1.15, r * 0.55), (r * 1.0, r * 0.7), (r * 0.98, h * 0.4), (r * 0.84, h - r * 1.1)]
    if not broken: prof += [(r * 1.2, h - r * 0.62), (r * 1.2, h - r * 0.5)]
    v, f = [], []
    for k, (rr, y) in enumerate(prof):
        for i in range(n):
            t = 2 * math.pi * i / n; yy = y + (rnd.uniform(-0.5, 0.3) * r if broken and k == len(prof) - 1 else 0); v.append((rr * math.cos(t), yy, rr * math.sin(t)))
    for k in range(len(prof) - 1):
        for i in range(n):
            j = (i + 1) % n; a, b, c, d = k * n + i, k * n + j, (k + 1) * n + j, (k + 1) * n + i; f += [(a, d, c), (a, c, b)]
    t = len(v); v.append((0, prof[-1][1], 0)); b = (len(prof) - 1) * n; f += [(t, b + (i + 1) % n, b + i) for i in range(n)]
    g = trimesh.Trimesh(v, f, process=False); g.fix_normals(); out = [g]
    if not broken: a = slab(r * 2.7, r * 0.5, r * 2.7, 0.03); a.apply_translation([0, h, 0]); out.append(a)
    return trimesh.util.concatenate(out)

# ---- her forearm: from the elbow to the hand, on the picture's left, lying across her lap
EL, HA = np.array([-0.342, 0.142]), np.array([-0.105, 0.455])                 # (x, z) on the body
line = []
for t in np.linspace(0, 1, 26):
    x, z = EL + (HA - EL) * t; best = None
    for dx in np.linspace(-0.05, 0.05, 11):                                # (the top of the arm across its length)
        n = np.array([HA[1] - EL[1], -(HA[0] - EL[0])]); n /= np.linalg.norm(n); q = (x + n[0] * dx, z + n[1] * dx); y = down(q[0], q[1], -0.10)
        if y is not None and (best is None or y > best[1]): best = (q, y)
    if best: line.append((best[0][0], best[1], best[0][1]))
line = np.array(line); ang = math.atan2(-(HA[1] - EL[1]), HA[0] - EL[0])                 # (yaw that lays +x along the arm)
hy = [down(HA[0] + dx, HA[1] + dz, -0.10) or -9 for dx in (-.05, 0, .05) for dz in (-.05, 0, .05)]; ty = max(max(hy), line[-6:, 1].max()) + 0.012
TER = W((HA[0] - 0.012, ty, HA[1] - 0.012)); add(slab(6.4, 1.5, 3.3, 0.14, 0.03), TER, ang); add(slab(4.6, 1.3, 2.2, 0.12, 0.03), TER + [0, -1.1, 0], ang)
along = np.array([math.cos(-ang), 0, math.sin(-ang)])
for t in (0.20, 0.31, 0.42, 0.53, 0.64):
    p = line[int(t * (len(line) - 1))]; b = rnd.random() < 0.0; h = 3.0; q = W(p); add(slab(1.3, 0.9, 1.3, 0.07), q + [0, 0.30, 0], ang); add(column(h, 0.32), q + [0, 0.28, 0], ang + rnd.uniform(-.2, .2), rnd.uniform(-.02, .02), rnd.uniform(-.02, .02))

# ---- the landing before her shoulder, the stair, the temple
LX = -0.205; ly = 0.10; lz = max(front(LX + dx, ly + dy) or -1 for dx in (-.05, 0, .05) for dy in (-.05, 0, .04)) + 0.058
LAN = W((LX, ly, lz)); add(slab(3.0, 0.7, 2.7, 0.10, 0.03), LAN, 0); add(slab(2.4, 0.8, 5.0, 0.10), LAN + [0, -0.62, -1.6], 0); add(slab(1.8, 0.9, 4.6, 0.10), LAN + [0, -1.35, -1.9], 0); add(slab(1.2, 0.9, 4.2, 0.10), LAN + [0, -2.15, -2.1], 0)
TX, TZ = -0.325, -0.05; sy = max(down(TX + dx, TZ + dz) or -9 for dx in (-.06, 0, .06) for dz in (-.02, .05, .09)); sy = min(sy, 0.36) + 0.02
TEM = W((TX, sy, TZ)); tw, td, th = 3.8, 4.2, 2.9
add(slab(tw + 0.9, 2.2, td + 0.9, 0.12), TEM, 0); add(slab(tw + 0.5, 0.35, td + 0.5, 0.08), TEM + [0, 0.35, 0], 0); FL = TEM[1] + 0.35
for x in (-1, -0.33, 0.33, 1):
    for z in (1, -1): add(column(th, 0.22), [TEM[0] + x * tw * 0.42, FL, TEM[2] + z * td * 0.42])
for z in (-0.36, 0.32):
    for x in (-1, 1): add(column(th, 0.22), [TEM[0] + x * tw * 0.42, FL, TEM[2] + z * td * 0.42])
add(slab(tw * 0.62, th, td * 0.50, 0.05), [TEM[0], FL + th, TEM[2] - 0.55], 0, shade=0.8)                     # the room within
add(slab(tw * 1.02, 0.45, td * 1.02, 0.06), [TEM[0], FL + th + 0.45, TEM[2]]); add(slab(tw * 1.12, 0.22, td * 1.10, 0.05), [TEM[0], FL + th + 0.66, TEM[2]])
rf = 1.15; x1, z1 = tw * 0.57, td * 0.56; v = np.array([(-x1, 0, z1), (x1, 0, z1), (0, rf, z1), (-x1, 0, -z1), (x1, 0, -z1), (0, rf, -z1)], float); g = trimesh.Trimesh(v, [(0, 1, 2), (3, 5, 4), (0, 2, 5), (0, 5, 3), (1, 4, 5), (1, 5, 2), (0, 3, 4), (0, 4, 1)], process=False); g.fix_normals(); add(g, [TEM[0], FL + th + 0.66, TEM[2]])
for x, z, y in ((0, z1, rf), (-x1, z1, 0), (x1, z1, 0)): add(slab(0.35, 0.5, 0.35, 0.05), [TEM[0] + x, FL + th + 0.66 + y + 0.42, TEM[2] + z - 0.15])
top = np.array([TEM[0] + 0.3, FL, TEM[2] + td / 2 + 0.35]); bot = np.array([LAN[0] - 0.2, LAN[1], LAN[2] - 0.6]); n = max(6, int(round((top[1] - bot[1]) / 0.32)))
for i in range(1, n + 1):
    q = bot + (top - bot) * (i / n); q[1] = bot[1] + (top[1] - bot[1]) * i / n; d = 2.6; add(slab(1.7, 1.5, d, 0.04), [q[0], q[1], q[2] - d / 2 + 0.35], 0)

# ---- the boat's mooring, before her cheek: clear of her at every height it passes
BX, BL, BW = -1.7, 4.3, 1.5
def reachz(x0, x1, y0, y1): return max((front(x / K, y / K + Y0) or -1) for x in np.linspace(x0, x1, 9) for y in np.linspace(y0, y1, 14)) * K
BZ = reachz(BX - BL / 2, BX + BL / 2, 30.0, 39.5) + BW / 2 + 0.45                                      # (before her face; lower it comes in under her chin)
B28 = reachz(BX - BL / 2, BX + BL / 2, 26.8, 29.6) + BW / 2 + 0.35
POR = np.array([TEM[0] + tw / 2 + 0.2, FL, TEM[2] + td / 2 + 0.05])                                       # (the porch's right end)
QC = np.array([POR[0] - 0.1, FL, B28 - BW / 2 - 1.1]); QE = np.array([BX - 0.9, FL, B28 - BW / 2 - 0.25])     # (round her hair: out along the temple's side, then across)
add(slab(1.6, 0.55, QC[2] - POR[2] + 2.0, 0.08, 0.02), [QC[0], FL, (QC[2] + POR[2]) / 2 - 0.2], 0); add(slab(1.2, 0.7, (QC[2] - POR[2]) * 0.7 + 1.0, 0.08), [QC[0], FL - 0.5, POR[2] + 1.0], 0); add(slab(1.0, 0.8, (QC[2] - POR[2]) * 0.4 + 1.0, 0.08), [QC[0], FL - 1.15, POR[2] + 0.4], 0)
add(slab(QE[0] - QC[0] + 1.1, 0.55, 1.6, 0.08, 0.02), [(QC[0] + QE[0]) / 2 + 0.35, FL - 0.02, QC[2] + 0.35], 0)
RY = 25.5; LZ = max(LAN[2] + 1.35 + BW / 2 + 0.2, reachz(BX - BL / 2, BX + BL / 2, 18, 25) + BW / 2 + 0.4); rz = max(front((BX + a) / K, RY / K + Y0) or -1 for a in (-1, 0, 1)) * K                            # (the ledge it lies on when the sea has left it)
for k, (l, w, dy) in enumerate(((3.4, 1.9, 0), (2.6, 2.2, -0.5))): zz = LZ - 0.1 - k * 0.8; add(slab(l, 0.62, w, 0.08, 0.02), [BX, RY + dy, zz], 0, to=ledge)
if rz < LZ - 1.0: add(slab(2.0, 0.5, LZ - rz + 0.4, 0.08), [BX, RY - 0.25, (LZ + rz) / 2 - 0.5], 0, to=ledge)
# its line below: out past the landing, then down behind the terrace to her lap
perp = np.array([along[2], 0, -along[0]]); LO = TER + perp * (1.65 + BW / 2 + 0.2) - along * 0.5;
foot = [LO + along * a + perp * b for a in np.linspace(-BL * .4, BL * .4, 7) for b in (-.6, 0, .6)]; lap = max((down(q[0] / K, q[2] / K, (TER[1] - 0.2) / K + Y0) or -9) for q in foot); lap = (lap - Y0) * K
print('lap under the boat', round(lap, 2), 'low', LO.round(2), 'landing z', round(LZ, 2), 'cheek z', round(BZ, 2), 'ledge reaches', round(rz, 2))
for y in (12, 14, 16, 18, 20): print('  body at the line', y, round(reachz(BX - 2, 1.5, y - .5, y + .5), 2))
jt = int(np.argmax(m.vertices[:, 1])); cx, cz = float(m.vertices[jt, 0]), float(m.vertices[jt, 2]); JY = H - 1.7 + 0.38                                # (level with the boat when the sea stands highest)
LINE = [[LO[0], TER[1] + 1.0, LO[2], ang], [LO[0], TER[1] + 3.0, LO[2], ang], [BX, LAN[1] - 1.5, LZ, 0], [BX, RY + 0.7, LZ, 0], [BX, FL - 0.4, B28, 0], [BX, FL + 0.3, B28, 0], [BX, FL + 3.0, BZ, 0], [BX, JY + 0.5, BZ, 0]]

# ---- the islet on her crown
cy = down(cx, cz); CR = W((cx, cy, cz)); iy = CR[1] + 0.35
add(slab(3.4, 1.6, 2.6, 0.12, 0.04), [CR[0] - 0.4, iy, CR[2] + 0.2], 0.35)
JT = np.array([BX + 0.5, JY, BZ - BW / 2 - 0.95]); st0 = np.array([CR[0] - 0.9, iy, CR[2] + 1.5]); ns = 6
add(slab(2.3, 0.55, 1.5, 0.08, 0.02), JT, 0); add(slab(1.7, 0.9, 1.6, 0.08), JT + [0.2, -0.45, -0.5], 0)
for i in range(1, ns + 1):
    q = st0 + (JT + [0.2, 0, -0.7] - st0) * (i / ns); add(slab(1.7, 1.3, abs(JT[2] - 0.7 - st0[2]) / ns + 0.75, 0.05), [q[0], iy + (JY - iy) * i / ns, q[2]], 0)
add(slab(1.3, 0.9, 1.3, 0.07), [CR[0] - 1.6, iy + 0.15, CR[2] - 1.6]); add(column(5.0, 0.40), [CR[0] - 1.6, iy + 0.12, CR[2] - 1.6], 0, 0, 0.02)
add(slab(1.3, 0.9, 1.3, 0.07), [CR[0] - 3.1, iy - 0.40, CR[2] - 0.7]); add(column(2.5, 0.40, True), [CR[0] - 3.1, iy - 0.43, CR[2] - 0.7], 0, 0.03, -0.03)
stone = trimesh.util.concatenate(parts)
# the olive tree: a twisted trunk, tufts of leaves lit from the right
def tube(ps, rs, n=8):
    v, f = [], []
    for k, (p, r) in enumerate(zip(ps, rs)):
        for i in range(n): t = 2 * math.pi * i / n; v.append((p[0] + r * math.cos(t), p[1], p[2] + r * math.sin(t)))
    for k in range(len(ps) - 1):
        for i in range(n): j = (i + 1) % n; a, b, c, d = k * n + i, k * n + j, (k + 1) * n + j, (k + 1) * n + i; f += [(a, d, c), (a, c, b)]
    return trimesh.Trimesh(v, f, process=False)
base = np.array([CR[0] + 1.9, iy - 0.45, CR[2] - 0.1]); tv, tf, tc = [], [], []
def tree_add(g, col):
    global tv, tf, tc
    n0 = sum(len(a) for a in tv); g = g.copy(); g.unmerge_vertices(); nn = np.repeat(g.face_normals, 3, axis=0); l = np.clip(nn @ np.array([.62, .66, .42]) * .5 + .55, 0, 1)[:, None]; c = np.array(col[0]) * (1 - l) + np.array(col[1]) * l
    tv.append(np.asarray(g.vertices)); tf.append(np.asarray(g.faces) + n0); tc.append(np.c_[np.clip(c, 0, 255), np.full(len(c), 255)])
bark = ((74, 52, 56), (158, 116, 92)); leaf = ((70, 84, 82), (158, 168, 132))
tree_add(tube([base + d for d in ([0, 0, 0], [.10, .5, .05], [-.05, 1.0, 0], [.15, 1.6, .05])], [.34, .25, .22, .15]), bark)
for d in ([-.8, 2.4, .1], [.9, 2.5, -.2], [.1, 2.9, .3]): tree_add(tube([base + [0, 1.35, 0], base + np.array(d) * [.6, .8, .6], base + d], [.15, .10, .05]), bark)
for i in range(260):
    t, u = rnd.uniform(0, 2 * math.pi), rnd.uniform(-1, 1); r = rnd.uniform(.55, 1.0); s = math.sqrt(1 - u * u); c = base + [.05 + 1.75 * r * s * math.cos(t), 3.0 + 1.05 * r * u, 1.6 * r * s * math.sin(t)]
    a = rnd.normal(size=3); a /= np.linalg.norm(a); b = np.cross(a, rnd.normal(size=3)); b /= np.linalg.norm(b); L, w = rnd.uniform(.30, .55), rnd.uniform(.07, .12)
    tree_add(trimesh.Trimesh([c - a * L, c + b * w, c + a * L, c - b * w], [(0, 1, 2), (0, 2, 3)], process=False), leaf); 
tree = trimesh.Trimesh(np.vstack(tv), np.vstack(tf), process=False); tree.visual = trimesh.visual.ColorVisuals(tree, vertex_colors=np.vstack(tc).astype(np.uint8))
# the boat: pale old wood, a terracotta strake, prow and stern drawn up
def boat():
    n, vs, fs, cs = 13, [], [], []; wood, dark, red = (206, 178, 150), (150, 116, 100), (176, 92, 72)
    def sec(t):                                                          # t -1 stern .. 1 prow: half breadth, keel, gunwale
        a = abs(t); hb = BW / 2 * (1 - a ** 2.6) + 0.03; return hb, -0.62 + 0.62 * a ** 3.2, 0.30 + 0.95 * a ** 3.0
    prof = []
    for i in range(n):
        t = -1 + 2 * i / (n - 1); hb, k, g = sec(t); x = t * BL / 2; prof.append([(x, k, 0), (x, k * 0.72 + g * .10, hb * .62), (x, g * .45 + k * .28, hb * .93), (x, g - 0.13, hb), (x, g, hb), (x, g, hb * .86), (x, min(g - .05, max(0.0, k + .12)), hb * .74), (x, min(g - .05, max(0.0, k + .12)), 0)])
    col = [dark, wood, wood, red, wood, dark, wood]
    for i in range(n - 1):
        for j in range(7):
            for sg in (1, -1):
                q = [np.array(prof[i][j]), np.array(prof[i + 1][j]), np.array(prof[i + 1][j + 1]), np.array(prof[i][j + 1])]; q = [v * [1, 1, sg] for v in q]
                if sg < 0: q = q[::-1]
                nn = np.cross(q[2] - q[0], q[1] - q[0]); nn = nn / (np.linalg.norm(nn) + 1e-9); 
                l = float(np.clip(nn @ np.array([.62, .66, .42]) * .5 + .55, 0, 1)); c = np.array(col[j]) * (np.array([.60, .56, .70]) * (1 - l) + np.array([1.12, 1.08, 1.02]) * l); b0 = len(vs); vs += q; cs += [np.r_[np.clip(c, 0, 255), 255]] * 4; fs += [(b0, b0 + 2, b0 + 1), (b0, b0 + 3, b0 + 2)]
    g = trimesh.Trimesh(np.array(vs), fs, process=False); g.visual = trimesh.visual.ColorVisuals(g, vertex_colors=np.array(cs, np.uint8)); _ = g.vertex_normals; g.export(OUT + '/boat.glb', include_normals=True)
boat()
lg = trimesh.util.concatenate(ledge); _ = lg.vertex_normals; lg.export(OUT + '/ledge.glb', include_normals=True)
sc = trimesh.Scene(); sc.add_geometry(stone, node_name='built', geom_name='built'); sc.add_geometry(tree, node_name='tree', geom_name='tree')
_ = stone.vertex_normals, tree.vertex_normals; sc.export(OUT + '/built.glb', include_normals=True)

# ---- the hand's places and the eye's
right = along * 1.0; feet = TER + along * 5.6 + np.array([0, 0.0, 0.0]); topp = LAN + np.array([4.6, 0.0, 0.7]); rest = W((0.25, max(down(0.25 + a, 0.44, -0.12) or -9 for a in (-.06, 0, .06)) + 0.055, 0.47)); rest[1] = min(rest[1], feet[1] - 0.6)
P = top + [0, 0, 0.15]; KP = np.array([CR[0] + 0.45, iy, CR[2] + 0.85]); L = LAN + [0.7, 0, 0.1]; T = TER - along * 0.6; l = lambda *q: [np.asarray(v, float).tolist() for v in q]
S = dict(h=H + 2, crown=float(CR[1] - 1.7), low=2.6, revealed=float(TER[1] - 1.5), start=T.tolist(), start_yaw=math.atan2(along[0], along[2]), hero_front=0.0, door=P.tolist(),
  nodes=dict(T=T.tolist(), L=L.tolist(), P=P.tolist(), K=KP.tolist()),
  via={'T>palm': l(TER + along * 2.6), 'L>P': l(bot + [0, 0, 0.5]), 'P>boat': l(POR + [0, 0, 0.5], QC, QE), 'L>boat': l(LAN + [0.9, 0, 1.0]), 'K>boat': l(st0, JT + [0.2, 0, -0.5], JT + [0, 0, 0.3]), 'T>boat': l(TER + perp * 1.3 - along * 0.5)},
  lights=l([TEM[0], FL, TEM[2] + td * 0.2], [CR[0] + 0.75, iy, CR[2] + 0.55], TER - along * 1.9),
  hand=dict(rest=rest.tolist(), feet=feet.tolist(), top=topp.tolist(), under=1.7, turn_low=26.0, turn_top=17.0, elbow_low=W((0.385, -0.68, 0.04)).tolist(), elbow_top=W((0.35, -0.16, 0.0)).tolist()), out=[0, 0, 1], bulge=1.6, half=17.0, mid=[0, 0, 0],
  boat=dict(at=[BX, RY + 0.62, LZ], jetty=[BX, JY, BZ], top=JY, rest=lap + 0.64, free=0.38, line=LINE),
  eye_isle=dict(c=[CR[0] + 0.7, CR[1] + 0.2, CR[2]], h=20.5), eye_all=dict(c=[0.6, 18.5, 0], h=52.0), eye_near=dict(c=[-1.3, 0, 0], up=3.6, h=34.0), eye_low=dict(c=[0.5, 0, 0], up=1.4, h=39.0), eye_up=dict(c=[-1.2, 0, 0], up=5.0, h=32.0), palm=[0, 0, 0], tri=int(len(stone.faces) + len(tree.faces)))
try: S['palm'] = json.load(open(OUT + '/stage.json'))['palm']
except Exception: pass
json.dump({k: ([round(x, 4) for x in v] if isinstance(v, list) and v and isinstance(v[0], float) else v) for k, v in S.items()}, open(OUT + '/stage.json', 'w'), indent=1)
print('terrace', TER.round(2), 'landing', LAN.round(2), 'temple', TEM.round(2), 'crown', CR.round(2), 'feet', feet.round(2), 'top', topp.round(2), 'rest', rest.round(2), 'faces', len(stone.faces), len(tree.faces))
