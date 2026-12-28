#!/usr/bin/env python3
# python3 -B hair.py <downloads> <work folder>  -> hair.bin: each head of hair laid on both bodies, fewer triangles, its picture (R how light a strand is, A where it is)
import sys, os, io, json, gzip, subprocess
import numpy as np
from PIL import Image
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import mh, pose
from simp import simplify
DL, OUT = sys.argv[1:3]; ONLY = sys.argv[3].split(',') if len(sys.argv) > 3 else None; D = mh.Data(DL); z = np.load(OUT + '/cache.npz'); TX = D.ara + 'textures/'
# name: file, triangles near, far, picture size
STYLES = {'crop': ('short01', 1050, 360, 512), 'swept': ('short02', 1050, 360, 512), 'mop': ('short03', 1300, 400, 512), 'parted': ('culturalibre_hair_02', 1050, 360, 512), 'curls': ('afro01', 1300, 420, 512),
          'long': ('long01', 1300, 420, 512), 'bob': ('bob01', 1300, 420, 512), 'tail': ('ponytail01', 1800, 420, 512), 'braid': ('braid01', 1700, 420, 512), 'bun': ('rehmanpolanski_hair_bun_brown', 1800, 420, 512), 'sleek': ('culturalibre_hair_01', 1600, 420, 512)}
body = {'man': z['body_man'], 'woman': z['body_woman']}; fr = {}
for g in body: F, _ = pose.frames(D, body[g]); fr[g] = F[2]
def rig(g, v): _, s, a, A = fr[g][:4]; return (v - a) * s + A
def tri(f, t):
    T, U = [], []
    for q, u in zip(f, t):
        T.append(q[:3]); U.append(u[:3])
        if q[3] != q[2] and q[3] != q[0]: T.append(q[[0, 2, 3]]); U.append(u[[0, 2, 3]])
    return np.array(T), np.array(U)
