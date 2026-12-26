"""kit.py : great buildings in the sea, from a plain description (python3.11: numpy, scipy, embree, blender's mathutils).

    from kit import *
    K = Kit()
    base = K.mass(rect(8, 8), -10, 2, 'wall', open=[window('front', 0, -1), door('right', 0, 0)])
    base.cornice(2)
    with K.at((0, 2, 0), turn=30): K.column(3)
    with K.whole(): K.tree()                      # only under the water
    with K.node('raft', (3, 0, 0)): K.raft(2, 2)  # a moving thing, a node of its own
    K.save('models/x.glb')

Metres, y up. A thing is laid in the frame it is made in: x to its right, y up, z out of its front. Angles in degrees, 0 to the front (+z),
growing toward the right (+x). Everything a point needs is in its colour: r material and flag, g shade in the stone world, b shade in the living
one, a tone or sway. See KIT.md."""
import numpy as np, json, struct, os, sys, zlib
from contextlib import contextmanager
HERE = os.path.dirname(os.path.abspath(__file__)); TAU = 2 * np.pi

# ---------------------------------------------------------------- the materials: name, (over the sea: its own colour or None for the pale stone, how far it is its own), (alive), what it is
PLAIN, GLOW, LIGHT, CLOTH, LEAF, CHAIN, WATER = range(7)
def h(c): return tuple(int(c[i:i + 2], 16) / 255 for i in (0, 2, 4))
MATS = [
    # walls: (own -1) the great tower's one stone, that goes with the height from a warm sand to a lilac white (tower.gdshaderinc); alive each storey its own colour
    ('wall',   (h('ffffff'), -1),  h('f3dcc0'), PLAIN),      # cream plaster
    ('red',    (h('ffffff'), -1),  h('d2503c'), PLAIN),      # warm red
    ('saffron',(h('ffffff'), -1),  h('f0a83c'), PLAIN),
    ('coral',  (h('ffffff'), -1),  h('e8785c'), PLAIN),
    ('marble', (h('fdf4ea'), 0),   h('fdf6ec'), PLAIN),      # white marble: columns, steps
    ('floor',  (h('fffaf0'), 0),   h('f8e3c6'), PLAIN),      # what is walked on: the lightest thing there is
    ('trim',   (h('fcf1e6'), 0),   h('fff1d8'), PLAIN),      # the edges of the ways, frames
    ('deep',   (h('c49db0'), 0),   h('8e2f3a'), PLAIN),      # backs of blind arches and niches
    # with a colour of their own over the sea too
    ('roof',   (h('dd7650'), 1),   h('d8452f'), PLAIN),      # terracotta: roofs, and nothing else
    ('tile',   (h('d8cfe4'), 0),   h('1fa9ae'), PLAIN),      # glazed tiles: pale stone over the sea, turquoise under it
    ('tile2',  (h('c9bdda'), 0),   h('16808f'), PLAIN),
    ('ink',    (h('c98f86'), .55), h('a8262c'), PLAIN),      # painted lines of bands
    ('ink2',   (h('a99ac6'), .55), h('128a93'), PLAIN),
    ('ink3',   (h('e6c8bc'), .55), h('f2b13c'), PLAIN),
    ('rail',   (h('c9694a'), 1),   h('c8402c'), PLAIN),      # hand rails, small terracotta things
    ('wood',   (h('b98a86'), .9),  h('a8623a'), PLAIN),
    ('wood2',  (h('a87a80'), .9),  h('8a4a2e'), PLAIN),
    ('bronze', (h('9a7f94'), .85), h('d99a35'), PLAIN),
    ('gold',   (h('f0c79a'), .8),  h('ffc849'), PLAIN),
    ('glass',  (h('6d4b68'), 1),   h('ffcf62'), GLOW),       # a window: dark, or a golden light
    ('dark',   (h('7d5876'), 1),   h('8a3436'), PLAIN),      # the deep of a way in
    ('leafdoor',(h('a4604f'), 1),  h('1c8f94'), PLAIN),      # a door's leaf
    ('light',  (h('fff6e0'), 1),   h('fff6e0'), LIGHT),      # the gate's own light
    ('cloth',  (h('b7a3b4'), 1),   h('d93f34'), CLOTH),      # flags, awnings, curtains
    ('cloth2', (h('c4b1be'), 1),   h('f7e6c8'), CLOTH),
    ('cloth3', (h('b0a0b8'), 1),   h('f0a62e'), CLOTH),
    ('leaf',   (h('a7b48c'), .85), h('4f9a4d'), LEAF),
    ('leaf2',  (h('86997c'), .85), h('2f7f5b'), LEAF),
    ('flower', (h('e3c2c4'), .5),  h('ea5a86'), LEAF),
    ('pot',    (h('cf8268'), .8),  h('cf5a34'), PLAIN),
    ('chain',  (h('4a75b8'), 1),   h('3a7edb'), CHAIN),      # what a moving thing hangs from, in its blue; drawn only under the world height kept in uv.x
    ('white',  (h('fffaf4'), .5),  h('ffffff'), PLAIN),      # statues
    ('water',  (h('cfeae8'), 1),   h('bff0ec'), WATER),      # a thread of falling water
    ('move',   (h('5887cc'), 1),   h('3b86e0'), PLAIN),      # THE accent: what moves or can be worked is this blue, dry and under the sea, and nothing else is
    # parts beside the great tower, each its own stone of the family over the sea too
    ('honey',  (h('f4cf98'), 0),   h('f0a83c'), PLAIN),
    ('rose',   (h('eba898'), 0),   h('e8785c'), PLAIN),
    ('lilac',  (h('d6cbe6'), 0),   h('f2c79c'), PLAIN),      # what keeps the sea: a cistern, its tower
    ('tank',   (h('d6cbe6'), 0),   h('f3dcc0'), PLAIN),
    ('tankdeep',(h('b9a3c4'), 0),  h('eab48a'), PLAIN),      # the backs of the cistern tower's tall arches
    ('tankrim',(h('fcf1e6'), 0),   h('f6d3ac'), PLAIN),      # and their frames: under the water one calm tower
    ('way',    (h('b5654f'), 1),   h('ffcf62'), GLOW),       # the opening of a door one can go in at: warmer than a window
    ('niche',  (h('a27f9c'), 0),   h('9a3140'), PLAIN),      # the deep of a great niche
    # the veiled woman: over the sea the great woman's own stone, under it her red robe, her gold veil, her skin
    ('korerobe',(h('f0ccc2'), 0),  h('c8402c'), PLAIN),
    ('koreveil',(h('f4d8d0'), 0),  h('eda63a'), PLAIN),
    ('koreskin',(h('fbe6da'), 0),  h('eeb184'), PLAIN),
]
ID = {m[0]: i for i, m in enumerate(MATS)}
def write_palette(path):
    v = lambda c, a: 'vec4(%.4f, %.4f, %.4f, %.4f)' % (*c, a)
    open(path, 'w').write('// made by tools/tower/kit.py (python3.11 kit.py palette): what each material is, over the sea (a: how far the colour is its own) and alive (a: its kind)\n'
        'const int MATS = %d;\nconst vec4 PS[%d] = vec4[](\n\t%s);\nconst vec4 PA[%d] = vec4[](\n\t%s);\n' % (len(MATS), len(MATS), ',\n\t'.join(v(*m[1]) + '/*%s*/' % m[0] for m in MATS).replace(')/*', ') /* ').replace('*/', ' */'), len(MATS), ',\n\t'.join(v(m[2], m[3]) for m in MATS)))

# ---------------------------------------------------------------- lines and outlines
def unit(v): v = np.asarray(v, float); return v / np.linalg.norm(v, axis=-1, keepdims=True).clip(1e-9)
def steps(a, b, d): n = max(1, int(np.ceil(abs(b - a) / d - 1e-6))); return np.linspace(a, b, n + 1)
def soft(pts, r=0., closed=False, d=9., seg=3):
    """a line of corners -> points and normals (to the right of the way it runs); corners rounded by r, a corner of r 0 keeps a point for each side"""
    pts = np.asarray(pts, float); n = len(pts); r = np.broadcast_to(np.asarray(r, float), n); P, N, ends = [], [], []
    for i in range(n):
        if not closed and i in (0, n - 1): ends.append((pts[i], pts[i], None)); continue
        a, b, c = pts[i - 1], pts[i], pts[(i + 1) % n]; la, lc = np.linalg.norm(a - b), np.linalg.norm(c - b); u, v = (a - b) / la, (c - b) / lc; t2 = np.arccos(np.clip(u @ v, -1, 1)) / 2
        t = min(r[i] / np.tan(t2), .49 * la, .49 * lc) if t2 < 1.56 else 0
        if t < 1e-6: ends.append((b, b, None)); continue
        rr = t * np.tan(t2); ends.append((b + u * t, b + v * t, (b + unit(u + v) * rr / np.sin(t2), rr)))
    nor = lambda a, b: (lambda q: np.array([q[1], -q[0]]))(unit(b - a))
    for i in range(n):
        a, b, arc = ends[i]; pv, nx = ends[i - 1][1], ends[(i + 1) % n][0]
        if arc is not None:
            n0, n1 = nor(pv, a), nor(b, nx); m, rr = arc; sg = 1 if (a - m) @ n0 > 0 else -1; k = np.linspace(0, 1, seg + 1); t0, t1 = np.arctan2(*n0[::-1]), np.arctan2(*n1[::-1]); dt = (t1 - t0 + np.pi) % TAU - np.pi; q = np.c_[np.cos(t0 + dt * k), np.sin(t0 + dt * k)]; P += list(m + sg * rr * q); N += list(q)
        else:
            if closed or i > 0: P.append(a); N.append(nor(pv, a))
            if closed or i < n - 1: P.append(a); N.append(nor(a, nx))
        if closed or i < n - 1:
            L = np.linalg.norm(nx - b); k = int(np.ceil(L / d))
            for j in range(1, k): P.append(b + (nx - b) * j / k); N.append(nor(b, nx))
    return np.array(P), np.array(N)
def quads(a, b, wrap=False):
    i = np.arange(a * b).reshape(a, b); i = np.r_[i, i[:1]] if wrap else i
    return np.r_[np.c_[i[:-1, :-1].ravel(), i[1:, :-1].ravel(), i[:-1, 1:].ravel()], np.c_[i[:-1, 1:].ravel(), i[1:, :-1].ravel(), i[1:, 1:].ravel()]]
def inside(poly, q):
    """points in an outline (n,2)"""
    a, b = poly, np.roll(poly, -1, 0); q = np.asarray(q)[:, None]; c = (a[:, 1] > q[..., 1]) != (b[:, 1] > q[..., 1]); d = np.where(b[:, 1] == a[:, 1], 1e-12, b[:, 1] - a[:, 1])
    return (c & (q[..., 0] < (b[:, 0] - a[:, 0]) * (q[..., 1] - a[:, 1]) / d + a[:, 0])).sum(1) % 2 == 1
def near(poly, q, closed=True):
    a = poly if closed else poly[:-1]; b = np.roll(poly, -1, 0) if closed else poly[1:]; q = np.asarray(q)[:, None]; e = b - a; t = np.clip(((q - a) * e).sum(-1) / (e * e).sum(-1).clip(1e-12), 0, 1); return np.linalg.norm(q - a - e * t[..., None], axis=-1).min(1)
def fill(outer, holes=(), grid=.5, extra=None):
    """a flat outline with holes -> points, triangles; inner points a grid apart, so soft shade can lie on it"""
    from mathutils.geometry import delaunay_2d_cdt; from mathutils import Vector
    loops = [np.asarray(outer, float)] + [np.asarray(q, float) for q in holes]; pts, edges, k = [], [], 0
    for l in loops: pts.append(l); m = len(l); edges += [(k + i, k + (i + 1) % m) for i in range(m)]; k += m
    if grid:
        lo, hi = loops[0].min(0), loops[0].max(0); X, Y = [steps(lo[i], hi[i], grid)[1:-1] for i in (0, 1)]
        if len(X) and len(Y):
            q = np.stack(np.meshgrid(X, Y), -1).reshape(-1, 2); ok = inside(loops[0], q) & (near(loops[0], q) > grid * .3)
            for l in loops[1:]: ok &= ~inside(l, q) & (near(l, q) > grid * .3)
            pts.append(q[ok])
    if extra is not None and len(extra): pts.append(np.asarray(extra, float))
    pts = np.concatenate(pts); V, _, F, *_ = delaunay_2d_cdt([Vector(p) for p in pts], edges, [], 0, 1e-6, False); V = np.array([tuple(v) for v in V]); F = np.array([f for f in F if len(f) == 3], int); m = V[F].mean(1); ok = inside(loops[0], m)
    for l in loops[1:]: ok &= ~inside(l, m)
    a = V[F]; ok &= np.abs(np.cross(a[:, 1] - a[:, 0], a[:, 2] - a[:, 0])) > 1e-9; return V, F[ok]

class Flat:                                                                    # a straight side: u along it from its left end as seen from outside, d how deep behind its face
    round = False
    def __init__(s, a, b): s.a, s.b = np.asarray(a, float), np.asarray(b, float); s.L = np.linalg.norm(s.b - s.a); s.t = (s.b - s.a) / s.L; s.n = np.array([-s.t[1], s.t[0]]); s.t0 = s.t1 = 0.
    def p(s, u, d): u = np.asarray(u, float); return s.a + s.t * u[..., None] - s.n * np.asarray(d, float)[..., None]
    def nor(s, u): return np.broadcast_to(s.n, np.shape(u) + (2,))
    def tan(s, u): return np.broadcast_to(s.t, np.shape(u) + (2,))
    def U(s, g, a=None, b=None): return steps(0 if a is None else a, s.L if b is None else b, g)
    def back(s): q = Flat(s.b, s.a); q.t0, q.t1 = -s.t1, -s.t0; return q
    def at(s, u): return s.L / 2 + u
class Arc:                                                                     # a round side, from angle a0 to a1; its hollow side when a1 < a0
    round = True
    def __init__(s, c, r, a0, a1, zero=None): s.c, s.r, s.a0, s.a1 = np.asarray(c, float), r, np.radians(a0), np.radians(a1); s.s = 1 if a1 > a0 else -1; s.L = r * abs(s.a1 - s.a0); s.t0 = s.t1 = 0.; s.full = abs(abs(a1 - a0) - 360) < 1e-6; s.zero = (s.a0 + s.a1) / 2 if zero is None else zero
    def at(s, u): v = (np.radians(u) + s.zero - s.a0) * s.r * s.s; return v % s.L if s.full else v      # degrees from its middle (any turn of them on a whole circle), as metres along it
    def seam(s, need):                                                          # the same whole circle, begun where none of the openings (degrees, half their width) is cut by its beginning
        need = [(np.degrees(np.radians(u) + s.zero), h) for u, h in need]; clear = lambda a: min([abs((a - u + 180) % 360 - 180) - h for u, h in need] + [180.])
        a0 = np.degrees(s.a0); best = a0 if clear(a0) > 0 else max((a0 + k * 3. for k in range(120)), key=clear)
        if clear(best) <= 0: print('kit: a round wall so full of openings that one is cut by its seam, at', round(best % 360), 'degrees')
        return s if best == a0 else Arc(s.c, s.r, best, best + 360. * s.s, s.zero)
    def ang(s, u): return s.a0 + s.s * np.asarray(u, float) / s.r
    def p(s, u, d): a = s.ang(u); return s.c + (s.r - s.s * np.asarray(d, float))[..., None] * np.stack([np.sin(a), np.cos(a)], -1)
    def nor(s, u): a = s.ang(u); return s.s * np.stack([np.sin(a), np.cos(a)], -1)
    def tan(s, u): a = s.ang(u); return s.s * np.stack([np.cos(a), -np.sin(a)], -1)
    def U(s, g, a=None, b=None): return steps(0 if a is None else a, s.L if b is None else b, min(g, max(.10, .30 * np.sqrt(s.r) * (.62 if s.r < 1.2 else 1))))
    def back(s): return Arc(s.c, s.r, np.degrees(s.a1), np.degrees(s.a0))
class Foot:
    """an outline on the ground, its sides in turn (seen from outside, left to right)"""
    def __init__(s, segs, closed=True, names=None):
        s.segs, s.closed, s.names = segs, closed, names or {}; n = len(segs)
        for i in range(n if closed else n - 1):                                # the corner between two sides: how sharply it turns
            a, b = segs[i], segs[(i + 1) % n]
            if a is b: continue
            ta, tb = a.tan(a.L), b.tan(0.); t = np.arctan2(ta[1] * tb[0] - ta[0] * tb[1], ta @ tb); a.t1 = b.t0 = 0. if abs(t) < .05 else np.tan(t / 2)
        s.ring = closed and n == 1
    def side(s, k): return s.segs[s.names.get(k, k) if isinstance(k, str) else k]
    def line(s, d=0., g=.5):                                                   # its outline set in by d, as points
        q = []
        for e in s.segs: U = e.U(g, e.t0 * d, e.L - e.t1 * d); q.append(e.p(U, np.full(len(U), d)))
        P = np.concatenate(q); k = np.r_[True, np.linalg.norm(np.diff(P, axis=0), axis=1) > 1e-5]; P = P[k]
        return P[:-1] if s.closed and np.linalg.norm(P[0] - P[-1]) < 1e-5 else P
    def part(s, k, u0, u1):
        """a piece of one side as an open line, for a rail, a wall, a band: u from the side's left end, metres"""
        e = s.side(k); return Foot([Arc(e.c, e.r, np.degrees(e.a0) + e.s * np.degrees(u0 / e.r), np.degrees(e.a0) + e.s * np.degrees(u1 / e.r)) if e.round else Flat(e.p(np.array(u0), np.array(0.)), e.p(np.array(u1), np.array(0.)))], False)
    def hollow(s): return Foot([e.back() for e in s.segs[::-1]], s.closed)     # the same line seen from within
    def grow(s, o):
        """the outline o further out (or in, o < 0)"""
        q = []
        for e in s.segs:
            if e.round: q.append(Arc(e.c, e.r + e.s * o, np.degrees(e.a0), np.degrees(e.a1)))
            else: q.append(Flat(e.p(np.array(-e.t0 * o), np.array(-o)), e.p(np.array(e.L + e.t1 * o), np.array(-o))))
        return Foot(q, s.closed, s.names)
FOUR = dict(front=0, right=1, back=2, left=3)
def rect(w, d=None, x=0., z=0., r=0.):
    """a rectangle, w along x, d along z; r rounds its corners. Sides: 'front' 'right' 'back' 'left'"""
    d = w if d is None else d; X, Z = w / 2, d / 2; c = [(-X, Z), (X, Z), (X, -Z), (-X, -Z)]
    if r <= 0: return Foot([Flat((x + c[i][0], z + c[i][1]), (x + c[(i + 1) % 4][0], z + c[(i + 1) % 4][1])) for i in range(4)], True, FOUR)
    q = []; e = [((-X + r, Z), (X - r, Z)), ((X, Z - r), (X, -Z + r)), ((X - r, -Z), (-X + r, -Z)), ((-X, -Z + r), (-X, Z - r))]; m = [(X - r, Z - r), (X - r, -Z + r), (-X + r, -Z + r), (-X + r, Z - r)]
    for i in range(4): q += [Flat((x + e[i][0][0], z + e[i][0][1]), (x + e[i][1][0], z + e[i][1][1])), Arc((x + m[i][0], z + m[i][1]), r, 90 * i, 90 * i + 90)]
    return Foot(q, True, dict(front=0, right=2, back=4, left=6))
def circ(r, x=0., z=0.): return Foot([Arc((x, z), r, -180, 180)], True, dict(front=0))
def ngon(n, r, x=0., z=0., turn=0.):
    """n sides, r to the middle of a side; side 0 faces the front"""
    R = r / np.cos(np.pi / n); a = np.radians(turn) + (np.arange(n + 1) - .5) * TAU / n; q = np.c_[x + R * np.sin(a), z + R * np.cos(a)]; return Foot([Flat(q[i], q[i + 1]) for i in range(n)])
