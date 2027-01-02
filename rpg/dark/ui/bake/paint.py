"""A small painter of reliefs: shapes with height and material, one candle up on the left, a cold edge from the right, colours in whole steps.
All places are in a square of 40, whatever size it is drawn at. x to the right, y DOWN, z towards the eye."""
import numpy as np

def _hex(s): return np.array([int(s[i:i + 2], 16) for i in (0, 2, 4)], float)
def _ramp(keys, n=9):
    k = [_hex(c) for c in keys.split()]; x = np.linspace(0, len(k) - 1, n)
    return np.array([k[int(min(i, len(k) - 1))] * (1 - (i % 1)) + k[int(min(i + 1, len(k) - 1))] * (i % 1) for i in x])
# dark and cold first, light and warm last
RAMP = {k: _ramp(v) for k, v in {
    "iron": "0a0c12 1c2028 3a3e46 636468 98948c d8cfb8", "steel": "0c1018 252d3a 4c5866 7f8b94 b9bdb6 f6f0dc", "black": "050507 0e0e14 1b1c24 30303a 54505a 8c8480",
    "gold": "120a08 3a2110 6e4418 a8732a dcaa4c ffeaa2", "brass": "100a08 2e1e12 553a1c 82602e b48c4a e8cc8a", "bronze": "0c0a0a 2a1a14 4e3020 7a4c2e aa7444 dca874", "rust": "0c0808 2a1410 4c2418 74381e 9c562c c88a50",
    "bone": "15100f 3c2e28 6e5a48 a48c6c d2bd94 f8ecca", "oldbone": "100c0c 2c221e 524236 7e6a52 a8926e d6c49c", "tooth": "1a1414 4c3c34 88745c c0ac88 e8dcb8 fffaea",
    "leather": "0c0808 26160f 45281a 6c4028 965e3c c48c5c", "hide": "080707 1a1210 30201a 4c3226 6e4a36 987050", "wood": "0c0807 281910 4a2f1c 70492a 98683c c49660", "darkwood": "080606 1a110d 301f16 4c3222 6c4a30 946c48",
    "red": "0e0408 2c0810 540e14 86181a b83226 e87048", "blue": "060812 10183a 1c2c62 304c92 5678bc 9cbce4", "green": "060a08 121f14 223a20 3c5a2c 648044 9cb070", "cream": "14110f 3a322a 6a5e4c 9c8e72 ccbe9c f2e8cc",
    "cloth": "060609 121219 22222c 363642 525260 7c7a84", "grey": "0a0a0d 1e1f24 383a40 58595c 807e7a b4ac9c", "wool": "120f0e 342c28 5e5046 8a7a68 b8a88e e4d8bc", "brown": "0c0908 241a14 42301f 68502f 927648 c0a474",
    "stone": "0b0c10 20232a 3c4048 5e6064 86847e b8b09c", "flesh": "160a0a 401c1a 743630 a85c4a d08c6c f0c49a", "blood": "0c0205 300408 640a0e 9c1414 d23020 ff8058", "wax": "1c1210 52382a 8e6c4c c4a274 eed8a4 fff8dc",
    "paper": "17120f 443626 7c6644 b0966a d8c298 f8eccc", "ice": "0a1424 1a3a5c 34709c 68aace a8dcea f2ffff", "glass": "060c12 0e222c 1e444e 3c7276 7cb0a8 e2faec", "frost": "101624 2c3c5a 5474a0 8cb0d0 c4e0ee ffffff",
    "rope": "0e0a08 302414 584526 846a3c ae925a dcc48c", "rot": "080a04 1c260c 384a14 5f761e 93a834 d2dc74", "cheese": "1c1006 583608 9a6812 d29c28 f2ca54 fff0a0", "bread": "140a06 40200c 743e14 a86624 d29a4a f4d08c", "crust": "0e0705 2c1509 522a10 7c451c a86a30 d49c58",
    "dirt": "080605 1a120d 302218 4a3624 685034 8c7450", "ink": "030304 07070b 0d0d14 16161f 22222d 343440", "salt": "1c1c22 4a4a52 82807e b8b2a6 e2dccc ffffff", "purple": "0a0610 20122e 3c2350 5e3c74 8a649a c09cc4",
    "void": "020203 030305 050508 07070b 0a0a0f 0e0e14"}.items()}
