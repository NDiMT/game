"""house.py : THE DROWNED HOUSE, the second level: one great round house climbing out of the sea, five puzzles from door to door up to the shining gate (rules and proof: rules.py; how each is solved: HOUSE.md).
    python3.11 tools/tower/house.py [quick]   ->  models/tower.glb (the building, what moves, the pools' water), models/tower.json (what the game reads)
A place is said by its bearing b (degrees: 0 the +z way, 90 the +x way, the eye at home at 45; it grows to the right on the picture), its distance r from the axis, and its height y.
How it is to be read, 6 cm wide: large bare walls; one light way winding up them; a terracotta brow over each door; and blue, which is only what moves or can be worked. Each part its own stone: the great
tower from warm sand to a lilac white, the wing honey, the little tower rose, what keeps the sea lilac."""
import sys, os, json; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); from kit import *
K = Kit(); Q = 'quick' in sys.argv; S_ = lambda b: np.sin(np.radians(b)); C_ = lambda b: np.cos(np.radians(b)); xz = lambda b, r: (r * S_(b), r * C_(b))
def P(b, r, y): return [round(float(r * S_(b)), 3), round(float(y), 3), round(float(r * C_(b)), 3)]
def at(b, r, y, turn=0.): return K.at((r * S_(b), y, r * C_(b)), b + turn)      # a frame at a bearing: z out of the house
R, RO = 2.25, 3.35                                                              # the core, the walks' edge
USE = dict(raft1=1, raft2=2, lift2=2, float2=2, lift3=4, float3=4, cistern3=4, bell4=8, float4=8, raft4=8, raft5=16, float5=16, bell5=16, basin5=16); K.use = USE      # which puzzle each moving thing is for (a bit for each): in the others its blue sleeps (tower.gd, wake)
# ---------------------------------------------------------------- the house's own parts
BELT = ([(0, 0), (.09, .02), (.09, .28), (0, .30)], [0, .02, .03, 0])
def floor(a0, a1, y, r0=2.1, r1=RO, t=.30): return K.mass(pie(r1, a0, a1, r0), y - t, y, 'trim', bottom=True, bev=.035, grid=.5)
def walk(a0, a1, y, mat, free=(), rail=True, r1=RO, h=1.1, sw=None):
    """a walk round the house on its hollow round, a low plain wall at its edge but where one steps off (free: from, to); sw: where the round is, if not under all of it"""
    floor(a0, a1, y, r1=r1); a = a0 + 2.2
    if h: K.swell(*(sw or (a0 + .8, a1 - .8)), y - .28, R - .04, r1 - .07, h, mat)
    for f0, f1 in sorted(free) + [(a1, a1)]:
        if rail and f0 - a > 6: K.parapet(r1 - .16, a, min(f0, a1 - 2.2), y)
        a = f1
def broken(a0, a1, y, r1=RO, seed=1, rail=True):
    """a piece of a walk the ages took: whole under the water; over it only its torn ends, two stones each"""
    with K.whole():
        floor(a0, a1, y, r1=r1)
        if rail: K.parapet(r1 - .16, a0, a1, y, posts=False)
    g = np.random.default_rng(seed)
    with K.ruin():
        for a, s in ((a0, 1), (a1, -1)):
            r = 2.1
            for w, l in ((.62, 1.6), (.65, 3.6)) if g.random() < .5 else ((.62, 3.8), (.65, 1.9)): l *= g.uniform(.85, 1.15); K.mass(pie(min(r + w, r1), min(a - .3 * s, a + s * l), max(a - .3 * s, a + s * l), r), y - .29, y - .012, 'trim', bottom=True, bev=.03, grid=.6); r += w - .02
def bay(q, w, b, r, y, mat='trim'):                                            # a flat shape standing out of the wall at a bearing, w thick
    with at(b, 0, y): K.slab(q, w, mat)
