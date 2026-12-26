"""house.py : THE DROWNED HOUSE, the second level: one great round house climbing out of the sea, five puzzles from door to door up to the shining gate (rules and proof: rules.py; how each is solved: HOUSE.md).
    python3.11 tools/tower/house.py [quick]   ->  models/tower.glb (the building, what moves, the pools' water), models/tower.json (what the game reads)
A place is said by its bearing b (degrees: 0 the +z way, 90 the +x way, the eye at home at 45; it grows to the right on the picture), its distance r from the axis, and its height y."""
import sys, os, json; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); from kit import *
K = Kit(); Q = 'quick' in sys.argv; S_ = lambda b: np.sin(np.radians(b)); C_ = lambda b: np.cos(np.radians(b)); xz = lambda b, r: (r * S_(b), r * C_(b))
def P(b, r, y): return [round(float(r * S_(b)), 3), round(float(y), 3), round(float(r * C_(b)), 3)]
def at(b, r, y, turn=0.): return K.at((r * S_(b), y, r * C_(b)), b + turn)      # a frame at a bearing: z out of the house
R, RO = 2.25, 3.35                                                              # the core, the walks' edge
# ---------------------------------------------------------------- the house's own parts
def floor(a0, a1, y, r0=2.1, r1=RO, t=.30): m = K.mass(pie(r1, a0, a1, r0), y - t, y, 'trim', bottom=True, bev=.035, grid=.5); K.course(arc(r1, a0, a1), y - .13, ([(0, 0), (.05, .02), (.05, .10), (0, .13)], [0, .015, .02, 0]), 'trim'); return m
def walk(a0, a1, y, free=(), rail=True, corb=True, r1=RO, ends=(.08, .08)):
    """a walk round the house, its rail left out where one steps off (free: from, to)"""
    floor(a0, a1, y, r1=r1); n = max(2, int(round((a1 - a0) / 20)))
    if corb:
        for i in range(n):
            with at(a0 + (i + .5) * (a1 - a0) / n, R - .03, y - .29): K.bracket(r1 - R - .22, .85, .20)
    a = a0
    for f0, f1 in sorted(free) + [(a1, a1)]:
        if rail and f0 - a > 7: K.rail(arc(r1, a, f0), y, .55, inset=.11, ends=ends, gap=.21, post=1.5)
        a = f1
def broken(a0, a1, y, r1=RO, seed=1, rail=True):
    """a piece of a walk the ages took: whole under the water; over it only its torn ends"""
    with K.whole():
        floor(a0, a1, y, r1=r1)
        if rail: K.rail(arc(r1, a0, a1), y, .55, inset=.11, gap=.21, post=1.5)
    g = np.random.default_rng(seed)
    with K.ruin():
        for a, s in ((a0, 1), (a1, -1)):
            r = 2.1
            for w in (.42, .36, .47):
                l = g.uniform(1.0, 4.4) * (1.35 - .3 * (r - 2.1)); K.mass(pie(min(r + w, r1), min(a - .3 * s, a + s * l), max(a - .3 * s, a + s * l), r), y - .29 + g.uniform(0, .1), y - g.uniform(.0, .03), 'trim', bottom=True, bev=.02, grid=.6); r += w - .02
def bay(q, w, b, r, y, mat='trim'):                                            # a flat shape standing out of the wall at a bearing, w thick
    with at(b, 0, y): K.slab(q, w, mat)
def cove(out, h, r0=2.05, n=9): t = np.linspace(0, np.pi / 2, n); return [(r0, 0)] + [(r0 + (out - r0) * (1 - np.cos(x)), h * np.sin(x)) for x in t[1:]] + [(out, h + .12), (r0, h + .12)]      # a hollow quarter round, from the wall up and out
def cradle(b, y, r1=4.95, w=1.25):
    """the stone bed a raft rests in when the sea has left it"""
    bay(cove(r1 - .15, 1.5, 3.05 if y < 1 else 2.1), w * .55, b, 0, y - 1.95)
    with at(b, (3.2 + r1) / 2, 0): K.mass(rect(w, r1 - 3.2), y - .62, y - .42, 'trim', bottom=True, bev=.04); [K.box(.16, .16, r1 - 3.35, 'marble', (x, y - .42, 0), .03, bottom=False) for x in (-w / 2 + .1, w / 2 - .1)]
