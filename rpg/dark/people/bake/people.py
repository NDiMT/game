#!/usr/bin/env python3
# python3 -B people.py <folder with the unpacked downloads> <out folder>  -> people.bin (corners, shapes, triangles, bones), face.bin (what a face can do), and cache.npz for skins.py
# Everybody shares one net of corners; a person = body + face + age, added up in person.gd. Far figures use fewer triangles over the same corners.
import sys, json, os, gzip
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import mh, shape, pose
from simp import simplify
DL, OUT = sys.argv[1], sys.argv[2]; D = mh.Data(DL); os.makedirs(OUT, exist_ok=True)
f, t = D.f, D.t
# islands of the picture: which piece of skin a face belongs to
par = np.arange(len(D.uv))
def root(a):
    while par[a] != a: par[a] = par[par[a]]; a = par[a]
    return a
for q in t:
    for x in q[1:]: par[root(x)] = root(q[0])
isl = np.array([root(a) for a in t[:, 0]]); um = D.uv[t].mean(1)
def island(u, v): return isl == isl[np.argmin(((um - (u, v)) ** 2).sum(1))]
HEAD, BODY, MOUTH = island(.90, .48), island(.38, .6), island(.84, .08); SOCK = island(.045, .59) | island(.118, .59); HANDS = island(.46, .1) | island(.66, .1); FEET = island(.1, .09) | island(.28, .09)
body = {g: D.v + D.mix(w) for g, w in (('man', shape.MAN), ('woman', shape.WOMAN))}; old = {'man': D.v + D.mix(shape.OLD_M), 'woman': D.v + D.mix(shape.OLD_W)}
bb, bk = pose.weights(D)
def rig(v, how='rest'):
    F, tw = pose.frames(D, v); return pose.place(pose.fingers(D, v, how), bb, bk, F, tw)
R = {g: rig(v) for g, v in body.items()}; fist = {g: rig(v, 'fist') - R[g] for g, v in body.items()}
for g in R: print(g, 'top', R[g][:13380, 1].max().round(3), 'low', R[g][:13380, 1].min().round(3), 'wide', R[g][:13380, 0].max().round(3))
def head_delta(g, v):                                            # another head on the same neck: only the head's own frame, so that a stoop does not count
    F, tw = pose.frames(D, v); a = pose.place(v, bb, bk, F, tw); return a - rig_flat[g]
rig_flat = {g: pose.place(v, bb, bk, *pose.frames(D, v)) for g, v in body.items()}
hw = np.where(bb[:, 0] == 2, bk, np.where(bb[:, 1] == 2, 1 - bk, 0.))[:, None]      # how much of a corner is head
scale = {g: 1.80 / np.ptp(body[g][:13380, 1]) for g in body}
faces = {g: [D.mix(q['w']) * scale[g] * hw * shape.PUSH for q in shape.FACES[g]] for g in body}
age = {}
for g in body:                                                   # the old head laid over the young one by its eyes and neck
    a, b = old[g], body[g]; k = scale[g]; e = D.joint(a, 'eye.L____head') + D.joint(a, 'eye.R____head') - D.joint(b, 'eye.L____head') - D.joint(b, 'eye.R____head'); n = D.joint(a, 'head____head') - D.joint(b, 'head____head'); up = np.clip((b[:, 1] - D.joint(b, 'head____head')[1]) / 1.0, 0, 1)[:, None]
    fr = np.clip((b[:, 1] - D.joint(b, 'neck01____head')[1]) / (D.joint(b, 'head____head')[1] - D.joint(b, 'neck01____head')[1]), 0, 1)[:, None]; age[g] = (a - b - (n * (1 - up) + e / 2 * up)) * k * hw * fr + D.mix({'head/head-age': .8, 'eyes/@-eye-bag': .5, 'mouth/mouth-laugh-lines': -.5}) * k * hw
chan = {g: [D.mix({shape.E + k: a for k, a in w.items()}) * scale[g] * hw for _, w in shape.CHANNELS] for g in body}

