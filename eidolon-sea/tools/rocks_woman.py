# what stands and floats round the great woman (read by rocks.py)
# SHE STANDS IN WHAT IS LEFT OF A ROUND HALL: two orders of slender columns, one on the other, of her own pale stone, their lower beam at 1.6, the upper order broken. Only two pieces of it stand, both behind her as the game begins,
# at her left (bearing 270) and at her right (186): so before her there is only the water, and from every corner something stands behind and beside her; they go straight down into the deep. Four pieces, with steps and stones about their feet, were too many: she stood in a cage.
RO, LOW, UP = 4.34, 1.62, 8.3
def beam(b, a0, a1, top, n=0.4): slab(spot(b, (a0 + a1) / 2, RO), top, 0.42, abs(a1 - a0) / 2, 0.36, -math.radians(b), num=n, paint=0.25)
def low(b, a, top=None, broken=None, n=0.2): column(spot(b, a, RO), LOW - 0.42 if top is None else top, 0.37, num=n, broken=broken, drum=2.0, slim=0.012, n=16, at=(-4.75,))      # (it goes on down, so that deep under the sea no end of it is seen)
def high(b, a, top=None, broken=None, n=0.5): column(spot(b, a, RO), UP - 0.42 if top is None else top, 0.31, foot=LOW - 0.02, num=n, broken=broken, drum=2.1, slim=0.010, n=16)
# a pair, of the upper order only two stumps: whole to the top it went before her as the eye turned, like a door across her
low(270, -0.72, n=0.2); low(270, 0.72, n=0.6); beam(270, -1.20, 1.20, LOW); high(270, -0.72, 6.0, (-0.16, 0.14), n=0.3); high(270, 0.72, 3.5, (0.16, -0.14), n=0.7)
# one with a stump of the upper order on it
low(186, 0.66, n=0.9); beam(186, 0.10, 1.22, LOW, n=0.1); high(186, 0.66, 3.0, (-0.16, 0.18), n=0.2)

# three near lilies lie close about the one column
NEAR = [('p', 0.32, tuple(spot(186, -0.85, 4.48))), ('w', 0.20, tuple(spot(186, -0.22, 4.62))), ('p', 0.16, tuple(spot(186, -0.40, 4.05)))]
# The drifts lie over open water only, whole at their own corner (45, 135, 225, 315) at every height of the sea: some low in the picture, where her robe is lost in the deep, some up beside her, past the columns. Before her drowned robe they seemed to fly.
LINE = lambda Y: np.interp(Y, [-6, -4, -1, 2.6, 5, 8.6], [9.6, 10.6, 12.6, 14.2, 14.9, 15.6])      # so that they stay between the picture's foot and the sea's middle as it rises; they hardly move over the water
drift(45, -4.10, 5.30, ('p', 1.00, 0, 0), ('p', 0.56, 1.45, 0.62), ('r', 0.40, 0.56, -0.68), ('p', 0.42, -0.75, 0.85), ('p', 0.24, 2.07, 0.3), ('p', 0.16, 2.35, 0.75), ('b', 0.15, 1.3, -0.3))
drift(45, 4.30, -11.25, ('p', 0.44, 0, 0), ('p', 0.21, -0.1, 0.66), ('w', 0.26, 0.06, -0.6))
drift(135, 3.90, 6.35, ('p', 0.80, 0, 0), ('p', 0.46, -1.25, 0.3), ('w', 0.36, -0.76, -0.47), ('p', 0.24, -1.85, 0.05))
drift(135, -4.00, -7.50, ('p', 0.62, 0, 0), ('p', 0.30, 0.1, 0.85), ('r', 0.30, -0.45, -0.7), ('p', 0.16, 0.55, 0.62))
drift(225, -4.50, 6.10, ('p', 0.72, 0, 0), ('p', 0.50, 1.15, 0.45), ('r', 0.38, 0.66, -0.47), ('p', 0.20, 1.75, 0.15))
drift(225, 4.50, 6.30, ('p', 0.55, 0, 0), ('p', 0.30, -0.8, 0.3), ('b', 0.14, -0.62, -0.25))
drift(315, 4.50, 5.85, ('p', 1.00, 0, 0), ('p', 0.56, -1.4, 0.5), ('w', 0.40, -0.74, -0.64), ('p', 0.26, -2.1, 0.25), ('p', 0.17, -2.4, 0.6))
drift(315, 4.00, -8.75, ('p', 0.55, 0, 0), ('p', 0.26, -0.72, 0.36), ('B', 0.14, -0.62, -0.32))
drift(315, -4.20, 6.40, ('p', 0.40, 0, 0), ('p', 0.19, 0.58, 0.22))

# the lilies near her keep off her: from where the sea meets her, and out of the way of her left hand
from PIL import Image
_t = np.asarray(Image.open(M + '/../tex/shore.png').convert('RGB')).astype(float) / 255; _t = _t[..., 2 if _t[..., 2].any() else 0]; _t = (1.8 * _t - 0.3) / (1 - np.minimum(_t, 0.99)); _t = np.stack([_t[l // 8 * 96:l // 8 * 96 + 96, l % 8 * 96:l % 8 * 96 + 96] for l in range(64)])      # (blue: without the stones)
def her(Q, Y):
    q = Q / 0.15 + 47.5; c = np.clip(q, 0, 94.99); l = np.clip((Y + 6.0) * 4.31507, 0, 62.99).astype(int); i = c.astype(int); f = c - i; a = lambda dx, dz: _t[l, i[:, 1] + dz, i[:, 0] + dx]
    return (a(0, 0) * (1 - f[:, 0]) + a(1, 0) * f[:, 0]) * (1 - f[:, 1]) + (a(0, 1) * (1 - f[:, 0]) + a(1, 1) * f[:, 0]) * f[:, 1] + 0.15 * np.linalg.norm(q - c, axis=1)
def KEEP(Q, Y, r):
    e = 0.2; d = her(Q, Y); n = np.stack([her(Q + [e, 0], Y) - her(Q - [e, 0], Y), her(Q + [0, e], Y) - her(Q - [0, e], Y)], 1); n /= np.maximum(np.linalg.norm(n, axis=1), 1e-6)[:, None]; return Q + n * np.maximum(r + 0.45 - d, 0)[:, None]
