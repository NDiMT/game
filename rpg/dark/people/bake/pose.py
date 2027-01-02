# From MakeHuman's stance to the rest of our rig (dark/heroes: arms hang, fists look forward), in metres. The skin keeps two of our bones a corner.
import numpy as np
BONES = [['hips', -1, (0, .96, 0)], ['chest', 0, (0, 1.1, 0)], ['head', 1, (0, 1.5, .01)], ['jaw', 2, (0, 1.605, .018)],      # the first sixteen of dark/heroes/sdf/*.json, in their order
 ['armr', 1, (-.195, 1.42, -.01)], ['forer', 4, (-.255, 1.145, -.04)], ['handr', 5, (-.265, .895, .03)], ['arml', 1, (.195, 1.42, -.01)], ['forel', 7, (.255, 1.145, -.04)], ['handl', 8, (.265, .895, .03)],
 ['legr', 0, (-.095, .93, 0)], ['shinr', 10, (-.105, .5, .025)], ['footr', 11, (-.11, .085, -.02)], ['legl', 0, (.095, .93, 0)], ['shinl', 13, (.105, .5, .025)], ['footl', 14, (.11, .085, -.02)]]
N = {b[0]: i for i, b in enumerate(BONES)}
def unit(a): return a / (np.linalg.norm(a, axis=-1, keepdims=True) + 1e-12)
def turn(axis, a):
    x, y, z = unit(np.asarray(axis, float)); c, s = np.cos(a), np.sin(a); C = 1 - c
    return np.array([[c + x * x * C, x * y * C - z * s, x * z * C + y * s], [y * x * C + z * s, c + y * y * C, y * z * C - x * s], [z * x * C - y * s, z * y * C + x * s, c + z * z * C]])
def least(a, b):
    a, b = unit(a), unit(b); v = np.cross(a, b); l = np.linalg.norm(v); return np.eye(3) if l < 1e-9 else turn(v, np.arctan2(l, a @ b))
def owner(n):                                                   # a bone of theirs -> ours
    s = {'L': 'l', 'R': 'r'}.get(n[-1], '') if '.' in n else ''; b = n.split('.')[0]
    if b.startswith(('finger', 'metacarpal', 'wrist')): return 'hand' + s
    if b.startswith('lowerarm'): return 'fore' + s
    if b.startswith('upperarm'): return 'arm' + s
    if b.startswith('upperleg'): return 'leg' + s
    if b.startswith('lowerleg'): return 'shin' + s
    if b.startswith(('foot', 'toe')): return 'foot' + s
    if b.startswith(('spine04', 'spine05', 'root', 'pelvis')): return 'hips'
    if b.startswith(('spine', 'clavicle', 'shoulder', 'breast')): return 'chest'
    if b == 'neck01': return 'neck'
    return 'head'
def weights(D):
    w = np.zeros((len(D.v), len(BONES)))
    for i, n in enumerate(D.bones):
        o = owner(n)
        if o == 'neck': w[:, N['chest']] += .55 * D.w[:, i]; w[:, N['head']] += .45 * D.w[:, i]
        else: w[:, N[o]] += D.w[:, i]
    b = np.argsort(-w, 1)[:, :2]; k = np.take_along_axis(w, b, 1); k /= k.sum(1, keepdims=True) + 1e-9; return b, k[:, 0]
CURL = {'rest': ([10, 12, 10], [13, 20, 12], [17, 24, 14], [21, 27, 15], [25, 29, 16]), 'fist': ([22, 38, 46], [66, 84, 50], [72, 88, 52], [76, 88, 52], [80, 86, 52])}
def fingers(D, v, how):
    v = v.copy()
    for S in 'LR':
        sg = -1 if S == "L" else 1; J = lambda n: D.joint(v0, n)
        v0 = v; w0 = J(f'wrist.{S}____head'); m = unit(J(f'finger3-1.{S}____head') - w0); side = unit(J(f'finger5-1.{S}____head') - J(f'finger2-1.{S}____head')); down = unit(np.cross(m, side)) * sg      # out of the palm
        T = {}
        for q in range(1, 6):
            R, o = np.eye(3), np.zeros(3); ax0 = np.cross(m, down) if q > 1 else unit(-.62 * np.cross(m, down) + .10 * down - .75 * m + .25 * side)
            for k in range(1, 4):
                n = f'finger{q}-{k}.{S}'; h = J(n + '____head'); a = np.radians(CURL[how][q - 1][k - 1]); r = turn(ax0, a)
                if k == 1 and q > 1: d = unit(J(f'finger{q}-2.{S}____head') - h); d = unit(d - down * (d @ down)); r = r @ turn(down, .85 * np.arctan2(np.cross(d, m) @ down, d @ m))      # the fingers lie together
                R2 = R @ r; o = R @ h + o - R2 @ h; R = R2; T[n] = (R, o)
        if how == 'fist':                                       # the thumb lies over the first two fingers: tried until its tip is there
            h1, h2, h3 = (J(f'finger1-{k}.{S}____head') for k in (1, 2, 3)); tip = h3 + (h3 - h2) * .85; at = lambda n, x: T[n][0] @ x + T[n][1]; a_, b_ = f'finger2-2.{S}', f'finger3-2.{S}'
            goal = .55 * at(a_, J(f'finger2-3.{S}____head')) + .45 * at(b_, J(f'finger3-2.{S}____head')) + down * .13 - m * .02; rng = np.random.default_rng(3); best = (9e9, None)
            for _ in range(5000):
                ax = unit(rng.normal(size=3)); g1 = rng.uniform(0, 1.15); R1 = turn(ax, g1); d = R1 @ unit(h2 - h1); bend = unit(np.cross(d, unit(goal - h1) - d * 0)); g2, g3 = rng.uniform(0, .9, 2); R2 = turn(bend, g2) @ R1; R3 = turn(bend, g3) @ R2
                p2 = h1 + R1 @ (h2 - h1); p3 = p2 + R2 @ (h3 - h2); e = p3 + R3 @ (tip - h3); mid = (p2 + p3) / 2; c = np.linalg.norm(e - goal) + .06 * g1 + .05 * abs(g2 - .5) + .05 * abs(g3 - .5) + 2 * max(0., .10 - (p3 - w0) @ down) + 2 * max(0., .05 - (mid - w0) @ down)
                if c < best[0]: best = (c, [(R1, h1 - R1 @ h1), (R2, p2 - R2 @ h2), (R3, p3 - R3 @ h3)])
            for k in (1, 2, 3): T[f'finger1-{k}.{S}'] = best[1][k - 1]
        i = [D.bones.index(n) for n in T]; w = D.w[:, i]; s = w.sum(1); on = s > 1e-4; out = v0 * (1 - s)[:, None]
        for k, n in enumerate(T): out += w[:, k, None] * (v0 @ T[n][0].T + T[n][1])
        v = np.where(on[:, None], out, v0)
    return v