def cove(out, h, r0=2.05, n=9): t = np.linspace(0, np.pi / 2, n); return [(r0, 0)] + [(r0 + (out - r0) * (1 - np.cos(x)), h * np.sin(x)) for x in t[1:]] + [(out, h + .12), (r0, h + .12)]      # a hollow quarter round, from the wall up and out
def cradle(b, y, mat, r1=4.72, w=.8): bay(cove(r1, 1.5, 3.05 if y < 1 else 2.1), w, b, 0, y - 2.06, mat)      # the stone arm a raft rests on when the sea has left it
def hood(b, y, w=1.55):                                                        # the brow over a door
    with at(b, R - .02, y): K.canopy(w, .62, h=.36)
def corbel(w, d, r, y, h, mat):
    """under a room that stands out of the wall (w broad, its front d out of r): it draws in, hollow, to a point on the wall. In the room's own frame, z out of the house"""
    k = min(w, d) / 2 - .20; K.mass(rect(w, d, 0, r + d / 2), y - h, y, mat, bottom=True, out=lambda v: -k * np.sqrt(np.clip(1 - np.clip((np.asarray(v, float) - y + h) / h, 0, 1) ** 2, 0, 1)), grid=.24)
def porch(b, y, mat='honey'):
    """a small house on the wall with a way in, its sill at the shaft: a bell comes down to it"""
    f = rect(1.62, 1.35)
    with at(b, 0, 0): corbel(1.46, 1.36, 1.84, y - .28, 1.15, mat)
    with at(b, 2.60, 0): K.mass(f, y - .3, y + 2.35, mat, 'trim', open=[door('front', 0, y, 1.0, 1.95, leaf=None, back='way', depth=.55, frame=.15, out=.05)], bottom=True, grid=.6); K.roof(1.62, 1.35, .50, .07, p=(0, y + 2.33, 0), kind='curve', gable=mat, thick=.14)
def pulley(n, a, b, y, r0=2.1, foot=1.45):
    """one great wheel over a lift (a) and its float (b), each a (bearing, distance): as broad as they stand apart, so the chain of each comes straight down from its side; n: the lift's name; y: its axle.
    One stone arm out of the house holds it"""
    A, B = np.array(xz(*a)), np.array(xz(*b)); c = (A + B) / 2; r = float(np.linalg.norm(B - A) / 2); d = (B - A) / (2 * r); t = float(np.degrees(np.arctan2(d[0], d[1])))
    with K.node(f'wheel_{n}', (c[0], y, c[1]), t, of=n, r=round(r, 4), axis=[round(float(C_(t)), 4), round(float(-S_(t)), 4)]): K.wheel(r, .20)
    ax = np.array([C_(t), -S_(t)]); ax = ax * np.sign(ax @ c); e = float(ax @ c); b0 = float(np.degrees(np.arctan2(ax[0], ax[1]))); o = c - ax * e
    with K.at((o[0], y, o[1]), b0):
        u = np.linspace(0, np.pi / 2, 9); L = e - .15 - r0; q = [(r0, .15), (e - .15, .15), (e - .15, -.13)] + [(r0 + .12 + (L - .3) * (1 - np.sin(x)), -.13 - (foot - .13) * (1 - np.cos(x))) for x in u] + [(r0, -foot)]; K.slab(q, .28, 'trim')
        with K.at((0, 0, e), tip=90): K.lathe([(.075, -.30), (.075, .16), (.12, .16), (.12, .23), (0, .23)], 'trim', [0, 0, .02, .03, 0], 12)
def floater(n, b, r, y, wy, s=1.):
    """a float: a blue ball in a pale band, half in the water, its chain up over the wheel; its origin 0.30 over the water"""
    with K.node(n, (r * S_(b), y, r * C_(b)), b):
        q = .46 * s; K.lathe([(0, -.30 - q), (.5 * q, -.30 - .86 * q), (.92 * q, -.30 - .38 * q), (q, -.30), (.92 * q, -.30 + .38 * q), (.5 * q, -.30 + .86 * q), (.14, -.30 + q), (0, -.30 + q)], 'move', m=20, smooth=14); K.lathe([(q * .985, -.38), (q + .025, -.36), (q + .025, -.24), (q * .985, -.22)], 'floor', [0, .01, .01, 0], 20)
        K.lathe([(.12, -.30 + q * .96), (.10, .24), (0, .30)], 'move', m=10); K.chain(.26, wy - y + 9., top=wy - y)