def poly(pts, closed=True):
    """any outline of straight sides, seen from outside left to right (from above, against the clock)"""
    q = [np.asarray(p, float) for p in pts]; n = len(q); return Foot([Flat(q[i], q[(i + 1) % n]) for i in range(n if closed else n - 1)], closed)
def arc(r, a0, a1, x=0., z=0.): return Foot([Arc((x, z), r, a0, a1)], False)      # a part of a ring, for walls, rails, bands
def pie(r, a0, a1, r0=0., x=0., z=0.):
    """a slice of a round floor, from r0 to r"""
    p = lambda q, a: (x + q * np.sin(np.radians(a)), z + q * np.cos(np.radians(a)))
    if r0 <= 0: return Foot([Arc((x, z), r, a0, a1), Flat(p(r, a1), (x, z)), Flat((x, z), p(r, a0))], True, dict(front=0))
    return Foot([Arc((x, z), r, a0, a1), Flat(p(r, a1), p(r0, a1)), Arc((x, z), r0, a1, a0), Flat(p(r0, a0), p(r, a0))], True, dict(front=0, right=1, back=2, left=3))

# ---------------------------------------------------------------- openings in a wall
def opening(side, u, y, w, h, arch=True, depth=.35, back='glass', frame=.09, out=.05, mat='trim', sill=True, hood=False, key=False, reveal=None, through=False, steps_=0, leaf=None, inside=None):
    """side: which one; u: metres from its middle (degrees on a round one); y: its foot; w, h: its size, the arch within h; back: what closes it, None leaves it to be seen through
    (with through=True it goes to the other side); frame, out: the band about it and how far that stands out; inside: a function called in its frame, on its floor"""
    return dict(side=side, u=u, y=y, w=w, h=h, arch=arch, depth=depth, back=back, frame=frame, out=out, mat=mat, sill=sill, hood=hood, key=key, reveal=reveal, through=through, leaf=leaf, inside=inside)
