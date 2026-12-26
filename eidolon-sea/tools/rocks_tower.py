# what stands and floats round the drowned house (read by rocks.py):  python3 tools/rocks.py models tools/rocks_tower.py tower ; then --import. Run it again when the
# house or tex/shore_tower.png changes. The sea goes there from -2 to 30, so the set has heights of its own. A place is given as it is seen with the eye at a bearing:
# at(bearing, x to the right in the picture, v toward the eye). The house is within 5.8 m of its middle; no stone comes nearer than APART.
# THE STACKS: one for each puzzle, at the edge of the picture there (its bearing in models/tower.json), its top a few metres over the sea of that puzzle, lower ones
# leaning on it: as the sea rises they go under one by one. From another side it stands far to the left or right, or behind in the pale air; where a free eye would have
# it before the house, it is away (round.gd). THE LOW ONES: about the foot, seen at the beginning.
BOT = -8.2; LO, HI = -2.5, 30.5; NH = 100; APART = 6.0; CLEAR = 4.15; SPLIT = (1.8, 6.0)
POSTS = [(0, 0, 2.5, -99.0, 99.0, 99.0), (0, 0, 3.4, -99.0, 7.5, 6.5), (-4.4, 0, 0.9, -99.0, 23.5, 6.0), (0, -4.4, 0.8, -99.0, 30.0, 5.0), (-3.4, 3.4, 0.9, -99.0, 14.0, 6.0)]      # the house itself, its quay, the water tower with its cistern, the basin, the round turret (only near their feet: deeper down it is soft, and a lily over it does no harm); then, once they are under it, the rafts and the bells of air
PIECES = []; GROUPS = []; GROUP = []; _n = [300]
def at(b, x, v): return spot((b - 45) / 90, x, v)
def R(b, x, v, t, r, *more, **kw):                                            # more: (to the right, toward the eye, how much lower (-) or higher, radius, others)
    base = math.radians(-b); fam = kw.pop('fam', 0); g = GROUP[-1] + 1 if GROUP else 0
    for q in [(0, 0, 0, r, kw)] + list(more): _n[0] += 1; o = dict(q[4]) if len(q) > 4 else {}; o.setdefault('fam', fam); PIECES.append(Piece(at(b, x + q[0], v + q[1]), t + q[2], q[3], _n[0], turn=base + o.pop('turn', 0.2), **o)); GROUP.append(g)
# (turn and at: 0 looks to the right in that picture, 1.57 toward the eye)
TALL = dict(lean=(2.4, 4.6), n=6, long=1.25, cham=2, steep=(0.4, 0.9), deep=(0.35, 0.65), tilt=10.0); MID = dict(lean=(2.0, 5.0), n=6, long=1.35, cham=2, steep=(0.6, 1.2), tilt=7.0); LOW = dict(lean=(12, 24), cham=3, tilt=7.0); SLAB = dict(long=1.45, cham=1, tilt=4.0, lean=(7, 14))
# the raft (55): on the right
R(55, 5.45, 7.0,  6.0, 0.90, (-0.55, 1.2, -2.4, 0.90, dict(turn=0.5, **MID)), (0.2, 2.4, -4.2, 1.05, dict(turn=0.7, **SLAB)), cut=0.4, at=2.6, **TALL)
# the two scales (160): on the left
R(160, -5.5, 7.3, 11.3, 0.85, (0.65, 1.2, -2.9, 0.90, dict(turn=0.5, **MID)), (-0.3, 2.3, -5.4, 1.1, dict(turn=0.6, **MID)), fam=1, cut=0.4, at=0.5, **TALL)
# the cistern (235): on the left, a tuft on its shoulder
R(235, -5.45, 9.4, 16.4, 0.80, (0.6, 1.4, -2.6, 0.95, dict(top='tuft', **MID)), (-0.3, 2.6, -5.4, 1.1, dict(turn=0.8, **MID)), cut=0.4, at=0.6, **TALL)
# the bell (330): on the left
R(330, -5.75, 8.9, 21.3, 0.85, (0.65, 1.3, -2.4, 0.90, dict(turn=0.6, **MID)), (-0.2, 2.4, -5.0, 1.15, dict(turn=0.8, **MID)), fam=2, cut=0.35, at=0.7, **TALL)
# the whole house (190): on the right, a pool on its shoulder
R(190, 5.5, 7.3, 26.3, 0.80, (-0.65, 1.3, -1.9, 0.95, dict(top='pool', n=7, long=1.15, lean=(2, 5))), (0.2, 2.5, -4.4, 1.15, dict(turn=0.7, **MID)), cut=0.4, at=2.5, **TALL)
# low, about the foot
R(55, -5.3, 7.4, -0.5, 1.2, (1.4, 1.5, -1.1, 0.6, LOW), top='pool', n=7, long=1.2, lean=(10, 18))
R(55, -4.8, -7.6, 1.6, 1.0, (-1.2, 0.9, -1.4, 0.7, LOW), **SLAB)
R(190, -4.6, 6.4, 0.4, 0.95, (0.9, 1.4, -1.2, 0.55, LOW), fam=1, **SLAB)