HARD = {"iron": .75, "steel": 1.15, "gold": 1., "brass": .7, "bronze": .55, "rust": .2, "ice": 1.2, "glass": 1.5, "black": .7, "tooth": .5, "wax": .3, "blood": .8, "frost": .8, "bone": .15, "leather": .2, "salt": .3}     # shine
# what gives light itself: from the rim to the heart
GLOW = {k: _ramp(v, 6) for k, v in {"fire": "5c1008 b02c0c ee6a14 ffae34 ffe682 fffbe0", "ember": "400a08 8c1e0a d84812 ff8a2a ffc46a fff0c0", "frost": "10284e 1e5490 3e90cc 80ccee c4f2fc ffffff", "spark": "20205c 3c44b0 6a86f0 a8c8ff e0f0ff ffffff",
    "rot": "1a2a08 38580c 68901a a2c838 d8f07a faffd0", "holy": "4a2c10 8e5a1c cc9434 f4c862 ffeaa8 fffdee", "soul": "0c3034 185c5c 36948a 74ccb4 bcf0d4 f4fff4", "blood": "38040a 700a10 a81616 dc3a24 ff8254 ffd8a8", "ghost": "141c2c 26344c 40587a 6c8cac a8c4d8 e4f2f8"}.items()}
KEY = np.array([-.50, -.62, .60]); KEY /= np.linalg.norm(KEY)

