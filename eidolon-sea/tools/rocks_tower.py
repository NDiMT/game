# what stands and floats round the drowned house (read by rocks.py):  python3 tools/rocks.py models tools/rocks_tower.py tower ; then tools/shore.py for the house, then --import.
# Run it again when the house (models/tower.glb, .json) changes. The sea goes there from -2 to 30, so the set has heights of its own.
# The house is nearly as broad as the picture, so nothing tall stands free beside it: only what belongs to its own foot, low, seen at the beginning and sinking as the sea first rises;
# and what floats, at every height: drifts of lilies for each puzzle's bearing (45, 166, 218, 318, 98).
LO, HI = -2.5, 30.5; NH = 100
R0 = 0.37
# at the house's foot: what is left of a landing on each side of its quay, and one behind
column(spot(8, 0.0, 4.42), 0.85, R0, turn=-math.radians(8), num=0.1, drum=2.0, slim=0.012, n=16)
column(spot(97, 0.15, 4.42), 0.5, R0, num=0.7, broken=(0.16, 0.18), drum=2.0, slim=0.012, n=16)
column(spot(226, 0.0, 4.42), 1.2, R0, num=0.4, broken=(-0.16, 0.16), drum=2.0, slim=0.012, n=16)

LINE = lambda Y: 10.6 + 0.5 * np.sin(Y * 0.45)                                  # (a hair to and fro as the sea rises)
# They lie over open water only: before the drowned walls a lily seems to hang on them, whatever the water shows round it, and at a wall's edge it comes and goes. So: beside the house and behind it, where the sea is open at every height
# this puzzle has it (laid all at once by a search over the house itself: each drift whole at its own bearing, none over another). A drift: x to the right, how far toward the eye from the axis, less 10.6
drift(45, 4.00, -16.6, ('p', 0.62, 0, 0), ('p', 0.27, -0.75, 0.38), ('r', 0.30, -0.62, -0.42), ('p', 0.15, -1.15, 0.05))
drift(45, 4.90, -1.6, ('p', 0.24, 0, 0), ('p', 0.15, -0.02, 0.62), ('B', 0.13, -0.10, -0.50))
drift(45, -4.60, -17.1, ('p', 0.84, 0, 0), ('p', 0.44, 1.02, 0.70), ('w', 0.36, 0.98, -0.40), ('p', 0.20, 1.55, 0.35))
drift(98, 4.90, -14.6, ('p', 0.84, 0, 0), ('p', 0.44, -1.05, 0.70), ('r', 0.36, -0.96, -0.40), ('p', 0.19, -1.60, 0.30))
drift(98, -4.90, -6.1, ('p', 0.24, 0, 0), ('p', 0.16, 0.0, 0.70), ('b', 0.13, 0.08, -0.55))
drift(98, -4.70, -16.1, ('p', 0.50, 0, 0), ('p', 0.23, 0.65, 0.40), ('c', 0.28, 0.50, -0.45), ('p', 0.15, 1.05, 0.05))
drift(166, -4.40, -15.6, ('p', 0.86, 0, 0), ('p', 0.45, 1.05, 0.70), ('w', 0.36, 0.98, -0.40), ('p', 0.20, 1.60, 0.25))
drift(166, -4.80, -7.1, ('p', 0.30, 0, 0), ('p', 0.17, 0.04, 0.62), ('b', 0.14, 0.05, -0.60))
drift(166, 4.70, -14.1, ('p', 0.48, 0, 0), ('p', 0.22, -0.65, 0.32), ('B', 0.13, -0.55, -0.30))
drift(218, -4.10, -15.6, ('p', 0.84, 0, 0), ('p', 0.44, 1.02, 0.70), ('r', 0.36, 0.98, -0.40), ('p', 0.20, 1.60, 0.30))
drift(218, -3.20, -20.1, ('p', 0.40, 0, 0), ('p', 0.20, 0.58, 0.25))
drift(218, 4.50, -11.1, ('p', 0.48, 0, 0), ('p', 0.21, -0.62, 0.25), ('w', 0.26, -0.50, -0.34))
drift(318, 4.80, -16.6, ('p', 0.62, 0, 0), ('p', 0.28, -0.78, 0.40), ('w', 0.32, -0.66, -0.42), ('p', 0.15, -1.18, 0.05))
drift(318, 4.90, -3.1, ('p', 0.24, 0, 0), ('p', 0.15, 0.0, 0.62), ('B', 0.13, -0.08, -0.52))
drift(318, -3.50, -17.1, ('p', 0.82, 0, 0), ('p', 0.42, 1.0, 0.65), ('p', 0.19, 1.50, 0.2), ('b', 0.13, 0.95, -0.25))
NEAR = []

# the lilies keep off the house at every height (tex/shore_tower.png, blue: without the stones), off all that rides on the water there, and off its threads of water
from PIL import Image
_J = json.load(open(M + '/tower.json')); _f = _J['foam']; _t = np.asarray(Image.open(M + '/../tex/shore_tower.png').convert('RGB')).astype(float) / 255; _t = _t[..., 2 if _t[..., 2].any() else 0]; _t = (1.8 * _t - 0.3) / (1 - np.minimum(_t, 0.99)); _t = np.stack([_t[l // 16 * 96:l // 16 * 96 + 96, l % 16 * 96:l % 16 * 96 + 96] for l in range(128)])
def wall(Q, Y):
    q = Q / 0.15 + 47.5; c = np.clip(q, 0, 94.99); l = np.clip((Y - _f[0]) * _f[1], 0, _f[2] - 0.01).astype(int); i = c.astype(int); f = c - i; a = lambda dx, dz: _t[l, i[:, 1] + dz, i[:, 0] + dx]
    return (a(0, 0) * (1 - f[:, 0]) + a(1, 0) * f[:, 0]) * (1 - f[:, 1]) + (a(0, 1) * (1 - f[:, 0]) + a(1, 1) * f[:, 0]) * f[:, 1] + 0.15 * np.linalg.norm(q - c, axis=1)
RIDES = [(np.array(_J['kit']['nodes'][m]['at'])[[0, 2]], 1.15 if m[:4] == 'raft' else 1.0 if m[:4] in ('lift', 'bell') else 0.75, d['low'] - (0.8 if m[:4] == 'raft' else 5.0), d['top'] + 1.5) for m, d in _J['movers'].items()] + [(np.array(_J['kit']['nodes'][m]['at'])[[0, 2]], 0.4, -99.0, 99.0) for m in _J['kit']['nodes'] if m[:5] == 'spout']
def KEEP(Q, Y, r):
    if r > 0.31 and np.linalg.norm(Q, axis=1).min() > 7: return Q
    e = 0.2; d = wall(Q, Y); n = np.stack([wall(Q + [e, 0], Y) - wall(Q - [e, 0], Y), wall(Q + [0, e], Y) - wall(Q - [0, e], Y)], 1); n /= np.maximum(np.linalg.norm(n, axis=1), 1e-6)[:, None]; Q = Q + n * np.maximum(r + 0.35 - d, 0)[:, None]
    for c, s, a, b in RIDES:
        w = Q - c; l = np.maximum(np.linalg.norm(w, axis=1), 1e-6); Q = Q + w / l[:, None] * (np.maximum(s + r + 0.15 - l, 0) * np.clip((Y - a) / 1.5 + 1, 0, 1) * np.clip((b - Y) / 1.5 + 1, 0, 1))[:, None]
    return Q