# THE LILIES: groups all round, (their bearing from the middle, how far out), set so that from any side three or four are in the picture; each wanders a little as the sea rises
_A = ((0.94, 0.68, 0.50, 0.40), ('r', '', 'b', '')); _B = ((0.84, 0.58, 0.44), ('w', 'b', '')); _C = ((0.90, 0.72, 0.46, 0.56), ('c', '', '', 'B')); _D = ((0.72, 0.50), ('', 'r')); _E = ((0.80, 0.62, 0.42), ('r', '', 'B')); _F = ((0.66, 0.86, 0.42), ('b', 'c', ''))
WHERE = [(20, 11.8, _C), (25, 6.6, _D), (39, 11.5, _A), (68, 8.6, _B), (107, 6.6, _E), (138, 6.8, _D), (141, 11.9, _A), (172, 11.0, _C), (191, 7.8, _F), (252, 6.8, _E), (259, 11.2, _A), (290, 6.9, _B), (329, 6.9, _F), (352, 9.4, _C)]
GROUPS = [((a - 45) / 90, 0.0, d, *w) for a, d, w in WHERE]
def DRIFT(gi, Y): return 0.9 * np.stack([np.sin(Y * 0.21 + gi * 2.4), np.cos(Y * 0.17 + gi * 1.7)], 1)

# the lilies keep off the house at every height (tex/shore_tower.png), off all that rides on the water there, and off its threads of water
from PIL import Image
_J = json.load(open(M + '/tower.json')); _f = _J['foam']; _t = np.asarray(Image.open(M + '/../tex/shore_tower.png').convert('RGB'))[..., 0].astype(float) / 255; _t = (1.8 * _t - 0.3) / (1 - np.minimum(_t, 0.99)); _t = np.stack([_t[l // 16 * 96:l // 16 * 96 + 96, l % 16 * 96:l % 16 * 96 + 96] for l in range(128)])
def wall(Q, Y):
    q = Q / 0.15 + 47.5; c = np.clip(q, 0, 94.99); l = np.clip((Y - _f[0]) * _f[1], 0, _f[2] - 0.01).astype(int); i = c.astype(int); f = c - i; a = lambda dx, dz: _t[l, i[:, 1] + dz, i[:, 0] + dx]
    return (a(0, 0) * (1 - f[:, 0]) + a(1, 0) * f[:, 0]) * (1 - f[:, 1]) + (a(0, 1) * (1 - f[:, 0]) + a(1, 1) * f[:, 0]) * f[:, 1] + 0.15 * np.linalg.norm(q - c, axis=1)
POSTS += [(*[_J['kit']['nodes'][m]['at'][i] for i in (0, 2)], 1.0 if m[:4] == 'raft' else 0.7, d['top'] - 0.3 if m[:4] == 'raft' else d['low'] + 0.5, d['top'] + (3.0 if m[:4] == 'raft' else 5.0), 4.5) for m, d in _J['movers'].items() if m[:4] in ('raft', 'bell')]
RIDES = [(np.array(_J['kit']['nodes'][m]['at'])[[0, 2]], 1.45 if m[:4] == 'raft' else 1.05 if m[:4] in ('lift', 'bell') else 0.65, d['low'] - 5.0, d['top'] + 1.5) for m, d in _J['movers'].items()] + [(np.array(_J['kit']['nodes'][m]['at'])[[0, 2]], 0.4, -99.0, 99.0) for m in _J['kit']['nodes'] if m[:5] == 'spout']
def KEEP(Q, Y, r):
    e = 0.2; d = wall(Q, Y); n = np.stack([wall(Q + [e, 0], Y) - wall(Q - [e, 0], Y), wall(Q + [0, e], Y) - wall(Q - [0, e], Y)], 1); n /= np.maximum(np.linalg.norm(n, axis=1), 1e-6)[:, None]; Q = Q + n * np.maximum(r + 0.8 - d, 0)[:, None]
    for c, s, a, b in RIDES:
        w = Q - c; l = np.maximum(np.linalg.norm(w, axis=1), 1e-6); Q = Q + w / l[:, None] * (np.maximum(s + r + 0.4 - l, 0) * np.clip((Y - a) / 2.5 + 1, 0, 1) * np.clip((b - Y) / 2.5 + 1, 0, 1))[:, None]
    return Q
