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
LINE = lambda Y: np.interp(Y, [-6, -4, -1, 2.6, 5, 8.6], [9.6, 10.6, 12.6, 14.2, 14.9, 15.6])      # so that they stay between the picture's foot and the sea's middle as it rises; they hardly move over the water
drift(45, -3.7, 0, ('p', 1.0, 0, 0), ('p', 0.60, 1.55, -0.55), ('r', 0.40, 0.45, 0.80), ('p', 0.44, -0.5, 0.95), ('p', 0.28, 1.75, 0.35), ('p', 0.17, 2.35, 0.0), ('b', 0.15, 1.2, -0.95))
drift(45, 2.95, -1.0, ('p', 0.40, 0, 0), ('p', 0.19, -0.68, 0.25))      # (the finger that shows the way goes up at the right edge: clear of it)
drift(135, 3.7, 0, ('p', 0.80, 0, 0), ('p', 0.46, -1.25, 0.4), ('w', 0.36, -0.7, -0.5), ('p', 0.26, -1.8, -0.1), ('p', 0.16, -2.2, 0.35))
drift(135, -4.1, -1.8, ('p', 0.34, 0, 0), ('p', 0.17, 0.55, 0.3))
drift(225, -3.6, 0.5, ('p', 0.72, 0, 0), ('p', 0.50, 1.25, 0.35), ('r', 0.38, 0.6, -0.55), ('p', 0.22, 1.9, -0.05))
drift(225, 3.6, -1.2, ('p', 0.55, 0, 0), ('p', 0.30, 0.85, 0.35), ('b', 0.14, -0.55, 0.5))
drift(315, 3.7, 0, ('p', 1.05, 0, 0), ('p', 0.6, -1.5, -0.35), ('w', 0.40, -0.95, 0.62), ('p', 0.3, -2.2, 0.2), ('p', 0.17, -2.7, -0.2))
drift(315, -4.0, 0.6, ('p', 0.40, 0, 0))

# the lilies near her keep off her: from where the sea meets her, and out of the way of her left hand
from PIL import Image
_t = np.asarray(Image.open(M + '/../tex/shore.png').convert('RGB')).astype(float) / 255; _t = _t[..., 2 if _t[..., 2].any() else 0]; _t = (1.8 * _t - 0.3) / (1 - np.minimum(_t, 0.99)); _t = np.stack([_t[l // 8 * 96:l // 8 * 96 + 96, l % 8 * 96:l % 8 * 96 + 96] for l in range(64)])      # (blue: without the stones)
def her(Q, Y):
    q = Q / 0.15 + 47.5; c = np.clip(q, 0, 94.99); l = np.clip((Y + 6.0) * 4.31507, 0, 62.99).astype(int); i = c.astype(int); f = c - i; a = lambda dx, dz: _t[l, i[:, 1] + dz, i[:, 0] + dx]
    return (a(0, 0) * (1 - f[:, 0]) + a(1, 0) * f[:, 0]) * (1 - f[:, 1]) + (a(0, 1) * (1 - f[:, 0]) + a(1, 1) * f[:, 0]) * f[:, 1] + 0.15 * np.linalg.norm(q - c, axis=1)
def KEEP(Q, Y, r):
    e = 0.2; d = her(Q, Y); n = np.stack([her(Q + [e, 0], Y) - her(Q - [e, 0], Y), her(Q + [0, e], Y) - her(Q - [0, e], Y)], 1); n /= np.maximum(np.linalg.norm(n, axis=1), 1e-6)[:, None]; return Q + n * np.maximum(r + 0.45 - d, 0)[:, None]
