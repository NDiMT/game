# what stands and floats round the great woman (read by rocks.py). A group of stones: G(corner, sx, sy, top, radius, others...), each other one (to the right,
# toward the eye, how much higher, radius, more) from the first. Lilies: (corner, sx, v toward the eye, the pads' radii, what blooms on each: w c r a flower,
# white, cream, rose; b B a bud)
PIECES = []; GROUPS = []; _n = [100]
def G(k, sx, sy, t, r, *more, **kw):                                          # fam: what lives on it under the water: 0 moss and sea-grass, 1 coral, 2 lilac
    v = vat(sy, t); fam = kw.get('fam', 0); base = math.radians(-45 - 90 * k); _n[0] += 1; PIECES.append(Piece(spot(k, sx, v), t, r, _n[0], turn=base + kw.pop('turn', 0.3), **kw))
    for q in more: _n[0] += 1; o = dict(q[4]) if len(q) > 4 else {}; PIECES.append(Piece(spot(k, sx + q[0], v + q[1]), t + q[2], q[3], _n[0], turn=base + o.pop('turn', 0.1), fam=fam, **o))
# (turn and at: 0 looks to the right in that corner's picture, 1.57 toward the eye)
LOW = dict(lean=(12, 24), cham=3, tilt=7.0); SLAB = dict(long=1.45, cham=1, tilt=4.0)
# at each corner of the picture's foot one hill of stones, stepping down from the edge toward the open water: a large one that stands out of the highest sea, a middle one, two small
G(0, -6.15, -4.0,  8.9, 1.0, (0.5, 0.4, -2.3, 1.15, dict(at=1.1, cut=0.35, **SLAB)), (1.25, 1.5, -4.6, 1.2, dict(turn=0.5, **SLAB)), (3.0, -2.2, -8.4, 0.75, dict(turn=0.4, long=1.2, lean=(8, 16))), cut=0.4, at=0.5)
G(1,  6.0, -4.1,  9.0, 1.05, (-0.6, 0.5, -2.7, 1.25, dict(at=2.2, cut=0.35, **SLAB)), (-1.5, 0.0, -5.6, 1.1, dict(turn=0.8, **SLAB)), (-2.5, -3.2, -9.0, 0.7, LOW), cut=0.4, at=2.6)
G(2, -6.0, -4.0,  8.8, 1.05, (0.6, 0.3, -2.6, 1.2, dict(turn=0.6, **SLAB)), (1.5, 0.2, -5.4, 1.15, dict(at=1.0, cut=0.35, **SLAB)), (2.5, -3.0, -8.8, 0.7, LOW), cut=0.35, at=0.7, fam=1)
G(3,  6.1, -4.0,  9.0, 1.05, (-0.6, 0.4, -2.2, 1.2, dict(turn=0.7, **SLAB)), (-1.4, 0.2, -4.7, 1.2, dict(at=2.0, cut=0.35, **SLAB)), (-2.4, -1.6, -7.8, 0.8, dict(turn=0.3, **SLAB)), cut=0.4, at=2.4)
# round her, midway between the corners, low: seen from every side, now before her at the edge, now behind her in the pale air. Some are tables with a pool
G(0,  4.75, -8.9, -3.9, 1.15, (-1.25, 1.3, -1.0, 0.55, LOW), (1.5, 0.6, 1.5, 0.8, dict(cut=0.5, at=2.6)), top='pool', n=7, long=1.2, lean=(10, 18))      # low in the corner: the finger that shows the way up is drawn over the water above it, the words left of it
G(1,  5.2, -5.3, -3.2, 0.9, (0.9, 1.3, -1.3, 0.55, LOW), fam=1, **SLAB)
G(2,  5.1, -4.6, -2.2, 1.1, (1.2, 1.6, 1.3, 0.85, dict(cut=0.5, at=2.6)), top='pool', n=7, long=1.15, lean=(7, 13))
G(3,  5.2, -5.4, -3.4, 0.95, (-0.8, 1.4, -1.0, 0.5, dict(top='tuft', **LOW)), cut=0.4, at=1.4, long=1.3)
# far ones, low and pale behind her; from the other side the small group at the other lower corner
G(0, -4.5, 3.4, -2.2, 0.95, (-1.3, -0.7, -1.2, 0.6, LOW), **SLAB)
G(1,  4.1, 3.0, -2.4, 0.9, (1.2, -0.8, -0.8, 0.6, LOW), **SLAB)
G(2, -4.5, 0.5, -4.6, 1.0, (-1.2, -0.8, 0.7, 0.55, LOW), **SLAB)
G(3,  4.2, 2.6, -2.8, 0.95, (1.2, -0.9, -0.9, 0.6, LOW), fam=1, **SLAB)