def lift(n, b, y, wy, **k):
    with K.node(n, (4.2 * S_(b), y, 4.2 * C_(b)), b): K.lift(1.4, 1.4, top=wy - y, **k)
def raft(n, b, y, top, s=-1, turn=90.):
    """a raft and its mooring, that says why it stops: a post on its stone arm, beside it (s: which side, away from where she steps off), a ring of the raft's round it, and a cap on it just where the raft is at its top"""
    with K.node(n, (4.2 * S_(b), y, 4.2 * C_(b)), b + turn):
        K.raft(1.4, 1.4)
        with K.at((0, 0, 0), -turn): K.tube([(s * .87 + .098 * S_(a), -.03, .098 * C_(a)) for a in range(0, 360, 24)], .036, 'move', 6, closed=True); K.box(.10, .07, .16, 'move', (s * .75, -.065, 0), .015)
    with K._set(used=USE[n]), at(b, 4.2, 0): K.tube([(s * .36, y - .56, 0), (s * .87, y - .56, 0)], .05, 'move', 8); K.lathe([(0, y - .64), (.085, y - .64), (.085, y - .50), (.048, y - .47), (.048, top + .05), (.15, top + .05), (.15, top + .12), (.09, top + .20), (0, top + .23)], 'move', [0, .02, .02, .01, 0, .02, .04, .06, 0], 14, p=(s * .87, 0, 0))
def bell(n, b, y, wy):
    """the lift with a dome, a small round temple: a door that travels; the air stays under it"""
    with K.node(n, (4.2 * S_(b), y, 4.2 * C_(b)), b):
        K.plate(1.52, 1.52, .22, round_=True)
        for a in (45, 135, 225, 315): K.lathe([(.10, 0), (.10, .07), (.066, .10), (.056, 1.80), (.09, 1.86)], 'marble', [0, .01, 0, 0, 0], 10, p=(.63 * S_(a), 0, .63 * C_(a)))      # (tall and slender, the ring thin: from the eye's height the ring in front leaves her head free)
        K.lathe([(.54, 1.86), (.72, 1.86), (.72, 1.96), (.76, 1.98), (.76, 2.04), (.70, 2.06)], 'marble', [0, .01, .01, .015, .015, 0], 28); K.lathe([(.54, 2.00), (.54, 1.86)], 'marble', m=24); t = np.linspace(0, 1, 11); K.lathe(np.c_[.71 * np.cos(t * np.pi / 2), 2.05 + .60 * np.sin(t * np.pi / 2)], 'move', m=28, smooth=14); K.lathe(np.c_[.65 * np.cos(t[::-1] * np.pi / 2), 1.93 + .60 * np.sin(t[::-1] * np.pi / 2)], 'deep', m=22, smooth=10)
        K.lathe([(.14, 2.62), (.14, 2.68), (.065, 2.72), (.09, 2.81), (0, 2.88)], 'floor', [0, .02, .01, .03, 0], 12); K.chain(2.83, wy - y + 9., top=wy - y)
def pots(l):
    for b, r, y, h_, k in l: K.tree(h_, k, (r * S_(b), y, r * C_(b)))
def win(b, y, w=.58, h=1.5, **k): return window('front', b, y, w, h, **{**dict(frame=.11, out=.07, depth=.34), **k})
def way_in(b, y, w=.92, h=1.95): return door('front', b, y, w, h, leaf=None, back='way', depth=.45, frame=.16, out=.09)

