#!/usr/bin/env python3
# python3 -B hair.py <downloads> <work folder>  -> hair.bin: heads of hair. Nothing of it is anybody's model: locks (tapering cards) grow out of the skull along a combing, fall, and lie on what is below them.
# All share one picture of four locks (R how light a strand is, A where it is). Every lock is told apart by a tone; roots and tips are thin, so no edge is ever cut.
import sys, os, io, json, gzip
import numpy as np
from PIL import Image
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from simp import simplify
DL, OUT = sys.argv[1:3]; z = np.load(OUT + '/cache.npz'); EYE = 1.6884
def unit(a): return a / (np.linalg.norm(a, axis=-1, keepdims=True) + 1e-9)
def sm(a, b, x): x = np.clip((x - a) / (b - a), 0, 1); return x * x * (3 - 2 * x)
def mh_faces():
    import mh; return mh.Data(DL).f
part, F = z['part'], mh_faces()
HT = np.array([[q[a] for a in s] for q, p in zip(F, part) if p in (0, 1) for s in ((0, 1, 2), (0, 2, 3))])
class Skull:
    def __init__(s, P):
        s.P = P; m = np.cross(P[HT[:, 1]] - P[HT[:, 0]], P[HT[:, 2]] - P[HT[:, 0]]); N = np.zeros_like(P)
        for j in range(3): np.add.at(N, HT[:, j], m)
        s.N = unit(N); u = np.unique(HT); u = u[z['man'][u, 1] > 1.36]; s.p, s.n = P[u], s.N[u]; s.area = np.linalg.norm(m, axis=1); s.low = None
    def near(s, x):
        d = ((x[:, None] - s.p[None]) ** 2).sum(-1); i = np.argpartition(d, 4, 1)[:, :4]; w = 1 / (np.take_along_axis(d, i, 1) + 1e-6); w /= w.sum(1, keepdims=True); n = unit((s.n[i] * w[..., None]).sum(1)); return n, (((x[:, None] - s.p[i]) * s.n[i]).sum(-1) * w).sum(1)
    def out(s, x, off):                                        # nothing goes into the head, the neck, the shoulders
        n, d = s.near(x); x = x + n * np.maximum(off - d, 0)[:, None]; ax = np.abs(x[:, 0]); t = np.clip((ax - .03) / .138, 0, 1); c = np.stack([np.sign(x[:, 0] + 1e-9) * (.03 + .138 * t), 1.462 - .028 * t, -.012 - .004 * t], 1); v = x - c; l = np.linalg.norm(v, axis=1); R = .080 + off; k = (l < R) & (x[:, 1] < 1.56); x = np.where(k[:, None], c + v / (l[:, None] + 1e-9) * R[:, None], x)
        q = np.stack([x[:, 0] / .178, (x[:, 2] - .004) / .134], 1); r = np.linalg.norm(q, axis=1); k = (x[:, 1] < 1.45) & (r < 1.0 + off * 5); f = np.where(k, (1.0 + off * 5) / (r + 1e-9), 1); x = x.copy(); x[:, 0] *= f; x[:, 2] = (x[:, 2] - .004) * f + .004; return x, n
def grows(p, line=0.):                                         # 0..1 where hair grows: forehead high, temples back, down before the ear, nape
    x, y, zz = np.abs(p[:, 0]), p[:, 1] - EYE - line, p[:, 2]; a = sm(.046, .062, y + .45 * sm(.070, .030, zz) - .10 * np.clip(x - .018, 0, .030)); ear = (x > .075) & (zz > -.034) & (zz < .038) & (y < .060); return a * np.where(zz > -.03, y > -.030 + .4 * np.clip(zz - .042, 0, 1), y > -.085 + .25 * np.clip(x - .02, 0, 1)) * ~ear