def porch(b, y, mat):
    """a small house on the wall with a way in, its sill at the shaft: a bell comes down to it"""
    f = rect(1.62, 1.35); bay(cove(3.42, 1.0), 1.3, b, 0, y - 1.42)
    with at(b, 2.74, 0): m = K.mass(f, y - .3, y + 2.35, mat, 'trim', open=[door('front', 0, y, .98, 1.95, leaf=None, back='glass', depth=.55, frame=.12)], bottom=True, grid=.6); m.cornice(k=.6); K.roof(1.62, 1.35, .42, .10, p=(0, y + 2.36, 0), kind='curve')
def pulley(n, a, b, y, r=.40, post=None, r0=2.1):
    """the two wheels over a lift (a) and its float (b), each a (bearing, distance); n: the lift's name; y: their axles"""
    A, B = np.array(xz(*a)), np.array(xz(*b)); d = (B - A) / np.linalg.norm(B - A); t = float(np.degrees(np.arctan2(d[0], d[1])))
    for k, (q, s, (be, rr)) in enumerate(((A, 1, a), (B, -1, b))):
        c = q + d * s * r
        with K.node(f'wheel_{n}_{k}', (c[0], y, c[1]), t, of=n, r=r, axis=[round(float(C_(t)), 4), round(float(-S_(t)), 4)]): K.wheel(r, .17, spokes=5)
        be2 = float(np.degrees(np.arctan2(c[0], c[1]))); rr2 = float(np.hypot(*c)); up = np.array([S_(be2), C_(be2)]); ax = np.array([d[1], -d[0]]) * np.sign(np.dot([d[1], -d[0]], up) or 1)
        for w in (-.2, .2):                                                     # two arms out of the house, one at each side of the wheel, a strut under each
            e = c + ax * w; i = e - ax * (np.dot(e, up) - r0) / max(np.dot(ax, up), .3); u = (e - i) / np.linalg.norm(e - i); f = e + u * .28; Y = y
            K.tube([(i[0], Y, i[1]), (f[0], Y, f[1])], .075, 'wood2', 6); K.tube([(i[0], Y - (1.0 if not post else post), i[1]), ((i[0] + 3 * e[0]) / 4, Y - .05, (i[1] + 3 * e[1]) / 4)], .055, 'wood2', 6)
            if post: K.tube([(i[0], Y - post, i[1]), (i[0], Y + .05, i[1])], .085, 'wood2', 6)
        g, h_ = c - ax * .3, c + ax * .3; K.tube([(g[0], y, g[1]), (h_[0], y, h_[1])], .045, 'bronze', 6)
    p, q = A + d * r, B - d * r; K.tube([(p[0], y + r - .03, p[1]), (q[0], y + r - .03, q[1])], .035, 'bronze', 5)
def floater(n, b, r, y, wy, s=1.):
    """a float: a red buoy with a gold band, half in the water, its chain up over the wheel; its origin 0.30 over the water"""
    with K.node(n, (r * S_(b), y, r * C_(b)), b):
        q = .46 * s; K.lathe([(0, -.30 - q), (.5 * q, -.30 - .86 * q), (.92 * q, -.30 - .38 * q), (q, -.30), (.92 * q, -.30 + .38 * q), (.5 * q, -.30 + .86 * q), (.14, -.30 + q), (0, -.30 + q)], 'rail', m=20, smooth=16); K.lathe([(q * .99, -.40), (q + .035, -.38), (q + .035, -.22), (q * .99, -.20)], 'gold', [0, .01, .01, 0], 20)
        K.lathe([(.07, -.30 + q * .97), (.05, .30), (.09, .36), (0, .42)], 'bronze', m=8); K.chain(.40, wy - y + 9., top=wy - y)
def lift(n, b, y, wy):
    with K.node(n, (4.2 * S_(b), y, 4.2 * C_(b)), b): K.lift(1.4, 1.4, top=wy - y)
def raft(n, b, y, turn=90.):
    with K.node(n, (4.2 * S_(b), y, 4.2 * C_(b)), b + turn): K.raft(1.4, 1.4)