# ================================================================ the building
core = circ(R); foot = circ(RO); flare = lambda y: 1.5 * np.clip((-3.0 - np.asarray(y, float)) / 7.5, 0, 1) ** 2
belt = lambda y: K.course(core, y - .30, BELT)                                  # where a walk's edge runs on round the house as a plain band
# ---- the great foot in the sea, y .. 0.5, a tall blind arch at each of its sides, one bold meander, and the landing on it
F = K.mass(foot, -10.5, .5, 'red', out=flare, grid=.7, open=[blind('front', a, -7.2, 1.45, 5.2, back='deep', depth=.24, frame=.14) for a in range(-158, 180, 45)])
F.cornice(k=1.0); F.band(-.62, kind='key', h=.66, ground='trim'); F.string(-.86, k=1.1)
K.parapet(RO - .16, -168, 30, .5); K.parapet(RO - .16, 60, 176, .5); cradle(45, .5, 'red')
# ---- first storey, 0.5 .. 6.1
A = K.mass(core, .5, 6.1, 'red', open=[way_in(12, .5), win(-60, 2.0), win(150, 1.9), win(172, 1.9), win(-140, 1.9)], grid=.5)
hood(12, 2.72)
walk(38, 52, 4.75, 'red', rail=False, h=.8); broken(52, 64, 4.75, seed=3); walk(64, 74, 4.9, 'red', rail=False, h=.8)
K.stair_round(R, 1.08, 74, 108, 4.9, 6.4, under=.42, side='red', rise=.1875)
# ---- second storey, 6.1 .. 12.3
B = K.mass(core, 6.1, 12.3, 'saffron', open=[way_in(115, 6.4), win(-10, 7.6, h=1.9), win(-110, 7.6, h=1.9)], grid=.5); belt(6.4)
walk(108, 185, 6.4, 'red', [(122, 152), (162, 185)]); cradle(137, 6.4, 'red')
walk(128, 145, 9.3, 'saffron', rail=False, h=.8, sw=(133, 144)); broken(145, 166, 9.3, seed=5); walk(166, 184, 9.3, 'saffron', rail=False, h=.8)
hood(115, 8.62, 1.3)
# ---- third storey, 12.3 .. 19.1
D = K.mass(core, 12.3, 19.1, 'wall', open=[way_in(208, 12.6), way_in(206, 15.65, .92, 1.9), way_in(150, 15.2)], grid=.5); belt(12.6); hood(206, 17.8, 1.4); hood(150, 17.35, 1.4)
walk(166, 251, 12.6, 'saffron', [(166, 186), (228, 251)])
floor(196, 214, 15.45); broken(214, 228, 15.45, seed=8); walk(228, 249, 15.45, 'wall', rail=False, h=.8)
walk(118, 158, 15.2, 'wall', [(118, 143)]); cradle(130, 15.2, 'wall'); porch(330, 15.2)
# ---- fourth storey, 19.1 .. 23.1
E = K.mass(core, 19.1, 23.1, 'coral', open=[way_in(300, 19.4), win(110, 19.6, h=1.8), win(135, 19.6, h=1.8)], grid=.5); belt(19.4)
with at(47, R, 20.92): K.oculus(.86)                                          # one great round window over the temple's front
walk(286, 343, 19.4, 'wall', [(316, 343)], h=.95); porch(215, 21.1); hood(300, 21.6)
# ---- fifth storey, 23.1 .. 27.9: the gallery with its columns
G = K.mass(core, 23.1, 27.9, 'red', open=[way_in(65, 23.4), win(-60, 24.3), win(-100, 24.3)], grid=.5); belt(23.4)
walk(-8, 100, 23.4, 'coral', [(70, 100)]); cradle(85, 23.4, 'coral')
broken(100, 117, 23.1, seed=12); walk(117, 143, 23.1, 'coral', rail=False, h=.9)
for b in (-3, 14, 31, 48): K.column(4.25, .20, (2.77 * S_(b), 23.4, 2.77 * C_(b)), cap='plain', m=16)
walk(74, 95, 25.9, 'red', rail=False, h=.8, sw=(84, 94)); broken(95, 106, 25.9, seed=14); walk(106, 228, 26.1, 'red', [(202, 228)])
# ---- the roof, 28.2, its eaves to the front; the crown and the gate on it
K.mass(circ(R + .08), 27.8, 28.2, 'trim', bottom=True); K.mass(pie(RO, -115, -26, 2.0), 27.86, 28.2, 'trim', bottom=True); K.mass(pie(RO, -4, 78, 2.0), 27.86, 28.2, 'trim', bottom=True); K.swell(-114, -27, 27.88, R - .04, RO - .07, 1.3, 'red')
broken(-26, -4, 28.2, seed=17, r1=RO); K.parapet(RO - .16, -113, -28, 28.2); K.parapet(RO - .16, -2, 76, 28.2)
H = K.mass(circ(1.45), 28.2, 30.6, 'wall', open=[door('front', -42, 28.2, .86, 1.8, leaf=None, back='way', depth=.4, frame=.15, out=.08)], grid=.4)
K.stair_round(1.45, .98, 0, 92, 28.2, 30.6, under=.42, side='wall', rise=.20)
c_ = lambda a, r: xz(a, r); K.mass(Foot([Arc((0, 0), 2.56, 93, 120), Flat(c_(120, 2.56), c_(120, 2.02)), Arc((0, 0), 2.02, 120, 357), Flat(c_(357, 2.02), c_(357, 1.47)), Arc((0, 0), 1.47, 357, 453), Flat(c_(453, 1.47), c_(453, 2.56))]), 30.34, 30.6, 'trim', bottom=True)      # the gate's terrace: drawn in to the drum over the stair, so that nothing hangs over her head, and a landing where it arrives
K.swell(121, 356, 30.36, 1.43, 1.90, .5, 'wall'); K.swell(94, 119, 30.36, 1.43, 2.44, .7, 'wall'); K.parapet(2.42, 95, 118, 30.6, h=.30); K.parapet(1.88, 122, 355, 30.6, h=.30)
with K.at((0, 30.6, 0), 42): K.light_gate(1.1, 2.7, steps_=1)
pots([(-62, 2.72, 28.2, 1.9, 'cypress'), (-88, 2.72, 28.2, 1.5, 'cypress')]); K.garden(RO, -108, -54, 28.2, 1.7)      # a garden that hangs from the roof on the plain side
# ---- the wing over the landing, a temple's front: in its one great niche a veiled woman, taller than two of Ione
f = rect(2.7, 2.0)
with K.at((0, 0, 0), 56):
    corbel(2.5, 2.4, 1.24, 9.42, 2.1, 'honey')
    with K.at((0, 0, 2.7)):
        N = K.mass(f, 9.4, 17.4, 'honey', 'trim', open=[opening('front', 0, 10.35, 1.62, 5.0, back='niche', depth=.72, frame=.16, out=.09, reveal='honey', inside=lambda k: k.veiled(4.0, (0, 0, .06)))] + [window(s, .15, 12.2, .58, 1.9, frame=.11, out=.07) for s in ('right', 'left')], bottom=True, grid=.55)
        K.course(f, 9.4, BELT); N.band(16.22, kind='key', mat='ink', ground='trim', h=.70); N.cornice(k=1.1); K.roof(2.7, 2.0, 1.15, .28, p=(0, 17.42, 0), kind='gable', gable='honey', thick=.16)