def roots(sk, rng, gap, where, many=60000):
    c = sk.P[HT].mean(1); w = sk.area * (c[:, 1] > EYE - .10); i = rng.choice(len(HT), many, p=w / w.sum()); a = rng.random((many, 2)); f = a.sum(1) > 1; a[f] = 1 - a[f]; t = sk.P[HT[i]]; p = t[:, 0] + (t[:, 1] - t[:, 0]) * a[:, :1] + (t[:, 2] - t[:, 0]) * a[:, 1:]; g = where(p); k = g > rng.random(many) * .6 + .3; p = p[k]; o = []
    grid = {}
    for q in p:                                                # none nearer than `gap` to another
        h = tuple((q / gap).astype(int)); ok = True
        for d in np.ndindex(3, 3, 3):
            for r in grid.get((h[0] + d[0] - 1, h[1] + d[1] - 1, h[2] + d[2] - 1), ()):
                if ((q - r) ** 2).sum() < gap * gap: ok = False; break
            if not ok: break
        if ok: grid.setdefault(h, []).append(q); o.append(q)
    return np.array(o)
CROWN = np.array([.008, 1.800, -.045]); down = np.array([0, -1., 0])
def tang(v, n): return unit(v - n * (v * n).sum(1, keepdims=True))
def over(q):                                                    # combed back over the skull, and only behind it towards q
    f = to(q)
    def g(p, n): k = sm(.045, -.075, p[:, 2])[:, None]; return tang(back(p, n) * (1 - k) + f(p, n) * k, n)
    return g
def radial(p, n): return tang(p - CROWN + [0, 0, .0], n)
def back(p, n): x = np.abs(p[:, 0]); return tang(np.stack([p[:, 0] * 0, -.25 - 6 * np.clip(x - .045, 0, .05), np.full(len(p), -1.)], 1), n)
def parted(at):
    def f(p, n): s = np.sign(p[:, 0] - at); fr = sm(-.05, .06, p[:, 2]); return tang(np.stack([s * 1., -.4 + 0 * s, .15 - .75 * fr], 1), n)
    return f
def to(q, up=0.):
    def f(p, n): return tang(np.array(q) - p + [0, up, 0], n)
    return f