def window(side, u, y, w=.55, h=1.1, **k): return opening(side, u, y, w, h, **{**dict(depth=.30, frame=.08), **k})
def door(side, u, y, w=.95, h=2.0, **k): return opening(side, u, y, w, h, **{**dict(depth=.45, back='dark', frame=.13, out=.07, sill=False, leaf='leafdoor'), **k})
def blind(side, u, y, w=1.2, h=2.4, **k): return opening(side, u, y, w, h, **{**dict(depth=.16, back='deep', frame=.09, out=.04, sill=False), **k})
def niche(side, u, y, w=.8, h=1.7, what='statue', **k): return opening(side, u, y, w, h, **{**dict(depth=.45, back='deep', frame=.09, sill=True, inside=what), **k})
def passage(side, u, y, w=1.3, h=2.6, **k): return opening(side, u, y, w, h, **{**dict(back=None, through=True, frame=.12, out=.05, sill=False), **k})
def row(f, side, n, gap, y, u=0., **k): return [f(side, u + (i - (n - 1) / 2) * gap, y, **k) for i in range(n)]
def outline(o, seg=None):
    w, hh = o['w'] / 2, o['h']; seg = seg or (12 if o['w'] > 1.0 else 10); y0 = 0.
    if o['arch'] in (False, None): return np.array([(-w, 0), (w, 0), (w, hh), (-w, hh)], float), np.array([0, 0, 0, 0])
    a = np.linspace(0, np.pi, seg + 1)
    if o['arch'] == 'point':                                                   # a pointed arch, of two arcs
        R = 1.5 * w; m = np.arccos(1 - w / R); b = np.linspace(0, m, seg // 2 + 1); q = np.c_[w - R + R * np.cos(b), R * np.sin(b)]; q = np.r_[q, (q * [-1, 1])[:-1][::-1]]
    elif o['arch'] == 'low': q = np.c_[w * np.cos(a), .55 * w * np.sin(a)]
    else: q = np.c_[w * np.cos(a), w * np.sin(a)]
    q[:, 1] += hh - q[:, 1].max(); return np.r_[[(-w, 0), (w, 0)], q], None

# ---------------------------------------------------------------- the kit
CORNICE = ([(0, 0), (.05, 0), (.05, .06), (.13, .13), (.20, .16), (.20, .27), (0, .27)], [0, .01, .02, .03, .02, .025, 0])
STRING = ([(0, 0), (.06, .02), (.06, .12), (0, .14)], [0, .02, .03, 0])
PLINTH = ([(0, 0), (.12, 0), (.12, .28), (.05, .36), (0, .36)], [0, 0, .04, .03, 0])
class Kit:
    def __init__(s): s.parts = []; s.M = np.eye(4); s.fl = 0; s.tone = .3; s.lamps = []; s.cur = 'building'; s.nodes = {'building': np.zeros(3)}; s.pools = []; s.marks = {}; s.rng = np.random.default_rng(7); s.solid = True; s.props = {}; s.lean = None; s.use = {}; s.used = 0      # (use: which puzzles each moving thing is for, a bit for each; its blue faces keep it, 64 and more, in uv.y)
    # ---- where, what world, which node
    @contextmanager
    def at(s, p=(0, 0, 0), turn=0., tip=0., roll=0., scale=1.):
        """a frame: moved to p, turned about the up, tipped back about its x, rolled about its z"""
        a, b, c = np.radians([turn, tip, roll]); Ry = np.array([[np.cos(a), 0, np.sin(a)], [0, 1, 0], [-np.sin(a), 0, np.cos(a)]]); Rx = np.array([[1, 0, 0], [0, np.cos(b), -np.sin(b)], [0, np.sin(b), np.cos(b)]]); Rz = np.array([[np.cos(c), -np.sin(c), 0], [np.sin(c), np.cos(c), 0], [0, 0, 1]])
        T = np.eye(4); T[:3, :3] = Ry @ Rx @ Rz * scale; T[:3, 3] = p; k = s.M; s.M = k @ T
        try: yield s
        finally: s.M = k
    @contextmanager
    def mirror(s):
        T = np.diag([-1., 1, 1, 1]); k = s.M; s.M = k @ T
        try: yield s
        finally: s.M = k
    @contextmanager
    def _set(s, **q):
        k = {a: getattr(s, a) for a in q}
        for a in q: setattr(s, a, q[a])
        try: yield s
        finally:
            for a in k: setattr(s, a, k[a])
    def whole(s): return s._set(fl=1)                                       # drawn only where it lies under the water
    def ruin(s): return s._set(fl=2)                                        # drawn only over the water
    def always(s): return s._set(fl=0)
    def toned(s, t): return s._set(tone=.3 + .6 * np.clip(t, -.5, .5))                               # a breath lighter (+) or deeper (-) than its stone, -0.5 .. 0.5
    @contextmanager
    def node(s, name, p=(0, 0, 0), turn=0., **props):
        """a thing that moves: all made within is a node of its own in the glb, its origin at p. props go to the json beside it"""
        with s.at(p, turn): s.nodes[name] = s.M[:3, 3].copy(); s.props[name] = props; k = s.cur, s.used; s.cur = name; s.used = s.use.get(name.split('_')[-1], 0); yield s; s.cur, s.used = k
    def lamp(s, p, r=2.2, k=1., n=None):
        """a warm light lying on what stands about p (baked): r how far it reaches, k how strong; n: only out of this side (in the frame)"""
        s.lamps.append(((s.M @ [*p, 1])[:3], r, k, None if n is None else unit(s.M[:3, :3] @ np.asarray(n, float)), s.cur))
    def mark(s, name, p=(0, 0, 0), **q): s.marks[name] = dict(at=[round(float(v), 3) for v in (s.M @ [*p, 1])[:3]], **q)      # a place the game wants to know
    def on(s, foot, side, u, y, out=0.):
        """a frame on a side of an outline: x along it, z out of it"""
        e = foot.side(side); v = e.at(u); p = e.p(np.array(v), np.array(-out)); n = e.nor(np.array(v)); return s.at((p[0], y, p[1]), np.degrees(np.arctan2(n[0], n[1])))
    # ---- laying points
    def add(s, P, N, F, mat, uv=None, a=None, occ=True):
        P, N, F = np.asarray(P, float).reshape(-1, 3), np.asarray(N, float).reshape(-1, 3), np.asarray(F, int)
        if not len(F): return
        if s.used and mat in ('move', 'chain'): uv = np.zeros((len(P), 2)) + (0 if uv is None else uv); uv[:, 1] = 64 + s.used
        R = s.M[:3, :3]; P = P @ R.T + s.M[:3, 3]; N = unit(N @ np.linalg.inv(R)); q = P[F]; f = np.cross(q[:, 1] - q[:, 0], q[:, 2] - q[:, 0]); ok = np.linalg.norm(f, axis=1) > 1e-9; F, f = F[ok], f[ok]; w = (f * N[F].sum(1)).sum(1) < 0; F = F.copy(); F[w] = F[w][:, ::-1]
        n = len(P); s.parts.append(dict(P=P, N=N, F=F, m=np.full(n, ID[mat]), fl=np.full(n, s.fl), uv=np.zeros((n, 2)) if uv is None else np.broadcast_to(np.asarray(uv, float), (n, 2)).copy(), a=(np.full(n, s.tone) if a is None else np.broadcast_to(np.asarray(a, float).ravel() if np.size(a) > 1 else float(a), n).copy()), node=s.cur, occ=occ and s.solid))
    def lathe(s, prof, mat, r=0., m=20, seg=2, p=(0, 0, 0), ribs=0, rib=.06, a0=0., a1=360., a=None, d=9., smooth=False):
        """a line (radius, height), from the bottom up its outside, turned about the up; r rounds its corners; ribs: so many swellings round it"""
        if smooth:
            from scipy.interpolate import PchipInterpolator as I; q = np.array(prof, float); t = np.r_[0, np.cumsum(np.linalg.norm(np.diff(q, axis=0), axis=1))]; u = np.linspace(0, t[-1], smooth if smooth is not True else 14); P = np.c_[I(t, q[:, 0])(u), I(t, q[:, 1])(u)]; g = np.gradient(P, axis=0); N = unit(np.c_[g[:, 1], -g[:, 0]])
        else: P, N = soft(prof, r, d=d, seg=seg)
        full = abs(a1 - a0) > 359.9; t = np.radians(np.linspace(a0, a1, m + 1)[:-1] if full else np.linspace(a0, a1, m + 1)); S, C = np.sin(t), np.cos(t); k = np.ones(len(t)); 
        R = P[:, 0][None] * k[:, None]
        if ribs: k = 1 + rib * (np.abs(np.sin(t * ribs / 2)) - .5); R = P[:, 0][None] * k[:, None]
        X = np.stack([p[0] + R * S[:, None], np.repeat(p[1] + P[:, 1][None], len(t), 0), p[2] + R * C[:, None]], -1); Y = np.stack([N[:, 0][None] * S[:, None], np.repeat(N[:, 1][None], len(t), 0), N[:, 0][None] * C[:, None]], -1)
        if ribs: dk = rib * np.cos(t * ribs / 2) * np.sign(np.sin(t * ribs / 2)) * ribs / 2; Y = Y - np.stack([C[:, None] * dk[:, None] * np.abs(N[:, :1].T), 0 * R, -S[:, None] * dk[:, None] * np.abs(N[:, :1].T)], -1)
        s.add(X, Y, quads(len(t), len(P), full), mat, a=a)
    def tube(s, pts, r, mat, m=6, closed=False, caps=True):
        """a round bar along a line in space"""
        P = np.asarray(pts, float); n = len(P); r = np.broadcast_to(np.asarray(r, float), n); T = unit(np.roll(P, -1, 0) - np.roll(P, 1, 0)) if closed else unit(np.gradient(P, axis=0)); q = np.array([0, 1., 0]) if abs(T[0][1]) < .9 else np.array([1., 0, 0]); A = []
        for t in T: q = unit(q - t * (q @ t)); A.append(q)
        A = np.array(A); B = np.cross(T, A); a = np.linspace(0, TAU, m, endpoint=False); Nn = A[:, None] * np.cos(a)[:, None] + B[:, None] * np.sin(a)[:, None]; X = P[:, None] + Nn * r[:, None, None]
        F = quads(m, n, True); X = X.transpose(1, 0, 2); Nn = Nn.transpose(1, 0, 2)
        if closed: i = np.arange(m) * n; j = np.roll(i, -1); F = np.r_[F, np.c_[i + n - 1, j + n - 1, i], np.c_[j + n - 1, j, i]]
        s.add(X, Nn, F, mat)
        if caps and not closed:
            for e, d in ((0, -1), (n - 1, 1)): s.add(np.r_[X[:, e], P[e][None]], np.tile(T[e] * d, (m + 1, 1)), np.c_[np.arange(m), np.roll(np.arange(m), -1), np.full(m, m)], mat)
    def box(s, w, hh, d, mat='marble', p=(0, 0, 0), bev=.03, turn=0., bottom=True, top=None):
        """a small block, its foot's middle at p, its edges softly cut"""
        with s.at(p, turn):
            b = min(bev, w * .3, hh * .3, d * .3); X, Y, Z = w / 2, hh / 2, d / 2; P, N, F = [], [], []; k = 0
            ax = [((1, 0, 0), (0, 1, 0), (0, 0, 1)), ((0, 1, 0), (0, 0, 1), (1, 0, 0)), ((0, 0, 1), (1, 0, 0), (0, 1, 0))]; H = np.array([X, Y, Z]); idx = {}
            for i, (n, u, v) in enumerate(ax):
                n, u, v = map(np.array, (n, u, v)); hu, hv, hn = H @ u, H @ v, H @ n
                for sg in (1, -1):
                    if not bottom and i == 1 and sg < 0: continue
                    for a_, b_ in ((-1, -1), (1, -1), (1, 1), (-1, 1)): c = np.zeros(3); c += n * sg * hn + u * a_ * (hu - b) + v * b_ * (hv - b); P.append(c + [0, Y, 0]); N.append(n * sg); idx[(i, sg, tuple((np.sign(c)).astype(int)))] = len(P) - 1
                    F += [(k, k + 1, k + 2), (k, k + 2, k + 3)]; k += 4
            for sx in (1, -1) if b > 1e-4 else ():
                for sy in (1, -1):
                    for sz in (1, -1):
                        q = [idx.get((i, (sx, sy, sz)[i], (sx, sy, sz))) for i in range(3)]
                        if None not in q: F.append(tuple(q))
            for i, j, l in ((0, 1, 2), (1, 2, 0), (0, 2, 1)) if b > 1e-4 else ():                    # the cut along each edge between faces i and j, running along l
                for si in (1, -1):
                    for sj in (1, -1):
                        c = np.zeros(3, int); c[i], c[j] = si, sj; e = []
                        for sl in (1, -1): c[l] = sl; e.append((idx.get((i, si, tuple(c))), idx.get((j, sj, tuple(c)))))
                        if None in e[0] + e[1]: continue
                        F += [(e[0][0], e[0][1], e[1][1]), (e[0][0], e[1][1], e[1][0])]
            s.add(P, N, F, mat)
            if top and top != mat: s.add([(x * (X - b), hh + .001, z * (Z - b)) for x, z in ((-1, -1), (1, -1), (1, 1), (-1, 1))], [(0, 1, 0)] * 4, [(0, 1, 2), (0, 2, 3)], top, occ=False)
    def ball(s, r, mat, p=(0, 0, 0), sq=(1, 1, 1), m=10, a=None):
        k = max(5, m // 2 + 1); t = np.linspace(0, np.pi, k); u = np.linspace(0, TAU, m, endpoint=False); n = np.stack([np.sin(t)[None] * np.sin(u)[:, None], np.repeat(-np.cos(t)[None], m, 0), np.sin(t)[None] * np.cos(u)[:, None]], -1); s.add(np.array(p) + n * r * np.array(sq), n / np.array(sq), quads(m, k, True), mat, a=a)
    # ---- walls: a sheet over (u, v) of a side, with holes; d how deep behind the face
    def _lay(s, e, u, v, d, nu=0, nv=0, nd=-1., k=1.):
        u, v, d = np.broadcast_arrays(np.asarray(u, float), np.asarray(v, float), np.asarray(d, float)); p = e.p(u, d if s.lean is None else d - s.lean(v)); n2, t2 = e.nor(u), e.tan(u); nu, nv, nd = [np.broadcast_to(np.asarray(q, float), u.shape) for q in (nu, nv, nd)]
        return np.stack([p[..., 0], v, p[..., 1]], -1), np.stack([t2[..., 0] * nu - n2[..., 0] * nd, nv, t2[..., 1] * nu - n2[..., 1] * nd], -1)
    def _sheet(s, e, U, V, mat, holes=(), out=None, d=0., flip=False, grid=.5):
        if holes:
            b = [np.c_[U, np.full(len(U), V[0])], np.c_[np.full(len(V), U[-1]), V][1:], np.c_[U[::-1], np.full(len(U), V[-1])][1:], np.c_[np.full(len(V), U[0]), V[::-1]][1:-1]]; q, F = fill(np.concatenate(b), holes, grid=0, extra=None)
            G = np.stack(np.meshgrid(U[1:-1], V[1:-1]), -1).reshape(-1, 2); ok = np.ones(len(G), bool)
            for l in holes: ok &= ~inside(l, G) & (near(l, G) > .10)
            q, F = fill(np.concatenate(b), holes, grid=0, extra=G[ok]); u, v = q.T
        else: u, v = [w.ravel() for w in np.meshgrid(U, V, indexing='ij')]; F = quads(len(U), len(V))
        o = out(v) if out else np.zeros(len(v)); g = (out(v + .01) - out(v - .01)) / .02 if out else 0.
        if out and not e.round: L = U[-1] - U[0]; w = (u - U[0]) / L; u = u - (1 - w) * o * e.t0 + w * o * e.t1
        P, N = s._lay(e, u, v, d - o, 0, -g, -1.); s.add(P, -N if flip else N, F, mat)
    def _hole(s, e, o, y=None):                                                 # an opening's outline on its side, in (u, v)
        q, _ = outline(o); c = e.at(o['u']); return q + [c, o['y']], c
    def _dense(s, q): return q if s.lean is None else np.concatenate([a + (b - a) * steps(0, 1, .3 / max(np.linalg.norm(b - a), .01))[:-1, None] for a, b in zip(q, np.roll(q, -1, 0))])      # in a wall that leans out, its long sides in short pieces
    def _open(s, e, o, thick=None):                                            # its reveals, its back, the band about it, what stands in it
        q, c = s._hole(e, o); D = thick if o['through'] and thick else o['depth']; arch = o['arch'] not in (False, None); n = len(q)
        lp = np.r_[q, q[:1]]; ds = steps(0, D, .28 if D < 1 else .4); mat = o['reveal'] or 'wall'
        for i, j in ([(0, 1)] + ([(1, 2), (2, n - 1), (n - 1, n)] if arch else [(1, 2), (2, 3), (3, 4)])):      # sill, jamb, the arch, jamb
            w = lp[i:j + 1]
            if len(w) < 2: continue
            if i == 0: w = np.c_[steps(w[0][0], w[1][0], .4), np.full(len(steps(w[0][0], w[1][0], .4)), w[0][1])]
            elif j - i == 1: t = steps(0, 1, .45 / max(np.linalg.norm(w[1] - w[0]), .01)); w = w[0] + (w[1] - w[0]) * t[:, None]
            g = unit(np.gradient(w, axis=0)); nn = np.c_[-g[:, 1], g[:, 0]]; u, d = [k.T for k in np.meshgrid(w[:, 0], ds)]; v = np.repeat(w[:, 1][:, None], len(ds), 1); P, N = s._lay(e, u, v, d, nn[:, :1], nn[:, 1:], 0.); s.add(P, N, quads(len(w), len(ds)), 'floor' if i == 0 else mat)
        if o['back']:
            z, F = fill(s._dense(q), grid=.35 if o['back'] in ('deep', 'wall') else .5); P, N = s._lay(e, z[:, 0], z[:, 1], D); s.add(P, N, F, o['back'], uv=np.c_[(z[:, 0] - c) / o['w'] * 2, (z[:, 1] - o['y']) / o['h']])
        w, hh = o['w'], o['h']; fr = o['frame']
        faces = [(e, 1)] if not (o['through'] and thick) else [(e, 1), (e, -1)]
        for _, sd in faces:                                                    # sd -1: on the far face
            if fr:
                pr = np.array([(0, .04), (0, -o['out']), (fr, -o['out']), (fr, .04)]) if arch else np.array([(0, .04), (0, -o['out']), (fr, -o['out']), (fr, .04)]); sp, sn = soft(pr, [0, min(.02, fr * .3), min(.02, fr * .3), 0], seg=1)
                way = np.r_[q[1:], q[:1]] if arch else q[[1, 2, 3, 0]]
                if arch and s.lean: t = steps(0, 1, .08)[:, None]; way = np.r_[way[0] + (way[1] - way[0]) * t[:-1], way[1:-1], way[-2] + (way[-1] - way[-2]) * t[1:]]
                if arch: g = np.r_[[(1., 0)], unit(np.gradient(way[1:-1], axis=0)) @ np.array([[0, -1.], [1, 0]]), [(-1., 0)]]; k = np.ones(len(way))
                else: g = np.array([(1., 0), (1, 1), (-1, 1), (-1, 0)]); k = 1
                hard = [0, 1, 2, 3] if not arch else None
                O = sp[:, 0]; Z = sp[:, 1]; u = way[:, 0][:, None] + g[:, 0][:, None] * O[None]; v = way[:, 1][:, None] + g[:, 1][:, None] * O[None]
                if sd > 0: d = np.repeat(Z[None], len(way), 0); nd = np.repeat(sn[:, 1][None], len(way), 0)
                else: d = D - np.repeat(Z[None], len(way), 0); nd = -np.repeat(sn[:, 1][None], len(way), 0)
                sg = -1 if sn[len(sn) // 2][1] > 0 else 1
                if arch: P, N = s._lay(e, u, v, d, g[:, :1] * sn[:, 0][None] * sg, g[:, 1:] * sn[:, 0][None] * sg, nd * sg); s.add(P, N, quads(len(way), len(sp)), o['mat'])
                else:
                    for i in range(3):
                        t = [(1, 0), (0, 1), (-1, 0)][i]; P, N = s._lay(e, u[i:i + 2], v[i:i + 2], d[i:i + 2], t[0] * sn[:, 0][None] * sg, t[1] * sn[:, 0][None] * sg, nd[i:i + 2] * sg); s.add(P, N, quads(2, len(sp)), o['mat'])
            with s.at(*s._frame(e, c, o['y'], 0 if sd > 0 else D, sd)):
                if o['sill']: s.box(w + 2 * fr + .10, .10, .16, o['mat'], (0, -.10, .06), .02)
                if o['key'] and arch: s.box(.17, fr + .12, o['out'] + .12, o['mat'], (0, hh - .03, (o['out'] + .02) / 2), .02)
                if o['hood']: s.canopy(w + 2 * fr + .3, .5, p=(0, hh + fr + .12, 0), mat=o['hood'] if isinstance(o['hood'], str) else 'roof')
        with s.at(*s._frame(e, c, o['y'], 0, 1)):
            if o['leaf'] and o['back']: s.leaf(o, D)
            if o['inside']:
                with s.at((0, 0, -D * .52)):
                    if callable(o['inside']): o['inside'](s)
                    else: getattr(s, o['inside'])(h=(hh - .25) * .92)
    def _frame(s, e, u, y, d=0., sd=1):
        p, n = e.p(np.array(u, float), np.array(d, float)), e.nor(np.array(u, float)) * sd; return (p[0], y, p[1]), float(np.degrees(np.arctan2(n[0], n[1])))
    def leaf(s, o, D):
        """a door of two leaves half open is not needed: one shut leaf of boards with a ring, set back in its arch"""
        q, _ = outline({**o, 'w': o['w'] * .999, 'h': o['h']}); z = -D * .62; V, F = fill(q, grid=0); s.add(np.c_[V, np.full(len(V), z)], np.tile([0, 0, 1.], (len(V), 1)), F, o['leaf'])
        w = o['w']; s.box(.035, o['h'] * .985, .02, 'wood2', (0, 0, z + .012), .005)
        for y in (.18, .55): s.box(w * .98, .07, .03, 'bronze', (0, o['h'] * y, z + .016), .008)
        s.ball(.05, 'gold', (w * .13, o['h'] * .42, z + .05), m=6)
    def mass(s, foot, y0, y1, mat='wall', top='floor', open=(), bev=.045, bottom=False, holes=(), grid=.5, out=None):
        """a solid thing over an outline: its walls with openings, its top a floor (None: open); holes: outlines cut out of the top; out(y): how far the wall stands out at a height (a flaring foot, a leaning wall)"""
        own = foot; foot = s._seamed(foot, open); E = foot.segs; n = len(E); V = steps(y0, y1 - bev, grid)
        if bottom: V = steps(y0 + bev, y1 - bev, grid)
        byside = {}
        for o in open: byside.setdefault(id(foot.side(o['side'])), []).append(o)
        for i, e in enumerate(E):
            c0, c1 = bev * abs(e.t0), bev * abs(e.t1); mine = byside.get(id(e), []); U = e.U(grid, c0, e.L - c1); s.lean = out; H = [s._dense(s._hole(e, o)[0]) for o in mine]; far = []      # (openings lean out with their wall)
            for o in open:                                                      # a passage comes out on the far side
                if o['through'] and not foot.ring and foot.segs[(E.index(foot.side(o['side'])) + n // 2) % n] is e: H.append(s._hole(e, {**o, 'u': -o['u']})[0])
            s.lean = None; s._sheet(e, U, V, mat, H, out, grid=grid); s.lean = out
            for o in mine: s._open(e, o, thick=s._across(foot, e) if o['through'] else None)
            s.lean = None
            if top or bev:
                P, N = [], []
                for q in ([1] if not bottom else [1, -1]):
                    v0, v1 = (y1 - bev, y1) if q > 0 else (y0 + bev, y0); o_ = out(np.array([v0]))[0] if out else 0.
                    w = (U - U[0]) / max(U[-1] - U[0], 1e-9); u = U - (0 if e.round else (1 - w) * o_ * e.t0 - w * o_ * e.t1); d = np.array([0., bev]) - o_; UU, DD = np.meshgrid(u, d, indexing='ij'); VV = np.repeat(np.array([[v0, v1]]), len(U), 0); P, N = s._lay(e, UU, VV, DD, 0, np.array([[0, q]]), np.array([[-1, 0]])); s.add(P, N, quads(len(U), 2), mat)
            nx = E[(i + 1) % n]
            if abs(e.t1) > 0 and (foot.closed or i < n - 1):                    # the cut corner between this side and the next
                o_ = out(V) if out else np.zeros(len(V)); A, Na = s._lay(e, U[-1] + o_ * e.t1, V, -o_); B, Nb = s._lay(nx, c1 - o_ * nx.t0, V, -o_); s.add(np.stack([A, B]), np.stack([Na, Nb]), quads(2, len(V)), mat)
                for q, v0, v1 in ([(1, y1 - bev, y1)] + ([(-1, y0 + bev, y0)] if bottom else [])):
                    k = -1 if q > 0 else 0; C, _ = s._lay(e, U[-1] + o_[k] * e.t1, v1, bev - o_[k]); s.add([A[k], B[k], C], [Na[k], Nb[k], (0, q, 0)], [(0, 1, 2)], mat)
        o_ = float(out(np.array([y1]))[0]) if out else 0.
        for q, y, m in ([(1, y1, top)] if top else []) + ([(-1, y0, mat)] if bottom else []):
            d = bev - (o_ if q > 0 else (float(out(np.array([y0]))[0]) if out else 0.)); z, F = fill(foot.line(d, grid), [w.line(0, grid) if isinstance(w, Foot) else w for w in holes], grid); s.add(np.c_[z[:, 0], np.full(len(z), y), z[:, 1]], np.tile([0., q, 0], (len(z), 1)), F, m)
        return Mass(s, own, y0, y1)
    def _seamed(s, foot, open): return Foot([foot.segs[0].seam([(o['u'], np.degrees((o['w'] / 2 + o['frame'] + .12) / foot.segs[0].r)) for o in open])], True, foot.names) if foot.ring and open else foot
    def _across(s, foot, e): i = foot.segs.index(e); f = foot.segs[(i + len(foot.segs) // 2) % len(foot.segs)]; return abs((f.a - e.a) @ e.n)
    def wall(s, foot, t, y0, y1, mat='wall', top='trim', open=(), bev=.035, grid=.5, inner=None, bottom=False):
        """a wall of thickness t along an outline, set inward from it; both faces, its top, its ends; openings go through it (passage) or not"""
        own = foot; foot = s._seamed(foot, open); E = foot.segs; n = len(E); V = steps(y0, y1 - bev, grid); byside = {}
        for o in open: byside.setdefault(id(foot.side(o['side'])), []).append(o)
        for i, e in enumerate(E):
            c0, c1 = (bev * abs(e.t0) if e.t0 or (not foot.closed and i == 0) else 0), (bev * abs(e.t1) if e.t1 else 0); mine = byside.get(id(e), []); U = e.U(grid, c0, e.L - c1); H = [s._hole(e, o)[0] for o in mine]; s._sheet(e, U, V, mat, H)
            a, b = max(t * e.t0, 0) + 0, e.L - max(t * e.t1, 0); W = U.copy(); W[0], W[-1] = t * e.t0, e.L - t * e.t1; W = np.sort(W); s._sheet(e, W, V, inner or mat, [q for q, o in zip(H, mine) if o['through']], d=t, flip=True)
            for o in mine: s._open(e, o, thick=t if o['through'] else None)
            for d, k in ((0., 1), (t, -1)):                                    # the cut along the top's two edges
                u = U if k > 0 else W; UU, _ = np.meshgrid(u, [0, 1], indexing='ij'); DD = np.repeat([[d, d + k * bev]], len(u), 0); VV = np.repeat([[y1 - bev, y1]], len(u), 0); 
                if len(u): UU = UU.astype(float); UU[0, 1] += (k * bev * e.t0 if not (k > 0) else 0); UU[-1, 1] -= (k * bev * e.t1 if not (k > 0) else 0)
                P, N = s._lay(e, UU, VV, DD, 0, np.array([[0, 1]]), np.array([[-k, 0]])); s.add(P, N, quads(len(u), 2), mat)
                if bottom: P, N = s._lay(e, UU, np.full_like(VV, y0), np.repeat([[0., t]], len(u), 0) if k > 0 else DD, 0, -1, 0); (s.add(P, N, quads(len(u), 2), mat) if k > 0 else None)
            if top:                                                            # its top
                k = len(U); T = np.linspace(0, 1, 2); A = s._lay(e, U, y1, np.full(len(U), bev))[0]; B = s._lay(e, np.interp(np.linspace(0, 1, len(U)), np.linspace(0, 1, len(W)), W) + np.r_[-bev * e.t0, np.zeros(len(U) - 2), bev * e.t1] if len(U) > 1 else W, y1, np.full(len(U), t - bev))[0]; s.add(np.stack([A, B], 1), np.tile([0, 1., 0], (2 * k, 1)), quads(k, 2), top)
            nx = E[(i + 1) % n]
            if e.t1 and (foot.closed or i < n - 1): A, Na = s._lay(e, np.full(len(V), U[-1]), V, 0.); B, Nb = s._lay(nx, np.full(len(V), c1), V, 0.); s.add(np.stack([A, B]), np.stack([Na, Nb]), quads(2, len(V)), mat); C, _ = s._lay(e, U[-1], y1, bev); s.add([A[-1], B[-1], C], [Na[-1], Nb[-1], (0, 1, 0)], [(0, 1, 2)], mat)
            if not foot.closed:                                                # its ends
                for j, u, q in ((0, 0., -1), (n - 1, e.L, 1)):
                    if i == j: dd = steps(0, t, .4); DD, VV = np.meshgrid(dd, np.r_[V, y1], indexing='ij'); P, N = s._lay(e, np.full(DD.shape, u), VV, DD, q, 0, 0); s.add(P, N, quads(len(dd), len(V) + 1), mat)
        return Mass(s, own, y0, y1)
    # ---- what runs along a wall
    def course(s, foot, y, prof=CORNICE, mat='trim', k=1., sides=None, base=0., step=.6):
        """a moulded band round an outline; prof: ((out, up) .. from the wall and back to it, how each corner is rounded); sides: only some; base: the wall's own standing out there"""
        q, r = prof; q = np.array(q, float) * k; P0, N0 = soft(q, np.array(r) * k, seg=2); O, H_ = P0.T; n = len(foot.segs)
        for i, e in enumerate(foot.segs):
            if sides is not None and i not in [foot.names.get(w, w) if isinstance(w, str) else w for w in sides]: continue
            alone = sides is not None; U = e.U(step); o = O + base; uu = np.repeat(U[:, None], len(o), 1)
            if not e.round and not alone: uu[0] -= o * e.t0; uu[-1] += o * e.t1
            P, N = s._lay(e, uu, (y + H_)[None], -o[None], 0, N0[:, 1][None], -N0[:, 0][None]); s.add(P, N, quads(len(U), len(o)), mat)
            if alone and not (foot.ring):
                for u, sg in ((0., -1), (e.L, 1)): z, F = fill(q, grid=0); P, N = s._lay(e, np.full(len(z), u), y + z[:, 1], -(z[:, 0] + base), sg, 0, 0); s.add(P, N, F, mat)
    def dentils(s, foot, y, h=.12, w=.12, out=.10, gap=.24, mat='trim', sides=None, base=0.):
        for i, e in enumerate(foot.segs):
            if sides is not None and i not in [foot.names.get(q, q) if isinstance(q, str) else q for q in sides]: continue
            n = max(1, int(round(e.L / gap)))
            if e.L < .5: continue
            for j in range(n):
                with s.at(*s._frame(e, (j + .5) * e.L / n, y, -base)): 
                    X, Z, B = w / 2, out, -.03; q = [(-X, 0, Z), (X, 0, Z), (X, h, Z), (-X, h, Z), (-X, 0, Z), (-X, h, Z), (-X, h, B), (-X, 0, B), (X, 0, Z), (X, h, Z), (X, h, B), (X, 0, B), (-X, 0, B), (X, 0, B), (X, 0, Z), (-X, 0, Z), (-X, h, B), (X, h, B), (X, h, Z), (-X, h, Z)]
                    s.add(q, [n_ for n_ in ((0, 0, 1), (-1, 0, 0), (1, 0, 0), (0, -1, 0), (0, 1, 0)) for _ in range(4)], [(a + u, a + v, a + w_) for a in range(0, 20, 4) for u, v, w_ in ((0, 1, 2), (0, 2, 3))], mat)
    def band(s, foot, y, h=.42, kind='key', mat='ink', ground=None, unit_=None, sides=None, base=0., thick=.13):
        """a painted band: 'key' a running meander, 'wave', 'check', 'tooth' (triangles), 'dots', 'line'; ground: a coat of colour under it"""
        for i, e in enumerate(foot.segs):
            if sides is not None and i not in [foot.names.get(q, q) if isinstance(q, str) else q for q in sides]: continue
            if e.L < .3: continue
            L0, L1 = -base * e.t0, e.L + base * e.t1; L = L1 - L0; U = {'key': 1.18, 'wave': 1.0, 'check': 1.0, 'tooth': .9, 'dots': .9, 'line': 2}[kind] * h if unit_ is None else unit_; n = max(1, int(round(L / U))); g = L / n
            if ground: u = e.U(max(.10, np.sqrt(.03 * e.r)), 0, e.L) if e.round else np.linspace(L0, L1, max(2, int(L / .6) + 1)); a, b = np.meshgrid(u, [y, y + h], indexing='ij'); P, N = s._lay(e, a, b, -base - .006); s.add(P, N, quads(len(u), 2), ground, occ=False)
            R = []; T = []; t = thick * h
            if kind == 'key':                                                  # in tenths of the band: the line runs along the foot, climbs, turns in on itself
                w = 1 / 7.; m = [(0, 0, 7, 1), (0, 1, 1, 6), (1, 6, 5, 7) , (4, 3, 5, 6), (2, 3, 4, 4)]; m = [(0, 0, 1, 7), (1, 6, 6, 7), (5, 2, 6, 6), (3, 2, 5, 3), (3, 3, 4, 5)] + [(1, 0, 7, 1)]; R = [(a * w, b * w, c * w, d * w) for a, b, c, d in m]
            elif kind == 'check': R = [(0, 0, .5, .5), (.5, .5, 1, 1)]
            elif kind == 'line': R = [(0, 0, 1, 1)]
            elif kind == 'tooth': T = [[(.06, 0), (.94, 0), (.5, 1)]]
            elif kind == 'dots': a = np.linspace(0, TAU, 11)[:-1]; T = [[(.5, .5), (.5 + .30 * np.cos(p) * h / g, .5 + .30 * np.sin(p)), (.5 + .30 * np.cos(q) * h / g, .5 + .30 * np.sin(q))] for p, q in zip(a, np.roll(a, -1))]
            elif kind == 'wave':
                c = np.array([.60, .42]); a = np.linspace(-.9, 1.35 * np.pi, 12); r = np.linspace(.40, .13, 12); q = c + np.c_[-np.cos(a) * r, np.sin(a) * r]; q = np.r_[[(0., .06), (.16, .10)], q[1:]]; wd = np.r_[.05, .07, np.linspace(.085, .05, 11)]; gq = unit(np.gradient(q, axis=0)); nn = np.c_[-gq[:, 1], gq[:, 0]] * wd[:, None]; A, B = q + nn, q - nn
                for j in range(len(q) - 1): T += [[A[j], B[j], A[j + 1]], [A[j + 1], B[j], B[j + 1]]]
                R = [(0, 0, 1, .09)]
            pp, FF = [], []; k = 0
            if e.round: R = [(a + (c - a) * i / m, b, a + (c - a) * (i + 1) / m, d) for a, b, c, d in R for m in [max(1, int(np.ceil((c - a) * g / np.sqrt(.032 * e.r) - .05)))] for i in range(m)]      # (on a round wall its lines bend with it)
            for j in range(n):
                for a, b, c, d in R: pp += [(j + a, b), (j + c, b), (j + c, d), (j + a, d)]; FF += [(k, k + 1, k + 2), (k, k + 2, k + 3)]; k += 4
                for tr in T: pp += [(j + p[0], p[1]) for p in tr]; FF.append((k, k + 1, k + 2)); k += 3
            pp = np.array(pp); P, N = s._lay(e, L0 + pp[:, 0] * g, y + pp[:, 1] * h, -base - .012); s.add(P, N, FF, mat, occ=False)
    def oculus(s, r=.8, p=(0, 0, 0), turn=0., mat='trim', back='glass', bars=True, out=.16):
        """one great round window laid on a wall (z out of it, its middle at p): a deep round frame, a cross of stone in it"""
        with s.at(p, turn), s.at((0, 0, 0), tip=90):
            s.lathe([(r, -.35), (r + .20, -.35), (r + .20, out), (r, out)], mat, [0, 0, .04, .04], 36); s.lathe([(r, out), (r, -.35)], 'deep', m=36)
            a = np.linspace(0, TAU, 29)[:-1]; P = np.r_[[(0, .012, 0)], np.c_[(r + .01) * np.sin(a), 0 * a + .012, (r + .01) * np.cos(a)]]; i = np.arange(28) + 1; s.add(P, np.tile([0, 1., 0], (29, 1)), np.c_[0 * i, i, np.roll(i, -1)], back, uv=np.c_[P[:, 0] / r, .5 - P[:, 2] / r / 2])
            if bars: s.box(.09, .08, 2 * r, mat, (0, .01, 0), .02); s.box(2 * r, .08, .09, mat, (0, .01, 0), .02)
    def swell(s, a0, a1, y, r0, r1, h=1.1, mat='wall', n=9):
        """the hollow quarter round that carries a walk round a drum: from the wall (r0, h under y) up and out to r1 at y"""
        t = np.linspace(0, np.pi / 2, n); q = np.c_[r0 + (r1 - r0) * (1 - np.cos(t)), y - h + h * np.sin(t)]; m = unit(np.c_[h * np.cos(t), -(r1 - r0) * np.sin(t)]); A = np.radians(steps(a0, a1, 8.)); S, C = np.sin(A)[:, None], np.cos(A)[:, None]; o = np.ones((len(A), 1))
        s.add(np.stack([S * q[:, 0], o * q[:, 1], C * q[:, 0]], -1), np.stack([S * m[:, 0], o * m[:, 1], C * m[:, 0]], -1), quads(len(A), n), mat); V, F = fill(np.r_[q, [(r0 - .1, y), (r0 - .1, y - h)]], grid=.4)
        for a, sg in ((A[0], -1), (A[-1], 1)): s.add(np.c_[V[:, 0] * np.sin(a), V[:, 1], V[:, 0] * np.cos(a)], np.tile([sg * np.cos(a), 0, -sg * np.sin(a)], (len(V), 1)), F, mat)
    def parapet(s, r, a0, a1, y, h=.34, w=.15, mat='trim', posts=True):
        """a low plain wall round an edge, a squat post at each end of it"""
        s.lathe([(r - w / 2, y - .02), (r - w / 2, y + h), (r + w / 2, y + h), (r + w / 2, y - .02)][::-1], mat, [0, .035, .035, 0], max(2, int(np.ceil(abs(a1 - a0) / 7.5))), a0=a0, a1=a1)
        for a in (a0, a1) if posts else ():
            with s.at((r * np.sin(np.radians(a)), y, r * np.cos(np.radians(a))), a): s.box(.27, h + .16, .27, mat, (0, -.01, 0), .035, bottom=False)
    def crenels(s, foot, y, w=.42, h=.42, t=.26, gap=.40, mat='wall', cap='trim', inset=0., sides=None, every=None):
        """merlons along an edge, each with its little cap"""
        for i, e in enumerate(foot.segs):
            if sides is not None and i not in [foot.names.get(q, q) if isinstance(q, str) else q for q in sides]: continue
            n = max(1, int(round(e.L / (w + gap)))) if foot.ring else max(2, int(round((e.L - w) / (w + gap))) + 1)
            for j in range(n):
                if every and not every(i, j): continue
                u = (j + .5) * e.L / n if foot.ring else w / 2 + j * (e.L - w) / (n - 1)
                with s.at(*s._frame(e, u, y, inset + t / 2)): s.box(w, h, t, mat, bev=.03, bottom=False); s.box(w + .07, .07, t + .07, cap, (0, h - .01, 0), .02)
    def rail(s, foot, y, h=.62, kind='bars', mat='marble', cap='rail', inset=.12, sides=None, gap=.24, post=1.7, ends=(0., 0.)):
        """a balustrade set in from an edge: 'bars' | 'solid' (a low wall) | 'turned'; sides: only some; ends: how much is left free at each end of an open line"""
        S = range(len(foot.segs)) if sides is None else [foot.names.get(q, q) if isinstance(q, str) else q for q in sides]
        for i in S:
            e = foot.segs[i]; a, b = inset * max(e.t0, 0) + ends[0], e.L - inset * max(e.t1, 0) - ends[1]
            if b - a < .3: continue
            U = e.U(.6, a, b) if e.round else np.array([a, b]); D = lambda x: np.full(len(U), inset + x)
            for y0, y1, w, m in ([(h - .08, h, .075, cap), (.05, .12, .05, mat)] if kind != 'solid' else [(-.02, h - .07, .075, mat), (h - .07, h, .11, cap)]):      # each a bar along the line
                pr = np.array([(-w, y0), (-w, y1), (w, y1), (w, y0)]); P0, N0 = soft(pr, .015 if m == cap or kind == 'solid' else 0, True, seg=1); u, _ = np.meshgrid(U, P0[:, 0], indexing='ij'); P, N = s._lay(e, u, (y + P0[:, 1])[None], (inset + P0[:, 0])[None], 0, -N0[:, 1][None], -N0[:, 0][None]); F = quads(len(P0), len(U), True); F = F // len(U) + (F % len(U)) * len(P0); s.add(P, N, F, m)
                for u_, sg in ((U[0], -1), (U[-1], 1)):
                    if not foot.ring: P, N = s._lay(e, np.full(4, u_), y + pr[:, 1], inset + pr[:, 0], sg, 0, 0); s.add(P, N, [(0, 1, 2), (0, 2, 3)], m)
            np_ = max(1, int(round((b - a) / post)))
            for j in range(np_ + (0 if foot.ring else 1)):
                with s.at(*s._frame(e, a + (b - a) * j / np_, y, inset)): s.box(.20, h + .05, .20, mat, (0, -.01, 0), 0, bottom=False); s.box(.25, .06, .25, mat, (0, h + .03, 0), .02)
            if kind != 'solid':
                n = max(1, int((b - a) / gap))
                for j in range(n):
                    u = a + (b - a) * (j + .5) / n
                    if min(abs(u - (a + (b - a) * q / np_)) for q in range(np_ + 1)) < .14: continue
                    with s.at(*s._frame(e, u, y, inset)):
                        if kind == 'turned': s.lathe([(.03, .1), (.055, .22), (.03, .36), (.04, h - .08)], mat, m=6, smooth=5)
                        else: s.lathe([(.032, .1), (.032, h - .07)], mat, m=5)
    # ---- roofs and tops
    def dome(s, r, h=None, kind='dome', mat='tile', p=(0, 0, 0), ribs=0, m=None, finial=True, lip='trim', drum=0.):
        """kinds: 'dome' half a ball, 'onion', 'low' a shallow curved roof, 'cone' softly hollow, 'bell', 'bud' slender; ribs swell round it; on a low ring"""
        m = m or (ribs * 4 if ribs else max(16, int(20 * np.sqrt(r)) // 2 * 2)); hh = h or dict(dome=r, onion=2.0 * r, low=.42 * r, cone=1.5 * r, bell=1.5 * r, bud=2.6 * r)[kind]; t = np.linspace(0, 1, 13)
        with s.at(p):
            y = 0.
            if lip: s.lathe([(0, 0), (r + .02, 0), (r + .10, .06), (r + .10, .16), (r - .02, .20), (r - .1, .20)], lip, [0, .02, .03, .03, 0, 0], max(m if not ribs else 28, 20)); y = .17
            if drum: s.lathe([(r, y), (r, y + drum)], 'wall', m=m); y += drum
            if kind == 'dome': q = np.c_[r * np.cos(t * np.pi / 2), hh * np.sin(t * np.pi / 2)]
            elif kind == 'low': R = (r * r + hh * hh) / 2 / hh; a = np.arcsin(r / R) if hh < r else np.pi / 2; w = a * (1 - t); q = np.c_[R * np.sin(w), R * np.cos(w) - R + hh]
            elif kind == 'cone': q = np.c_[r * (1 - t) ** 1.18, hh * (t ** .94)]; q[-1, 0] = 0
            else:
                pts = dict(onion=[(.86, 0), (1.10, .13), (1.17, .26), (1.02, .43), (.66, .60), (.30, .74), (.10, .88), (0, 1)], bell=[(1.0, 0), (.94, .10), (.80, .32), (.66, .55), (.45, .78), (.20, .93), (0, 1)], bud=[(.9, 0), (1.02, .15), (.96, .33), (.70, .56), (.38, .77), (.12, .93), (0, 1)])[kind]; q = np.array(pts) * [r, hh]
            q = q + [0, y]
            if kind in ('dome', 'low', 'cone'): g = np.gradient(q, axis=0); s._turn(q, unit(np.c_[g[:, 1], -g[:, 0]]), mat, m, ribs)
            else: s.lathe(q, mat, m=m, smooth=16, ribs=ribs, rib=.07)
            if kind == 'cone' or kind == 'low': s.lathe([(r - .03, y - .01), (r + .14, y - .05), (r + .14, y + .03), (r * .97, y + .10)], mat, [0, .02, .02, 0], m)
            if finial: s.finial(.55 * max(.6, min(1.3, r)) if finial is True else finial, (0, y + hh - .03, 0))
        return y + hh
    def _turn(s, q, n, mat, m, ribs=0, rib=.05):
        t = np.linspace(0, TAU, m, endpoint=False); k = 1 + (rib * (np.abs(np.sin(t * ribs / 2)) - .6) if ribs else 0 * t); S, C = np.sin(t)[:, None], np.cos(t)[:, None]; R = q[:, 0][None] * k[:, None]; Y = np.stack([n[:, 0][None] * S, np.repeat(n[:, 1][None], m, 0), n[:, 0][None] * C], -1)
        if ribs: dk = (rib * np.cos(t * ribs / 2) * np.sign(np.sin(t * ribs / 2)) * ribs / 2)[:, None] * n[:, 0][None]; Y = Y - np.stack([C * dk, 0 * dk, -S * dk], -1)
        s.add(np.stack([R * S, np.repeat(q[:, 1][None], m, 0), R * C], -1), Y, quads(m, len(q), True), mat)
    def finial(s, h=.6, p=(0, 0, 0), mat='gold'): s.lathe(np.array([(.055, 0), (.10, .06), (.05, .14), (.045, .2), (.15, .32), (.16, .42), (.07, .56), (.03, .7), (0, 1.0)]) * [h, h], mat, m=8, smooth=14, p=p)
    def roof(s, w, d, h=1., over=.18, mat='roof', p=(0, 0, 0), kind='hip', gable='wall', thick=.10):
        """a tiled roof over a rectangle: 'hip', 'gable', or 'curve' (a round barrel roof along z)"""
        W, D = w / 2 + over, d / 2 + over
        with s.at(p):
            if kind == 'curve':
                a = np.linspace(np.pi, 0, 15); q = np.c_[W * np.cos(a), h * np.sin(a)]; n = unit(np.c_[np.cos(a) / W, np.sin(a) / h]); Z = steps(-D, D, .6); i = q * (1 - thick / max(W, h))
                for l, sg in ((q, 1), (i, -1)): s.add(np.stack([np.repeat(l[:, :1], len(Z), 1), np.repeat(l[:, 1:], len(Z), 1), np.repeat(Z[None], len(l), 0)], -1), np.repeat(np.c_[n, np.zeros(len(n))][:, None] * sg, len(Z), 1), quads(len(l), len(Z)), mat)
                for z, sg in ((-D, -1), (D, 1)): s.add(np.r_[np.c_[q, np.full(15, z)], np.c_[i, np.full(15, z)]], np.tile([0, 0, sg], (30, 1)), quads(2, 15), mat)
                if gable:
                    b = np.r_[(q * [(w / 2 - .02) / W, .93])]; V, F = fill(b, grid=0)
                    for z, sg in ((-d / 2 + .05, -1), (d / 2 - .05, 1)): s.add(np.c_[V, np.full(len(V), z)], np.tile([0, 0, sg], (len(V), 1)), F, gable)
                return
            rdg = max(D - W, 0) if kind == 'hip' else D; A = [(-W, 0, D), (W, 0, D), (W, 0, -D), (-W, 0, -D)]; T = [(0, h, rdg), (0, h, -rdg)]
            def face(c):
                c = np.array(c, float); n = unit(np.cross(c[1] - c[0], c[-1] - c[0])); n = n if n[1] > 0 or abs(n[1]) < 1e-6 else -n; s.add(c, np.tile(n, (len(c), 1)), [(0, i, i + 1) for i in range(1, len(c) - 1)], mat)
                for u in (c - [0, thick, 0],): s.add(u, np.tile(-n, (len(c), 1)), [(0, i, i + 1) for i in range(1, len(c) - 1)], mat)
            face([A[1], A[2], T[1], T[0]] if rdg > 0 else [A[1], A[2], T[0]]); face([A[3], A[0], T[0], T[1]] if rdg > 0 else [A[3], A[0], T[0]])
            if kind == 'hip': face([A[0], A[1], T[0]]); face([A[2], A[3], T[1]])
            elif gable:
                for z, sg in ((d / 2 - .02, 1), (-d / 2 + .02, -1)): s.add([(-w / 2, -.02, z), (w / 2, -.02, z), (0, h - .02 - h * over / W, z)], [(0, 0, sg)] * 3, [(0, 1, 2)], gable)
            for i in range(4): 
                a, b = np.array(A[i], float), np.array(A[(i + 1) % 4], float)
                if kind == 'gable' and i in (0, 2): m_ = np.array([0, h, a[2]]); [s._strip(q0, q1, thick, mat, (0, 0, np.sign(a[2]))) for q0, q1 in ((a, m_), (m_, b))]
                else: s._strip(a, b, thick, mat, unit(np.cross(b - a, [0, 1., 0])))
            hips = [(A[0], T[0]), (A[1], T[0]), (A[2], T[1]), (A[3], T[1])] if kind == 'hip' else []
            for a, b in hips + ([(T[0], T[1])] if rdg > 0 else []): s.tube([a, b], .055, mat, m=6)
    def _strip(s, a, b, t, mat, n): s.add([a, b, np.array(b) - [0, t, 0], np.array(a) - [0, t, 0]], np.tile(np.asarray(n, float), (4, 1)), [(0, 1, 2), (0, 2, 3)], mat)
    def canopy(s, w, d, p=(0, 0, 0), mat='roof', h=.28):
        """a small curved roof over a door or a window, on two brackets"""
        with s.at(p):
            a = np.linspace(np.pi, 0, 11); X = np.c_[w / 2 * np.cos(a), h * np.sin(a)]; n = unit(np.c_[np.cos(a) * h, np.sin(a) * w / 2]); i = X - n * .07
            for l, sg in ((X, 1), (i, -1)): s.add(np.stack([np.repeat(l[:, :1], 2, 1), np.repeat(l[:, 1:], 2, 1), np.repeat([[0, d]], 11, 0)], -1), np.repeat(np.c_[n * sg, np.zeros(11)][:, None], 2, 1), quads(11, 2), mat)
            s.add(np.r_[np.c_[X, np.full(11, d)], np.c_[i, np.full(11, d)]], np.tile([0, 0, 1.], (22, 1)), quads(2, 11), mat)
            for x in (-w / 2 + .12, w / 2 - .12): s.bracket(.36, .34, .13, p=(x, -.02, 0))
    def bracket(s, out=.35, h=.4, w=.14, p=(0, 0, 0), mat='trim'):
        """a corbel under something that stands out; its top at p"""
        a = np.linspace(0, np.pi / 2, 7); c = np.c_[out * (1 - np.sin(a)) + .04, -h * np.cos(a)]; q = np.r_[[(0, 0), (out, 0), (out, -.09)], np.c_[.05 + (out - .05) * (1 - np.sin(a)), -.09 - (h - .09) * np.sin(a) * 1.0]][:], ; q = q[0]; q = np.r_[q, [(0, -h)]]; s.slab(q, w, mat, p)
    def slab(s, q, w, mat='marble', p=(0, 0, 0), turn=0., holes=(), frame_=0):
        """a flat shape (out along z, up) of thickness w along x, its middle at p: brackets, buttresses, gables, crane arms"""
        with s.at(p, turn):
            q = np.asarray(q, float); V, F = fill(q, holes, grid=.45 if len(holes) else 0)
            for l in holes:                                                     # a band round each opening, on its outer side
                a, b = l[1:], l[1:] + 0; g = unit(np.gradient(l[1:], axis=0)); n = np.c_[g[:, 1], -g[:, 0]]; n = np.r_[n, n[-1:]]; a = np.r_[l[1:], l[:1]]; k = .10; x = frame_ * (w / 2 + .03); s.add(np.stack([np.c_[np.full(len(a), x), a[:, 1], a[:, 0]], np.c_[np.full(len(a), x), a[:, 1] + n[:, 1] * k, a[:, 0] + n[:, 0] * k], np.c_[np.full(len(a), x - frame_ * .06), a[:, 1] + n[:, 1] * k, a[:, 0] + n[:, 0] * k]]), np.stack([np.tile([frame_, 0, 0], (len(a), 1)), np.tile([frame_, 0, 0], (len(a), 1)), np.c_[0 * n[:, 0], n[:, 1], n[:, 0]]]), quads(3, len(a)), 'trim')
            for sg in (1, -1): s.add(np.c_[np.full(len(V), sg * w / 2), V[:, 1], V[:, 0]], np.tile([sg, 0, 0], (len(V), 1)), F, mat)
            A = np.sum(q[:, 0] * np.roll(q[:, 1], -1) - np.roll(q[:, 0], -1) * q[:, 1]); e = unit(np.roll(q, -1, 0) - q); n = np.c_[e[:, 1], -e[:, 0]] * np.sign(A)
            smooth = [abs(n[i] @ n[i - 1]) > .82 and n[i] @ n[i - 1] > 0 for i in range(len(q))]
            for i in range(len(q)):
                j = (i + 1) % len(q); na = unit(n[i] + n[i - 1]) if smooth[i] else n[i]; nb = unit(n[i] + n[j]) if smooth[j] else n[i]
                s.add([(-w / 2, q[i][1], q[i][0]), (w / 2, q[i][1], q[i][0]), (w / 2, q[j][1], q[j][0]), (-w / 2, q[j][1], q[j][0])], [(0, na[1], na[0])] * 2 + [(0, nb[1], nb[0])] * 2, [(0, 1, 2), (0, 2, 3)], mat)
    def buttress(s, h=4., out=.8, w=.7, p=(0, 0, 0), mat='wall', cap='trim', turn=0., steps_=2):
        """a stepped pier against a wall (its back in the wall at z 0), its foot at p"""
        with s.at(p, turn):
            y = 0.; o = out
            for i in range(steps_): 
                hh = h * (.55 if i == 0 and steps_ > 1 else .45 if steps_ > 1 else 1.); s.box(w * (1 - .1 * i), hh, o + .3, mat, (0, y, o / 2 - .15), .04, bottom=False); y += hh; no = o * .55 if i < steps_ - 1 else 0.; s.slab([(-.1, 0), (o + .06, 0), (o + .06, .07), (no, .34), (-.1, .34)], w * (1 - .1 * i) + .1, cap, (0, y - .01, 0)); o = no
    # ---- columns, arches
    def column(s, h=3., r=.17, p=(0, 0, 0), mat='marble', cap='leaf', base=True, m=12, broken=None):
        """cap: 'plain' a cushion and a slab, 'leaf' a flaring bell with a ring, 'ion' two small scrolls; broken: over the sea it stands only so high"""
        if broken:
            with s.at(p):
                b = .30 * r / .17; s.box(3.1 * r, .09, 3.1 * r, mat, bev=.015, bottom=False); s.lathe([(1.5 * r, .08), (1.5 * r, .18), (1.18 * r, .22), (1.0 * r, b)], mat, [0, .04, .02, 0], m); s.lathe([(r, b - .01), (r * .98, broken)], mat, m=m)
                t = np.linspace(0, TAU, m, endpoint=False); X = np.c_[.98 * r * np.sin(t), np.full(m, broken), .98 * r * np.cos(t)]; a = s.fl
                with s.ruin(): Y = X + np.c_[0 * t, .22 * r + .55 * r * np.sin(t + 1.) * .8 + .12 * r * np.sin(3 * t), 0 * t]; Y[:, 1] = np.maximum(Y[:, 1], broken); s.add(np.r_[X, Y], np.tile(np.c_[np.sin(t), 0 * t, np.cos(t)], (2, 1)), quads(2, m)[:].tolist() + [(m - 1, 0, 2 * m - 1), (0, m, 2 * m - 1)], mat); s.add(np.r_[Y, [Y.mean(0)]], np.tile([0, 1., 0], (m + 1, 1)), np.c_[np.arange(m), np.roll(np.arange(m), -1), np.full(m, m)], 'trim')
                with s.whole(): s.lathe([(r * .98, broken), (r * .84, h - .42 * r / .17)], mat, m=m); s._capital(h, r, mat, cap, m)
            return
        with s.at(p):
            b = .30 * r / .17 if base else 0.; c = .42 * r / .17
            if base: s.box(3.1 * r, .09, 3.1 * r, mat, bev=.015, bottom=False); s.lathe([(1.5 * r, .08), (1.5 * r, .18), (1.18 * r, .22), (1.0 * r, b)], mat, [0, .04, .02, 0], m)
            s.lathe([(r, b - .01), (r * 1.03, b + (h - b - c) * .35), (r * .84, h - c)], mat, m=m, smooth=4)
            s._capital(h, r, mat, cap, m)
    def _capital(s, h, r, mat, cap, m):
        c = .42 * r / .17; q = dict(plain=[(.86, 0), (1.05, .05), (1.0, .1), (.92, .14), (1.45, .30)], leaf=[(.86, 0), (1.08, .05), (.88, .1), (.95, .2), (1.55, .31)], ion=[(.86, 0), (1.05, .05), (.95, .12), (1.3, .28)])[cap]; q = np.array(q) * [r, r / .17]; q[:, 1] += h - c; s.lathe(q, mat, .02, m)
        s.box(3.3 * r, .115 * r / .17, 3.3 * r, mat, (0, h - .115 * r / .17, 0), .02)
        if cap == 'ion':
            for x in (-1, 1): 
                with s.at((x * 1.5 * r, h - .24 * r / .17, 0), tip=90): s.lathe([(0, -1.4 * r), (.62 * r, -1.4 * r), (.62 * r, 1.4 * r), (0, 1.4 * r)], mat, [0, .02, .02, 0], 10)
    def arcade(s, n, w=1.4, h=3., t=.42, r=.15, p=(0, 0, 0), turn=0., mat='wall', top=.55, cap='leaf', ends=True, cornice=True):
        """n open arches on columns in a straight row, its middle at p; the wall over them t thick; returns its length and height"""
        L = n * w; H = h + w * .42 + top; a = np.linspace(0, np.pi, 13); R = w * .42
        with s.at(p, turn):
            for i in range(n + 1):
                x = -L / 2 + i * w
                if (i in (0, n)) and ends: s.box(.36, h, t + .06, mat, (x + (.0), 0, 0), .035, bottom=False); s.box(.44, .1, t + .14, 'trim', (x, h - .1, 0), .02)
                else: s.column(h, r, (x, 0, 0), cap=cap)
            e = (.18 if ends else .22); q = [(-L / 2 - e, h), (-L / 2 - e, H), (L / 2 + e, H), (L / 2 + e, h)]
            for i in range(n): cx = L / 2 - (i + .5) * w; q += [(cx + R * np.cos(b), h + R * np.sin(b)) for b in a]
            q = np.array(q); dense = [q[0]]; V, F = fill(q, grid=.4)
            for sg in (1, -1): s.add(np.c_[V, np.full(len(V), sg * t / 2)], np.tile([0, 0, sg], (len(V), 1)), F, mat)
            for i in range(n):                                                   # under each arch, and between them
                cx = -L / 2 + (i + .5) * w; s.add(np.stack([np.repeat((cx + R * np.cos(a))[:, None], 2, 1), np.repeat((h + R * np.sin(a))[:, None], 2, 1), np.repeat([[-t / 2, t / 2]], 13, 0)], -1), np.repeat(np.c_[-np.cos(a), -np.sin(a), 0 * a][:, None], 2, 1), quads(13, 2), mat)
                k = np.array([(0, .04), (0, -.04), (.09, -.04), (.09, .04)]); sp, sn = soft(k, [0, .015, .015, 0], seg=1)
                for sg in (1, -1): s.add(np.stack([cx + (R + sp[:, 0][None]) * np.cos(a)[:, None], h + (R + sp[:, 0][None]) * np.sin(a)[:, None], np.repeat(sg * (t / 2 - sp[:, 1])[None], 13, 0)], -1), np.stack([sn[:, 0][None] * np.cos(a)[:, None], sn[:, 0][None] * np.sin(a)[:, None], np.repeat(-sg * sn[:, 1][None], 13, 0)], -1), quads(13, len(sp)), 'trim')
            for x0, x1 in [(-L / 2 - e, -L / 2 + (.5 * w - R))] + [(-L / 2 + i * w - (.5 * w - R), -L / 2 + i * w + (.5 * w - R)) for i in range(1, n)] + [(L / 2 - (.5 * w - R), L / 2 + e)]: s.add([(x0, h, -t / 2), (x1, h, -t / 2), (x1, h, t / 2), (x0, h, t / 2)], [(0, -1, 0)] * 4, [(0, 1, 2), (0, 2, 3)], mat)
            for x, sg in ((-L / 2 - e, -1), (L / 2 + e, 1)): s.add([(x, h, -t / 2), (x, h, t / 2), (x, H, t / 2), (x, H, -t / 2)], [(sg, 0, 0)] * 4, [(0, 1, 2), (0, 2, 3)], mat)
            f = rect(L + 2 * e, t); X = steps(-L / 2 - e, L / 2 + e, .8); s.add(np.stack([np.repeat(X[:, None], 2, 1), np.full((len(X), 2), H), np.repeat([[-t / 2, t / 2]], len(X), 0)], -1), np.tile([0, 1., 0], (2 * len(X), 1)), quads(len(X), 2), 'floor')
            if cornice: s.course(f, H - .20, CORNICE, k=.75)
        return L, H
    def rotunda(s, r, n=8, h=2.6, t=.36, cr=.13, top=.5, y=0., mat='wall', cap='leaf', turn=0., cornice=True):
        """a ring of n open arches on columns, r to its outer face; returns the height of its top"""
        w = TAU * (r - t / 2) / n; R = .40 * w; H = h + R + top
        with s.at((0, y, 0), turn):
            for i in range(n): a = (i + .5) * TAU / n; s.column(h, cr, ((r - t / 2) * np.sin(a), 0, (r - t / 2) * np.cos(a)), cap=cap)
            e = Arc((0, 0), r, -180, 180); q = []; b = np.linspace(np.pi, 0, 13); g = lambda i: -np.pi + (i + .5) * TAU / n + np.pi
            U = steps(0, e.L, .30); lo = []
            for i in range(n): c = (i + .5) * e.L / n; k = r / (r - t / 2); lo += [(c + R * k * np.cos(x), h + R * np.sin(x)) for x in b]
            q = [(0, H), (0, h)] + lo + [(e.L, h), (e.L, H)] + [(u, H) for u in U[1:-1][::-1]]; V, F = fill(np.array(q), grid=.34)
            for d, sg in ((0., 1), (t, -1)): P, N = s._lay(e, V[:, 0], V[:, 1], d); s.add(P, N * sg, F, mat)
            for i in range(n):
                c = (i + .5) * e.L / n; k = r / (r - t / 2); u, d = np.meshgrid(c + R * k * np.cos(b), [0, t], indexing='ij'); P, N = s._lay(e, u, np.repeat((h + R * np.sin(b))[:, None], 2, 1), d, -np.cos(b)[:, None], -np.sin(b)[:, None], 0); s.add(P, N, quads(13, 2), mat)
                sp, sn = soft([(0, .04), (0, -.04), (.08, -.04), (.08, .04)], [0, .015, .015, 0], seg=1); C, S = np.cos(b)[:, None], np.sin(b)[:, None]; P, N = s._lay(e, c + (R * k + sp[:, 0][None]) * C, h + (R + sp[:, 0][None]) * S, sp[:, 1][None], sn[:, 0][None] * C, sn[:, 0][None] * S, sn[:, 1][None]); s.add(P, N, quads(13, len(sp)), 'trim')
                u0, u1 = i * e.L / n - (e.L / n / 2 - R * k), i * e.L / n + (e.L / n / 2 - R * k); u, d = np.meshgrid(np.linspace(u0, u1, 3), [0, t], indexing='ij'); P, N = s._lay(e, u, np.full(u.shape, h), d, 0, -1, 0); s.add(P, N, quads(3, 2), mat)
            u, d = np.meshgrid(U, [0, t], indexing='ij'); P, N = s._lay(e, u, np.full(u.shape, H), d, 0, 1, 0); s.add(P, N, quads(len(U), 2), 'floor')
            if cornice: s.course(circ(r), H - .20, CORNICE, k=.8)
        return y + H
    # ---- stairs
    def stair(s, n, w=1.2, rise=.2, run=.28, p=(0, 0, 0), turn=0., down=0., under=None, cheeks=(True, True), mat='marble', side='wall', ch=.16, cw=.16, arches=()):
        """n steps up, away from the one who stands at p looking along -z; solid down to `down` under p, or, with under=t, a flying stair t thick; cheeks: a low wall at its left, right;
        arches: (how far along, foot under p, width, height) openings right through its solid side"""
        L, H = n * run, n * rise; b = .035
        with s.at(p, turn):
            for i in range(n):                                                  # each step: riser, soft edge, tread
                z, y = -i * run, i * rise; X = steps(-w / 2, w / 2, .5); q = np.array([(z, y), (z, y + rise - b), (z - b, y + rise), (z - run, y + rise)]); nn = np.array([(1, 0), (1, 0), (0, 1), (0, 1)]); k = len(X)
                s.add(np.stack([np.repeat(X[:, None], 4, 1), np.repeat(q[:, 1][None], k, 0), np.repeat(q[:, 0][None], k, 0)], -1), np.stack([np.zeros((k, 4)), np.repeat(nn[:, 1][None], k, 0), np.repeat(nn[:, 0][None], k, 0)], -1), quads(k, 4), mat)
            foot = (lambda z: -z / run * rise - under - rise * .2) if under else (lambda z: -down)
            pr = [(0, 0)] + [q for i in range(n) for q in ((-i * run, (i + 1) * rise), (-(i + 1) * run, (i + 1) * rise))]
            low = [(-L, foot(-L)), (0, min(foot(0), 0))] if not under else [(-L, H - under), (-under / rise * run if under / rise < n else -L, 0.)]; q = np.array(pr + low); g = [i for i in range(len(q)) if np.linalg.norm(q[i] - q[i - 1]) > 1e-6]; q = q[g]
            H_ = [np.array([(-c - ww / 2, -y0), (-c + ww / 2, -y0)] + [(-c + ww / 2 * np.cos(a), -y0 + hh - ww / 2 + ww / 2 * np.sin(a)) for a in np.linspace(0, np.pi, 13)]) for c, y0, ww, hh in arches]; V, F = fill(q, H_, grid=.45); wc = w / 2 + cw - .02
            for l in H_:
                l2 = np.r_[l, l[:1]]; Xs = steps(-wc, wc, .4)
                for a, b, m_ in ((0, 2, 'floor'), (1, 3, side), (2, len(l), side), (len(l) - 1, len(l) + 1, side)):
                    z = l2[a:b]; z = z if len(z) > 3 else z[0] + (z[-1] - z[0]) * steps(0, 1, .4 / max(np.linalg.norm(z[-1] - z[0]), .4))[:, None]; g = unit(np.gradient(z, axis=0)); s.add(np.stack([np.repeat(Xs[:, None], len(z), 1), np.repeat(z[:, 1][None], len(Xs), 0), np.repeat(z[:, 0][None], len(Xs), 0)], -1), np.stack([np.zeros((len(Xs), len(z))), np.repeat(g[:, 0][None], len(Xs), 0), np.repeat(-g[:, 1][None], len(Xs), 0)], -1), quads(len(Xs), len(z)), m_)
            for i, sg in ((0, -1), (1, 1)): s.add(np.c_[np.full(len(V), sg * w / 2), V[:, 1], V[:, 0]], np.tile([sg, 0, 0], (len(V), 1)), F, side)
            s.add([(-w / 2, H, -L), (w / 2, H, -L), (w / 2, low[0][1], -L), (-w / 2, low[0][1], -L)], [(0, 0, -1)] * 4, [(0, 1, 2), (0, 2, 3)], side)
            if under: a, c = np.array(low[0]), np.array(low[1]); nn = unit([-(c - a)[1], (c - a)[0]]); nn = -nn if nn[1] > 0 else nn; s.add([(x, z[1], z[0]) for z in (a, c) for x in (-w / 2, w / 2)], [(0, nn[1], nn[0])] * 4, [(0, 1, 2), (1, 3, 2)], side)
            else: s.add([(-w / 2, 0, 0), (w / 2, 0, 0), (w / 2, -down, 0), (-w / 2, -down, 0)], [(0, 0, 1)] * 4, [(0, 1, 2), (0, 2, 3)], side) if down > 0 else None
            for on, sg in zip(cheeks, (-1, 1)):                                 # the low walls beside it, running with it
                if on: s.slab([(.22, -down), (.22, rise + ch), (-L + run * .3, H + ch), (-L - .02, H + ch), (-L - .02, -down)] if not under else [(.22, 0), (.22, rise + ch), (-L + run * .3, H + ch), (-L - .02, H + ch), (-L - .02, H - under), (-under / rise * run, 0)], cw, side, (sg * (w / 2 + cw / 2 - .01), 0, 0), holes=H_, frame_=sg); s.slab([(.25, rise + ch - .01), (.25, rise + ch + .06), (-L + run * .3, H + ch + .06), (-L - .04, H + ch + .06), (-L - .04, H + ch - .01), (-L + run * .3, H + ch - .01)], cw + .07, 'trim', (sg * (w / 2 + cw / 2 - .01), 0, 0))
        return L, H
    def stair_round(s, r, w, a0, a1, y0, y1, down=None, under=None, mat='marble', side='wall', cheek=.16, cw=.14, rise=.2, grid=.5):
        """a stair winding about the up, from angle a0 to a1 (either way), its inner edge at r, w wide, from y0 to y1; solid down to the height `down`, or under=t thick"""
        n = max(2, int(round((y1 - y0) / rise))); ri = (y1 - y0) / n; A = np.linspace(np.radians(a0), np.radians(a1), n + 1); sg = np.sign(a1 - a0); b = .035
        pt = lambda q, a, y: np.stack(np.broadcast_arrays(q * np.sin(a), y, q * np.cos(a)), -1); R = steps(r - .05, r + w, .5); O = r + w
        lowat = lambda a: (np.full(np.shape(a), float(down)) if under is None else np.maximum(y0 + (np.asarray(a) - A[0]) / (A[-1] - A[0]) * (y1 - y0) - under, y0 if down is None else down))
        for i in range(n):
            t, u, y = A[i], A[i + 1], y0 + i * ri; k = sg * b / (r + w / 2); q = [(t, y), (t, y + ri - b), (t + k, y + ri), (u, y + ri)]; tn = np.array([-sg * np.cos(t), 0, sg * np.sin(t)]); up = np.array([0, 1., 0])
            s.add(np.stack([pt(R, a, v) for a, v in q]), np.stack([np.tile(m, (len(R), 1)) for m in (tn, tn, up, up)]), quads(4, len(R)), mat)
            m = max(2, int(np.ceil(abs(u - t) * O / .35)) + 1); aa = np.linspace(t, u, m); lo = lowat(aa); V = np.linspace(0, 1, max(2, int(np.ceil((y + ri - lo.min()) / grid)) + 1)); H = lo[:, None] + (y + ri - lo)[:, None] * V[None]
            s.add(pt(O, aa[:, None], H), np.repeat(pt(1., aa, 0.)[:, None], len(V), 1), quads(m, len(V)), side)
            if under is not None:
                sl = (y1 - y0) / ((A[-1] - A[0]) * (r + w / 2)); d = np.stack([-np.cos(aa) * -sl, -np.ones(m), np.sin(aa) * -sl], -1); s.add(np.stack([pt(R, a, float(l)) for a, l in zip(aa, lo)]), np.repeat(d[:, None], len(R), 1), quads(m, len(R)), side)
        l0, l1 = float(lowat(A[0])), float(lowat(A[-1])); e = A[-1]; tn = np.array([sg * np.cos(e), 0, -sg * np.sin(e)]); V = steps(l1, y1, grid); s.add(np.stack([pt(R, e, v) for v in V]), np.tile(tn, (len(V) * len(R), 1)), quads(len(V), len(R)), side)
        if l0 < y0: V = steps(l0, y0, grid); s.add(np.stack([pt(R, A[0], v) for v in V]), np.tile([-sg * np.cos(A[0]), 0, sg * np.sin(A[0])], (len(V) * len(R), 1)), quads(len(V), len(R)), side)
        if cheek:                                                               # its low wall, on the open side
            m = max(3, int(abs(A[-1] - A[0]) * O / .3)); aa = np.linspace(A[0] - sg * .02, A[-1], m); y = y0 + (aa - A[0]) / (A[-1] - A[0]) * (y1 - y0) + ri; lo = np.minimum(lowat(np.clip(aa, min(A[0], A[-1]), max(A[0], A[-1]))), y - ri); hi = y + cheek; I, X = O - .01, O + cw
            for q, d in ((I, -1), (X, 1)): V = np.linspace(0, 1, max(2, int((hi - lo).max() / grid) + 1)) if d > 0 else np.array([0, 1.]); l = lo if d > 0 else y - ri; H = l[:, None] + (hi - l)[:, None] * V[None]; s.add(pt(q, aa[:, None], H), np.repeat(d * pt(1., aa, 0.)[:, None], len(V), 1), quads(m, len(V)), side)
            pr = np.array([(I - .035, 0), (I - .035, .07), (X + .035, .07), (X + .035, 0)]); sp, sn = soft(pr, .02, True, seg=1); s.add(np.stack([np.stack([q * np.sin(aa), hi + v, q * np.cos(aa)], -1) for q, v in sp]), np.stack([np.stack([-c * np.sin(aa), np.full(m, -d), -c * np.cos(aa)], -1) for c, d in sn]), quads(len(sp), m, True), 'trim')
            for j, z in ((0, -1), (-1, 1)): 
                a = aa[j]; t_ = np.array([sg * z * np.cos(a), 0, -sg * z * np.sin(a)]); s.add([pt(I, a, lo[j]), pt(X, a, lo[j]), pt(X, a, hi[j]), pt(I, a, hi[j])], np.tile(t_, (4, 1)), [(0, 1, 2), (0, 2, 3)], side); s.add([pt(q, a, hi[j] + v) for q, v in pr], np.tile(t_, (4, 1)), [(0, 1, 2), (0, 2, 3)], 'trim')
            if under is not None: s.add(np.stack([pt(q, aa, lo) for q in (I, X)]), np.tile([0, -1., 0], (2 * m, 1)), quads(2, m), side)
        return n
    # ---- bridges, whole or torn
    def bridge(s, L, w=1.4, y=0., arch=1.2, thick=.45, p=(0, 0, 0), turn=0., torn=None, rail='solid', mat='wall', piers=None, seed=3, floor='floor'):
        """a bridge along x, its middle at p, its deck at y there, an arch under it rising so far (0: flat). torn=(x0, x1): what lies between is gone over the sea ('whole'), its two torn
        ends seen only there ('ruin'): courses of stone that step back in calm, clean edges. rail: 'solid', 'bars', 'turned' or None"""
        rng = np.random.default_rng(seed); X = L / 2; W = w / 2; k_ = lambda x: np.sqrt(np.clip(1 - (np.asarray(x, float) / X) ** 2 * .98, 0, 1)); bot = lambda x: -thick - arch * (1 - k_(x)); low = -thick - arch
        lanes = np.linspace(-W, W, 4 if torn else 2); jag = {q: rng.permutation([-.24, .02, .26]) * min(1., (X - abs(q)) / .9) for q in torn or ()}      # (a short bank tears less deep)
        def line(c, sd, k):                                                     # one torn edge from the deck down: each course steps back toward the bank (sd: where the bank lies)
            x, y0, q = c + jag[c][k], 0., [(c + jag[c][k], 0.)]; st = min(.24, max(0., abs(sd * X - x) - .14) / 3)
            for h_ in (.22, .30, .34, .4, .5, .6, .8, 1., 1.):
                b = float(bot(x))
                if y0 - h_ < b + .10: q.append((x, b)); return q
                y0 -= h_; m = min(st, max(0., abs(sd * X - x) - .12)); q += [(x, y0), (x + sd * m, y0)]; x += sd * m
            return q + [(x, float(bot(x)))]
        def solid(x0, x1, k, c0=None, c1=None):                                 # a lane of it between two banks or edges
            A = line(c0, 1, k) if c0 is not None and c0 == torn[1] else line(c0, -1, k) if c0 is not None else [(x0, 0.), (x0, float(bot(x0)))]
            B = line(c1, -1, k) if c1 is not None and c1 == torn[0] else line(c1, 1, k) if c1 is not None else [(x1, 0.), (x1, float(bot(x1)))]
            u = steps(A[-1][0], B[-1][0], .3)[1:-1]; q = np.array(A + [(a, float(bot(a))) for a in u] + B[::-1]); q = q[np.r_[True, np.linalg.norm(np.diff(q, axis=0), axis=1) > 1e-6]]; n = len(q); V, F = fill(q, grid=.45); z0, z1 = lanes[k], lanes[k + 1]
            for z, sg in ((z0, -1), (z1, 1)): s.add(np.c_[V, np.full(len(V), z)], np.tile([0, 0, sg], (len(V), 1)), F, mat if (z in (lanes[0], lanes[-1])) else 'trim')
            e = unit(np.roll(q, -1, 0) - q); nn = np.c_[e[:, 1], -e[:, 0]] * np.sign(np.sum(q[:, 0] * np.roll(q[:, 1], -1) - np.roll(q[:, 0], -1) * q[:, 1])); na, nb = len(A), len(B)
            for i in range(n):
                j = (i + 1) % n; so = na - 1 <= i < n - nb; m_ = floor if i == n - 1 else mat if so else 'trim'; g = lambda i_, o: unit(nn[i_] + nn[o]) if so and abs(nn[i_] @ nn[o]) > .8 else nn[i_]; a, b = g(i, i - 1), g(i, j); U = steps(0, 1, .45 / max(np.linalg.norm(q[j] - q[i]), .45)); Z = steps(z0, z1, .5); P_ = q[i] + (q[j] - q[i]) * U[:, None]; N_ = a + (b - a) * U[:, None]
                s.add(np.stack([np.c_[P_, np.full(len(U), z)] for z in Z]), np.stack([np.c_[N_, 0 * U]] * len(Z)), quads(len(Z), len(U)), m_)
        with s.at(p, turn), s.at((0, y, 0)):
            for k in range(len(lanes) - 1):
                if not torn: solid(-X, X, k); continue
                with s._set(fl=s.fl or 0): solid(-X, None, k, None, torn[0]); solid(None, X, k, torn[1], None)
                with s.whole(): solid(None, None, k, torn[0], torn[1])
            for x0, x1, fl in ([(-X, X, 0)] if not torn else [(-X, torn[0], 0), (torn[0], torn[1], 1), (torn[1], X, 0)]):      # its rails, and a string along its edge
                for sd in (-1, 1):
                    k = 0 if sd < 0 else -1; cut = lambda c, more: c + jag[c][k] + (-1 if c == torn[0] else 1) * more; line2 = lambda m: Foot([Flat((cut(x0, m) if torn and x0 in jag else x0, sd * W), (cut(x1, m) if torn and x1 in jag else x1, sd * W))] if sd > 0 else [Flat((cut(x1, m) if torn and x1 in jag else x1, sd * W), (cut(x0, m) if torn and x0 in jag else x0, sd * W))], False)
                    with s._set(fl=1 if fl else s.fl):
                        if rail == 'solid': f = line2(.30 + .12 * sd); s.wall(f, .16, -.02, .47, mat, 'trim'); s.course(f, .365, ([(0, 0), (.04, 0), (.04, .07), (0, .07)], [0, .01, .015, 0]), 'trim', sides=[0])
                        elif rail: s.rail(line2(.30 + .12 * sd), 0., kind=rail)
                        s.course(line2(.03), -.20, STRING, 'trim', sides=[0])
    def rubble(s, pts, mat='trim', r=.22, seed=1):
        """a few fallen squared stones"""
        rng = np.random.default_rng(seed)
        for q in pts:
            with s.at((q[0], q[1], q[2]), turn=rng.uniform(0, 360), tip=rng.uniform(-12, 12)): s.box(r * rng.uniform(1.2, 2.2), r * rng.uniform(.8, 1.2), r * rng.uniform(1., 1.6), mat, (0, -.04, 0), .035)
    # ---- water
    def basin(s, foot, y, rim=.5, deep=1.2, t=.24, name=None, mat='marble', inner='tile', floor='tile2', level=None, out=None):
        """a basin that keeps water: y the floor about it, its rim so high over that, its own floor so deep under the rim. name: a pool the shaders know, its water's surface a node of that name"""
        top, low = y + rim, y + rim - deep; ow = s.wall(foot, t, min(low, y) - .02, top - .08, mat, None, inner=inner); inn = foot.grow(-t)
        s.course(foot, top - .12, ([(0, 0), (.05, 0), (.07, .05), (.07, .11), (.05, .13), (0, .13)], [0, 0, .02, .02, .02, 0]), 'trim'); a, b = foot.grow(.05).line(0, .5), foot.grow(-t - .05).line(0, .5); V, F = fill(a, [b], .3); s.add(np.c_[V[:, 0], np.full(len(V), top + .01), V[:, 1]], np.tile([0, 1., 0], (len(V), 1)), F, 'trim'); hf = foot.grow(-t - .05).hollow(); s.course(hf, top - .12, ([(-.05, 0), (0, 0), (0, .13)], [0, 0, 0]), 'trim')
        V, F = fill(inn.line(0, .4), grid=.35); s.add(np.c_[V[:, 0], np.full(len(V), low), V[:, 1]], np.tile([0, 1., 0], (len(V), 1)), F, floor)
        if name: s.pool(name, inn, low, top, level if level is not None else top - .14)
    def pool(s, name, foot, low, top, level=None):
        """water within an outline: a flat surface, a node of its own (material 'pool'), and an entry in the json: its box in the world, floor, rim, first level. The box follows the world's
        axes: lay pools square to them, or make them round"""
        q = foot.line(0, .3); V, F = fill(q, grid=.3, extra=foot.line(.17, .3)); d = near(q, V); L = top if level is None else level; W = (np.c_[q[:, 0], np.full(len(q), low), q[:, 1], np.ones(len(q))] @ s.M.T)[:, :3]
        with s.node('pool_' + name, (0, L, 0)): s.solid = False; s.add(np.c_[V[:, 0], np.zeros(len(V)), V[:, 1]], np.tile([0, 1., 0], (len(V), 1)), F, 'water', uv=np.c_[d, np.zeros(len(V))]); s.solid = True
        s.pools.append(dict(name=name, box=[round(float(v), 3) for v in (W[:, 0].min(), W[:, 2].min(), W[:, 0].max(), W[:, 2].max())], low=round(float(low + s.M[1, 3]), 3), top=round(float(top + s.M[1, 3]), 3), level=round(float(L + s.M[1, 3]), 3), round=bool(foot.ring)))
    def shaft(s, foot, y0, y1, mat='wall', floor=None, holes=()):
        """the inside of a well: its walls seen from within; with a floor at y0"""
        f = foot.hollow()
        for e in f.segs: s._sheet(e, e.U(.5), steps(y0, y1, .5), mat)
        if floor: V, F = fill(foot.line(0, .4), holes, .4); s.add(np.c_[V[:, 0], np.full(len(V), y0), V[:, 1]], np.tile([0, 1., 0], (len(V), 1)), F, floor)
    def lion(s, r=.24, p=(0, 0, 0), mat='marble', fall=0.):
        """a lion's head in a round shield on a wall (z out), its mouth at p; fall: a thread of water from it so far down, in the living world and the stone one alike"""
        with s.at(p), s.at((0, .30 * r, 0)):
            with s.at((0, 0, 0), tip=90): s.lathe([(1.62 * r, -.03), (1.62 * r, .26 * r), (1.40 * r, .26 * r), (1.34 * r, .10 * r), (0, .10 * r)], 'trim', [0, .02, .02, .01, 0], 32); s.lathe([(1.14 * r, .08 * r), (1.12 * r, .26 * r), (.80 * r, .52 * r), (0, .60 * r)], mat, [0, .02, .02, 0], 40, ribs=10, rib=.16)
            s.ball(.62 * r, mat, (0, .10 * r, .46 * r), (1, 1.02, .8), 14)
            for x in (-1, 1): s.ball(.20 * r, mat, (x * .60 * r, .58 * r, .46 * r), m=8); s.ball(.27 * r, mat, (x * .19 * r, -.16 * r, .92 * r), (1, .9, .9), 10); s.ball(.085 * r, 'dark', (x * .27 * r, .26 * r, .885 * r), m=6)
            s.box(.20 * r, .13 * r, .16 * r, 'dark', (0, -.05 * r, 1.12 * r), .01); s.ball(.17 * r, 'dark', (0, -.40 * r, .86 * r), (1.3, 1, .9), 8); s.ball(.22 * r, mat, (0, -.60 * r, .78 * r), (1.1, .7, .9), 8)
            if fall: s.fall(fall, .10, (0, -.65 * r, 1.05 * r))
    def fall(s, h, w=.12, p=(0, 0, 0)):
        """a thread of falling water, h long"""
        t = np.linspace(0, 1, 9); z = .16 * np.sqrt(t); q = np.c_[0 * t, -h * t ** 1.25, z] + p; s.solid = False; s.tube(q, w * (.42 - .14 * t), 'water', 6, caps=False); s.solid = True
    # ---- cloth, plants, small figures
    def _sheetcloth(s, G, mat, sway, both=True):                                  # a grid of points (a, b, 3), seen from both its sides
        a, b, _ = G.shape; du, dv = np.gradient(G, axis=0), np.gradient(G, axis=1); N = unit(np.cross(du, dv)); F = quads(a, b); s.solid = False; s.add(G, N, F, mat, a=sway)
        if both: s.add(G - N * .012, -N, F, mat, a=sway)
        s.solid = True
    def flag(s, h=2.2, w=1.3, d=.55, p=(0, 0, 0), turn=90., mat='cloth', pole='wood', tail='swallow', stripe=None):
        """a mast with its flag: flying in the living world, a grey torn rag hanging over the sea"""
        with s.at(p, turn):
            s.lathe([(.035, 0), (.035, h * .5), (.022, h)], pole, m=6); s.ball(.07, 'gold', (0, h + .03, 0), m=8)
            u, v = np.meshgrid(np.linspace(0, 1, 9), np.linspace(0, 1, 5), indexing='ij'); x = u * w; k = (d / 2) * (1 - (.45 * u if tail == 'point' else .12 * u)); cut = (.22 * w * (1 - np.abs(2 * v - 1)) * u ** 4) if tail == 'swallow' else 0; G = np.stack([x - cut + .03, h - .12 - d / 2 + (2 * v - 1) * k - .10 * w * u ** 1.5, .10 * w * np.sin(u * 5.5 + v * .8) * u], -1)
            with s._set(fl=1):
                if stripe: s._sheetcloth(G[:, :3], mat, u[:, :3] * .9); s._sheetcloth(G[:, 2:], stripe, u[:, 2:] * .9)
                else: s._sheetcloth(G, mat, u * .9)
            u, v = np.meshgrid(np.linspace(0, 1, 5), np.linspace(0, 1, 6), indexing='ij'); L = d * (1.0 + .35 * np.array([1, .55, .9, .3, .5])[:, None]); G = np.stack([.03 + u * .22 * w * (1 - .3 * v), h - .12 - v * L, .06 * np.sin(u * 9 + v * 2)], -1)
            with s._set(fl=2): s._sheetcloth(G, mat, v * .25)
    def banner(s, w=.6, h=2., p=(0, 0, 0), mat='cloth', edge='cloth3'):
        """a long cloth down a wall (z out), whole and bright, or a grey rag"""
        with s.at(p):
            s.tube([(-w / 2 - .1, 0, .10), (w / 2 + .1, 0, .10)], .03, 'wood', 6); s.ball(.05, 'gold', (-w / 2 - .12, 0, .10), m=6); s.ball(.05, 'gold', (w / 2 + .12, 0, .10), m=6)
            u, v = np.meshgrid(np.linspace(-1, 1, 7), np.linspace(0, 1, 8), indexing='ij'); f = lambda u, v, H: np.stack([u * w / 2, -v * H - .15 * w * (1 - np.abs(u)) * v ** 6, .10 + .03 * np.sin(u * 5) * v], -1)
            with s._set(fl=1): s._sheetcloth(f(u, v * .86, h), mat, v * .3); s._sheetcloth(f(u, .86 + v * .14, h), edge, .3 + v * .1); s._sheetcloth(np.stack([u * w * .16, -.32 * h + (v - .5) * .30 * h, np.full(u.shape, .145)], -1), edge, 0 * v + .1)
            t = np.array([.62, .35, .8, .5, .9, .4, .7])[:, None]; g = f(u, v, 1.) * [1, 0, 1]; g[..., 1] = -v * h * t * .7
            with s._set(fl=2): s._sheetcloth(g, mat, v * .2)
    def awning(s, w=1.8, d=1.0, drop=.45, p=(0, 0, 0), mats=('cloth', 'cloth2'), n=6, poles=False):
        """a striped awning out of a wall, its high edge at p; over the sea only its bare rods and a rag of it"""
        with s.at(p):
            for x in (-w / 2, w / 2): s.tube([(x, -.03, 0), (x, -drop - .03, d)], .025, 'wood', 5)
            s.tube([(-w / 2 - .05, -drop - .03, d), (w / 2 + .05, -drop - .03, d)], .025, 'wood', 5); s.tube([(-w / 2, -.03, .03), (w / 2, -.03, .03)], .025, 'wood', 5)
            if poles: [s.lathe([(.035, -poles), (.03, -drop)], 'wood', m=6, p=(x, 0, d)) for x in (-w / 2, w / 2)]
            for i in range(n):
                x0, x1 = -w / 2 + w * i / n, -w / 2 + w * (i + 1) / n; u, v = np.meshgrid(np.linspace(0, 1, 5), np.linspace(0, 1, 5), indexing='ij'); X = x0 + (x1 - x0) * u; y = -drop * v - .05 * np.sin(v * np.pi); G = np.stack([X, y, d * v + .02], -1)
                with s._set(fl=1): s._sheetcloth(G, mats[i % 2], v * .06); e = np.stack([X, -drop - v * .20 * np.sqrt(np.clip(1 - .75 * (2 * u - 1) ** 2, 0, 1)), np.full(u.shape, d + .025)], -1); s._sheetcloth(e, mats[i % 2], v * .12)
                if i % 2 == 0 or i == 1:                                       # over the sea: rags of it on its outer rod
                    k = (.42, .75, .30, 0, .62, 0, .36, 0, .5)[i % 9]; y = -drop - .02 - v * k * (1 + .25 * np.sin(u * 6 + i)); G = np.stack([X + .03 * v * np.sin(i * 2.), y, d + .03 + .03 * np.sin(u * 4 + v * 3 + i)], -1)
                    with s._set(fl=2): s._sheetcloth(G, mats[i % 2], v * .12)
    def curtain(s, w, h, p=(0, 0, 0), mat='cloth'):
        """a cloth in a doorway, drawn to one side"""
        u, v = np.meshgrid(np.linspace(0, 1, 13), np.linspace(0, 1, 7), indexing='ij'); x = -w / 2 + u * w * (.62 - .30 * np.sin(np.minimum(v * 1.25, 1) * np.pi * .5) ** 2 + .12 * v); G = np.stack([x, h * (1 - v), .035 * np.cos(u * 6 * np.pi)], -1) + p
        with s._set(fl=1): s._sheetcloth(G, mat, v * .15)
        G[..., 1] = p[1] + h * (1 - v * np.array([.8, .7, .75, .5, .55, .4, .6, .45, .3, .5, .35, .4, .25])[:, None])
        with s._set(fl=2): s._sheetcloth(G, mat, v * .1)
    def pot(s, r=.22, h=.36, p=(0, 0, 0), mat='pot'): s.lathe([(0, 0), (.62 * r, 0), (.98 * r, .72 * h), (.92 * r, .78 * h), (1.12 * r, .80 * h), (1.12 * r, h), (.92 * r, h), (.88 * r, .86 * h), (0, .86 * h)], mat, [0, .02, .02, .01, .015, .015, .01, 0, 0], 12, p=p)
    def tree(s, h=1.8, kind='cypress', p=(0, 0, 0), pot=True, mat=None):
        """'cypress' a slender flame, 'round' a clipped ball on a stem, 'olive' a loose crown, 'palm'. Petrified over the sea, green under it"""
        with s.at(p):
            y = .30 if pot else 0.
            if pot: s.pot(.24 if h < 2.2 else .32, .36)
            r = s.rng
            if kind == 'cypress': s.lathe([(.05, y), (.05, y + .16)], 'wood2', m=6); s.lathe(np.array([(.02, 0), (.13, .07), (.165, .22), (.14, .48), (.08, .76), (0, 1)]) * [h * .92, h - y - .1] + [0, y + .1], mat or 'leaf2', m=10, smooth=9, a=.25, ribs=5, rib=.16)
            elif kind == 'round': s.lathe([(.045, y), (.035, h - .5)], 'wood2', m=6); s.ball(.36 * h / 1.8, mat or 'leaf', (0, h - .36 * h / 1.8, 0), m=12, a=.2)
            elif kind == 'olive':
                s.tube([(0, y, 0), (.05, h * .35, .03), (-.04, h * .62, 0)], [.09, .06, .04], 'wood2', 6); s.tube([(.03, h * .4, .02), (.22, h * .62, .06)], [.05, .03], 'wood2', 5)
                for q in [(0, .82, 0, .30), (.22, .70, .10, .23), (-.21, .72, .06, .24), (.03, .70, -.21, .23), (.06, .68, .24, .20)]: s.ball(q[3] * h / 1.6, mat or 'leaf', (q[0] * h / 1.6, q[1] * h, q[2] * h / 1.6), (1, .82, 1), 10, a=.3)
            elif kind == 'palm':
                s.tube([(0, y, 0), (.05, h * .4, 0), (.02, h * .8, .02)], [.09, .065, .055], 'wood2', 7)
                for i in range(9):
                    a = i * TAU / 9 + .2; t = np.linspace(0, 1, 6); L = .55 * h / 1.8; q = np.c_[np.sin(a) * L * t * 1.3, h * .8 + .34 * L * np.sin(t * 2.6) - .35 * L * t ** 2, np.cos(a) * L * t * 1.3] + [.02, 0, .02]; w = .11 * np.sin(np.pi * np.clip(t * .92 + .08, 0, 1)) + .004; sd = np.array([np.cos(a), 0, -np.sin(a)]); G = np.stack([q - sd * w[:, None] - [0, .04, 0], q, q + sd * w[:, None] - [0, .04, 0]], 1); s._sheetcloth(G, mat or 'leaf', np.repeat(t[:, None], 3, 1) * .4)
    def bush(s, w=.7, h=.4, p=(0, 0, 0), n=5, mat='leaf', flowers=0):
        r = s.rng
        for i in range(n): x = (i + .5) / n - .5; s.ball(h * r.uniform(.42, .6), mat if i % 2 else 'leaf2', (p[0] + x * w, p[1] + h * .36, p[2] + r.uniform(-.06, .06)), (1.1, .9, 1), 8, a=.2)
        for i in range(flowers): s.ball(.055, 'flower', (p[0] + r.uniform(-.5, .5) * w, p[1] + h * r.uniform(.6, .85), p[2] + r.uniform(.05, .22)), m=5, a=.3)
    def hanging(s, w=1.2, drop=1.2, p=(0, 0, 0), n=None, mat='leaf', flowers=5, out=.05):
        """ivy that falls over an edge at p (z out of the wall): strands of pointed leaves, one to the left, one to the right, longest in the middle, the wall seen between them; a low hedge along the edge"""
        r = s.rng; n = n or max(3, int(round(w / .20))); s.solid = False
        with s.at(p):
            for i in range(n):
                x0 = ((i + .5) / n - .5) * w; L = drop * (.30 + .70 * np.cos(x0 / w * 2.7)) * (r.uniform(.55, .85) if i % 2 else r.uniform(.9, 1.)); m = max(3, int(L / .115)); P, N, F, A = [], [], [], []; k = 0; wob = r.uniform(0, 6)
                for j in range(m):
                    t = (j + .5) / m; sd = 1 if j % 2 else -1; c = np.array([x0 + .035 * np.sin(4 * t + wob), .10 - L * t, out + .03 * (1 - t)]); q = 1 - .45 * t; a = np.radians(38 + 10 * np.sin(j * 2.1 + wob)) * sd; e, f = np.array([np.sin(a), -np.cos(a), 0]), np.array([np.cos(a), np.sin(a), 0]); l, h = .235 * q, .088 * q; o = np.array([0, 0, 1.])
                    P += [c - .02 * e, c + .45 * l * e + h * f + .01 * o, c + l * e + .035 * o, c + .45 * l * e - h * f + .01 * o, c + .42 * l * e + .05 * o]; N += [unit([0, .8, .6]), unit(.7 * f + [0, .25, .7]), unit(.4 * e + [0, 0, .9]), unit(-.7 * f + [0, .25, .7]), unit([0, .3, 1])]; F += [(k + 4, k + u, k + (u + 1) % 4) for u in range(4)]; A += [t * .5] * 5; k += 5
                s.add(P, N, F, 'leaf2' if i % 3 == 1 else mat, a=A)
            s.solid = True
            for i in range(flowers): x = r.uniform(-.40, .40); s.ball(.05, 'flower', (x * w, -r.uniform(.05, .45) * drop * np.cos(x * 2.7), out + .08), m=5, a=.3)
            s.bush(w * .95, .24, (0, .0, -.02), max(3, int(w * 4)))
    def vase(s, h=.8, p=(0, 0, 0), mat='pot', band='ink'):
        """an amphora"""
        s.lathe(np.array([(0, 0), (.13, 0), (.12, .05), (.07, .09), (.20, .30), (.265, .52), (.22, .70), (.10, .80), (.09, .92), (.14, 1.), (.10, 1.), (.07, .93)]) * h, mat, m=14, smooth=24, p=p); s.lathe(np.array([(.248, .43), (.268, .52), (.255, .60)]) * h, band, m=14, smooth=4, p=(p[0], p[1], p[2]))
        for x in (-1, 1): t = np.linspace(0, 1, 6); s.tube(np.c_[x * (.09 + .15 * np.sin(t * np.pi) + .11 * t) * h, (.90 - .22 * t) * h, 0 * t] + p, .022 * h, mat, 5, caps=False)
    def statue(s, h=1.3, p=(0, 0, 0), kind='veiled', mat='white', base=True, turn=0.):
        """a small draped figure, facing z: 'veiled', 'jar' (a jar on her head), 'headless' (what the ages left)"""
        with s.at(p, turn):
            y = .14 * h if base else 0.; H = h - y
            if base: s.box(.44 * h, .11 * h, .40 * h, 'trim', bev=.02, bottom=False); s.lathe([(.20 * h, .10 * h), (.20 * h, .15 * h), (0, .15 * h)], 'trim', [0, .01, 0], 14)
            q = np.array([(.175, 0), (.165, .03), (.135, .28), (.120, .46), (.105, .58), (.125, .68), (.135, .755), (.10, .815), (.045, .845), (.04, .87)]); t = np.linspace(0, TAU, 20, endpoint=False)
            from scipy.interpolate import PchipInterpolator as I
            v = np.linspace(0, .87, 15); R = I(q[:, 1], q[:, 0])(v); f = np.clip(1 - v / .55, 0, 1); a, b = np.meshgrid(t, np.arange(15), indexing='ij'); k = 1 + .075 * f[b] * np.cos(a * 9) + .02 * np.cos(a * 5 + 1); X = np.stack([R[b] * k * np.sin(a) * 1.0, v[b], R[b] * k * np.cos(a) * (.80 - .05 * f[b])], -1) * H + [0, y, 0]
            du = np.roll(X, -1, 0) - np.roll(X, 1, 0); dv = np.gradient(X, axis=1); N = unit(np.cross(dv, du)); N = np.where(((N * (X - [0, 0, 0]) * [1, 0, 1]).sum(-1) < 0)[..., None], -N, N); s.add(X, N, quads(20, 15, True), mat)
            if kind != 'headless':
                s.ball(.072 * H, mat, (0, y + .925 * H, .008 * H), (.92, 1.12, 1), 10)
                if kind == 'veiled': s.lathe(np.array([(.150, .70), (.128, .80), (.092, .88), (.088, .95), (.055, .995), (0, 1.01)]) * H, mat, m=12, smooth=9, a0=62, a1=298, p=(0, y, -.004 * H))
                if kind == 'jar': s.vase(.30 * H, (0, y + .99 * H, 0), 'pot'); s.tube([(.12 * H, y + .74 * H, 0), (.20 * H, y + .88 * H, .02), (.10 * H, y + 1.07 * H, .02)], [.035 * H, .028 * H, .022 * H], mat, 6)
            if kind != 'jar': s.tube([(.125 * H, y + .74 * H, .01), (.15 * H, y + .60 * H, .04), (.05 * H, y + .55 * H, .125 * H)], [.036 * H, .032 * H, .022 * H], mat, 6)
            s.tube([(-.125 * H, y + .74 * H, .01), (-.155 * H, y + .60 * H, .03), (-.03 * H, y + .575 * H, .12 * H)], [.036 * H, .032 * H, .022 * H], mat, 6)
    def veiled(s, h=3.6, p=(0, 0, 0), mat=('koreveil', 'korerobe', 'koreskin'), turn=0.):
        """the great veiled woman, facing z, for a niche: standing, her hands together under the veil that falls to her feet (tools/tower/veiled.py makes her)"""
        q = np.load(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'veiled.npz'))
        with s.at(p, turn):
            for i, m in enumerate(mat): s.add(q['P'] * h, q['N'], q['F'][q['L'] == i], m)
    def garden(s, r, a0, a1, y, drop=1.4, flowers=7):
        """a garden that falls over a round edge (r, at y, from bearing to bearing): soft round clumps, longest in the middle, a few great blossoms"""
        g = s.rng; n = max(3, int(np.radians(a1 - a0) * r / .40)); s.solid = False; tips = []
        for i in range(n):
            u = (i + .5) / n; a = np.radians(a0 + u * (a1 - a0) + g.uniform(-1.5, 1.5)); L = drop * (.35 + .65 * np.sin(np.pi * u) ** .8) * (g.uniform(.55, .8) if i % 2 else g.uniform(.9, 1.05)); m = max(3, int(L / .33) + 2)
            for j in range(m):
                t = j / (m - 1); k = .30 * (1 - .55 * t) * g.uniform(.9, 1.1); d = r + (-.16 if j == 0 else .06 - .02 * t) + g.uniform(-.02, .02); h_ = y + (.30 if j == 0 else .10 - L * (t - 1 / (m - 1))); b = a + g.uniform(-.045, .045) * (j > 0); c = (d * np.sin(b), h_, d * np.cos(b)); s.ball(k, 'leaf2' if (i + j) % 3 == 0 else 'leaf', c, (1.15, .85, 1.05), 10, a=.10 + .5 * t); tips.append((c, k))
        for i in g.choice(len(tips), min(flowers, len(tips)), replace=False): c, k = tips[i]; e = np.array([c[0], 0, c[2]]) / np.hypot(c[0], c[2]); s.ball(.085, 'flower', np.array(c) + e * k * .85 + [0, k * .4, 0], m=6, a=.2)
        s.solid = True
    def balcony(s, w=1.6, d=.8, p=(0, 0, 0), rail='bars', y=0.):
        """a small balcony out of a wall (z out), its floor at p, on three corbels"""
        with s.at(p):
            f = rect(w, d + .1, 0, d / 2 - .05); s.mass(f, -.16, 0, 'trim', bottom=True, bev=.03, grid=.6); s.rail(f, 0, .55, rail, sides=['front', 'right', 'left'], inset=.09)
            for x in np.linspace(-w / 2 + .18, w / 2 - .18, 3 if w > 1.4 else 2): s.bracket(d * .75, .42, .15, (x, -.15, 0))
    # ---- what moves
    def plate(s, w=1.4, d=1.4, thick=.34, round_=False, ring=True):
        """the floor of whatever moves, at y 0: a pale deck in a broad blue lip, a blue ring on it where one stands"""
        f = circ(w / 2) if round_ else rect(w, d, r=.16); g = f.grow(-.13); q = [(0, -thick), (.05, -thick * .75), (.05, .035), (-.13, .035), (-.13, -.02)]
        s.course(f, 0., (q, [0, .05, .03, .02, 0]), 'move', step=.3); V, F = fill(f.line(0, .3), grid=0); s.add(np.c_[V[:, 0], np.full(len(V), -thick), V[:, 1]], np.tile([0, -1., 0], (len(V), 1)), F, 'move'); V, F = fill(g.line(-.01, .3), grid=.4); s.add(np.c_[V[:, 0], 0 * V[:, 0], V[:, 1]], np.tile([0, 1., 0], (len(V), 1)), F, 'floor')
        if ring: s._inlay_ring(min(w, d) * .25, .055, .006, 'move')
    def raft(s, w=1.4, d=1.4, kind='plate', p=(0, 0, 0)):
        """a floating stage, its walking floor at y 0: 'plate' a square pale deck in a deep blue rim that swims, 'wood' boards on barrels"""
        with s.at(p):
            if kind == 'plate': s.plate(w, d, .42)
            else:
                n = int(round(w / .28))
                for i in range(n): s.box(w / n - .02, .08, d, 'wood' if i % 2 else 'wood2', (-w / 2 + (i + .5) * w / n, -.08, 0), .015)
                for z in (-d / 2 + .25, d / 2 - .25): s.box(w * .98, .09, .14, 'wood2', (0, -.17, z), .02)
                for x in (-w / 2 + .28, w / 2 - .28):
                    with s.at((x, -.33, 0), tip=90): s.lathe([(0, -d * .42), (.15, -d * .42), (.21, 0), (.15, d * .42), (0, d * .42)], 'wood', m=9)
                for x in (-w / 2 + .10, w / 2 - .10):
                    for z in (-d / 2 + .16, d / 2 - .16): s.lathe([(.05, 0), (.04, .42)], 'wood2', m=6, p=(x, 0, z)); s.ball(.06, 'gold', (x, .45, z), m=6)
                    s.tube([(x, .36, -d / 2 + .16), (x, .32, 0), (x, .36, d / 2 - .16)], .03, 'rail', 6)
    def _inlay_ring(s, r, w, y, mat='ink'): a = np.linspace(0, TAU, 29); s.solid = False; s.add(np.stack([np.stack([q * np.sin(a), np.full(29, y), q * np.cos(a)], -1) for q in (r, r + w)]), np.tile([0, 1., 0], (58, 1)), quads(2, 29), mat, occ=False); s.solid = True
    def lift(s, w=1.4, d=1.4, top=6., p=(0, 0, 0), h=1.72, arm=0.):
        """a scale: a square plate, floor at y 0, hung by two rods from a yoke; its chain goes up from the yoke's middle and is drawn only under the height `top` over the frame it stands in at rest
        (where the wheel is). arm: the yoke runs on so far to its left, for something else to hang there"""
        with s.at(p):
            s.plate(w, d, .22); X = w / 2 - .045
            for x in (-X, X): s.lathe([(.045, 0), (.045, h)], 'move', m=8, p=(x, 0, 0)); s.ball(.085, 'move', (x, h, 0), m=8)
            s.tube([(-X - arm, h, 0), (X, h, 0)], .055, 'move', 8); s.lathe([(.11, h - .06), (.13, h + .02), (.05, h + .16)], 'move', m=10)
            s.chain(h + .10, max(top, 2.) + 8., top=top)
    def chain(s, y0, y1, p=(0, 0, 0), top=None, bead=1.0, r=.042):
        """what a moving thing hangs from, from y0 up to y1: one clear line with a bead on it at every metre, so it is seen to run; top: the height in this frame over which it is not drawn (it goes
        over a wheel there), kept in the world: the chain may ride with its lift"""
        w = (s.M @ [0, top if top is not None else 1e3, 0, 1])[1]; s.solid = False; a = np.linspace(0, TAU, 6, endpoint=False); n = np.c_[np.sin(a), 0 * a, np.cos(a)]
        s.add(np.stack([n * r + [0, y, 0] for y in (y0, y1)]) + p, np.stack([n, n]), np.r_[quads(2, 6), [(5, 0, 11), (0, 6, 11)]], 'chain', uv=(w, 0), occ=False)
        for y in np.arange(y0 + bead * .6, y1, bead) if bead else (): s.add(np.r_[n * r * 2.1 + [0, y, 0], [(0, y + r * 2.4, 0), (0, y - r * 2.4, 0)]] + p, np.r_[n, [(0, 1, 0), (0, -1, 0)]], [(i, (i + 1) % 6, 6 + j) for i in range(6) for j in (0, 1)], 'chain', uv=(w, 0), occ=False)
        s.solid = True
    def wheel(s, r=.55, w=.22, p=(0, 0, 0), spokes=6, mat='move', turn=0., rim=.13):
        """a great plain wheel, its axle along x: a broad rim with a groove, a few stout spokes"""
        with s.at(p, turn, 0, 90):
            m = int(np.clip(24 * np.sqrt(r), 16, 34)); b = w / 2; s.lathe([(r - rim, -b), (r + .03, -b), (r + .03, -b * .45), (r - .03, 0), (r + .03, b * .45), (r + .03, b), (r - rim, b)], mat, [0, .025, 0, 0, 0, .025, 0], m); s.lathe([(r - rim, b), (r - rim, -b)], mat, m=m); k = .10 + .07 * r; s.lathe([(0, -b * 1.25), (k, -b * 1.25), (k, b * 1.25), (0, b * 1.25)], mat, [0, .03, .03, 0], 14)
            for i in range(spokes):
                with s.at((0, 0, 0), i * 360 / spokes): s.box(.05 + .05 * r, w * .55, r - rim + .02, mat, (0, -w * .275, (r - rim) / 2), 0)
    def gantry(s, w=2., h=2.4, arm=1.2, p=(0, 0, 0), mat='wood2', r=.42, chainlen=0.):
        """a crane on an edge: two posts, a beam reaching out along z with the wheel at its end; returns where the chain hangs (z)"""
        with s.at(p):
            for x in (-.26, .26):
                s.box(.16, h, .18, mat, (x, 0, 0), .025); s.box(.14, .16, arm + .75, mat, (x, h - .16, arm / 2 - .15), .025); s.tube([(x, h * .45, .05), (x, h - .12, arm * .72)], .055, mat, 6)
            s.box(.72, .12, .22, mat, (0, h * .4, 0), .02); s.wheel(r, .2, (0, h + .12, arm)); s.wheel(r * .55, .18, (0, h + .02, -.1)); s.tube([(-.36, h + .12, arm), (.36, h + .12, arm)], .05, 'bronze', 6)
            s.tube([(0, h + .12 + r * .93, arm), (0, h + .02 + r * .52, -.1)], .03, 'chain', 5)
        return arm + r * .93
    def portcullis(s, w=1.2, h=2.2, p=(0, 0, 0), mat='bronze', n=None):
        """a grating that sinks or rises in its slot: its foot at p"""
        n = n or max(3, int(w / .24)); 
        with s.at(p):
            for i in range(n):
                x = -w / 2 + (i + .5) * w / n; s.box(.06, h - .14, .06, mat, (x, .14, 0), .012); s.lathe([(0, 0), (.05, .15)], mat, m=4, p=(x, 0, 0))
            for y in np.arange(.4, h, .42): s.box(w, .055, .045, mat, (0, y, .012), .01)
    def light_gate(s, w=1.1, h=2.7, t=.55, p=(0, 0, 0), roof='roof', steps_=3, pier=.34, four=False, finial=.62, r=None):
        """the shining gate, full of light, on round low steps, under a curved roof: one arch, seen through from both sides, or four=True, an arch to every side under two crossing roofs"""
        with s.at(p):
            W = w / 2 + pier; t = 2 * W if four else t; r0 = r or 1.30 + (w - 1.1) * .5 + (.45 if four else 0)
            for i in range(steps_): s.mass(circ(r0 + .20 * (steps_ - 1 - i)), i * .13 - .02, (i + 1) * .13, 'marble', 'floor', bev=.03, grid=.35)
            y = steps_ * .13; R = w / 2; a = np.linspace(0, np.pi, 19); spr = h - R; O = W + .03; T = t / 2 + .13; o = passage('front', 0, 0, w, h, frame=.10, out=.05, key=True)
            if four:                                                            # a small square house of light, an arch in each side, under a curved tent of tiles
                top = h + .30; m = s.mass(rect(2 * W, 2 * W), y, y + top, 'marble', 'trim', open=[{**passage(k, 0, y, w, h, frame=.10, out=.05, key=True), 'depth': .18, 'through': False, 'back': None} for k in ('front', 'right', 'back', 'left')], grid=.3); m.cornice(k=.75); z = outline(o)[0]; V2, F2 = fill(z, grid=.3)
                for k in range(4):
                    with s.at((0, y, 0), 90 * k): s.add(np.c_[V2 * [.999, .999], np.full(len(V2), W - .175)], np.tile([0, 0, 1], (len(V2), 1)), F2, 'light', uv=np.c_[V2[:, 0] / w * 2, V2[:, 1] / h], occ=False); s.lamp((0, .55, W - .1), 2.6, .95, (0, 0, 1)); s.lamp((0, 1.5, W + .15), 1.0, .5)
                    with s.at((0, y, 0), 90 * k): s.box(pier + .14, .12, pier + .14, 'trim', (W - pier / 2 + .03, spr - .12, W - pier / 2 + .03), .025); s.box(pier + .10, .16, pier + .10, 'trim', (W - pier / 2 + .02, 0, W - pier / 2 + .02), .025, bottom=False)
                s.tent(2 * W + .30, 1.25 * W + .35, (0, y + top, 0), roof); s.finial(finial, (0, y + top + 1.25 * W + .33, 0)) if finial else None; return y
            for ang in (0,):
                with s.at((0, y, 0), ang):
                    q = np.array([(-W, 0), (-R, 0)] + [(R * np.cos(b), spr + R * np.sin(b)) for b in a[::-1]] + [(R, 0), (W, 0), (W, spr)] + [(W * np.cos(b), spr + W * np.sin(b)) for b in a[1:-1]] + [(-W, spr)]); V, F = fill(q, grid=.22); e = Flat((-W, t / 2), (W, t / 2)); D = t / 2 - .02
                    for sg, tr in ((1, 0), (-1, 180)):
                        s.add(np.c_[V, np.full(len(V), sg * t / 2)], np.tile([0, 0, sg], (len(V), 1)), F, 'marble')
                        with s.at((0, 0, 0), tr):
                            s._open(e, {**o, 'depth': D, 'through': False, 'back': None}); z = outline(o)[0] * [.999, .999]; V2, F2 = fill(z, grid=.3); s.add(np.c_[V2, np.full(len(V2), t / 2 - D + .005)], np.tile([0, 0, 1], (len(V2), 1)), F2, 'light', uv=np.c_[V2[:, 0] / w * 2, V2[:, 1] / h], occ=False); s.lamp((0, .55, t / 2 - .1), 2.6, .95, (0, 0, 1)); s.lamp((0, 1.5, t / 2 + .15), 1.0, .5)
                    for sg in (1, -1): Y = steps(0, spr, .4); Z = steps(-t / 2, t / 2, .3); dd, yy = np.meshgrid(Z, Y, indexing='ij'); s.add(np.stack([np.full(dd.shape, sg * W), yy, dd], -1), np.tile([sg, 0, 0], (dd.size, 1)), quads(len(Z), len(Y)), 'marble')
                    c, z = np.cos(a)[:, None], np.sin(a)[:, None]
                    for m_, prof, r in ((roof, [(0, -T), (0, T), (.13, T), (.13, -T)], [.02, .02, .045, .045]), ('trim', [(-.07, .06 - T), (-.07, T - .06), (.01, T - .06), (.01, .06 - T)], .01)):
                        sp, sn = soft(prof, r, True, seg=2, d=.5); mid = np.mean(prof, 0); sn = sn * np.sign(((sp - mid) * sn).sum()); s.add(np.stack([(O + sp[:, 0][None]) * c, spr + (O + sp[:, 0][None]) * z, np.repeat(sp[:, 1][None], 19, 0)], -1), np.stack([sn[:, 0][None] * c, sn[:, 0][None] * z, np.repeat(sn[:, 1][None], 19, 0)], -1), _wrapq(19, len(sp)), m_)
                        for j_, sg in ((0, -1), (18, -1)): V3, F3 = fill(np.array(prof, float), grid=0); s.add(np.c_[(O + V3[:, 0]) * np.cos(a[j_]), np.full(len(V3), spr), V3[:, 1]], np.tile([0, -1., 0], (len(V3), 1)), F3, m_)
            with s.at((0, y, 0)):
                for sx in (1, -1):
                    for sz in (0,):
                        d = t; z = sz * (t / 2 - pier / 2); s.box(pier + .14, .13, d + .14, 'trim', (sx * (W - pier / 2 + .02), spr - .13, z + sz * .02), .025); s.box(pier + .10, .16, d + .10, 'trim', (sx * (W - pier / 2 + .02), 0, z + sz * .02), .025, bottom=False)
                if finial: s.finial(finial, (0, spr + O + .11, 0))
        return y
    def tent(s, w, h=1.2, p=(0, 0, 0), mat='roof', d=None, thick=.10, sag=.55, lip=True):
        """a tiled tent roof over a square w wide (d deep): its four sides sweep up to a point; its hips a soft round line"""
        d = d or w; n = 9; t = np.linspace(0, 1, n); r = 1 - t; f = (1 - r ** (1 + sag)) * .0 + t ** (1 + sag) * .72 + t * .28; pr = np.c_[r, f * h]
        with s.at(p):
            for k in range(4):
                a, b = (w / 2, d / 2) if k % 2 == 0 else (d / 2, w / 2)          # half along the edge, half toward it
                with s.at((0, 0, 0), 90 * k):
                    X = np.stack([np.outer(pr[:, 0] * a, U_ := np.linspace(-1, 1, 5)), np.repeat(pr[:, 1:2], 5, 1), np.repeat(pr[:, :1] * b, 5, 1)], -1); g = np.gradient(pr, axis=0); m = unit(np.c_[0 * t, -g[:, 0] * b, g[:, 1]] * [1, 1, 1]); s.add(X, np.repeat(m[:, None], 5, 1), quads(n, 5), mat); s.add([(-a, 0, b), (a, 0, b), (a, -thick, b), (-a, -thick, b)], [(0, 0, 1.)] * 4, [(0, 1, 2), (0, 2, 3)], mat); s.add([(-a, -thick, b), (a, -thick, b), (0, -thick, 0)], [(0, -1., 0)] * 3, [(0, 1, 2)], 'trim')
                    s.tube(np.c_[pr[:, 0] * a, pr[:, 1] + .01, pr[:, 0] * b][:-1], np.linspace(.06, .035, n - 1), mat, 5)
    def ragged(s, foot, t, y0, y1, keep=.35, stone=.55, seed=2, mat='wall', top='trim'):
        """a free wall whose top the ages took: over the sea it ends in calm steps of stone, no lower than keep of its height; under it, it is whole"""
        rng = np.random.default_rng(seed)
        for k, e in enumerate(foot.segs):
            U = steps(0, e.L, stone); hs = np.round((keep + (1 - keep) * rng.uniform(0, 1, len(U) - 1)) * (y1 - y0) / .3) * .3
            for a, b, h_ in zip(U[:-1], U[1:], hs): f = foot.part(k, a, b); hh = min(max(h_, .3), y1 - y0); s.wall(f, t, y0, y0 + hh, mat, top, bev=.02); 
            with s.whole():
                for a, b, h_ in zip(U[:-1], U[1:], hs):
                    if h_ < y1 - y0 - .02: s.wall(foot.part(k, a, b), t, y0 + max(h_, .3), y1, mat, top, bev=.02)
    # ---- shade, and all of it into a glb
    def bake(s, thin=.07, least=.11, rays=96, rounds=3, near_=.75, far_=3.6, say=True):
        """soft shade in both worlds; where it bends, faces are cut finer; what lies buried in the building is left out"""
        from embreex import rtcore_scene as rs; from embreex.mesh_construction import TriangleMesh
        P = []; k = 0; cat = {q: [] for q in ('P', 'N', 'F', 'm', 'fl', 'uv', 'a', 'node', 'occ')}; names = list(s.nodes)
        for q in s.parts:
            n = len(q['P'])
            for w in ('P', 'N', 'm', 'fl', 'uv', 'a'): cat[w].append(q[w])
            cat['F'].append(q['F'] + k); cat['node'].append(np.full(n, names.index(q['node']))); cat['occ'].append(np.full(n, q['occ'])); k += n
        c = {q: np.concatenate(v) for q, v in cat.items()}; F = c['F']
        # one point for all that share place, look and kind
        key = np.c_[np.round(c['P'] * 2e3), np.round(c['N'] * 60), c['m'], c['fl'], np.round(c['uv'] * 100), np.round(c['a'] * 100), c['node'], c['occ']].astype(np.int64); _, i, j = np.unique(key, axis=0, return_index=True, return_inverse=True); j = j.ravel(); F = j[F]; c = {q: v[i] for q, v in c.items() if q != 'F'}; F = F[(F[:, 0] != F[:, 1]) & (F[:, 1] != F[:, 2]) & (F[:, 0] != F[:, 2])]
        if say: print('laid:', len(c['P']), 'points', len(F), 'faces')
        i = np.arange(rays) + .5; ph = np.pi * (1 + 5 ** .5) * i; z = np.sqrt(1 - i / rays); q = np.sqrt(i / rays); D = np.c_[q * np.cos(ph), q * np.sin(ph), z]; OFF = np.array([.012, .02])
        sc = {}
        for nd in range(len(names)):
            for w, bad in (('stone', 1), ('alive', 2)):
                ok = c['occ'][F[:, 0]] & (c['fl'][F[:, 0]] != bad) & (c['node'][F[:, 0]] == nd)
                if ok.any(): t = c['P'][F[ok]].astype(np.float32); g = rs.EmbreeScene(); TriangleMesh(g, t); sc[nd, w] = (g, np.cross(t[:, 1] - t[:, 0], t[:, 2] - t[:, 0]))
        def look(p, n, nd, occ, w, D=D):                                            # how open, and whether it lies inside something
            o = np.ones(len(p)); b = np.zeros(len(p))
            for k in np.unique(nd):
                if (k, w) not in sc: continue
                g, gn = sc[k, w]; I = np.nonzero(nd == k)[0]; N = n[I]; h_ = np.where(np.abs(N[:, 1:2]) < .9, [[0, 1., 0]], [[1., 0, 0]]); X = unit(np.cross(h_, N)); Y = np.cross(N, X); A = (p[I] + N * np.where(occ[I], *OFF)[:, None]).astype(np.float32); t = np.zeros(len(I)); inn = np.zeros(len(I))
                for d in D:
                    v = (X * d[0] + Y * d[1] + N * d[2]).astype(np.float32); r = g.run(A, v, output=1); hit = r['primID'] >= 0; f = np.where(hit, r['tfar'], 1e3); t += .55 * np.clip(1 - f / near_, 0, 1) + .45 * np.clip(1 - f / far_, 0, 1); inn[hit] += (gn[r['primID'][hit]] * v[hit]).sum(1) > 0
                o[I] = 1 - t / len(D); b[I] = inn / len(D)
            return o, b
        def shade(P, N, nd, occ, fl, **k):
            a = np.ones((len(P), 2)); b = np.zeros((len(P), 2))
            for j, (w, bad) in enumerate((('stone', 1), ('alive', 2))): i = np.nonzero(fl != bad)[0]; a[i, j], b[i, j] = look(P[i], N[i], nd[i], occ[i], w, **k)
            a[fl == 1, 0], b[fl == 1, 0] = a[fl == 1, 1], b[fl == 1, 1]; a[fl == 2, 1], b[fl == 2, 1] = a[fl == 2, 0], b[fl == 2, 0]; return a, b
        S, B = shade(c['P'], c['N'], c['node'], c['occ'], c['fl'])
        def drop(F):                                                           # a face goes only if its ends and its middle lie buried
            i = np.nonzero((B > .42).all(1)[F].all(1))[0]
            if not len(i): return F
            q = F[i]; k = q[:, 0]; ok = np.zeros(len(F), bool); b = np.ones(len(i), bool)
            for w in [(x, y, 7 - x - y) for x in range(8) for y in range(8 - x) if max(x, y, 7 - x - y) < 7]:
                w = np.array(w) / 7; I = np.nonzero(b)[0]
                if len(I): b[I] = (shade((c['P'][q[I]] * w[None, :, None]).sum(1), unit(c['N'][q[I]].sum(1)), c['node'][k[I]], c['occ'][k[I]], c['fl'][k[I]], D=D[::4])[1] > .42).all(1)
            ok[i[b]] = True; return F[~ok]
        for rd in range(rounds):                                               # where the shade at the middle of an edge is not what lies between its ends, the edge is cut
            F = drop(F); e = np.sort(np.r_[F[:, :2], F[:, 1:], F[:, [2, 0]]], 1); E, j = np.unique(e, axis=0, return_inverse=True); j = j.ravel(); L = np.linalg.norm(c['P'][E[:, 0]] - c['P'][E[:, 1]], axis=1); ok = (L > 2 * least) & np.isin(c['m'][E[:, 0]], [m for m in range(len(MATS)) if MATS[m][3] in (PLAIN,)]) & c['occ'][E[:, 0]]
            I = np.nonzero(ok)[0]; q = E[I]; mP = c['P'][q].mean(1); mN = unit(c['N'][q].sum(1)); a, b = shade(mP, mN, c['node'][q[:, 0]], c['occ'][q[:, 0]], c['fl'][q[:, 0]]); buried = B[q] > .42; bm = b > .42
            v = S[q]; dv = np.abs(a - v.mean(1)); dv = np.where(bm | buried.any(1), 0, dv).max(1); half = ((buried.any(1) != buried.all(1)).any(1) | (buried.all(1) & ~bm).any(1)) & (L[I] > 3.2 * least); w = (dv * np.minimum(L[I] / .5, 1.5) > thin) | half
            I, a, b, mP, mN, q = I[w], a[w], b[w], mP[w], mN[w], q[w]; n0 = len(c['P']); new = np.full(len(E), -1); new[I] = n0 + np.arange(len(I))
            c['P'], c['N'] = np.r_[c['P'], mP], np.r_[c['N'], mN]; S, B = np.r_[S, a], np.r_[B, b]
            for w in ('m', 'fl', 'node', 'occ'): c[w] = np.r_[c[w], c[w][q[:, 0]]]
            for w in ('uv', 'a'): c[w] = np.r_[c[w], c[w][q].mean(1)]
            t = new[j].reshape(3, -1).T; m = t >= 0; G = [F[~m.any(1)]]; nm = m.sum(1)      # t: middles of edges 01, 12, 20
            for k in range(3): o = [k, (k + 1) % 3, (k + 2) % 3]; f, u = F[:, o], t[:, o]; w = (nm == 1) & m[:, k]; G += [np.c_[f[w, 0], u[w, 0], f[w, 2]], np.c_[u[w, 0], f[w, 1], f[w, 2]]]; w = (nm == 2) & ~m[:, o[2]]; G += [np.c_[u[w, 0], f[w, 1], u[w, 1]], np.c_[f[w, 0], u[w, 0], u[w, 1]], np.c_[f[w, 0], u[w, 1], f[w, 2]]]
            w = nm == 3; G += [np.c_[F[w, 0], t[w, 0], t[w, 2]], np.c_[t[w, 0], F[w, 1], t[w, 1]], np.c_[t[w, 2], t[w, 1], F[w, 2]], t[w]]; F = np.concatenate(G)
            if say: print('round', rd + 1, 'cut', len(I), '->', len(F), 'faces')
        F = drop(F); hid = B > .42                                                # what is buried takes its shade from beside it
        from scipy.sparse import coo_matrix
        e = np.r_[F[:, :2], F[:, 1:], F[:, [2, 0]]]; e = np.r_[e, e[:, ::-1]]; A = coo_matrix((np.ones(len(e)), (e[:, 0], e[:, 1])), (len(S),) * 2).tocsr(); A.data[:] = 1
        for j in (0, 1):
            kn = (~hid[:, j]).astype(float)
            for _ in range(5): q = A @ kn; m = (kn == 0) & (q > 0); S[m, j] = (A @ (S[:, j] * kn))[m] / q[m] * .92; kn[m] = 1
        for p, r, k, n, nd in s.lamps:
            v = p - c['P']; d = np.linalg.norm(v, axis=1); i = np.nonzero((d < r) & (c['node'] == list(s.nodes).index(nd)) & np.isin(c['m'], [m for m in range(len(MATS)) if MATS[m][3] == PLAIN]))[0]; w = unit(v[i]); a = k * np.clip(1 - d[i] / r, 0, 1) ** 1.6 * np.clip((c['N'][i] * w).sum(1) * 1.2 + .25, 0, 1)
            if n is not None: a *= np.clip(-(w @ n) * 2.2 + .1, 0, 1)
            c['a'][i] = np.maximum(c['a'][i], np.where(a > .02, .6 + .4 * np.clip(a, 0, 1), 0))
        s.data = {**c, 'F': F, 'S': np.clip(S, 0, 1)}; return s
    def save(s, path, **k):
        """bake, and write the glb: one node for the building, one for each moving thing, each with up to two surfaces: 'solid', and 'cut' (what is drawn only under or over the water, and chains);
        beside it a .json: nodes, pools, marks"""
        if not hasattr(s, 'data'): s.bake(**k)
        c, F = s.data, s.data['F']; blob, views, acc, nodes, meshes = [], [], [], [], []; size = 0
        def put(a, comp, typ, target, norm=False, mm=False):
            nonlocal size
            b = a.tobytes(); b += b'\0' * (-len(b) % 4); views.append(dict(buffer=0, byteOffset=size, byteLength=len(b), target=target)); blob.append(b); size += len(b); d = dict(bufferView=len(views) - 1, componentType=comp, count=len(a) if typ != 'SCALAR' else a.size, type=typ)
            if norm: d['normalized'] = True
            if mm: d['min'] = a.min(0).tolist(); d['max'] = a.max(0).tolist()
            acc.append(d); return len(acc) - 1
        col = np.c_[(c['m'] + 64 * c['fl']), np.round(c['S'] * 255), np.round(np.clip(c['a'], 0, 1) * 255)].astype(np.uint8); chain = np.array([m[3] == CHAIN for m in MATS])[c['m']]; cut = (c['fl'] > 0) | chain; names = list(s.nodes); tot = {}
        for i, nm in enumerate(names):
            pr = []
            for part, sel in (('solid', ~cut), ('cut', cut)):
                f = F[(c['node'][F[:, 0]] == i) & sel[F[:, 0]]]
                if not len(f): continue
                u, j = np.unique(f, return_inverse=True); f = j.reshape(-1, 3); g = lambda a: a.astype('<f4'); at = dict(POSITION=put(g(c['P'][u] - s.nodes[nm]), 5126, 'VEC3', 34962, mm=True), NORMAL=put(g(c['N'][u]), 5126, 'VEC3', 34962), TEXCOORD_0=put(g(c['uv'][u]), 5126, 'VEC2', 34962), COLOR_0=put(col[u], 5121, 'VEC4', 34962, norm=True))
                pr.append(dict(attributes=at, indices=put(f.astype('<u4' if len(u) > 65535 else '<u2').reshape(-1), 5125 if len(u) > 65535 else 5123, 'SCALAR', 34963), material=0 if part == 'solid' else 1)); tot[nm] = tot.get(nm, 0) + len(f)
            if pr: meshes.append(dict(name=nm, primitives=pr)); nodes.append(dict(name=nm, mesh=len(meshes) - 1, translation=[float(v) for v in s.nodes[nm]]))
        j = json.dumps(dict(asset=dict(version='2.0'), scene=0, scenes=[dict(nodes=list(range(len(nodes))))], nodes=nodes, meshes=meshes, materials=[dict(name='solid'), dict(name='cut')], accessors=acc, bufferViews=views, buffers=[dict(byteLength=size)])).encode(); j += b' ' * (-len(j) % 4); b = b''.join(blob)
        open(path, 'wb').write(struct.pack('<III', 0x46546C67, 2, 28 + len(j) + len(b)) + struct.pack('<II', len(j), 0x4E4F534A) + j + struct.pack('<II', len(b), 0x004E4942) + b)
        json.dump(dict(nodes={n: dict(at=[round(float(v), 3) for v in s.nodes[n]], **s.props.get(n, {})) for n in names}, pools=s.pools, marks=s.marks), open(path[:-4] + '.json', 'w'), indent=1); P = c['P'][np.unique(F)]
        print(path, sum(tot.values()), 'faces', {k: v for k, v in tot.items()}, '%.2f MB' % ((len(j) + len(b)) / 1e6), 'from', P.min(0).round(1), 'to', P.max(0).round(1))
def _wrapq(a, b):                                                              # a grid of a x b points, closed along b
    i = np.arange(a * b).reshape(a, b); i = np.c_[i, i[:, :1]]; return np.r_[np.c_[i[:-1, :-1].ravel(), i[1:, :-1].ravel(), i[:-1, 1:].ravel()], np.c_[i[:-1, 1:].ravel(), i[1:, :-1].ravel(), i[1:, 1:].ravel()]]
class Mass:
    """what was built, to go on dressing it: base.cornice(y) base.string(y) base.band(y, kind=..) base.rail(y) base.crenels(y) ; with base.on(side, u, y): ... a frame on its wall"""
    def __init__(s, k, foot, y0, y1): s.k, s.foot, s.y0, s.y1 = k, foot, y0, y1
    def on(s, side, u, y, out=0.): return s.k.on(s.foot, side, u, y, out)
    def cornice(s, y=None, k=1., **q): s.k.course(s.foot, (s.y1 if y is None else y) - .27 * k + .0, CORNICE, k=k, **q); return s
    def string(s, y, k=1., **q): s.k.course(s.foot, y, STRING, k=k, **q); return s
    def plinth(s, y=None, k=1., **q): s.k.course(s.foot, s.y0 if y is None else y, PLINTH, k=k, **q); return s
    def band(s, y, **q): s.k.band(s.foot, y, **q); return s
    def dentils(s, y, **q): s.k.dentils(s.foot, y, **q); return s
    def rail(s, y=None, **q): s.k.rail(s.foot, s.y1 if y is None else y, **q); return s
    def crenels(s, y=None, **q): s.k.crenels(s.foot, s.y1 if y is None else y, **q); return s
def rect_foot(*a, **k): return rect(*a, **k)
try: import mathutils                                                          # (blender's, for flat outlines with holes)
except ImportError:
    try: import bpy, mathutils
    except ImportError: pass
if __name__ == '__main__' and 'palette' in sys.argv: write_palette(os.path.join(HERE, '../../shaders/tower_pal.gdshaderinc')); print('palette written')