# ---- the cistern's own tower at the back, from the sea: plain walls, on each side one blind arch near its top (taller ones were stripes under the water); its basin at the top, waves round it
wt = rect(1.86, 1.96, -4.25, 0); three = ('front', 'left', 'back')
W = K.mass(wt, -10.5, 15.9, 'lilac', out=lambda y: .5 * np.clip((-3 - np.asarray(y, float)) / 7, 0, 1) ** 2, open=[blind(s, 0, 11.1, 1.12, 3.3, back='tankdeep', mat='tankrim', depth=.18, frame=.12, out=.05) for s in three], grid=.7); K.course(wt, 10.2, BELT); K.course(wt, .1, BELT)
tk = rect(2.06, 2.16, -4.25, 0); K.mass(tk, 15.55, 16.12, 'trim', bottom=True); K.basin(rect(2.0, 2.1, -4.25, 0), 18.4, .5, 2.8, .25, name='cistern3', mat='tank'); K.band(rect(2.0, 2.1, -4.25, 0), 17.72, kind='wave', mat='ink2', ground='trim', h=.70)
for y in (4.9, 11.9): u = np.linspace(0, np.pi, 13); bay([(2.12, -1.0), (2.28, -1.0)] + [(2.78 - .5 * np.cos(x), -1.0 + .62 * np.sin(x)) for x in u[1:-1]] + [(3.28, -1.0), (3.42, -1.0), (3.42, 0), (2.12, 0)], .8, 270, 0, y, 'trim')      # arches that hold it to the house
# ---- the basin that holds the last bell, out of the wall at the back
bay(cove(5.05, 3.4), 1.5, 180, 0, 19.2, 'coral')
K.mass(rect(1.96, 2.2, 0, -4.18), 22.6, 22.95, 'trim', bottom=True); K.basin(rect(1.9, 2.1, 0, -4.2), 24.7, .5, 2.2, .25, name='basin5', mat='tank'); K.band(rect(1.9, 2.1, 0, -4.2), 24.14, kind='wave', mat='ink2', ground='trim', h=.64)
# ---- a slender tower at the left, from the sea, open under its cone of tiles
with K.at((3.85 * S_(-52), 0, 3.85 * C_(-52))):
    T = K.mass(circ(.95), -10.5, 8.3, 'rose', out=lambda y: .5 * np.clip((-3 - np.asarray(y, float)) / 7, 0, 1) ** 2, open=[window('front', a, y, .46, 1.25, frame=.09) for y, a in ((-2.9, -20), (2.0, 25), (5.2, -35))], grid=.6)
    K.course(circ(.95), .2, BELT); K.course(circ(.95), 8.06, CORNICE, k=.9)
    for a in range(0, 360, 60): K.column(1.55, .10, (.76 * S_(a + 8), 8.32, .76 * C_(a + 8)), cap='plain', m=8)
    K.mass(circ(.98), 9.86, 10.16, 'trim', bottom=True); K.dome(1.06, 2.5, kind='cone', mat='roof', p=(0, 10.12, 0), lip=None)