def fwd(p, n): fr = sm(-.08, .03, p[:, 2]); return tang(radial(p, n) * (1 - .6 * fr[:, None]) + np.stack([0 * fr + .35, 0 * fr, fr], 1) * .9 * fr[:, None], n)
class Head:
    def __init__(s, sk, seed): s.sk, s.rng = sk, np.random.default_rng(seed); s.V, s.N, s.U, s.C, s.T, s.far = [], [], [], [], [], []; s.n = 0
    def locks(s, p, L, w, flow, seg=3, lift=.4, fall=.25, comb=.6, curl=0., freq=0., off=(.004, .010), col=(0, 1), jit=.25, stop=None, tips=1., keep=2, tone=(0, 1), shade=1., wave=0., hug=.75):
        r = s.rng; m = len(p); n, _ = s.sk.near(p); d0 = flow(p, n); d0 = tang(d0 + r.normal(size=(m, 3)) * jit, n); d = unit(d0 + n * lift); L = L * r.uniform(.72, 1.12, m) if np.ndim(L) == 0 else L; h = r.uniform(off[0], off[1], m); x = p + n * .001; X, M = [x], [n]; ph = r.uniform(0, 6.3, (m, 2)); ds = L / seg
        for j in range(seg):
            q = unit(d); x = x + q * ds[:, None]
            if curl: u = np.cross(q, M[-1]); a = ph[:, 0] + freq * (j + 1); x = x + (u * np.sin(a)[:, None] + M[-1] * np.cos(a)[:, None] * .6) * curl
            if wave: x = x + np.cross(q, M[-1]) * (np.sin(ph[:, 0] * .3 + j * 1.25) * wave)[:, None]
            if stop: x = stop(x)
            nh, dh = s.sk.near(x); tk = (x[:, 1] > EYE - .075) & (dh < .09); x = x - nh * (np.maximum(dh - h, 0) * hug * tk)[:, None]; x, nn = s.sk.out(x, h * min(1., (j + 1.) / seg * 2.2) + .0015); X.append(x); M.append(nn); f = flow(x, nn) if comb else d; g = np.where((x[:, 1] < EYE + .05) | (np.abs(nn[:, 1]) < .6), 1., .35)[:, None]; d = unit(unit(x - X[-2]) * (1 - comb * .5) + f * comb * .5 + down * fall * g + r.normal(size=(m, 3)) * jit * .25)
        X = np.stack(X, 1); M = np.stack(M, 1); D = unit(np.gradient(X, axis=1)); rd = unit(X - [0, 1.665, .0]); O = unit(M * .5 + rd * .6); S = unit(np.cross(D, O)); O = unit(np.cross(S, D)); O = np.where((O * rd).sum(-1, keepdims=True) < 0, -O, O)
        w = w * r.uniform(.7, 1.25, m); t = np.linspace(0, 1, seg + 1); wd = w[:, None] * (.62 + .38 * np.sin(np.pi * np.minimum(t * .8 + .1, 1)))[None]; roll = r.uniform(-.35, .35, m)[:, None, None]; S = unit(S + O * roll); c = r.choice(col, m); tn = r.uniform(tone[0], tone[1], m); flip = r.random(m) < .5; ntri = []
        for i in range(m):
            b = s.n; u0, u1 = c[i] * .25 + .008, c[i] * .25 + .242
            if flip[i]: u0, u1 = u1, u0
            for j in range(seg + 1):
                s.V += [X[i, j] - S[i, j] * wd[i, j], X[i, j] + S[i, j] * wd[i, j]]; nr = unit(O[i, j] * .6 + rd[i, j] * .6); s.N += [unit(nr - S[i, j] * .35), unit(nr + S[i, j] * .35)]; s.U += [(u0, .004 + .992 * t[j]), (u1, .004 + .992 * t[j])]; a = shade * (.42 + .58 * min(1, t[j] * 2.2)); s.C += [(tn[i], a)] * 2
            for j in range(seg):
                a = b + j * 2; q = [(a, a + 1, a + 2), (a + 2, a + 1, a + 3)]; v = s.V; e = np.cross(v[a + 1] - v[a], v[a + 2] - v[a]) @ O[i, j]
                if e < 0: q = [(y, x_, z_) for x_, y, z_ in q]
                ntri += q; s.far += q if i % keep == 0 else []
            s.n += 2 * seg + 2
        s.T += ntri; return s
    def rope(s, pts, R, turns, w, strands=3, step=30, col=0):   # a plait along points: three strands that cross
        P = np.array(pts, float); l = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(P, axis=0), axis=1))]); t = np.linspace(0, l[-1], step + 1); C = np.stack([np.interp(t, l, P[:, k]) for k in range(3)], 1)
        for _ in range(3): C[1:-1] = (C[:-2] + 2 * C[1:-1] + C[2:]) / 4
        D = unit(np.gradient(C, axis=0)); O = unit(C * [1, 0, 1] - [0, 0, -.015]); S = unit(np.cross(D, O)); O = np.cross(S, D); u = t / l[-1]; r = np.interp(u, [0, .1, .8, 1], [R * .8, R, R * .75, R * .3])
        for k in range(strands):
            a = 2 * np.pi * (u * turns + k / strands); X = C + S * (np.sin(a) * r * .72)[:, None] + O * (np.sin(2 * a) * r * .42)[:, None]; Dk = unit(np.gradient(X, axis=0)); b = s.n; nk = 5
            for j in range(step + 1):
                s1 = unit(np.cross(Dk[j], O[j]))
                for q in range(nk): an = np.pi * (q / (nk - 1) - .5) * 1.25; nn = O[j] * np.cos(an) + s1 * np.sin(an); s.V.append(X[j] + nn * r[j] * .74); s.N.append(nn); s.U.append((col * .25 + .03 + .19 * q / (nk - 1), .10 + .75 * ((u[j] * turns * 1.0 + k * .37) % 1.) * 0 + .10 + .7 * abs(((j / 5. + k * .6) % 2) - 1))); s.C.append((.35 + .3 * np.cos(2 * a[j]), .45 + .55 * max(0, np.sin(2 * a[j]) * .5 + .5) * np.cos(an) ** .5 if abs(an) < 1.5 else .4))
            for j in range(step):
                for q in range(nk - 1):
                    a0 = b + j * nk + q; t2 = [(a0, a0 + 1, a0 + nk), (a0 + nk, a0 + 1, a0 + nk + 1)]; v = s.V; e = np.cross(v[a0 + 1] - v[a0], v[a0 + nk] - v[a0]) @ (s.N[a0] + s.N[a0 + 1])
                    if e < 0: t2 = [(y, x, z_) for x, y, z_ in t2]
                    s.T += t2; s.far += t2 if q in (1, 2) else []
            s.n += (step + 1) * nk
        return s