# ---- what is kept: head, neck and collar, lower arms, hands, shins, feet. Cloth covers the rest always, so nobody has it.
H = R['man']; fc = H[f].mean(1); own = bb[f, 0]
collar = BODY & (fc[:, 1] > 1.33) & (abs(fc[:, 0]) < .15); fore = BODY & np.isin(own, [5, 8]).any(1); shin = BODY & np.isin(own, [11, 14]).any(1)
PART = np.full(len(f), -1); PART[HEAD | (BODY & (fc[:, 1] > 1.46) & (abs(fc[:, 0]) < .12))] = 0; PART[collar & (PART < 0)] = 1; PART[MOUTH] = 2; PART[fore | HANDS] = 3; PART[shin | FEET] = 4
W = {g: R[g] for g in R}; young = [R['man'], R['woman'], R['man'] + age['man'], R['woman'] + faces['woman'][5], R['man'] + faces['man'][2], R['man'] + chan['man'][8] + chan['man'][0] + chan['man'][1], R['man'] + chan['man'][11]]
eye = (D.joint(body['man'], 'eye.L____head') * [0, 1, 1]); 
def cost():
    c = np.ones(len(D.v)); p = body['man']; e = D.joint(p, 'eye.L____head'); q = p * [1, 1, 1]; q[:, 0] = abs(q[:, 0]); d = np.linalg.norm(q - e, axis=1); m = np.array([0, D.joint(p, 'oris01____head')[1], D.joint(p, 'oris01____head')[2]])
    front = np.clip((p[:, 2] - .6) / .5, 0, 1) * (p[:, 1] > e[1] - 1.6); c += 5 * front + 60 * np.exp(-(d / .30) ** 2); dm = np.linalg.norm((p - m) * [.8, 1.3, 1], axis=1); c += 40 * np.exp(-(dm / .32) ** 2); no = np.array([0, (e[1] + m[1]) / 2, m[2]]); c += 12 * np.exp(-(np.linalg.norm(p - no, axis=1) / .3) ** 2); return c
C = cost(); C[(D.w[:, [i for i, n in enumerate(D.bones) if n.startswith(('finger', 'metacarpal', 'wrist'))]].sum(1) > .3)] = 2.2
GOAL = {0: (4300, 1150), 1: (150, 40), 2: (120, 24), 3: (1500, 300), 4: (700, 160)}
def tris(m):
    out, wo = [], []
    for q, u in zip(f[m], t[m]):
        out += [(q[0], q[1], q[2])] + ([(q[0], q[2], q[3])] if q[3] != q[2] and q[3] != q[0] else []); wo += [(u[0], u[1], u[2])] + ([(u[0], u[2], u[3])] if q[3] != q[2] and q[3] != q[0] else [])
    return np.array(out), np.array(wo)
near, far = {}, {}
for p, (a, b) in GOAL.items():
    T, U = tris(PART == p); S = np.stack([y[:, :] for y in young]); c = C.copy()
    if p == 2: c[:] = 1
    T1, U1 = simplify(S * 10, T, U, a, c); T2, U2 = simplify(S[:4] * 10, T1.copy(), U1.copy(), b, np.sqrt(c)); near[p] = (T1, U1); far[p] = (T2, U2); print('part', p, len(T), '->', len(T1), len(T2), flush=True)

# ---- things that are not in the net: eyeballs, lashes, teeth, the middles of the eyes. A function of the shape, so they go along with every one of them.
EYE, LASH, TOOTH, GUM = 5, 6, 7, 8
from collections import Counter
def rim(T):                                                      # the edges of the lids: [left, right] -> corners from the nose outwards over the top
    e = Counter(tuple(sorted((q[j], q[(j + 1) % 3]))) for q in T for j in range(3)); c = [x for x, n in e.items() if n == 1]; at = {int(a) for x in c for a in x}; p = body['man']; out = []
    for S in 'LR':
        m = D.joint(p, f'eye.{S}____head'); l = [a for a in at if np.linalg.norm(p[a] - m) < .33]; l.sort(key=lambda a: abs(p[a, 0])); i, o = p[l[0]], p[l[-1]]
        up = [a for a in l if p[a, 1] >= i[1] + (o[1] - i[1]) * (abs(p[a, 0]) - abs(i[0])) / (abs(o[0]) - abs(i[0])) - .012]; out.append(sorted(up, key=lambda a: abs(p[a, 0]))); print('rim', S, len(l), 'upper', len(out[-1]))
    return out