def frames(D, v):                       # their joints under our bones; -> for each bone (R, scale, from, to), and how far the hand turns against the arm
    s = 1.80 / (v[:13380, 1].max() - v[:13380, 1].min()); J = lambda n: D.joint(v, n + '____head'); P = np.array([b[2] for b in BONES], float); F = [None] * len(BONES); I = np.eye(3); F[3] = (I, s, np.zeros(3), np.zeros(3)); foot = v[:13380, 1].min()
    sh = (J('upperarm01.L') + J('upperarm01.R')) / 2; base = np.array([0, 1.5 / s + foot, sh[2] + .2])      # the neck begins where ours does, at its natural height
    F[N['head']] = (I, s, base, P[N['head']]); F[N['hips']] = (I, s, (J('upperleg01.L') + J('upperleg01.R')) / 2, (P[N['legl']] + P[N['legr']]) / 2); F[N['chest']] = (I, s, sh, np.array([0, 1.42, -.01])); tw = {}
    for S, c in (('L', 'l'), ('R', 'r')):
        def seg(a, b, x, y, R0=I): d = b - a; e = y - x; return least(R0 @ d, e) @ R0, np.linalg.norm(e) / np.linalg.norm(d)
        a, e, w = J('upperarm01.' + S), J('lowerarm01.' + S), J('wrist.' + S); A, E, W = (P[N[x + c]] for x in ('arm', 'fore', 'hand'))
        Ra, ka = seg(a, e, A, E); F[N['arm' + c]] = (Ra, s, a, A, ka, e - a); Rf, kf = seg(e, w, E, W, Ra); F[N['fore' + c]] = (Rf, s, e, E, kf, w - e)
        m = unit(J('finger3-1.' + S) - w); q = J('finger2-1.' + S) - J('finger5-1.' + S); q = unit(q - m * (q @ m)); src = np.stack([m, q, np.cross(m, q)], 1); M = unit(np.array([0, -1, .10])); Q = unit(np.array([(-.22 if S == 'L' else .22), 0, 1.])); Q = unit(Q - M * (Q @ M)); dst = np.stack([M, Q, np.cross(M, Q)], 1); Rh = dst @ src.T; F[N['hand' + c]] = (Rh, s, w, W)
        ax = unit(W - E); r = Rh @ Rf.T; vq = r - r.T; th = np.arctan2(.5 * (np.array([vq[2, 1], vq[0, 2], vq[1, 0]]) @ ax), .5 * (np.trace(r) - ax @ r @ ax)); tw['fore' + c] = (th, ax)
        h, k, f = J('upperleg01.' + S), J('lowerleg01.' + S), J('foot.' + S); H, K, T = (P[N[x + c]] for x in ('leg', 'shin', 'foot')); Rl, kl = seg(h, k, H, K); F[N['leg' + c]] = (Rl, s, h, H, kl, k - h); Rs, ks = seg(k, f, K, T); F[N['shin' + c]] = (Rs, s, k, K, ks, f - k); F[N['foot' + c]] = (turn([0, 1, 0], -.12 if S == 'L' else .12), s, f, T)
    return F, tw
def place(v, b, k, F, tw):              # corners -> metres of our rig
    out = np.zeros_like(v)
    for j in range(2):
        w = (k if j == 0 else 1 - k)[:, None]
        for i, f in enumerate(F):
            m = b[:, j] == i
            if not m.any(): continue
            R, s, a, A = f[:4]; p = v[m] - a
            if len(f) > 4: d = unit(f[5]); al = p @ d; L = np.linalg.norm(f[5]); q = (p - al[:, None] * d) * s + (al * f[4])[:, None] * d     # as long as our bone, as thick as it was
            else: q = p * s
            q = q @ R.T; n = BONES[i][0]
            if n in tw:
                th, ax = tw[n]; t = np.clip(al / L, 0, 1) * th; c, sn = np.cos(t)[:, None], np.sin(t)[:, None]; q = q * c + np.cross(ax, q) * sn + ax * (q @ ax)[:, None] * (1 - c)
            out[m] += w[m] * (q + A)
    return out