FACE = lambda x: np.abs(x[:, 0]) < .058
def fringe(low):                                                # locks over the forehead end above the eyes
    def f(x): x = x.copy(); k = FACE(x) & (x[:, 2] > .05) & (x[:, 1] < EYE + low); x[k, 1] = EYE + low; return x
    return f
def aside(x):                                                   # long hair frames a face, never hangs into it
    x = x.copy(); k = (x[:, 2] > .02) & (x[:, 1] < EYE + .055); lim = .066 + .012 * sm(.0, -.10, x[:, 1] - EYE); b = k & (np.abs(x[:, 0]) < lim); s = np.sign(x[:, 0] + 1e-9); x[b, 0] = (s * lim)[b]; x[k, 2] = np.minimum(x[k, 2], .070 - .3 * np.clip(EYE - x[k, 1], 0, .15)); return x
def style(name, sk):
    H = Head(sk, 11); r = H.rng; R = lambda gap, where=grows: roots(sk, r, gap, where); hl = lambda p: grows(p, -.004) * np.maximum(1 - grows(p, .010), (p[:, 2] > .036) * (p[:, 1] < EYE + .05))      # hl: the hairline, thin short locks
    top = lambda p: grows(p) * (p[:, 1] > EYE + .045)
    if name == 'crop': H.locks(R(.0125), .046, .0110, fwd, 3, .25, .15, .5, off=(.003, .007), shade=.60, jit=.3); H.locks(R(.0150), .050, .0100, fwd, 3, .32, .20, .45, off=(.006, .012), jit=.38, hug=.75); H.locks(R(.0085, hl), .026, .0058, fwd, 2, .35, .1, .3, off=(.002, .006), col=(2, 1), jit=.45)
    elif name == 'swept': H.locks(R(.0125), .080, .0118, back, 5, .25, .10, .75, off=(.003, .008), shade=.60, jit=.14); H.locks(R(.0165, top), .100, .0105, back, 5, .55, .10, .7, off=(.010, .020), jit=.22, hug=.65); H.locks(R(.0080, hl), .050, .0062, back, 4, .6, .05, .7, off=(.004, .014), col=(1, 2), jit=.25)
    elif name == 'mop': st = fringe(.020); H.locks(R(.0130), .092, .0130, radial, 4, .30, .30, .5, off=(.005, .010), shade=.60, stop=st, jit=.25); H.locks(R(.0170, top), .115, .0115, radial, 5, .50, .30, .45, off=(.012, .022), stop=st, jit=.45, wave=.004, hug=.6); H.locks(R(.0095, hl), .055, .0065, radial, 3, .4, .35, .4, off=(.004, .012), col=(2, 1), stop=st, jit=.5)
    elif name == 'parted': f = parted(.026); H.locks(R(.0125), .090, .0120, f, 5, .24, .25, .7, off=(.003, .009), shade=.60, stop=aside, jit=.12); H.locks(R(.0160, top), .115, .0105, f, 6, .40, .28, .6, off=(.010, .018), stop=aside, jit=.2, hug=.7); H.locks(R(.0080, hl), .045, .0060, f, 3, .3, .25, .6, off=(.003, .009), col=(1, 2), stop=aside, jit=.3)
    elif name == 'curls': H.locks(R(.0115), .038, .0130, radial, 3, .7, .10, .2, curl=.006, freq=1.7, off=(.005, .013), shade=.55, col=(3, 1), jit=.8, hug=.5); H.locks(R(.0140), .055, .0125, radial, 4, .65, .15, .2, curl=.008, freq=1.6, off=(.012, .023), col=(3, 1), jit=.75, hug=.55); H.locks(R(.0095, hl), .030, .0085, radial, 3, .6, .05, .2, curl=.005, freq=1.8, off=(.004, .012), col=(3,), jit=.8, hug=.4)
    elif name == 'tight': H.locks(R(.0080), .015, .0098, radial, 2, .5, .0, .1, off=(.002, .006), col=(3, 1), jit=1.0, hug=.5); H.locks(R(.0075, hl), .009, .0050, radial, 2, .5, .0, .1, off=(.002, .004), col=(3, 2), jit=1.2)
    elif name == 'thin': w = lambda p: grows(p) * (sm(.066, .036, p[:, 1] - EYE - .02 * sm(.0, -.08, p[:, 2]))); H.locks(R(.0105, w), .045, .0110, back, 3, .25, .22, .5, off=(.003, .010), jit=.25); H.locks(R(.0130, top), .115, .0085, back, 6, .08, .05, .9, off=(.0015, .0045), col=(1, 0, 2), jit=.05, hug=.97)
    elif name == 'wisps': w = lambda p: grows(p) * (sm(.056, .022, p[:, 1] - EYE - .02 * sm(.0, -.08, p[:, 2]))); H.locks(R(.0088, w), .050, .0115, radial, 4, .32, .22, .4, off=(.004, .015), col=(1, 2, 1), jit=.42, wave=.003, hug=.7)
    elif name in ('long', 'bob'):
        f = parted(.012 if name == 'long' else -.030); L = .36 if name == 'long' else .165; g = 8 if name == 'long' else 6; H.locks(R(.0170), L, .0175, f, g - 1, .22, .50, .55, off=(.003, .010), shade=.60, stop=aside, jit=.10, wave=.003, hug=.85); H.locks(R(.0185), L * 1.04, .0125, f, g, .36, .50, .45, off=(.011, .020), stop=aside, jit=.17, wave=.006, hug=.8); H.locks(R(.0085, hl), .070, .0062, f, 4, .3, .4, .6, off=(.004, .012), col=(1, 2), stop=aside, jit=.22)
    elif name in ('tail', 'braid', 'bun', 'sleek'):
        q = {'tail': (0, 1.735, -.086), 'braid': (.0, 1.610, -.088), 'bun': (0, 1.742, -.084), 'sleek': (0, 1.60, -.09)}[name]; f = over(q); up = lambda p: (p[:, 2] < -.036) | (p[:, 1] > EYE + .032 + 1.1 * np.clip(np.abs(p[:, 0]) - .040, 0, .03)); hl_ = lambda p: hl(p) * ((p[:, 2] < -.036) | (p[:, 1] > EYE + .050) & (np.abs(p[:, 0]) < .045)); g_ = lambda p: grows(p) * up(p); p1, p2 = R(.0125, g_), R(.0155, g_)
        def lens(p, k=1.): return np.maximum(np.linalg.norm(p - q, axis=1) * (1.05 + .30 * sm(-.02, .07, p[:, 2])) * k, .02)
        H.locks(p1, lens(p1), .0115, f, 5, .15, .0, .95, off=(.002, .006), shade=.62, jit=.06, hug=.95); H.locks(p2, lens(p2), .0100, f, 5, .28, .0, .9, off=(.006, .011), jit=.10, hug=.9); H.locks(R(.0100, hl_), .050, .0055, f, 3, .30, .05, .6, off=(.002, .008), col=(2, 1), jit=.28)
        q = np.array(q)
        if name == 'tail': p = q + [0, .004, .004] + r.normal(size=(40, 3)) * [.009, .008, .003]; H.locks(p, .30, .0135, lambda x, n: np.broadcast_to(np.array([0, -.3, -.6]), x.shape), 8, .55, .55, .12, off=(.014, .030), jit=.12, wave=.006, keep=3, hug=0.); core(H, q + [0, .002, -.012], .017)
        if name == 'braid': core(H, q + [0, .012, .012], .024); H.rope([q + [0, .022, .010], q + [.012, -.040, .006], [.052, 1.545, -.050], [.090, 1.530, .010], [.096, 1.490, .092], [.092, 1.40, .158], [.088, 1.27, .172], [.086, 1.12, .168]], .0260, 4.6, .02, step=44); p = np.array([.086, 1.125, .168]) + r.normal(size=(8, 3)) * .004; H.locks(p, .05, .008, lambda x, n: np.broadcast_to(np.array([0, -1., .05]), x.shape), 3, .1, .5, .3, off=(.004, .01), col=(1, 2), jit=.2)
        if name == 'bun':
            c = q + [0, .006, -.022]; core(H, c, .034); m = 30; a = r.uniform(0, 6.3, m); b = r.uniform(-1.0, 1.4, m); e = np.stack([np.cos(b) * np.cos(a), np.cos(b) * np.sin(a), -np.sin(b)], 1); ball(H, c, e, .037)
    elif name == 'under':                                       # what a cap or a headscarf leaves: a fringe, the sides, the nape
        w = lambda p: grows(p) * (p[:, 1] < EYE + .058 + .0 * p[:, 2]); st = fringe(.030); H.locks(R(.0105, w), .070, .0100, radial, 4, .22, .45, .4, off=(.003, .009), jit=.35, stop=st, wave=.003); H.locks(R(.016, w), .092, .0080, radial, 4, .35, .45, .35, off=(.008, .016), jit=.5, stop=st, wave=.006)
    elif name == 'undershort': w = lambda p: grows(p) * (p[:, 1] < EYE + .055); H.locks(R(.0115, w), .032, .0085, radial, 3, .30, .30, .4, off=(.003, .009), jit=.4)
    at = {'long': .012, 'bob': -.030, 'parted': .026}.get(name)
    if at is not None: near_ = lambda p: grows(p) * (np.abs(p[:, 0] - at) < .013) * (p[:, 1] > EYE + .05); H.locks(R(.0062, near_), .062, .0080, parted(at), 4, .06, .10, .9, off=(.001, .004), shade=.8, jit=.08, hug=.95)
    return H