RIM = rim(near[0][0]); eyep = D.ara + 'proxies/eyes_low-poly.pack'; tp = D.ara + 'proxies/teeth_teeth_base.pack'
tb = mh.proxy(tp, body['man'])['v']; mid = (tb[:, 1].min() + tb[:, 1].max()) / 2; zc = tb[:, 2].min(); ang = np.degrees(np.arctan2(tb[:, 0], tb[:, 2] - zc)); rad = np.hypot(tb[:, 0], tb[:, 2] - zc)
def arc(up):                                                    # the front of a row of teeth: [gum, edge] by angle
    m = (tb[:, 1] > mid) if up else (tb[:, 1] <= mid); out = []
    for a in np.linspace(-62, 62, 13):
        k = np.where(m & (abs(ang - a) < 5.5))[0]; k = k[rad[k] > rad[k].max() - .035]; out.append((k[np.argmax(tb[k, 1])], k[np.argmin(tb[k, 1])]) if up else (k[np.argmin(tb[k, 1])], k[np.argmax(tb[k, 1])]))
    return np.array(out)
ARC = [arc(True), arc(False)]
RING = np.radians([0, 9, 19, 30, 43, 58, 76]); SEG = 12
def ext(v, long=.075):                                          # -> places in decimetres; the last two are the middles of the eyes
    P = []; q = mh.proxy(eyep, v)['v']; c = [D.joint(v, f'eye.{S}____head') for S in 'LR']
    for k in range(2):
        h = q[q[:, 0] > 0] if k == 0 else q[q[:, 0] < 0]; r = np.percentile(np.linalg.norm(h - c[k], axis=1), 60)
        P.append(c[k] + [0, 0, r]); P += [c[k] + r * np.array([np.sin(a) * np.cos(b), np.sin(a) * np.sin(b), np.cos(a)]) for a in RING[1:] for b in np.arange(SEG) * 2 * np.pi / SEG]
    for k in range(2):
        for j, a in enumerate(RIM[k]):
            u = j / (len(RIM[k]) - 1); d = pose.unit((v[a] - c[k]) * [1.0, .55, 1.3] + [0, .16, .04]); l = long * (.55 + .55 * np.sin(np.pi * min(1, u * .75 + .22))) if 0 < u else long * .4; P += [v[a] + d * .004, v[a] + d * l + [0, l * .35, 0]]
    t = mh.proxy(tp, v)['v']
    for A, gum, edge in zip(ARC, (.02, -.012 - (.035 if long < .08 else 0)), (.030, -.02)): P += [t[x] * [.94, 1, 1] + [0, gum if j == 0 else edge, -.004] for r in A for j, x in enumerate(r)]      # well behind the lips, the upper row a little up and the lower down: a glimpse of teeth, never a bar
    return np.array(P + c)
et, ep = [], []
for k in range(2):
    o = k * (1 + SEG * 6)
    for b in range(SEG): et.append((o, o + 1 + b, o + 1 + (b + 1) % SEG)); ep.append(EYE)
    for r in range(5):
        for b in range(SEG): x, y = o + 1 + r * SEG + b, o + 1 + r * SEG + (b + 1) % SEG; et += [(x, x + SEG, y), (y, x + SEG, y + SEG)]; ep += [EYE] * 2
o = 2 * (1 + SEG * 6); luv = {}
for k in range(2):
    n = len(RIM[k])
    for j in range(n): luv[o + 2 * j] = (j / (n - 1), 0); luv[o + 2 * j + 1] = (j / (n - 1), 1)
    for j in range(n - 1):
        a, b, c, d = o + 2 * j, o + 2 * j + 1, o + 2 * j + 2, o + 2 * j + 3; q = [(a, b, c), (c, b, d)]; q += [(y, x, z) for x, y, z in q]; et += q; ep += [LASH] * 4
    o += 2 * n
for k in range(2):
    for j in range(12):
        a, b, c, d = o + 2 * j, o + 2 * j + 1, o + 2 * j + 2, o + 2 * j + 3; q = [(a, b, c), (c, b, d)]; q = q if k == 0 else [(y, x, z) for x, y, z in q]; et += q; ep += [TOOTH] * 2
    for j in range(13): luv[o + 2 * j] = (j / 12, 0); luv[o + 2 * j + 1] = (j / 12, 1)
    o += 26
et = np.array(et); ep = np.array(ep)
if True:                                                        # which way round: outwards, away from the middle of the head
    P = ext(body['man'])