def bell(n, b, y, wy):
    """the lift with a dome: a door that travels; the air stays under it"""
    with K.node(n, (4.2 * S_(b), y, 4.2 * C_(b)), b):
        K.mass(circ(.80), -.20, 0, 'bronze', 'wood', bottom=True, bev=.03, grid=.3); K.course(circ(.80), -.17, ([(0, 0), (.05, .02), (.05, .12), (0, .14)], [0, .01, .01, 0]), 'gold'); K._inlay_ring(.42, .05, .004)
        for a in (45, 135, 225, 315): K.lathe([(.05, 0), (.05, 1.62)], 'bronze', m=7, p=(.70 * S_(a), 0, .70 * C_(a))); K.ball(.075, 'gold', (.70 * S_(a), 1.0, .70 * C_(a)), m=7)
        K.lathe([(.76, 1.50), (.86, 1.54), (.86, 1.70), (.78, 1.74)], 'gold', [0, .015, .02, 0], 26); t = np.linspace(0, 1, 11); K.lathe(np.r_[np.c_[.80 * np.cos(t * np.pi / 2), 1.72 + .74 * np.sin(t * np.pi / 2)]], 'bronze', m=26, smooth=16); K.lathe(np.r_[np.c_[.72 * np.cos(t[::-1] * np.pi / 2), 1.60 + .70 * np.sin(t[::-1] * np.pi / 2)]], 'deep', m=22, smooth=16)
        for a in range(8):
            u = np.linspace(0, .93, 8) * np.pi / 2; K.tube(np.c_[.815 * np.cos(u) * S_(a * 45), 1.72 + .755 * np.sin(u), .815 * np.cos(u) * C_(a * 45)], .022, 'gold', 5, caps=False)
        K.lathe([(.16, 2.40), (.13, 2.50), (.06, 2.56), (.06, 2.66), (0, 2.70)], 'gold', m=12, smooth=10); K.chain(2.66, wy - y + 9., top=wy - y)
def pots(l):
    for b, r, y, h_, k in l: K.tree(h_, k, (r * S_(b), y, r * C_(b)))
def win(b, y, w=.42, h=1.0, **k): return window('front', b, y, w, h, frame=.07, **k)
def way_in(b, y, w=.92, h=1.95): return door('front', b, y, w, h, leaf=None, back='glass', depth=.45, frame=.13)

# ================================================================ the building
core = circ(R); foot = circ(RO); flare = lambda y: 1.5 * np.clip((-3.0 - np.asarray(y, float)) / 7.5, 0, 1) ** 2
# ---- the great foot in the sea, y .. 0.5, a tall blind arch at each of its sides, and the landing round it
F = K.mass(foot, -10.5, .5, 'red', out=flare, grid=.7, open=[blind('front', a, -7.2, 1.35, 5.3, back='deep', depth=.22, frame=.11) for a in range(-158, 180, 45)] + [win(a, -1.42, .40, .72, depth=.22) for a in range(-180, 180, 45) if a not in (0, 45)])
F.cornice(k=1.0); F.string(-1.72); F.band(-.30, kind='key', h=.40, ground='trim'); F.string(-.52, k=.8)
K.rail(arc(RO, -168, 31), .5, .55, inset=.13, ends=(.1, .1)); K.rail(arc(RO, 59, 176), .5, .55, inset=.13, ends=(.1, .1)); cradle(45, .5)
K.vase(.8, (2.72 * S_(-6), .5, 2.72 * C_(-6))); K.vase(.55, (2.95 * S_(-13), .5, 2.95 * C_(-13)))
# ---- first storey, 0.5 .. 6.1
A = K.mass(core, .5, 6.1, 'red', open=[way_in(12, .5), win(45, 2.0), win(75, 1.6), win(-28, 2.0), win(-60, 2.0), door('front', -110, .5, .9, 1.9), win(150, 2.0), win(185, 2.0), win(-145, 2.0), niche('front', 112, 1.1, .75, 1.7, 'statue')], grid=.5); A.plinth(k=.8); A.string(3.55, k=.8)
with at(12, R, 2.62): K.canopy(1.35, .5)
floor(38, 52, 4.75); broken(52, 64, 4.75, seed=3); walk(64, 74, 4.9, rail=False); K.rail(arc(RO, 65, 74), 4.9, .5, inset=.11, ends=(.05, 0))
for b in (45, 69):
    with at(b, R - .03, 4.46): K.bracket(.85, .8, .2)
K.stair_round(R, 1.08, 74, 108, 4.9, 6.4, under=.42, side='trim', rise=.1875)
# ---- second storey, 6.1 .. 12.3
B = K.mass(core, 6.1, 12.3, 'saffron', open=[way_in(115, 6.4), win(157, 7.3), win(-20, 7.4), win(-55, 7.4), win(-95, 7.4), win(-130, 7.4), win(20, 7.4), win(-38, 10.0), win(-112, 10.0), win(5, 10.0), win(200, 9.8), niche('front', 196, 6.9, .75, 1.7, 'statue')], grid=.5); B.string(6.12, k=.9); B.string(9.55, k=.8); B.band(11.5, kind='wave', mat='ink2', ground='trim', h=.40)
walk(108, 185, 6.4, [(122, 152), (162, 185)]); cradle(137, 6.4)
floor(128, 145, 9.3); broken(145, 166, 9.3, seed=5); floor(166, 184, 9.3)
for b in (136, 175):
    with at(b, R - .03, 9.01): K.bracket(.85, .8, .2)