def core(H, c, R):                                              # what is under it, dark
    b = H.n
    for j in range(7):
        for i in range(9): u, w = 2 * np.pi * i / 8, np.pi * j / 6; n = np.array([np.sin(w) * np.cos(u), np.cos(w), np.sin(w) * np.sin(u)]); H.V.append(c + n * R); H.N.append(n); H.U.append((.09 + .08 * i / 8, .12 + .4 * j / 6)); H.C.append((.4, .5))
    for j in range(6):
        for i in range(8): a = b + j * 9 + i; t = [(a, a + 9, a + 1), (a + 1, a + 9, a + 10)]; V = H.V; e = np.cross(V[a + 9] - V[a], V[a + 10] - V[a]) @ (H.N[a] + H.N[a + 10]); t = [(x, z, y) for x, y, z in t] if e < 0 else t; H.T += t; H.far += t
    H.n += 63
def ball(H, c, e, R):                                           # a bun: locks wound round a ball
    r = H.rng
    for i in range(len(e)):
        a0 = r.uniform(0, 6.3); tilt = r.uniform(-.9, .9); ax = unit(np.array([[tilt * .6, .35 * r.normal(), 1.]]))[0]; u = unit(np.cross(ax, [0, 1, 0])); v = np.cross(ax, u); seg = 6; h = r.uniform(-.8, .8); rr = np.sqrt(1 - h * h); b = H.n; tn = r.random(); cc = r.choice((0, 1)); rad = R * r.uniform(.92, 1.08)
        for j in range(seg + 1):
            t = a0 + 2.4 * j / seg; nn = ax * h + (u * np.cos(t) + v * np.sin(t)) * rr; s1 = unit(np.cross(-u * np.sin(t) + v * np.cos(t), nn))
            for q in (-1, 1): H.V.append(c + nn * rad + s1 * .0125 * q); H.N.append(unit(nn + s1 * .3 * q)); H.U.append((cc * .25 + .125 + .117 * q, .05 + .85 * j / seg)); H.C.append((tn, .55 + .45 * max(0., nn[1] * .5 + .5)))
        for j in range(seg):
            a = b + 2 * j; t2 = [(a, a + 1, a + 2), (a + 2, a + 1, a + 3)]; V = H.V
            if np.cross(V[a + 1] - V[a], V[a + 2] - V[a]) @ H.N[a] < 0: t2 = [(y, x, w_) for x, y, w_ in t2]
            H.T += t2; H.far += t2 if i % 2 == 0 else []
        H.n += 2 * seg + 2