pots([(97, 2.85, .5, 2.4, 'cypress'), (116, 2.85, .5, 1.9, 'cypress'), (-100, 2.7, .5, 1.8, 'olive')])
# ---- what moves (each made where the sea at its lowest leaves it)
W2, W3, W4, W5 = 15.55, 20.6, 26.6, 29.65
raft('raft1', 45, .5, 4.6); raft('raft2', 137, 6.4, 9.4); raft('raft4', 130, 15.2, 23.0, 1); raft('raft5', 85, 23.4, 25.8)
lift('lift2', 175, 12.6, W2); floater('float2', 197, 4.2, 6.8, W2); pulley('lift2', (175, 4.2), (197, 4.2), W2)
lift('lift3', 240, 15.4, W3, arm=.40); floater('float3', 270, 4.25, 16.4, W3, .95); pulley('lift3', (240, 4.2), (270, 4.25), W3)
bell('bell4', 330, 23.0, W4); floater('float4', 0, 4.2, 13.7, W4); pulley('bell4', (330, 4.2), (0, 4.2), W4)
bell('bell5', 215, 26.1, W5); floater('float5', 180, 4.2, 23.3, W5, .95); pulley('bell5', (215, 4.2), (180, 4.2), W5, r0=1.35)
# the two pulls: a ring on a cord through the end of the lift's yoke, a knob above it; and a hand wheel on a post
with K.node('pull_cistern3', P(226, 4.35, 15.4), 226): K.lathe([(.035, 1.36), (.035, 2.16)], 'move', m=6); K.ball(.10, 'move', (0, 2.20, 0), m=8); K.tube([(.23 * np.sin(a), 1.12 + .23 * np.cos(a), 0) for a in np.linspace(0, TAU, 21)[:-1]], .065, 'move', 8, closed=True)
with K.node('pull_basin5', P(168, 3.05, 26.1), 168): K.lathe([(.13, 0), (.13, .08), (.07, .13), (.06, 1.10), (0, 1.14)], 'move', [0, .02, .02, .02, 0], 10); K.wheel(.40, .13, (0, 1.12, .12), 5, 'move', 90, .09)
for n, p, t in (('cistern3', (-5.30, 16.9, 0), -90), ('basin5', (0, 23.4, -5.30), 180)):      # the lions' mouths: where the water leaves (its thread is drawn only while it runs)
    with K._set(used=USE[n]), K.at(p, t): K.lion(.32, mat='move')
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
    dict(a='head5', b='gate', ruin=28.0, pts=[P(-42, 1.9, 28.2)] + ring(-34, -26, 28.2, n=1, r=2.3) + ring(-15, -3, 28.2, n=1, r=2.2) + ring(4, 90, 28.3, 30.6, 1.95) + [P(103, 1.8, 30.6), P(84, 1.12, 30.6), P(56, 1.05, 30.6)], ruined=[2, 4])]