def hp(g, e): F, _ = pose.frames(D, body[g]); R0, s, a, A = F[2][:4]; return (e - a) * s + A
XB = {g: hp(g, ext(body[g], .070 if g == 'man' else .095)) for g in body}
def dx(g, d): return (ext(body[g] + d, .070 if g == 'man' else .095) - ext(body[g], .070 if g == 'man' else .095)) * scale[g]
XF = {g: [dx(g, D.mix(q['w']) * shape.PUSH) for q in shape.FACES[g]] for g in body}; XA = {g: dx(g, age[g] / scale[g]) for g in body}; XC = []
for n, w in shape.CHANNELS:
    d = dx('man', D.mix({shape.E + k: a for k, a in w.items()})); o = 2 * (1 + SEG * 6); d[:o] = 0
    if n.startswith('blink'):                                   # lashes look down when the lid is shut
        for k in range(2):
            m = len(RIM[k])
            if (n == 'blinkl') == (k == 0): d[o + 1:o + 2 * m:2] += np.array([0, -.0075, .0005])
            o += 2 * m
    XC.append(d)

# ---- one list of corners: first all that belongs to the head, so that only those need a place in the picture of what a face can do
order = [0, 2, 1, 3, 4]; corner = {}; src, wed, prt = [], [], []
def idx(T, U, p):
    out = np.zeros_like(T)
    for i in range(len(T)):
        for j in range(3):
            k = (int(T[i, j]), int(U[i, j]))
            if k not in corner: corner[k] = len(src); src.append(k[0]); wed.append(k[1]); prt.append(p)
            out[i, j] = corner[k]
    return out
NEAR, FAR = {}, {}
for p in (0, 2): NEAR[p] = idx(*near[p], p)
nx = len(src); src += [-1 - i for i in range(len(XB['man']))]; wed += [-1] * len(XB['man']); xp = np.full(len(XB['man']), EYE)
for t3, p in zip(et, ep): xp[t3] = p
prt += list(xp); NEAR['x'] = et + nx; heads = len(src)
for p in (1, 3, 4): NEAR[p] = idx(*near[p], p)
for p in GOAL: FAR[p] = idx(*far[p], p)
keep = ep == EYE; fe = et[keep]; FAR['x'] = np.array([q for i, q in enumerate(et.tolist()) if ep[i] == EYE and i % 1 == 0]) + nx
src = np.array(src); wed = np.array(wed); prt = np.array(prt); n = len(src); isx = src < 0; ix = -1 - src[isx]
print('corners', n, 'of the head', heads, {k: (len(NEAR[k]), len(FAR[k])) for k in NEAR})
def full(a, x): o = a[np.maximum(src, 0)].copy(); o[isx] = x[ix]; return o
def norms(P, tr):
    m = np.cross(P[tr[:, 1]] - P[tr[:, 0]], P[tr[:, 2]] - P[tr[:, 0]]); N = np.zeros_like(P); s = {}
    for j in range(3): np.add.at(N, tr[:, j], m)
    key = np.where(isx, n + np.arange(n), src); A = np.zeros((key.max() + 1, 3)); np.add.at(A, key, N); return pose.unit(A[key])