def picture(S=512):                                             # four locks, root above, tip below
    K = 2; W = S * K; rng = np.random.default_rng(8); lum = np.zeros((W, W)); al = np.zeros((W, W)); cw = W // 4
    for c, (n, wide, conv, wob, curl, thick) in enumerate([(64, .40, .72, .03, 0, 3.4), (46, .40, .45, .06, 0, 3.0), (17, .36, .30, .10, 0, 2.6), (40, .24, .20, .05, .15, 3.4)]):
        for k in range(n):
            x0 = rng.uniform(-wide, wide); e = abs(x0) / wide; a, b = rng.uniform(0, .07), rng.uniform(.72, 1.) - .22 * e * (c != 1) - .30 * rng.random() ** 3; y = np.arange(int(a * W) + 1, int(b * W)); t = y / W; u = (t - a) / (b - a); ph = rng.uniform(0, 6.3, 2); cv = np.clip(conv + rng.normal() * .12, 0, .95); lean = .10 * (k % 3 - 1) * (c == 1); x = x0 * (1 - cv * u ** 1.6) + lean * u ** 2 + wob * np.sin(ph[0] + 3.2 * t) * t + curl * np.sin(ph[1] * .25 + t * 19.) * np.minimum(t * 5, 1)
            px = (c + .5 + x) * cw; th = thick * K * .5 * (np.minimum(u * 12 + .35, 1) * np.clip((1 - u) * 7, .42, 1)); tone = rng.uniform(.30, 1.) * (1 - .35 * (k < n * .4)) 
            for d in range(-5 * K, 5 * K + 1):
                q = np.round(px + d).astype(int); ok = (np.abs(q - px) <= th) & (q >= c * cw + 2) & (q < (c + 1) * cw - 2); s = 1 - np.abs(q - px) / (th + .5); lum[y[ok], q[ok]] = (tone * (.55 + .45 * s) * (.80 + .20 * np.sin(u * 7 + ph[0])))[ok]; al[y[ok], q[ok]] = 1
    a = np.asarray(Image.fromarray((al * 255).astype(np.uint8)).resize((S, S), Image.BOX)) / 255; l = np.asarray(Image.fromarray((lum * al * 255).astype(np.uint8)).resize((S, S), Image.BOX)) / 255 / np.maximum(a, .05); m = a > .1; g = l.copy()
    for _ in range(24):                                          # colour runs on beyond the strands, or small pictures get dark edges
        q = np.pad(np.where(m, g, 0), 1); w = np.pad(m.astype(float), 1); s_ = sum(q[1 + i:S + 1 + i, 1 + j:S + 1 + j] for i in (-1, 0, 1) for j in (-1, 0, 1)); n_ = sum(w[1 + i:S + 1 + i, 1 + j:S + 1 + j] for i in (-1, 0, 1) for j in (-1, 0, 1)); g = np.where(m, g, s_ / np.maximum(n_, 1)); m = m | (n_ > 0)
    g = np.where(m, g, .5).clip(0, 1); im = (np.stack([g, g, g, a], -1) * 255 + .5).astype(np.uint8); b = io.BytesIO(); Image.fromarray(im, 'RGBA').save(b, 'WEBP', quality=80, alpha_quality=85, method=6, exact=True); Image.fromarray(im, 'RGBA').save(OUT + '/hair.png'); return b.getvalue()
