#!/usr/bin/env python3.11
# isles.py [preview.png] : THE FAR ISLES, one whole round of them (then --import). Some few rocks of the game's own pale stone far off where the sea is lost, each with one simple Greek thing on it, each always at its own bearing.
# -> tex/isles.png: the round in two halves, one over the other (the left of the sun, the right of the sun; the sun stands at 0 degrees, the moon at 180, and by them no isle ever: so the picture has no seam). shaders/sky.gdshaderinc lays it over the sky.
# They are real things in the round (numpy and embree), each seen from its own bearing by the game's own eye, from 30 degrees above, lit as this world is by the sun where it stands, and given to the air of just that bearing (tex/sky.png).
import sys, os, math, numpy as np
from PIL import Image
from scipy.spatial import ConvexHull
from embreex import rtcore_scene as rs; from embreex.mesh_construction import TriangleMesh
HERE = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
R = 16.0                                                                      # metres of the picture to a radian: the sky's own (world.gd R_SKY), so that the sun, the moon and the isles are one world and never come nearer to one another
W, LO, HI = 3072, -1.7, 5.6; PM = W / (math.pi * R); H = round((HI - LO) * PM / 8) * 8; HI = LO + H / PM      # the picture's breadth (half the round), how low and high it reaches over the place where the sea is lost; points a metre
sm = lambda a, b, x: (lambda t: t * t * (3 - 2 * t))(np.clip((x - a) / (b - a), 0, 1)); mix = lambda a, b, t: a + (b - a) * t
C30, S30 = math.cos(math.pi / 6), 0.5
STONE, ROOF = 0, 1

# ---- things: x to the right on the picture, y up from the water, z toward the eye; triangles, each with the way its corners look
class Isle:
    def __init__(s): s.T, s.N, s.M = [], [], []; s.o = np.zeros(3); s.a = 0.0; s.k = 1.0
    def at(s, x=0, y=0, z=0, turn=0, k=1.0): s.o = np.array([x, y, z], float); s.a = math.radians(turn); s.k = k; return s
    def put(s, T, N=None, m=STONE):
        T = np.asarray(T, float); c, q = math.cos(s.a), math.sin(s.a); B = np.array([[c, 0, -q], [0, 1, 0], [q, 0, c]])      # (turn: its front, +z, goes toward the right)
        if N is None: N = np.cross(T[:, 1] - T[:, 0], T[:, 2] - T[:, 0]); N = np.repeat((N / (np.linalg.norm(N, axis=1)[:, None] + 1e-12))[:, None], 3, 1)
        s.T.append(T @ B * s.k + s.o); s.N.append(N @ B); s.M.append(np.full(len(T), m))
    def hull(s, P, m=STONE):
        P = np.asarray(P, float); h = ConvexHull(P); T = P[h.simplices]; n = np.cross(T[:, 1] - T[:, 0], T[:, 2] - T[:, 0]); f = (n * h.equations[:, :3]).sum(1) < 0; T[f] = T[f][:, ::-1]; s.put(T, np.repeat(h.equations[:, None, :3], 3, 1), m)
    def crag(s, x, z, r, top, seed, n=7, long=1.0, turn=0.0, wide=1.45, lean=(0, 0), tilt=(0, 0), flat=0.80, foot=-1.6):      # a rock: broad planes, a level top, its edge broken off in a few places, broader below
        g = np.random.default_rng(seed); P = []; t = math.radians(turn)
        for y, q, j, o in ((top, flat, .07, 0), (top - .16 * min(r, top), flat + .13, .06, .5), (top * .45, 1.0 + (wide - 1) * .30, .10, 0), (foot, wide, .08, .5)):
            for i in range(n): a = (i + o + g.uniform(-.22, .22)) * 2 * math.pi / n; d = r * q * (1 + g.uniform(-j, j)); u, v = d * math.cos(a) * long, d * math.sin(a); f = (top - y) / max(top, .1); P.append((x + u * math.cos(t) - v * math.sin(t) + lean[0] * (1 - f), y + (tilt[0] * u + tilt[1] * v if q < 1 else 0), z + u * math.sin(t) + v * math.cos(t) + lean[1] * (1 - f)))
        s.hull(P)
    def drum(s, y0, y1, r0, r1, n=12, x=0, z=0, m=STONE, turn=0): a = np.arange(n) * 2 * math.pi / n + math.radians(turn); s.hull(np.r_[np.c_[x + r0 * np.cos(a), np.full(n, y0), z + r0 * np.sin(a)], np.c_[x + r1 * np.cos(a), np.full(n, y1), z + r1 * np.sin(a)]], m)
    def box(s, x0, x1, y0, y1, z0, z1, m=STONE): s.hull([(x, y, z) for x in (x0, x1) for y in (y0, y1) for z in (z0, z1)], m)
    def column(s, x, z, y0, y1, r, cap=True, broken=0.0):
        n = 10; a = np.arange(n) * 2 * math.pi / n; t = y1 - (r * 1.1 if cap else 0); top = t + broken * np.cos(a + .6) - (abs(broken) if broken else 0)
        s.hull(np.r_[np.c_[x + r * np.cos(a), np.full(n, y0), z + r * np.sin(a)], np.c_[x + .86 * r * np.cos(a), top, z + .86 * r * np.sin(a)]])
        if cap: s.drum(t, t + r * .55, r * .9, r * 1.45, 10, x, z); s.box(x - r * 1.5, x + r * 1.5, t + r * .55, y1, z - r * 1.5, z + r * 1.5)