with at(115, R, 8.55): K.canopy(1.35, .5)
# ---- third storey, 12.3 .. 19.1
D = K.mass(core, 12.3, 19.1, 'wall', open=[way_in(208, 12.6), way_in(206, 15.65, .92, 1.9), way_in(150, 15.2), win(-30, 13.0), win(-60, 13.0), win(-82, 16.4), win(180, 13.6), win(182, 16.3), win(120, 12.9), win(-6, 13.2), win(-5, 16.6), win(-60, 16.6)], grid=.5); D.string(12.32, k=.9); D.string(15.02, k=.7); D.band(18.30, kind='key', mat='ink', ground='trim', h=.42)
walk(166, 251, 12.6, [(166, 186), (228, 251)])
floor(196, 214, 15.45); broken(214, 228, 15.45, seed=8); floor(228, 249, 15.45)
for b in (205, 238):
    with at(b, R - .03, 15.16): K.bracket(.85, .8, .2)
walk(118, 158, 15.2, [(118, 143)]); cradle(130, 15.2); porch(330, 15.2, 'saffron')
# ---- fourth storey, 19.1 .. 23.1
E = K.mass(core, 19.1, 23.1, 'coral', open=[way_in(300, 19.4), win(160, 19.9), win(125, 19.9), win(262, 20.0), win(30, 20.0), win(5, 20.0), win(-35, 20.4), win(95, 20.0), win(185, 19.6, h=.8)], grid=.5); E.string(19.12, k=.9); E.string(22.75, k=.7)
walk(286, 343, 19.4, [(316, 343)]); porch(215, 21.1, 'red')
with at(300, R, 21.55): K.canopy(1.35, .5)
# ---- fifth storey, 23.1 .. 27.9: the gallery with its columns
G = K.mass(core, 23.1, 27.9, 'red', open=[way_in(65, 23.4), win(38, 24.2, .5, 1.3), win(12, 24.2, .5, 1.3), win(-20, 24.2, .5, 1.3), win(-60, 24.0), win(-95, 24.0), win(-128, 24.0), win(150, 23.7, h=.9), win(120, 23.7, h=.9)], grid=.5); G.string(23.12, k=.9); G.band(27.02, kind='key', mat='ink', ground='trim', h=.40); G.string(26.80, k=.7)
walk(-8, 100, 23.4, [(70, 100)]); cradle(85, 23.4)
floor(320, 338, 23.1); broken(338, 352, 23.1, seed=11); broken(100, 117, 23.1, seed=12); floor(117, 143, 23.1)
for b in (330, 130):
    with at(b, R - .03, 22.8): K.bracket(.85, .8, .2)
for b in (-3, 14, 31, 48):
    K.column(4.25, .155, (2.98 * S_(b), 23.4, 2.98 * C_(b)), cap='leaf', m=14)
floor(74, 95, 25.9); broken(95, 106, 25.9, seed=14); walk(106, 228, 26.1, [(202, 228)])
with at(85, R - .03, 25.6): K.bracket(.85, .8, .2)
with at(65, R, 25.55): K.canopy(1.35, .5)
# ---- the roof, 28.2, its eaves to the front; the crown and the gate on it
K.mass(circ(R + .08), 27.8, 28.2, 'trim', bottom=True); K.mass(pie(RO, -115, -26, 2.0), 27.86, 28.2, 'trim', bottom=True); K.mass(pie(RO, -4, 78, 2.0), 27.86, 28.2, 'trim', bottom=True)
broken(-26, -4, 28.2, seed=17, r1=RO); K.rail(arc(RO, -114, -27), 28.2, .5, inset=.11, ends=(.05, .05)); K.rail(arc(RO, 6, 77), 28.2, .5, inset=.11, ends=(.05, .05))
for b in (-105, -88, -71, -54, -37, 66):
    with at(b, R - .03, 27.86): K.bracket(.95, .9, .2)