alln = np.concatenate([NEAR[k] for k in NEAR]); P0 = full(R['man'], XB['man']); N0 = norms(P0, alln)
# a face's own doings: moved places and turned normals, 8 bits, 256 wide
SP, SN = .036, 1.0; pic = np.full((512, 256, 4), 128, np.uint8); per = 2 * heads
rows = int(np.ceil(heads / 256)); assert rows * 32 <= 512, rows
for c in range(16):
    d = full(chan['man'][c], XC[c]); d[heads:] = 0; d[heads - 54:heads - 2] = 0                      # teeth stay with the skull; the lower row goes with the jaw, about the ear, as one piece
    if shape.CHANNELS[c][0] == 'open': q = P0[heads - 28:heads - 2] - [0, 1.655, 0]; a = .27; d[heads - 28:heads - 2] = np.stack([q[:, 0], q[:, 1] * np.cos(a) - q[:, 2] * np.sin(a), q[:, 1] * np.sin(a) + q[:, 2] * np.cos(a)], 1) - q
    Nn = norms(P0 + d, alln) - N0; Nn[(abs(d).max(1) < 1e-6) & (abs(Nn).max(1) < .02)] = 0; print(shape.CHANNELS[c][0], abs(d).max().round(4), end=' ')
    for k, (a, s) in enumerate(((d, SP), (Nn, SN))):
        q = np.clip(np.round(a[:heads] / s * 127), -127, 127) + 128; r0 = (c * 2 + k) * rows; i = np.arange(heads); pic[r0 + i // 256, i % 256, :3] = q
        pic[r0:r0 + rows, :, 3] = 255
print()
open(OUT + '/face.bin', 'wb').write(gzip.compress(pic[:rows * 32].tobytes(), 9))
# ---- the picture places: head rotated upright and spread, the rest beside it (skins.py paints by the same table)
import atlas
uv = np.zeros((n, 2)); isl_of = {}
for i in range(n):
    if not isx[i]: uv[i] = D.uv[wed[i]]
sidex = np.where(isx, 0, P0[:, 0]); uv = atlas.place(uv, prt, sidex, wed, isx)
for i, l in enumerate(ix): uv[np.where(isx)[0][i]] = luv.get(l, (0, 0))
twin = {}; pairs = []
for i in range(n):
    if isx[i]: continue
    k = int(src[i])
    if k in twin: pairs.append((twin[k], i))
    else: twin[k] = i
# hands: closed fist as a shape of its own
def q(a): return np.round(a * 16384) / 16384
blob, table = bytearray(), {}
def put(name, a, t): b = np.ascontiguousarray(a).astype(t).tobytes(); table[name] = [len(blob), len(b)]; blob.extend(b); blob.extend(b'\0' * (-len(blob) % 4))
nh = heads
for g in body:
    put(g, q(full(R[g], XB[g])), '<f4'); put(g + '_fist', q(full(fist[g], XB[g] * 0)), '<f4'); put(g + '_age', q(full(age[g], XA[g]))[:nh], '<f4')
    for i in range(8): put(f'{g}_{i}', q(full(faces[g][i], XF[g][i]))[:nh], '<f4')
put('uv', uv, '<f4'); w = bk[np.maximum(src, 0)]; b = bb[np.maximum(src, 0)].copy(); b[isx] = (2, 2); w = np.where(isx, 1., w); ids = prt.copy()
side = np.where(sidex > 0, 1, 0); xs = np.where(isx)[0]
for i in xs: side[i] = 1 if P0[i, 0] > 0 else 0
side[heads - 54:heads - 28] = 0; side[heads - 28:heads - 2] = 1      # of teeth: which row
put('c0', np.stack([ids, side, b[:, 0], b[:, 1]], 1), 'u1'); put('w', np.round(w * 255), 'u1'); put('pairs', np.array(pairs), '<i4')
for k, t3 in NEAR.items(): put(f'near_{k}', t3[:, ::-1], '<i4')
for k, t3 in FAR.items(): put(f'far_{k}', t3[:, ::-1], '<i4')
crown = {}
for g in body:                                                   # the skull's box in every face, to lay hair on it; and the box of the face
    def box(P): m = (HEAD_v & (P[:, 1] > 1.70 - .0)); return m
    crown[g] = []
sk = np.unique(f[HEAD]); hv = D.joint(body['man'], 'eye.L____head')
def skull(P): v = P[sk]; e = v[:, 1] > np.percentile(v[:, 1], 45); u = v[e]; return [float(x) for x in np.round([np.ptp(u[:, 0]) / 2, u[:, 1].max(), u[:, 2].min(), u[:, 2].max()], 4)]
for g in body: crown[g] = [skull(R[g])] + [skull(R[g] + d) for d in faces[g]] + [skull(R[g] + age[g])]
hd = {'n': n, 'heads': nh, 'rows': rows, 'reach': SP, 'table': table, 'bones': [[b[0], b[1], *b[2]] for b in pose.BONES], 'eyes': [int(heads - 2), int(heads - 1)], 'names': {g: [q_['name'] for q_ in shape.FACES[g]] for g in body}, 'skull': crown}
h = json.dumps(hd, separators=(',', ':')).encode(); h += b' ' * (-(len(h) + 4) % 4); raw = len(h).to_bytes(4, 'little') + h + bytes(blob); z = gzip.compress(raw, 9); open(OUT + '/people.bin', 'wb').write(z); print('people.bin', len(raw), len(z), 'face.bin', os.path.getsize(OUT + '/face.bin'))
np.savez_compressed(OUT + '/cache.npz', src=src, wed=wed, prt=prt, uv=uv, P0=P0, N0=N0, near=alln, man=R['man'], woman=R['woman'], age_man=age['man'], part=PART, body_man=body['man'], body_woman=body['woman'], ext=ext(body['man']), et=et, ep=ep, rim0=np.array(RIM[0]), rim1=np.array(RIM[1]), scale=scale['man'], scale_w=scale['woman'], faces_man=np.array(faces['man']), faces_woman=np.array(faces['woman']))