# ---- what stands on them
def tholos(s, r=0.62, h=1.05):                                                # a small round temple, open: steps, eight columns, a ring, a low roof
    s.drum(-.4, .10, r * 1.42, r * 1.40, 20); s.drum(.10, .20, r * 1.24, r * 1.22, 20)
    for i in range(8): a = (i + .5) * math.pi / 4; s.column(r * math.cos(a), r * math.sin(a), .18, .18 + h, r * .135)
    t = .18 + h; s.drum(t, t + .17, r * 1.20, r * 1.22, 20); s.drum(t + .17, t + .24, r * 1.36, r * 1.36, 20); s.drum(t + .24, t + .80, r * 1.34, r * .02, 12, m=ROOF)
def colonnade(s, n=5, gap=0.50, h=1.55, r=0.115, beam=(0, 2), low=(3,), stump=(4,)):      # what is left of a temple's side
    L = gap * (n - 1); s.box(-L / 2 - .30, L / 2 + .30, -.7, .10, -.36, .36); s.box(-L / 2 - .22, L / 2 + .22, .10, .20, -.27, .27)
    for i in range(n):
        x = -L / 2 + i * gap
        if i in stump: s.column(x, 0, .2, .2 + h * .30, r, False, .05)
        elif i in low: s.column(x, 0, .2, .2 + h * .66, r, False, .07)
        else: s.column(x, 0, .2, .2 + h, r)
    a, b = -L / 2 + beam[0] * gap, -L / 2 + beam[1] * gap; t = .2 + h; s.box(a - .19, b + .19, t, t + .15, -.17, .17); s.box(a - .22, b + .22, t + .15, t + .30, -.20, .20)
def stair(s, x0, y0, x1, y1, n, w=.32, z=0):                                  # steps from (x0, y0) up to (x1, y1)
    for i in range(n): a, b = x0 + (x1 - x0) * i / n, x0 + (x1 - x0) * (i + 1) / n; s.box(min(a, b), max(a, b) + .0, -.2, y0 + (y1 - y0) * (i + 1) / n, z - w, z + w)
def veiled(s, h=3.4):                                                         # she of the first game's sea, colossal
    q = np.load(os.path.join(HERE, 'tools/tower/veiled.npz')); s.put(q['P'][q['F']].astype(float) * h, q['N'][q['F']].astype(float))
# ---- THE ROUND: each at its own bearing (degrees to the right of the sun), its water where the sea there is two thirds itself, one third air: so it stands in the sea, never over it. The mist stands still in the world (common.gdshaderinc haze: the same sum)
def haze(b): x = 16 * math.radians(b); return 2.5 * math.sin(x * .1875 + .9) + 1.8 * math.sin(x * .0625 + 2.4) + .4 * math.sin(x * .4375)
def UP(b): return DOWN - .275 * haze(b)
DOWN = -0.25
def temple(s):                                                                # to the right of the sun as the game begins: a round temple on its rock
    s.crag(0, 0, .94, 1.70, 11, 7, 1.0, wide=1.25); s.crag(-.68, .50, .48, 1.02, 5, 6, tilt=(.05, .06), wide=1.3); s.at(0, 1.70, 0, k=.90); tholos(s); s.at()
def ruin(s):                                                                  # what is left of a temple, on a long low isle
    s.crag(-.15, -.05, 1.0, 1.12, 41, 8, 1.42); s.crag(1.42, .35, .52, .74, 14, 6); s.at(-.12, 1.30, 0, turn=-22); colonnade(s); s.at()