H = K.mass(circ(1.45), 28.2, 30.6, 'wall', open=[door('front', -42, 28.2, .86, 1.8, leaf=None, back='glass', depth=.4, frame=.12), win(120, 28.8, .38, .9), win(-120, 28.8, .38, .9), win(170, 28.8, .38, .9)], grid=.4); H.band(29.98, kind='tooth', mat='ink3', ground='deep', h=.30)
K.stair_round(1.45, .98, 0, 92, 28.2, 30.6, down=28.2, side='trim', rise=.20)
K.lathe([(1.43, 30.05), (1.55, 30.12), (1.88, 30.36)], 'trim', .04, 34); V = K.mass(circ(2.02), 30.34, 30.6, 'trim', bottom=True); K.rail(arc(2.02, 122, 415), 30.6, .5, inset=.11, ends=(.05, .05), gap=.2)
with K.at((0, 30.6, 0), 42): K.light_gate(1.1, 2.7, steps_=1)
pots([(-60, 2.75, 28.2, 1.3, 'cypress'), (-85, 2.75, 28.2, 1.1, 'round')])
K.flag(2.4, 1.25, .5, (1.62 * S_(-120), 30.6, 1.62 * C_(-120)), 90)
# ---- the bay over the landing: a front with a gable, three tall windows, its balcony
f = rect(2.7, 2.0)
with K.at((0, 0, 0), 56):
    K.slab(cove(3.72, 1.9), 2.3, 'trim', (0, 7.45, 0))
    with K.at((0, 0, 2.7)):
        N = K.mass(f, 9.4, 17.4, 'saffron', 'trim', open=row(window, 'front', 3, .74, 11.0, w=.52, h=1.9) + [window('front', x, 14.6, .42, 1.0) for x in (-.8, .8)] + [niche('front', 0, 14.35, .62, 1.55, 'statue')] + [window(s, .1, y, .42, 1.1) for s in ('right', 'left') for y in (11.2, 14.5)], bottom=True, grid=.55)
        N.string(9.42, k=.9); N.string(13.62, k=.9); N.band(16.42, kind='key', mat='ink', ground='trim', h=.40); N.cornice(k=.9); K.roof(2.7, 2.0, 1.05, .22, p=(0, 17.42, 0), kind='gable'); K.finial(.55, (0, 18.42, 1.1))
        with K.on(f, 'front', 0, 10.86): K.balcony(2.3, .62)
        with K.on(f, 'front', -.72, 10.72, .60): K.hanging(.8, 1.3)
        with K.on(f, 'front', .75, 10.72, .60): K.hanging(.7, .9)
# ---- the cistern's own tower at the back, from the sea; its basin at the top
wt = rect(1.86, 1.96, -4.25, 0)
W = K.mass(wt, -10.5, 15.9, 'coral', out=lambda y: .5 * np.clip((-3 - np.asarray(y, float)) / 7, 0, 1) ** 2, open=[window(s, 0, y, .42, 1.1) for s in ('front', 'left', 'back') for y in (2.2, 6.4, 10.4)] + [blind(s, 0, -6.5, .9, 4.4) for s in ('front', 'left', 'back')], grid=.7)
for y in (.5, 4.9, 9.1, 13.2): W.string(y, k=.9)
W.band(14.35, kind='wave', mat='ink2', ground='trim', h=.40); K.course(wt, 15.55, CORNICE, k=1.1)
K.mass(rect(2.04, 2.14, -4.25, 0), 15.82, 16.12, 'trim', bottom=True); K.basin(rect(2.0, 2.1, -4.25, 0), 18.4, .5, 2.8, .25, name='cistern3', mat='wall'); K.band(rect(2.0, 2.1, -4.25, 0), 17.5, kind='scale' if False else 'key', mat='ink2', ground='trim', h=.36)
for y in (4.6, 11.6):                                                           # arches that hold it to the house
    with K.at((-2.75, y, 0), 90): K.bridge(1.5, .9, arch=.5, thick=.3, rail=None) if False else K.box(.8, .34, 1.6, 'trim', (0, 0, 0), .04)