class Icon:
    def __init__(s, size=40, ss=4, seed=1):
        s.n = size; s.ss = ss; m = size * ss; s.rng = np.random.default_rng(seed)
        g = (np.arange(m) + .5) * 40. / m; s.X, s.Y = np.meshgrid(g, g); s.H = np.full((m, m), -99.); s.N = np.zeros((m, m, 3)); s.N[..., 2] = 1; s.M = np.full((m, m), "", dtype=object); s.S = np.zeros((m, m)); s.G = []; s.L = []; s.flip = 1
        k = 40; s.noise = s.rng.random((k * 2 + 2, k * 2 + 2))
    # ---- putting shapes down
    def put(s, mask, z, nx, ny, nz, mat, over=False, tint=0.):
        m = mask & ((z >= s.H) | over)
        s.H = np.where(m, z, s.H); s.M[m] = mat; s.S = np.where(m, tint, s.S)
        l = np.sqrt(nx * nx + ny * ny + nz * nz) + 1e-9
        for i, v in enumerate((nx, ny, nz)): s.N[..., i] = np.where(m, v / l, s.N[..., i])
        return s
    def ball(s, x, y, r, mat, z=0., sx=1., sy=1., turn=0., tint=0., over=False, flat=1.):
        a = np.radians(turn); dx, dy = s.X - x, s.Y - y; u = (dx * np.cos(a) + dy * np.sin(a)) / (r * sx); v = (-dx * np.sin(a) + dy * np.cos(a)) / (r * sy); q = u * u + v * v
        h = np.sqrt(np.maximum(1 - q, 0)); nu, nv = u / sx, v / sy
        return s.put(q < 1, z + h * r * flat * min(sx, sy, 1), nu * np.cos(a) - nv * np.sin(a), nu * np.sin(a) + nv * np.cos(a), h / flat + .02, mat, over, tint)
    def cap(s, x0, y0, x1, y1, r0, r1, mat, z=0., z1=None, tint=0., over=False, flat=1.):
        z1 = z if z1 is None else z1; dx, dy = x1 - x0, y1 - y0; l2 = dx * dx + dy * dy + 1e-9; t = np.clip(((s.X - x0) * dx + (s.Y - y0) * dy) / l2, 0, 1); r = r0 + (r1 - r0) * t
        ex, ey = s.X - x0 - dx * t, s.Y - y0 - dy * t; d2 = ex * ex + ey * ey; h = np.sqrt(np.maximum(r * r - d2, 0))
        return s.put(d2 < r * r, z + (z1 - z) * t + h * flat, ex, ey, h / flat + .03, mat, over, tint)
    def path(s, pts, r, mat, z=0., smooth=True, tint=0., stripes=0, over=False, flat=1.):
        p = np.array(pts, float); r = np.array(r if hasattr(r, "__len__") else [r, r], float)
        if smooth and len(p) > 2:
            q = np.vstack([2 * p[0] - p[1], p, 2 * p[-1] - p[-2]]); o = []
            for i in range(1, len(q) - 2):
                for t in np.arange(0, 1, .125): o.append(.5 * ((2 * q[i]) + (-q[i - 1] + q[i + 1]) * t + (2 * q[i - 1] - 5 * q[i] + 4 * q[i + 1] - q[i + 2]) * t * t + (-q[i - 1] + 3 * q[i] - 3 * q[i + 1] + q[i + 2]) * t ** 3))
            p = np.array(o + [q[-2]])
        d = np.concatenate([[0], np.cumsum(np.hypot(*(p[1:, :2] - p[:-1, :2]).T))]); d /= max(d[-1], 1e-9); rr = np.interp(d, np.linspace(0, 1, len(r)), r)
        for i in range(len(p) - 1): s.cap(p[i][0], p[i][1], p[i + 1][0], p[i + 1][1], rr[i], rr[i + 1], mat, z + (p[i][2] if p.shape[1] > 2 else 0), z + (p[i + 1][2] if p.shape[1] > 2 else 0), tint + (-.12 if stripes and (i // stripes) % 2 else 0), over, flat)
        return s
    def _sdf(s, p):
        p = np.array(p, float); d = np.full(s.X.shape, 1e9); inside = np.zeros(s.X.shape, bool); gx = np.zeros(s.X.shape); gy = np.zeros(s.X.shape); j = len(p) - 1
        for i in range(len(p)):
            ax, ay = p[j]; bx, by = p[i]; ex, ey = bx - ax, by - ay; wx, wy = s.X - ax, s.Y - ay; t = np.clip((wx * ex + wy * ey) / (ex * ex + ey * ey + 1e-9), 0, 1); qx, qy = wx - ex * t, wy - ey * t; q = np.hypot(qx, qy); m = q < d
            d = np.where(m, q, d); gx = np.where(m, qx, gx); gy = np.where(m, qy, gy); c = ((ay > s.Y) != (by > s.Y)) & (s.X < (bx - ax) * (s.Y - ay) / (by - ay + 1e-12) + ax); inside ^= c; j = i
        return d, inside, gx / (d + 1e-9), gy / (d + 1e-9)
    def poly(s, pts, mat, z=0., h=1.6, bevel=1.4, tint=0., over=False, tilt=(0, 0), curve=0.):
        d, ins, gx, gy = s._sdf(pts); k = np.clip(d / bevel, 0, 1); e = d < bevel; sl = h / bevel * (1 - curve * k)
        c = np.array(pts, float).mean(0)
        return s.put(ins, z + h * k + (s.X - c[0]) * tilt[0] * -1 + (s.Y - c[1]) * tilt[1] * -1, np.where(e, -gx * sl, 0) + tilt[0], np.where(e, -gy * sl, 0) + tilt[1], np.ones_like(d), mat, over, tint)
    def smooth(s, pts, k=6):
        p = np.array(pts, float); n = len(p); o = []
        for i in range(n):
            a, b, c, d = p[i - 1], p[i], p[(i + 1) % n], p[(i + 2) % n]
            for t in np.arange(0, 1, 1 / k): o.append(.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
        return o
    def blob(s, pts, mat, **k): return s.poly(s.smooth(pts), mat, **k)
    def ring(s, x, y, R, r, mat, sy=1., z=0., a0=0., a1=360., tint=0., turn=0., over=False, front=0.):       # front: how far the near side stands before the far side
        n = max(10, int(abs(a1 - a0) / 9)); t = np.radians(np.linspace(a0, a1, n + 1)); c, q = np.cos(np.radians(turn)), np.sin(np.radians(turn)); u, v = np.cos(t) * R, np.sin(t) * R * sy
        return s.path([(x + a * c - b * q, y + a * q + b * c, front * np.sin(k)) for a, b, k in zip(u, v, t)], r, mat, z, False, tint, over=over)
    def dent(s, x, y, r, sx=1., sy=1., mat="void", turn=0.):                        # a hole
        a = np.radians(turn); dx, dy = s.X - x, s.Y - y; u = (dx * np.cos(a) + dy * np.sin(a)) / (r * sx); v = (-dx * np.sin(a) + dy * np.cos(a)) / (r * sy); q = u * u + v * v; m = (q < 1) & (s.H > -50)
        return s.put(m, s.H - 1.2 * np.sqrt(np.maximum(1 - q, 0)), -u * .6, -v * .6, np.ones_like(u), mat, True)
    def hole(s, pts, mat="void", depth=1.2): d, ins, gx, gy = s._sdf(pts); return s.put(ins & (s.H > -50), s.H - depth * np.clip(d, 0, 1), np.where(d < 1, gx, 0), np.where(d < 1, gy, 0), np.ones_like(d), mat, True)
    def line(s, x0, y0, x1, y1, w=.5, k=-.3):                                    # a scratch (k<0) or a light edge on what is there
        dx, dy = x1 - x0, y1 - y0; t = np.clip(((s.X - x0) * dx + (s.Y - y0) * dy) / (dx * dx + dy * dy + 1e-9), 0, 1); m = np.hypot(s.X - x0 - dx * t, s.Y - y0 - dy * t) < w; s.S = np.where(m & (s.H > -50), s.S + k, s.S); return s
    def clear(s, pts): d, ins, _, _ = s._sdf(pts); s.H[ins] = -99; s.M[ins] = ""; return s
    def dye(s, mask, mat): m = mask & (s.H > -50); s.M[m] = mat; return s
    # ---- what gives light
    def lamp(s, x, y, z, col, k=1., reach=16.): s.L.append((x, y, z, _hex(col) / 255., k, reach)); return s
    def shine(s, x, y, r, kind="fire", k=1., sx=1., sy=1.): d = np.hypot((s.X - x) / sx, (s.Y - y) / sy); s.G.append(("add", np.clip(1 - d / r, 0, 1) ** 1.6 * k, kind)); return s
    def light(s, d, kind="fire", width=1.):                                      # d: distance inside a glowing shape (< 0 outside), its heart is `width` deep
        s.G.append(("body", np.where(d > 0, np.clip(d / width, .0, 1) * .999, -1), kind)); return s
    def flame(s, x, y, h, w=None, kind="fire", lean=0., glow=True):
        w = w or h * .42; pts = [(x - w * .55, y), (x - w, y - h * .22), (x - w * .72, y - h * .48), (x - w * .15 + lean * .5, y - h * .72), (x + lean, y - h), (x + w * .35 + lean * .4, y - h * .62), (x + w * .95, y - h * .34), (x + w * .8, y - h * .1), (x + w * .3, y + h * .04)]
        d, ins, _, _ = s._sdf(s.smooth(pts, 5)); s.light(np.where(ins, d, -1), kind, w * .85)
        if glow: s.shine(x, y - h * .4, h * 1.05, kind, .55)
        return s
    def streak(s, pts, r, kind="ghost", width=None):                              # a path of light, thick in the middle
        p = np.array(pts, float); r = np.array(r if hasattr(r, "__len__") else [r * .1, r, r * .1], float)
        if len(p) > 2:
            q = np.vstack([2 * p[0] - p[1], p, 2 * p[-1] - p[-2]]); o = []
            for i in range(1, len(q) - 2):
                for t in np.arange(0, 1, .125): o.append(.5 * ((2 * q[i]) + (-q[i - 1] + q[i + 1]) * t + (2 * q[i - 1] - 5 * q[i] + 4 * q[i + 1] - q[i + 2]) * t * t + (-q[i - 1] + 3 * q[i] - 3 * q[i + 1] + q[i + 2]) * t ** 3))
            p = np.array(o + [q[-2]])
        elif len(p) == 2: p = np.array([p[0] + (p[1] - p[0]) * t for t in np.linspace(0, 1, 9)])
        u = np.linspace(0, 1, len(p)); rr = np.interp(u, np.linspace(0, 1, len(r)), r); best = np.full(s.X.shape, -1.)
        for i in range(len(p) - 1):
            ax, ay = p[i]; dx, dy = p[i + 1] - p[i]; t = np.clip(((s.X - ax) * dx + (s.Y - ay) * dy) / (dx * dx + dy * dy + 1e-9), 0, 1); best = np.maximum(best, rr[i] + (rr[i + 1] - rr[i]) * t - np.hypot(s.X - ax - dx * t, s.Y - ay - dy * t))
        return s.light(best, kind, width or max(r.max() * .9, .6))
    def bolt(s, x0, y0, x1, y1, r=.8, kind="spark", jag=2.2, n=5):
        p = [(x0, y0)]; l = np.hypot(x1 - x0, y1 - y0)
        for i in range(1, n): t = i / n; j = jag * (1 if i % 2 else -1) * (.6 + .6 * s.rng.random()); p.append((x0 + (x1 - x0) * t - (y1 - y0) / l * j, y0 + (y1 - y0) * t + (x1 - x0) / l * j))
        p.append((x1, y1)); best = np.full(s.X.shape, -1.)
        for a, b in zip(p[:-1], p[1:]): dx, dy = b[0] - a[0], b[1] - a[1]; t = np.clip(((s.X - a[0]) * dx + (s.Y - a[1]) * dy) / (dx * dx + dy * dy), 0, 1); best = np.maximum(best, r - np.hypot(s.X - a[0] - dx * t, s.Y - a[1] - dy * t))
        return s.light(best, kind, r)
    def dots(s, pts, r=.6, kind="ember"):
        for x, y in pts: s.light(r - np.maximum(abs(s.X - x), abs(s.Y - y)), kind, r * .7)
        return s
    # ---- the picture
    def render(s, shadow=True):
        n, ss = s.n, s.ss; m = n * ss; un = m / 40.; solid = s.H > -50; H = np.where(solid, s.H, -99.)
        sh = np.zeros((m, m), bool)                                           # what the candle does not reach
        for t in np.arange(.7, 9, .55):
            ox, oy = int(round(-KEY[0] * t * un)), int(round(-KEY[1] * t * un)); q = np.full_like(H, -99.); ys = slice(max(0, oy), m + min(0, oy)); xs = slice(max(0, ox), m + min(0, ox)); q[ys, xs] = H[slice(max(0, -oy), m + min(0, -oy)), slice(max(0, -ox), m + min(0, -ox))]; sh |= q > H + t * KEY[2] / 1. + .7
        def blur(a, k):
            c = np.cumsum(np.pad(a, ((k + 1, k), (0, 0)), mode="edge"), 0); a = (c[2 * k + 1:] - c[:-2 * k - 1]) / (2 * k + 1); c = np.cumsum(np.pad(a, ((0, 0), (k + 1, k)), mode="edge"), 1); return (c[:, 2 * k + 1:] - c[:, :-2 * k - 1]) / (2 * k + 1)
        hh = np.where(solid, H, 0); ao = np.clip((blur(hh, int(2.2 * un)) - hh) * .11, 0, .34)
        d = np.clip(s.N @ KEY, 0, 1); R = 2 * d[..., None] * s.N - KEY; sp = np.clip(R[..., 2], 0, 1) ** 9
        hard = np.zeros((m, m)); 
        for k in set(s.M[solid].ravel()): hard[s.M == k] = HARD.get(k, 0)
        v = .10 + d * np.where(sh, .22, .74) + sp * hard * np.where(sh, .1, .5) - ao + s.S
        gn = s.noise[(s.Y * 1.0).astype(int) % 80, (s.X * 1.0).astype(int) % 80]; v += (gn - .5) * .075
        rim = np.clip(s.N @ np.array([.80, .42, -.1]), 0, 1) ** 1.6
        warm = np.zeros((m, m, 3))
        for x, y, z, c, k, reach in s.L:
            q = np.stack([x - s.X, y - s.Y, z - hh], -1); l = np.linalg.norm(q, axis=-1); warm += (np.clip((q / l[..., None] * s.N).sum(-1), 0, 1) * np.clip(1 - l / reach, 0, 1) * k)[..., None] * c
        # one art pixel = the material most of its samples have, their mean light
        def pool(a): return a.reshape(n, ss, n, ss, *a.shape[2:]).swapaxes(1, 2).reshape(n, n, ss * ss, *a.shape[2:])
        names = sorted(set(s.M.ravel())); idx = np.searchsorted(names, s.M.astype(str)); P = pool(idx); cnt = np.stack([(P == i).sum(-1) for i in range(len(names))], -1)
        cover = pool(solid).mean(-1); e = names.index("") if "" in names else -1
        if e >= 0: cnt[..., e] = 0
        best = cnt.argmax(-1); w = (P == best[..., None]); w = w / np.maximum(w.sum(-1, keepdims=True), 1)
        vv = (pool(v) * w).sum(-1); rr = (pool(rim) * w).sum(-1); ww = (pool(warm) * w[..., None]).sum(2); hp = (pool(hh) * w).sum(-1)
        out = np.zeros((n, n, 4)); on = cover >= .5
        for i, k in enumerate(names):
            if not k: continue
            r = RAMP[k]; q = on & (best == i); a = np.clip((vv[q] * len(r)).astype(int), 0, len(r) - 1); c = r[a]; mid = r[len(r) * 2 // 3]
            c = c + np.round(np.clip(rr[q] * 1.5 - .25, 0, 1) * 3)[:, None] / 3 * np.array([30, 42, 62.]) * (.45 + .55 * mid / 255.)
            c = c + np.round(np.clip(ww[q], 0, 1.2) * 5) / 5 * mid * 1.15
            out[q, :3] = c; out[q, 3] = 255
        # a dark line where something stands before something else, and all around
        hq = np.where(on, hp, -9.)
        for dy, dx in ((0, 1), (1, 0), (0, -1), (-1, 0)):
            q = np.full_like(hq, -9.); q[max(0, dy):n + min(0, dy), max(0, dx):n + min(0, dx)] = hq[max(0, -dy):n + min(0, -dy), max(0, -dx):n + min(0, -dx)]
            k = on & (q > hq + 1.7) & (q > -5); out[k, :3] *= .52
            edge = ~on & (q > -5); out[edge, 3] = 255; out[edge, :3] = (7, 6, 9)
        base = out.copy()
        for how, a, kind in s.G:
            r = GLOW[kind]
            if how == "add":
                k = pool(a).mean(-1); k = np.round(k * 6) / 6; c = r[2]; al = k * .75; out[..., :3] = np.where(out[..., 3:] > 0, np.minimum(out[..., :3] + c * k[..., None] * .62, 255), c * .9); out[..., 3] = np.where(out[..., 3] >= 255, 255, np.maximum(out[..., 3], al * 255))
            else:
                p = pool(a); q = (p >= 0).mean(-1) >= .5; k = np.where(p >= 0, p, 0).sum(-1) / np.maximum((p >= 0).sum(-1), 1); c = r[np.clip((k * len(r)).astype(int), 0, len(r) - 1)]; out[q, :3] = c[q]; out[q, 3] = 255
        return np.clip(out, 0, 255).round().astype(np.uint8)