def she(s):                                                                   # beside the moon a colossal veiled one, standing in the sea
    s.crag(0, 0, 1.0, 1.05, 21, 8, 1.05, wide=1.22); s.at(0, 1.0, 0, turn=16); veiled(s, 3.3); s.at(); s.crag(-1.18, .45, .42, .70, 4, 6)
def stairs(s):                                                                # a stair up to what is left of a gate: two columns (whole, with a roof, it stood over the gate on her head as a second goal)
    s.crag(-.55, -.30, 1.08, 1.84, 31, 7, wide=1.32); s.crag(.95, .20, .60, .80, 12, 6, 1.1); s.at(-.60, 1.84, -.24, turn=20); s.box(-.92, .92, -.3, .21, -.46, .46); s.column(-.46, 0, .2, 1.75, .15); s.column(.46, 0, .2, 1.05, .15, False, .06); s.at(0, 0, .72); stair(s, 1.20, .56, -.20, 2.05, 7, .30); s.box(-.60, -.20, -.2, 2.05, -.30, .30); s.at()
ISLES = [(13.5, temple), (100, ruin), (168, she), (-106, stairs)]                # one for each corner the eye rests at, so that as it goes round one leaves and one comes, and none only flits by

# ---- the light and the air
SKY = np.asarray(Image.open(os.path.join(HERE, 'tex/sky.png')).convert('RGBA'), float) / 255
def sky(b, up):                                                               # the air at a bearing, so high (sky.gdshaderinc round_sky, without its banks)
    x = np.mod(b / 360 + .5, 1) * SKY.shape[1] - .5; y = np.clip((24 - up) / 30, .004, .996) * SKY.shape[0] - .5; i, j = np.floor(x).astype(int), np.floor(y).astype(int); u, v = (x - i)[..., None], (y - j)[..., None]; g = lambda a, b: SKY[np.clip(b, 0, SKY.shape[0] - 1), a % SKY.shape[1], :3]
    return mix(mix(g(i, j), g(i + 1, j), u), mix(g(i, j + 1), g(i + 1, j + 1), u), v)
SS, AO, SUN = 4, 14, 4
def render(b, make, half=3.0, seed=0):                                 # -> its picture (points of the strip), rgb and how much of each point it fills
    up0 = UP(b); s = Isle(); make(s); T = np.concatenate(s.T); N = np.concatenate(s.N); M = np.concatenate(s.M); sc = rs.EmbreeScene(); TriangleMesh(sc, T.astype('f4')); g = np.random.default_rng(seed + 7)
    w, h = round(2 * half * PM), H; q = 1.0 / (PM * SS); X, Y = np.meshgrid((np.arange(w * SS) + .5) * q - w / PM / 2, HI - (np.arange(h * SS) + .5) * q); E = np.array([0, S30, C30])
    o = np.stack([X, (Y - up0) * C30 + 9 * S30, -(Y - up0) * S30 + 9 * C30], -1).reshape(-1, 3); r = sc.run(o.astype('f4'), np.broadcast_to(-E, o.shape).astype('f4'), output=1); hit = np.flatnonzero(r['primID'] >= 0); f = r['primID'][hit]; t = r['tfar'][hit][:, None]; p = o[hit] - E * t
    u, v = r['u'][hit][:, None], r['v'][hit][:, None]; n = N[f, 0] * (1 - u - v) + N[f, 1] * u + N[f, 2] * v; n /= np.linalg.norm(n, axis=1)[:, None]; n[(n @ E) < 0] *= -1; g0 = np.cross(T[f, 1] - T[f, 0], T[f, 2] - T[f, 0]); g0 /= np.linalg.norm(g0, axis=1)[:, None] + 1e-12; g0[(g0 @ E) < 0] *= -1; a0 = (p + g0 * .004).astype('f4')
    # the sun: far off at 0 degrees, so an isle at the bearing b has it that much to its left, behind it if it is near, before it if it is over against it; low. (Right from behind, or right in the face, all would be one tone: there it stands a little to the side)
    z = math.radians(180 + b); z = math.atan2(math.sin(z), math.cos(z)); z = math.copysign(min(max(abs(z), math.radians(38)), math.radians(128)), z if abs(z) < 3.1 else -b); e = math.radians(34); L = np.array([math.sin(z) * math.cos(e), math.sin(e), math.cos(z) * math.cos(e)])
    lit = np.zeros(len(p))
    for _ in range(SUN): d = L + g.normal(size=p.shape) * .05; d /= np.linalg.norm(d, axis=1)[:, None]; lit += (np.asarray(sc.run(a0, d.astype('f4'), query='OCCLUDED')) < 0) / SUN
    ao = np.zeros(len(p))
    for _ in range(AO): d = g.normal(size=p.shape); d /= np.linalg.norm(d, axis=1)[:, None]; d = d + g0 * 1.02; d /= np.linalg.norm(d, axis=1)[:, None]; ao += np.clip(np.where((x := np.asarray(sc.run(a0, d.astype('f4'), query='DISTANCE'))) > 1e3, 1.3, x) / 1.3, 0, 1) ** .7 / AO
    s_ = np.clip(n @ L, 0, 1) * lit; top = sm(.55, .95, n[:, 1]); ao = np.clip((ao - .15) / .75, 0, 1); back = sm(150, 60, abs(b))      # back: how much one looks at it against the light
    # the game's own pale stone (rock.gdshader), its shade, its half light, its light
    sh, hf, li, tp = (np.array(c) for c in ((.72, .59, .76), (.88, .73, .77), (1.0, .90, .81), (.99, .905, .855))); side = np.clip(.5 + .5 * (n @ np.array([math.sin(z), 0, math.cos(z)])), 0, 1)
    c = mix(sh, hf, (side * .8 + .2 * ao)[:, None]); c = mix(c, li, sm(.05, .75, s_)[:, None]); c = mix(c, mix(mix(sh, hf, .75), tp, lit[:, None]), top[:, None]); c = np.where((M[f] == ROOF)[:, None], c * np.array([1.0, .93, .90]), c); c *= mix(np.array([.80, .74, .84]), 1.0, ao[:, None])
    # the air between: its own colour there; more of it low down, till there is only mist
    up = Y.reshape(-1)[hit]; bb = b + np.degrees(X.reshape(-1)[hit] / R); A = sky(bb, up + .6); y = p[:, 1]; c = mix(c, A, mix(HAZE[1], HAZE[0], sm(.6, 3.0, y))[:, None])
    wob = .10 * np.sin(p[:, 0] * 2.1 + b) + .07 * np.sin(p[:, 0] * 4.3 + 2 * b); m = sm(1.8, .1, y + wob); c = mix(c, mix(A, 1.0, .40), .85 * m[:, None]); a = sm(.0, .75, y + wob)
    I = np.zeros((h * SS * w * SS, 4)); I[hit, :3] = c * a[:, None]; I[hit, 3] = a; I = I.reshape(h, SS, w, SS, 4).mean((1, 3)); I[..., :3] /= np.maximum(I[..., 3:], 1e-4); return I