# ---- the basin that holds the last bell, out of the wall at the back
with at(180, 0, 0): K.slab(cove(5.05, 3.4), 1.5, 'trim', (0, 19.2, 0))
K.mass(rect(1.96, 2.2, 0, -4.18), 22.6, 22.95, 'trim', bottom=True); K.basin(rect(1.9, 2.1, 0, -4.2), 24.7, .5, 2.2, .25, name='basin5', mat='wall'); K.band(rect(1.9, 2.1, 0, -4.2), 23.75, kind='key', mat='ink2', ground='trim', h=.36)
# ---- a slender tower at the left, from the sea, its cone of tiles
with K.at((3.85 * S_(-52), 0, 3.85 * C_(-52))):
    T = K.mass(circ(.95), -10.5, 10.2, 'coral', out=lambda y: .5 * np.clip((-3 - np.asarray(y, float)) / 7, 0, 1) ** 2, open=[window('front', a, y, .34, .9) for y, a in ((-2.6, -20), (1.6, -60), (1.6, 45), (4.4, 0), (4.4, 90), (7.6, -60), (7.6, 40), (7.6, 130))], grid=.6)
    for y in (.5, 3.7, 6.8): T.string(y, k=.8)
    T.band(9.2, kind='tooth', mat='ink3', ground='deep', h=.34); K.course(circ(.95), 9.93, CORNICE, k=1.0); K.dome(1.02, 2.3, kind='cone', mat='roof', p=(0, 10.18, 0))
pots([(97, 2.85, .5, 2.0, 'cypress'), (128, 2.85, .5, 1.5, 'round'), (170, 2.85, .5, 2.0, 'cypress'), (-100, 2.7, .5, 1.6, 'olive')])
with at(-45, RO, .5, 0): K.hanging(1.5, 1.6, (0, -.02, 0))
with at(196, RO, 12.6, 0): K.hanging(1.0, 1.4, (0, -.05, 0))
with at(150, RO, 26.1, 0): K.hanging(1.6, 1.5, (0, -.05, 0))
with at(12, RO, 23.4, 0): K.hanging(1.4, 1.3, (0, -.05, 0))
with at(300, RO, 19.4, 0): K.hanging(1.0, 1.2, (0, -.05, 0))
# ---- what moves (each made where the sea at its lowest leaves it)
W2, W3, W4, W5 = 14.95, 20.6, 26.6, 30.0
raft('raft1', 45, .5); raft('raft2', 137, 6.4); raft('raft4', 130, 15.2); raft('raft5', 85, 23.4)
lift('lift2', 175, 12.6, W2 + .4); floater('float2', 197, 4.2, 6.8, W2 + .4); pulley('lift2', (175, 4.2), (197, 4.2), W2)
lift('lift3', 240, 15.4, W3 + .4); floater('float3', 270, 4.25, 16.4, W3 + .4, .95); pulley('lift3', (240, 4.2), (270, 4.25), W3)
bell('bell4', 330, 23.0, W4 + .4); floater('float4', 0, 4.2, 13.7, W4 + .4); pulley('bell4', (330, 4.2), (0, 4.2), W4)
bell('bell5', 215, 26.1, W5 + .4); floater('float5', 180, 4.2, 23.3, W5 + .4, .95); pulley('bell5', (215, 4.2), (180, 4.2), W5, post=1.8, r0=2.0)
# the two pulls: a gold ring on a chain; the one of the cistern goes with the lift
with K.node('pull_cistern3', P(226, 4.35, 15.4), 226): K.chain(1.35, 14., top=W3 - 15.4 - .3); K.tube([(.21 * np.sin(a), 1.13 + .21 * np.cos(a), 0) for a in np.linspace(0, TAU, 17)[:-1]], .055, 'pull', 8, closed=True)
with at(226, 2.1, W3 - .35): K.box(.12, .12, 2.4, 'wood2', (0, 0, 1.2), .02)
with K.node('pull_basin5', P(168, 3.05, 26.1), 168): K.lathe([(.09, 0), (.05, .06), (.045, 1.0), (.07, 1.05)], 'bronze', m=8); K.wheel(.36, .10, (0, 1.12, .10), 5, 'pull', 90)
for n, p, t in (('cistern3', (-5.30, 16.9, 0), -90), ('basin5', (0, 23.4, -5.30), 180)):      # the lions' mouths: where the water leaves (its thread is drawn only while it runs)
    with K.at(p, t): K.lion(.26, mat='pull')
    with K.node('spout_' + n, p, t): K.fall(26., .24, (0, -.05, .22))
KIT = json.load(open('models/tower.json'))['kit'] if 'json' in sys.argv else (K.save('models/tower.glb', **(dict(rays=32, rounds=1) if Q else {})), json.load(open('models/tower.json')))[1]      # ('json': only what the game reads)