# each puzzle: its name, from where to where, the height the sea has when she begins it anew, the eye's bearing, how the door is pointed out, what there is to work with, how long before one who is stuck is helped
tr = [("The raft", 'door0', 'door1', -1.0, 45, "Climb to the next door.", "What the sea covers\nis whole again.", 8), ("The two scales", 'door1', 'door2', 5.4, 166, "The next door.", "As one goes up,\nthe other comes down.", 20),
      ("The cistern", 'door2', 'door3', 11.6, 218, "The arch above.", "The cistern keeps the sea.\nIts chain lets it go.", 25), ("The bell", 'door3', 'door4', 18.4, 318, "The door in the gallery.", "Under the bell there is air.", 28), ("The whole house", 'door4', 'gate', 22.4, 98, "The gate.", "The way up may go down.", 28)]
J = dict(name='The Drowned House', sea=[-2.0, 30.0, -1.0], size=22.0, sea_end=30.35, foam=[-2.5, 3.84848, 127, 16], start='door0', goal='gate', core=2.0, sluices={n: q['sluice'] for n, q in places.items() if 'sluice' in q},
    pools=dict(cistern3=dict(rim=18.9, bottom=16.1, rect=[-5.0, -.8, -3.5, .8]), basin5=dict(rim=25.2, bottom=23.0, rect=[-.7, -5.0, .7, -3.4])),
    movers=dict(raft1=dict(kind='float', low=.5, top=4.6), raft2=dict(kind='float', low=6.4, top=9.4), float2=dict(kind='float', low=6.8, top=13.0), lift2=dict(kind='counter', of='float2', low=6.4, top=12.6), float3=dict(kind='float', pool='cistern3', low=16.4, top=19.2), lift3=dict(kind='counter', of='float3', low=12.6, top=15.4),
        float4=dict(kind='float', low=13.7, top=21.5), bell4=dict(kind='counter', of='float4', low=15.2, top=23.0), raft4=dict(kind='float', low=15.2, top=23.0), raft5=dict(kind='float', low=23.4, top=25.8), float5=dict(kind='float', pool='basin5', low=23.3, top=28.3), bell5=dict(kind='counter', of='float5', low=21.1, top=26.1)),
    places=places, ways=ways, trials=[dict(name=n, start=a, goal=b, sea=s, bearing=be, aim=am, say=sy, wait=w, mark=dict(door3='arch3').get(b, b)) for n, a, b, s, be, am, sy, w in tr], kit=KIT)
json.dump(J, open('models/tower.json', 'w'), separators=(',', ':')); print('models/tower.json', len(places), 'places', len(ways), 'ways'); import prove; prove.main()
for i, t in enumerate(json.load(open('models/tower.json'))['trials']): assert all(USE[q] >> i & 1 for m in t['solution'] for q in [m.split()[1].replace('ledge', 'raft')] if q in USE), t['name']