blob, meta = bytearray(), {}
def put(b): at = len(blob); blob.extend(b); blob.extend(b'\0' * (-len(blob) % 4)); return [at, len(b)]
def f4(a): return (np.round(np.asarray(a) * 8192) / 8192).astype('<f4').tobytes()
pic = put(picture()); SK = {'man': Skull(z['man']), 'woman': Skull(z['woman'])}
STYLES = ['crop', 'swept', 'mop', 'parted', 'curls', 'tight', 'thin', 'wisps', 'long', 'bob', 'tail', 'braid', 'bun', 'sleek', 'under', 'undershort']; TWO = ('long', 'bob', 'tail', 'under', 'mop')
# laid on the man's skull; the woman's is the same with another size, so her locks are his, moved as her skull is to his
nm, nw = SK['man'], SK['woman']
for name in STYLES:
    H = style(name, nm); V, N, U, C, T, T2 = (np.array(a) for a in (H.V, H.N, H.U, H.C, H.T, H.far)); i = np.argmin(((V[:, None] - nm.p[None]) ** 2).sum(-1), 1); d = ((V[:, None] - nm.p[None]) ** 2).sum(-1); k = np.argpartition(d, 6, 1)[:, :6]; w = 1 / (np.take_along_axis(d, k, 1) + 1e-5); w /= w.sum(1, keepdims=True); Vw = V + ((nw.p - nm.p)[k] * w[..., None]).sum(1)
    if name in TWO:                                             # only what hangs free is seen from behind
        VV = np.asarray(H.V); fr = lambda t: t[(VV[t][:, :, 1].min(1) < EYE - .035) | (VV[t][:, :, 2].min(1) < -.105)]; T = np.concatenate([T, fr(T)[:, ::-1]]); T2 = np.concatenate([T2, fr(T2)[:, ::-1]])
    meta[name] = {'n': len(V), 'pic': pic, 'uv': put(U.astype('<f4').tobytes()), 'near': put(T[:, ::-1].astype('<i4').tobytes()), 'far': put(T2[:, ::-1].astype('<i4').tobytes()), 'tuft': put((np.clip(C, 0, 1) * 255).astype(np.uint8).tobytes())}
    for g, v in (('man', V), ('woman', Vw)): meta[name][g] = put(f4(v)); meta[name][g + 'n'] = put(np.clip(np.round(N * 127), -127, 127).astype('i1').tobytes())
    print(name, 'locks', len(H.C), 'triangles', len(T), len(T2), 'corners', len(V), 'low', V[:, 1].min().round(3), flush=True)