# ================================================================ what the game reads
H_ = 2.80
def ring(b0, b1, y0, y1=None, r=H_, n=None): n = n or max(1, int(np.ceil(abs(b1 - b0) / 14))); y1 = y0 if y1 is None else y1; return [P(b0 + (b1 - b0) * i / n, r, y0 + (y1 - y0) * i / n) for i in range(n + 1)]
def on(m, b, r=3.72): return [round(float(r * S_(b)), 3), 0.0, round(float(r * C_(b)), 3), m]
pl = lambda b, r: dict(at=[round(float(r * S_(b)), 3), round(float(r * C_(b)), 3)]); IN = 2.02
places = dict(
    door0=dict(y=.5, door=True, **pl(12, IN)), quay=dict(y=.5, **pl(38, H_)), raft1=dict(on='raft1', **pl(45, 4.2)), step1=dict(y=4.9, **pl(70, H_)), door1=dict(y=6.4, door=True, **pl(115, IN)),
    walk1=dict(y=6.4, **pl(133, H_)), raft2=dict(on='raft2', **pl(137, 4.2)), lift2=dict(on='lift2', **pl(175, 4.2)), walk2=dict(y=12.6, **pl(182, H_)), door2=dict(y=12.6, door=True, **pl(208, IN)),
    walk2b=dict(y=12.6, **pl(236, H_)), lift3=dict(on='lift3', sluice='cistern3', **pl(240, 4.2)), arch3=dict(y=15.6, door=True, **pl(206, IN)), door3=dict(y=19.4, door=True, **pl(300, IN)),
    walk3b=dict(y=19.4, **pl(324, H_)), bell4=dict(on='bell4', door=True, **pl(330, 4.2)), low4=dict(y=15.2, door=True, **pl(330, 3.08)), far4=dict(y=15.2, door=True, **pl(150, IN)), court4=dict(y=15.2, **pl(133, H_)), raft4=dict(on='raft4', **pl(130, 4.2)), door4=dict(y=23.4, door=True, **pl(65, IN)),
    walk4=dict(y=23.4, **pl(80, H_)), raft5=dict(on='raft5', **pl(85, 4.2)), ledge5=dict(y=26.1, sluice='basin5', **pl(178, H_)), bell5=dict(on='bell5', door=True, **pl(215, 4.2)), low5=dict(y=21.1, door=True, **pl(215, 3.08)), head5=dict(y=28.2, door=True, **pl(-42, 1.28)), gate=dict(y=30.73, **pl(42, .15)))
ways = [
    dict(a='door0', b='quay', pts=ring(12, 26, .5)), dict(a='quay', b='raft1', pts=[P(45, 3.12, .5)], hop=1),
    dict(a='raft1', b='step1', ruin=4.6, pts=[on('raft1', 46), P(48, 3.0, 4.75)] + ring(52, 64, 4.75, n=1), hop=1, ruined=[2, 2]),
    dict(a='step1', b='door1', pts=ring(74, 108, 4.9, 6.4, n=3) + [P(115, 2.7, 6.4)]),
    dict(a='door1', b='walk1', pts=[P(115, 2.7, 6.4)]), dict(a='walk1', b='raft2', pts=[P(137, 3.12, 6.4)], hop=1),
    dict(a='raft2', b='lift2', ruin=9.1, pts=[on('raft2', 138), P(140, 3.0, 9.3)] + ring(145, 166, 9.3) + [P(172, 3.05, 9.3), on('lift2', 171)], hop=1, hop2=6, ruined=[2, 3]),
    dict(a='lift2', b='walk2', pts=[on('lift2', 177), P(179, 3.0, 12.6)], hop=1), dict(a='walk2', b='door2', pts=ring(194, 208, 12.6)),
    dict(a='door2', b='walk2b', pts=ring(208, 222, 12.6)), dict(a='walk2b', b='lift3', pts=[P(240, 3.12, 12.6)], hop=1),
    dict(a='lift3', b='arch3', ruin=15.2, pts=[on('lift3', 238), P(235, 3.0, 15.45)] + ring(228, 214, 15.45, n=1) + [P(206, 2.6, 15.6)], hop=1, ruined=[2, 2]),
    dict(a='arch3', b='door3', inside=True, pts=[P(206, 1.6, 15.6)] + ring(220, 290, 16.2, 19.1, 1.4) + [P(300, 1.6, 19.4)]),
    dict(a='door3', b='walk3b', pts=ring(300, 314, 19.4)), dict(a='walk3b', b='bell4', pts=[P(330, 3.12, 19.4)], hop=1),
    dict(a='bell4', b='low4', pts=[]), dict(a='low4', b='far4', inside=True, pts=[P(330, 1.8, 15.2), P(150, 1.6, 15.2)]),
    dict(a='far4', b='court4', pts=[P(150, 2.7, 15.2)]), dict(a='court4', b='raft4', pts=[P(130, 3.12, 15.2)], hop=1),
    dict(a='raft4', b='door4', ruin=23.0, pts=[on('raft4', 127), P(124, 3.0, 23.1)] + ring(117, 100, 23.1, n=1) + ring(97, 65, 23.4) + [P(65, 2.6, 23.4)], hop=1, ruined=[2, 2]),
    dict(a='door4', b='walk4', pts=[P(65, 2.7, 23.4)]), dict(a='walk4', b='raft5', pts=[P(85, 3.12, 23.4)], hop=1),
    dict(a='raft5', b='ledge5', ruin=25.8, pts=[on('raft5', 87), P(89, 3.0, 25.9)] + ring(95, 106, 25.9, 26.1, n=1) + ring(120, 164, 26.1), hop=1, ruined=[2, 2]),
    dict(a='ledge5', b='bell5', pts=ring(190, 204, 26.1) + [P(212, 3.12, 26.1)], hop=3),
    dict(a='bell5', b='low5', pts=[]), dict(a='low5', b='head5', inside=True, pts=[P(215, 1.8, 21.1)] + ring(230, 480, 21.6, 27.8, 1.2) + [P(-42, .9, 28.2)]),
    dict(a='head5', b='gate', ruin=28.0, pts=[P(-42, 1.9, 28.2)] + ring(-34, -26, 28.2, n=1, r=2.3) + ring(-15, -3, 28.2, n=1, r=2.2) + ring(4, 90, 28.3, 30.6, 1.95) + [P(80, 1.35, 30.6), P(52, 1.15, 30.6)], ruined=[2, 4])]