HAZE = 0.40, 0.62                                                             # how much of the air lies over them, high up and low down
if __name__ == '__main__':
    P = np.zeros((2 * H, W, 4))
    for i, (b, make) in enumerate(ISLES):
        half = 3.0; I = render(b, make, half, i); w = I.shape[1]; row = 0 if b < 0 else 1; x = (b % 180) / 180 * W; x0 = round(x - w / 2); c = np.flatnonzero(I[..., 3].max(0) > .004); r = np.flatnonzero(I[..., 3].max(1) > .004); print('%5.0f %-6s x %.2f .. %.2f  up %.2f .. %.2f' % (b, make.__name__, c[0] / PM - half, c[-1] / PM - half, HI - r[-1] / PM, HI - r[0] / PM))
        c0, c1 = max(0, -x0), min(w, W - x0); q = P[row * H:(row + 1) * H, x0 + c0:x0 + c1]; J = I[:, c0:c1]; q[J[..., 3] > 0] = J[J[..., 3] > 0]
    Image.fromarray((P.clip(0, 1) * 255 + .5).astype(np.uint8)).save(os.path.join(HERE, 'tex/isles.png'), optimize=True); print(P.shape, os.path.getsize(os.path.join(HERE, 'tex/isles.png')) // 1000, 'KB')
    if len(sys.argv) > 1:      # each on its own air
        O = []
        for b, *_ in ISLES:
            row = 0 if b < 0 else 1; w = 170; x = round((b % 180) / 180 * W); X = np.arange(x - w, x + w); q = P[row * H:(row + 1) * H][:, X.clip(0, W - 1)]; q = q * ((X >= 0) & (X < W))[None, :, None]; up = HI - (np.arange(H) + .5) / PM; B = sky(np.broadcast_to(b + np.degrees((X - x) / PM / R), (H, 2 * w)), np.broadcast_to(up[:, None], (H, 2 * w))); O.append(mix(B, q[..., :3], q[..., 3:]))
        n = 4; O += [O[0] * 0 + 1] * (-len(O) % n); O = np.concatenate([np.concatenate(O[i:i + n], 1) for i in range(0, len(O), n)]); Image.fromarray((O.clip(0, 1) * 255).astype(np.uint8)).save(sys.argv[1])