# ---- where a beard grows: triangles of the skin (corners of people.bin) and how much of one each corner has
strip = Image.open(OUT + '/skin.bin').convert('RGBA'); S = strip.width; mask = np.asarray(strip.crop((0, S * 4, S, S * 5)).getchannel('R').resize((128, 128), Image.BOX)) / 255; P0, N0, uv, near, prt = z['P0'], z['N0'], z['uv'], z['near'], z['prt']
bw = mask[(uv[:, 1] * 128).astype(int).clip(0, 127), (uv[:, 0] * 128).astype(int).clip(0, 127)] * np.isin(prt, [0]) * (P0[:, 2] > .012) * (P0[:, 1] < 1.672); nose = np.linalg.norm((P0 - [0, 1.662, .140]) * [1, .80, .7], axis=1); bw = np.clip(bw / .62, 0, 1) * np.clip((nose - .020) / .012, 0, 1); bt = near[(bw[near].max(1) > .25) & (bw[near].mean(1) > .18)]; was = len(bt); bt = simplify([P0 * 10], bt, bt, 440, np.ones(len(P0)))[0]; print('beard triangles', was, '->', len(bt)); meta['beard'] = {'tri': put(bt[:, ::-1].astype('<i4').tobytes()), 'much': put(np.round(bw * 255).astype(np.uint8).tobytes())}
h = json.dumps(meta, separators=(',', ':')).encode(); h += b' ' * (-(len(h) + 4) % 4); raw = len(h).to_bytes(4, 'little') + h + bytes(blob); c = gzip.compress(raw, 9); open(OUT + '/hair.bin', 'wb').write(c); print('hair.bin', len(c))