# each puzzle: its name, from where to where, the height the sea has when she begins it anew, the eye's bearing, how the door is pointed out, what there is to work with, how long before one who is stuck is helped
tr = [("The raft", 'door0', 'door1', -1.0, 55, "Climb to the next door.", "What the sea covers\nis whole again.", 14), ("The two scales", 'door1', 'door2', 5.4, 160, "The next door.", "As one goes up,\nthe other comes down.", 40),
      ("The cistern", 'door2', 'door3', 11.6, 235, "The arch above.", "The cistern keeps the sea.\nIts chain lets it go.", 50), ("The bell", 'door3', 'door4', 18.4, 330, "The door in the gallery.", "Under the bell there is air.", 50), ("The whole house", 'door4', 'gate', 22.4, 190, "The gate.", "The way up may go down.", 50)]
J = dict(name='The Drowned House', sea=[-2.0, 30.0, -1.0], size=22.0, sea_end=30.35, foam=[-2.5, 3.84848, 127, 16], start='door0', goal='gate', core=2.0, sluices={n: q['sluice'] for n, q in places.items() if 'sluice' in q},
    pools=dict(cistern3=dict(rim=18.9, bottom=16.1, rect=[-5.0, -.8, -3.5, .8]), basin5=dict(rim=25.2, bottom=23.0, rect=[-.7, -5.0, .7, -3.4])),
    movers=dict(raft1=dict(kind='float', low=.5, top=4.6), raft2=dict(kind='float', low=6.4, top=9.4), float2=dict(kind='float', low=6.8, top=13.0), lift2=dict(kind='counter', of='float2', low=6.4, top=12.6), float3=dict(kind='float', pool='cistern3', low=16.4, top=19.2), lift3=dict(kind='counter', of='float3', low=12.6, top=15.4),
        float4=dict(kind='float', low=13.7, top=21.5), bell4=dict(kind='counter', of='float4', low=15.2, top=23.0), raft4=dict(kind='float', low=15.2, top=23.0), raft5=dict(kind='float', low=23.4, top=25.8), float5=dict(kind='float', pool='basin5', low=23.3, top=28.3), bell5=dict(kind='counter', of='float5', low=21.1, top=26.1)),
    places=places, ways=ways, trials=[dict(name=n, start=a, goal=b, sea=s, bearing=be, aim=am, say=sy, wait=w, mark=dict(door3='arch3').get(b, b)) for n, a, b, s, be, am, sy, w in tr], kit=KIT)
json.dump(J, open('models/tower.json', 'w'), separators=(',', ':')); print('models/tower.json', len(places), 'places', len(ways), 'ways'); import prove; prove.main()