for k in range(4):
    f = (1, -1, 1, -1)[k]                                                     # (the hill stands at the left, the right, the left, the right)
    GROUPS += [(k, 4.4 if k == 0 else f * 2.6, 4.6 if k == 0 else 10.9, (0.95, 0.70, 0.54, 0.42, 0.60), ('r', '', 'b', '', '')), (k, -f * 3.7, 13.6, (0.86, 0.62, 0.46), ('w', '', 'b')),
               (k, f * 3.6, 18.4, (0.92, 0.68, 0.52, 0.44), ('c', '', 'B', '')), (k, 2.8 if k == 1 else -f * 3.5, 23.4, (0.84, 0.60, 0.46), ('r', 'b')), (k, 9.6, 10.5, (0.8, 0.6, 0.45, 0.6), ('r', '', 'b'))]

# the lilies keep off her: a metre from where the sea meets her, out of the way of her left hand, and never before her as she is seen under the water from any of the four corners
from PIL import Image
_t = np.asarray(Image.open(M + '/../tex/shore.png').convert('RGB'))[..., 0].astype(float) / 255; _t = (1.8 * _t - 0.3) / (1 - np.minimum(_t, 0.99)); _t = np.stack([_t[l // 8 * 96:l // 8 * 96 + 96, l % 8 * 96:l % 8 * 96 + 96] for l in range(64)])
def her(Q, Y):
    q = Q / 0.15 + 47.5; c = np.clip(q, 0, 94.99); l = np.clip((Y + 6.0) * 4.31507, 0, 62.99).astype(int); i = c.astype(int); f = c - i; a = lambda dx, dz: _t[l, i[:, 1] + dz, i[:, 0] + dx]
    return (a(0, 0) * (1 - f[:, 0]) + a(1, 0) * f[:, 0]) * (1 - f[:, 1]) + (a(0, 1) * (1 - f[:, 0]) + a(1, 1) * f[:, 0]) * f[:, 1] + 0.15 * np.linalg.norm(q - c, axis=1)
def KEEP(Q, Y, r):
    e = 0.2; d = her(Q, Y); n = np.stack([her(Q + [e, 0], Y) - her(Q - [e, 0], Y), her(Q + [0, e], Y) - her(Q - [0, e], Y)], 1); n /= np.maximum(np.linalg.norm(n, axis=1), 1e-6)[:, None]; Q = Q + n * np.maximum(r + 1.0 - d, 0)[:, None]
    c, h = np.array([2.3, -0.2]), np.array([2.4, 2.9]); w = Q - c; o = h + r + 0.2 + 1.1 * np.clip((Y - 6.0) / 2.0, 0, 1)[:, None] - np.abs(w); m = o.min(1) > 0; j = o.argmin(1); a = np.arange(len(Q)); Q = Q.copy(); Q[a, j] += np.where(m, np.sign(w[a, j] + 1e-9) * o[a, j], 0)
    for k in range(4):
        R, T = axes(k); hx = R @ [-0.60, -0.06]; x = Q @ R - hx; v = Q @ T; end = 1.73 * np.minimum(Y + 9.9, 13.0); hw = 2.3 + 1.5 * np.clip(v / (1.74 * (Y + 9.9)), 0, 1) + r + 0.15; Q = Q + R * (np.where((v > 0) & (v < end), np.sign(x + 1e-9) * np.maximum(hw - np.abs(x), 0), 0))[:, None]
    return Q