blob, meta = bytearray(), {}
def put(b): at = len(blob); blob.extend(b); blob.extend(b'\0' * (-len(blob) % 4)); return [at, len(b)]
def f4(a): return (np.round(np.asarray(a) * 8192) / 8192).astype('<f4').tobytes()
part = z['part']; f = D.f; HT = np.array([[q[a] for a in s] for q, p in zip(f, part) if p in (0, 1) for s in ((0, 1, 2), (0, 2, 3))])
for name, (file, near, far, size) in STYLES.items():
    if ONLY and name not in ONLY: continue
    P = {g: mh.proxy(D.ara + f'proxies/hair_{file}.pack', body[g]) for g in body}; q = P['man']; T, U = tri(q['f'], q['t']); V = {g: rig(g, P[g]['v']) for g in P}; n = len(V['man'])
    # loose cards: which corner hangs together with which
    par = np.arange(n)
    def root(a):
        while par[a] != a: par[a] = par[par[a]]; a = par[a]
        return a
    for t in T: par[root(t[1])] = root(t[0]); par[root(t[2])] = root(t[0])
    card = np.array([root(a) for a in range(n)]); T1, U1 = simplify([V['man'] * 10, V['woman'] * 10], T, U, near, np.ones(n)); T2, U2 = simplify([V['man'] * 10], T1.copy(), U1.copy(), far, np.ones(n))
    key, src, wed = {}, [], []
    def idx(T, U):
        o = np.zeros_like(T)
        for i in range(len(T)):
            for j in range(3):
                k = (int(T[i, j]), int(U[i, j]))
                if k not in key: key[k] = len(src); src.append(k[0]); wed.append(k[1])
                o[i, j] = key[k]
        return o
    I1, I2 = idx(T1, U1), idx(T2, U2); src_, wed_ = np.array(src), np.array(wed); uv = P['man']['uv'][wed_].copy(); uv[:, 1] = 1 - uv[:, 1]
    im = Image.open(TX + f'hair_{file}' + ('_dye' if os.path.exists(TX + f'hair_{file}_dye.png') else '') + ('.png' if os.path.exists(TX + f'hair_{file}.png') else '.jpg')); im = im.convert('RGBA'); used = uv - np.floor(uv); w = np.array(im.resize((size, size), Image.LANCZOS)).astype(float) / 255
    al = w[..., 3]; lum = w[..., :3].mean(-1); m = al > .4; lo, hi = np.percentile(lum[m], [4, 97]); lum = np.clip((lum - lo) / (hi - lo + 1e-6), 0, 1) ** .9
    al = np.clip((al - .30) * 1.6 + .30, 0, 1); lum = np.where(m, lum, np.median(lum[m])); pic = np.stack([lum, lum, lum, al], -1); b = io.BytesIO(); Image.fromarray((pic * 255).astype(np.uint8), 'RGBA').save(b, 'WEBP', quality=72, alpha_quality=70, method=6, exact=True)
    sets = {}
    for g in V:
        v = V[g][src_]; nr = np.zeros((n, 3)); vv = V[g]; mm = np.cross(vv[T1[:, 1]] - vv[T1[:, 0]], vv[T1[:, 2]] - vv[T1[:, 0]]); c = vv[T1].mean(1) - np.array([0, 1.66, .01]); fl = (mm * c).sum(1) < 0; mm[fl] *= -1
        for j in range(3): np.add.at(nr, T1[:, j], mm)
        nr = pose.unit(nr)[src_]; rd = pose.unit((v - np.array([0, 1.64, .005])) * [1, .8, 1]); nn = pose.unit(nr * .55 + rd * .75)       # the light falls on the head of hair, not on each card
        sets[g] = (v, nn)
    v, nn = sets['man']; solid = np.concatenate([V['man'][T1], z['man'][HT]]).astype('<f4'); pt = np.concatenate([v + nn * .002, nn], 1).astype('<f4'); open(OUT + '/h.in', 'wb').write(np.array([len(solid), len(pt)], '<i4').tobytes() + solid.tobytes() + pt.tobytes()); subprocess.run([OUT + '/ao', OUT + '/h.in', '128', '.05', OUT + '/h.out'], check=True); ao = np.fromfile(OUT + '/h.out', '<f4')
    rng = np.random.default_rng(3); tone = rng.random(n)[card[src_]]; tuft = np.stack([tone * 255, np.clip(ao * 1.35, 0, 1) * 255], 1).astype(np.uint8)
    meta[name] = {'n': len(src_), 'pic': put(b.getvalue()), 'uv': put(uv.astype('<f4').tobytes()), 'near': put(I1.astype('<i4').tobytes()), 'far': put(I2.astype('<i4').tobytes()), 'tuft': put(tuft.tobytes()), 'low': round(float(v[:, 1].min()), 3)}
    for g in sets: meta[name][g] = put(f4(sets[g][0])); meta[name][g + 'n'] = put(np.clip(np.round(sets[g][1] * 127), -127, 127).astype('i1').tobytes())
    print(name, 'triangles', len(T), '->', len(I1), len(I2), 'corners', len(src_), 'picture', len(b.getvalue()), 'uv', uv.min(0).round(2), uv.max(0).round(2), 'low', v[:, 1].min().round(2), flush=True)
# ---- (one channel alone: PIL multiplies colours by alpha when it makes them small) where a beard grows: triangles of the skin (corners of people.bin) and how much of one each corner has
strip = Image.open(OUT + '/skin.bin').convert('RGBA'); S = strip.width; mask = np.asarray(strip.crop((0, S * 4, S, S * 5)).getchannel('R').resize((128, 128), Image.BOX)) / 255; P0, N0, uv, near, prt = z['P0'], z['N0'], z['uv'], z['near'], z['prt']
bw = mask[(uv[:, 1] * 128).astype(int).clip(0, 127), (uv[:, 0] * 128).astype(int).clip(0, 127)] * np.isin(prt, [0]) * (P0[:, 2] > .012) * (P0[:, 1] < 1.672); nose = np.linalg.norm((P0 - [0, 1.662, .140]) * [1, .80, .7], axis=1); bw = np.clip(bw / .62, 0, 1) * np.clip((nose - .020) / .012, 0, 1); bt = near[(bw[near].max(1) > .25) & (bw[near].mean(1) > .18)]; was = len(bt); bt = simplify([P0 * 10], bt, bt, 440, np.ones(len(P0)))[0]; print('beard triangles', was, '->', len(bt)); meta['beard'] = {'tri': put(bt[:, ::-1].astype('<i4').tobytes()), 'much': put(np.round(bw * 255).astype(np.uint8).tobytes())}
h = json.dumps(meta, separators=(',', ':')).encode(); h += b' ' * (-(len(h) + 4) % 4); raw = len(h).to_bytes(4, 'little') + h + bytes(blob); c = gzip.compress(raw, 9); open(OUT + '/hair.bin', 'wb').write(c); print('hair.bin', len(c))
