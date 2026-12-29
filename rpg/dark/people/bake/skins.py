#!/usr/bin/env python3
# python3 -B skins.py <downloads> <folder of people.py> <ao tool> -> skin.bin: six pictures under each other (WebP): young man, old man, young woman, old woman (colour against the plain skin, half = the same; alpha = height), then masks and marks
import sys, os, subprocess, io
import numpy as np
from PIL import Image
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import mh, atlas, pose
DL, OUT, AO = sys.argv[1:4]; D = mh.Data(DL); z = np.load(OUT + '/cache.npz'); S = atlas.S; part = z['part']; rng = np.random.default_rng(4)
P = z['man']; f, t = D.f, D.t
def blur(a, s):
    if s <= 0: return a
    n = a.shape; fy = np.fft.fftfreq(n[0])[:, None]; fx = np.fft.rfftfreq(n[1])[None]; g = np.exp(-2 * (np.pi * s) ** 2 * (fx * fx + fy * fy)); return np.fft.irfft2(np.fft.rfft2(a) * g, n)
def sm(a, b, x): x = np.clip((x - a) / (b - a), 0, 1); return x * x * (3 - 2 * x)
# ---- where every texel lies on the body: all faces of the full net drawn into our picture
def T3(q): return [(0, 1, 2)] + ([(0, 2, 3)] if q[3] != q[2] and q[3] != q[0] else [])
nrm = np.zeros_like(P); tr = np.array([[q[a] for a in s] for q in f for s in T3(q)]); m = np.cross(P[tr[:, 1]] - P[tr[:, 0]], P[tr[:, 2]] - P[tr[:, 0]])
for j in range(3): np.add.at(nrm, tr[:, j], m)
nrm = pose.unit(nrm); pos = np.zeros((S, S, 3)); nor = np.zeros((S, S, 3)); kind = np.zeros((S, S), int)      # 1 head 2 neck 3 mouth 4 hand 5 fore 6 foot 7 shin
KN = {'head': 1, 'neck': 2, 'mouth': 3, 'hand': 4, 'fore': 5, 'foot': 6, 'shin': 7}
for i in np.where(part >= 0)[0]:
    q, u = f[i], t[i]; uv = D.uv[u]; k = atlas.which(uv, np.full(4, part[i])); k = k[0]
    if not k: continue
    if k in atlas.MIRROR: lo = (atlas.BOX[k][0][0] + atlas.BOX[k][0][2]) / 2; 
    if k in atlas.MIRROR and abs(uv[:, 0].mean() - lo) > .1: continue
    px = atlas.head(uv) if k == 'head' else atlas.box(uv, k)
    for s in T3(q):
        a, b, c = px[list(s)]; lo = np.floor(np.minimum(np.minimum(a, b), c) - 1).astype(int).clip(0, S - 1); hi = np.ceil(np.maximum(np.maximum(a, b), c) + 1).astype(int).clip(0, S - 1); y, x = np.mgrid[lo[1]:hi[1] + 1, lo[0]:hi[0] + 1]; d = (b[0] - a[0]) * (c[1] - a[1]) - (b[1] - a[1]) * (c[0] - a[0])
        if abs(d) < 1e-9: continue
        w1 = ((x + .5 - a[0]) * (c[1] - a[1]) - (y + .5 - a[1]) * (c[0] - a[0])) / d; w2 = ((b[0] - a[0]) * (y + .5 - a[1]) - (b[1] - a[1]) * (x + .5 - a[0])) / d; e = .012 + 1.0 / np.sqrt(abs(d)); o = (w1 > -e) & (w2 > -e) & (w1 + w2 < 1 + e); inn = (w1 >= 0) & (w2 >= 0) & (w1 + w2 <= 1); o &= inn | (kind[y, x] == 0)
        yy, xx, w1, w2 = y[o], x[o], w1[o][:, None], w2[o][:, None]; g = [q[j] for j in s]; pos[yy, xx] = P[g[0]] * (1 - w1 - w2) + P[g[1]] * w1 + P[g[2]] * w2; nor[yy, xx] = nrm[g[0]] * (1 - w1 - w2) + nrm[g[1]] * w1 + nrm[g[2]] * w2; kind[yy, xx] = KN[k]
nor = pose.unit(nor); on = kind > 0; print('texels', on.mean().round(3))
# ---- shade of the folds
ex = z['ext']; F, _ = pose.frames(D, z['body_man']); XP = (ex - F[2][2]) * F[2][1] + F[2][3]; et, ep = z['et'], z['ep']; solid = np.concatenate([P[np.array([[q[a] for a in s] for q, p in zip(f, part) if p >= 0 for s in T3(q)])], XP[et[ep == 5]]]).astype('<f4')
half = 2; ys, xs = np.where(on[::half, ::half]); pt = np.concatenate([pos[::half, ::half][ys, xs], nor[::half, ::half][ys, xs]], 1).astype('<f4'); open(OUT + '/ao.in', 'wb').write(np.array([len(solid), len(pt)], '<i4').tobytes() + solid.tobytes() + pt.tobytes()); subprocess.run([AO, OUT + '/ao.in', '96', '.09', OUT + '/ao.out'], check=True); a = np.ones((S // half, S // half)); a[ys, xs] = np.fromfile(OUT + '/ao.out', '<f4'); ok = blur(on[::half, ::half].astype(float), .8); ao = blur(np.where(on[::half, ::half], a, 0), .8) / np.maximum(ok, .05); ao = np.asarray(Image.fromarray(ao.astype(np.float32)).resize((S, S), Image.BILINEAR)).clip(0, 1); os.remove(OUT + '/ao.in'); os.remove(OUT + '/ao.out')
# ---- photographs of skin, read at our texels
gy, gx = np.mgrid[0:S, 0:S] + .5; g = np.stack([gx.ravel(), gy.ravel()], 1); buv = np.zeros((S * S, 2)); kf = kind.ravel()
for n, i in KN.items():
    m = kf == i; buv[m] = atlas.head_back(g[m]) if n == 'head' else atlas.box_back(g[m], n)
def photo(p):
    im = np.asarray(Image.open(p).convert('RGB')).astype(float) / 255; n = im.shape[0]; x = buv[:, 0] * n - .5; y = (1 - buv[:, 1]) * n - .5; x0 = np.floor(x).astype(int).clip(0, n - 2); y0 = np.floor(y).astype(int).clip(0, n - 2); fx = (x - x0)[:, None]; fy = (y - y0)[:, None]
    c = (im[y0, x0] * (1 - fx) + im[y0, x0 + 1] * fx) * (1 - fy) + (im[y0 + 1, x0] * (1 - fx) + im[y0 + 1, x0 + 1] * fx) * fy; return (c ** 2.2).reshape(S, S, 3)
A = D.ara + 'textures/skin_'; K = DL + '/packs/'
eye = (XP[-2] + XP[-1]) / 2; ex_ = abs(XP[-1][0]); X, Y, Zp = pos[..., 0], pos[..., 1] - eye[1], pos[..., 2]; H = kind == 1; aX = abs(X)
cheek = H & (aX > .025) & (aX < .06) & (Y < -.03) & (Y > -.06) & (Zp > .03); print('cheek texels', cheek.sum(), 'eye', eye.round(4), ex_)
def flat(c):                                                    # colour against the plain skin of this photograph, and what is fine in it
    ref = np.median(c[cheek], 0); r = c / ref; big = np.stack([blur(np.where(on, r[..., i], 1), 60) for i in range(3)], -1); return r / big.clip(.3, 2) ** .35
hairy = sm(.046, .064, Y + .45 * sm(.070, .030, Zp) - .10 * np.clip(aX - .018, 0, .030)) * H * ~((aX > .076) & (Zp > -.034) & (Zp < .036) & (Y < .058)) * np.where(Zp > -.03, sm(-.045, -.020, Y - .4 * np.clip(Zp - .042, 0, 1)), 1.)                       # where hair grows on the skull (soft line; hair.py grows())
def fine(c, s): l = np.log(c.mean(-1).clip(.02)); return l - blur(np.where(on, l, 0), s) / np.maximum(blur(on.astype(float), s), .1)
n1 = rng.normal(size=(S, S)); pores = blur(n1, 1.1); pores /= pores.std(); mott = blur(rng.normal(size=(S, S)), 9); mott /= mott.std(); mott2 = blur(rng.normal(size=(S, S)), 26); mott2 /= mott2.std()
def layer(young, detail, k_d, k_h, k_p, mix=0., other=None):
    c = flat(photo(young))
    if other: c = c * (1 - mix) + flat(photo(other)) * mix
    d = photo(detail); l = fine(d, 14); keep = 1 - .92 * hairy; l = np.clip(l, -.9, .6) * keep * on; c = np.where(hairy[..., None] > 0, c * (1 - hairy[..., None]) + hairy[..., None] * np.array([1.02, 1, .98]), c)
    c = c * np.exp(l * k_d)[..., None]; c *= (1 + .035 * mott[..., None] * [.6, 1.1, 1.1]) * (1 + .03 * mott2[..., None] * [.4, 1.2, 1.3]); h = .5 + l * k_h + pores * k_p * (1 - .5 * hairy); return c, h
def lipmask(c): r = c / np.median(c[cheek], 0); q = (r[..., 0] / r[..., 1].clip(.05)); return sm(1.10, 1.45, blur(q, 1.5)) * H * (aX < .034) * (Y < -.050) * (Y > -.092) * (Zp > .05)
LAY = [layer(A + 'young_caucasian_male.jpg', K + 'skins02/x/skins/mindfront_skin_male_african_middleage/skin_male_african_middleage.png', .35, .20, .022, .5, A + 'middleage_caucasian_male.jpg'),
       layer(A + 'old_caucasian_male.jpg', K + 'skins02/x/skins/onlytheghosts_old_eurasian_male/old_eurasian_male_diffuse.png', .75, .42, .022),
       layer(A + 'young_caucasian_female.jpg', A + 'young_caucasian_female.jpg', .20, .14, .013, .4, K + 'skins01/x/skins/onlytheghosts_young_eurasian_female/young_eurasian_female_diffuse.png'),
       layer(A + 'old_caucasian_female.jpg', K + 'skins01/x/skins/onlytheghosts_old_eurasian_female/old_eurasian_female_diffuse.png', .70, .40, .018)]
lips = np.maximum(lipmask(photo(A + 'young_caucasian_male.jpg')), lipmask(photo(A + 'young_caucasian_female.jpg')))
# blood under the skin: nose, cheeks, ears, knuckles redder, sockets bluer, brow yellower; painted, because the photographs are pale there
g3 = lambda x, y, sx, sy: np.exp(-((aX - x) / sx) ** 2 - ((Y - y) / sy) ** 2) * H * (Zp > .02)
red = .9 * g3(0, -.040, .013, .012) + .55 * g3(.043, -.036, .020, .016) + .35 * g3(0, -.105, .02, .014) + .7 * H * (aX > .068) * (Zp < .03) * sm(-.06, -.03, Y) * sm(.03, .0, Y); red += .35 * (kind == 4) * sm(.3, .9, blur(n1, 14) / blur(n1, 14).std() * .3 + .5)
blue = .8 * g3(.027, -.013, .017, .008) + .5 * g3(.014, .001, .006, .010); yellow = .5 * g3(0, .05, .05, .025)
out = []
for i, (c, h) in enumerate(LAY):
    k = [1.0, 1.25, .62, 1.0][i]; c = c * (1 + k * (red[..., None] * [.10, -.20, -.16] + blue[..., None] * [-.20, -.15, -.02] + yellow[..., None] * [.03, .02, -.08]))
    lp = lips[..., None]; c = c * (1 - lp) + lp * ((c * .45 + .55 * np.array([.98, .90, .90])) if i < 2 else (c * .45 + .55 * np.array([1.02, .84, .86]))); h = h - lips * .025 * (np.sin(X * 2600 + 2 * mott) * .5 + .5); c[kind == 3] = [.42, .16, .15]; h[kind == 3] = .5
    c = np.where(on[..., None], c, 1); a = np.concatenate([(c / 2).clip(0, 1) ** (1 / 2.0), h[..., None].clip(0, 1)], -1); out.append(a)
# ---- masks: beard, brow, shade, lips
bd = photo(K + 'skins02/x/skins/jartur69_old_slavic_male_with_genitals_and_beard/Jartur_old_Slavic_Male_with_Genitals_and_beard_lsdif.png'); bl = bd.mean(-1) / np.median(bd[cheek].mean(-1)); low = blur(bl, 7); where = sm(.92, .60, low) * H * (Y < -.012) * sm(-.02, .01, Zp + .02) ; where = np.maximum(where * (1 - lips), 0); chin = sm(-.060, -.075, Y) * H * (aX < .05) * (Zp > .02) * sm(1.1, .4, lips * 3 + g3(0, -.071, .026, .012) * 1.0); neck = (kind == 2) * sm(1.505, 1.53, pos[..., 1]) * sm(.0, .03, Zp) * .8
hairs = blur(rng.normal(size=(S, S)), .7); hairs /= hairs.std(); beard = np.maximum(np.maximum(where, chin * .9), neck); beard = blur(beard, 3); beard = (beard * (.70 + .22 * hairs) + (beard > .1) * .0).clip(0, 1)
bp = [mh.proxy(D.ara + f'proxies/eyebrows_eyebrow00{i}.pack', z['body_man'])['v'] for i in (1, 6)]; bp = [(q - F[2][2]) * F[2][1] + F[2][3] for q in bp]; q = np.concatenate(bp); q = q[q[:, 0] > 0]; q[:, 1] -= eye[1]; print('brow', q.min(0).round(4), q.max(0).round(4))
bx = np.linspace(q[:, 0].min() + .001, q[:, 0].max(), 9); by = np.array([np.median(q[abs(q[:, 0] - x) < .006, 1]) for x in bx]); print('line', by.round(4)); mid = np.interp(aX, bx, by) + .0; u = ((aX - bx[0]) / (bx[-1] - bx[0])); mid = mid * .35 + .65 * (.0178 + .0048 * np.sin(np.pi * np.clip(u * .80 + .12, 0, 1)) - .0050 * sm(.60, 1., u)) + .0012; thick = .0044 * np.interp(u, [-.10, .10, .35, .65, .90, 1.0], [.0, .70, .92, .70, .30, .0]) * ((u > -.10) & (u < 1.0)); dist = abs(Y - mid) / np.maximum(thick, 1e-4)
way = np.where(u < .25, 1.2, .35); a = (X * np.sign(X) * np.cos(way) + (Y - mid) * np.sin(way)); b = (-aX * np.sin(way) + (Y - mid) * np.cos(way)); st = np.sin(b * 5200 + 3 * blur(n1, 5) / blur(n1, 5).std() + a * 500) * .5 + .5; brow = (1.10 - dist * .60) * sm(-.10, .12, u) * (thick > .0002) * H * (Zp > .01); brow = (brow * (.60 + .55 * st)).clip(0, 1)
# skull: the shadow of cut hair
sk = hairy * (.86 + .14 * hairs).clip(0, 1)
def path(pts, w):                                                # a cut along points (x, y from the eyes): distance in widths
    d = np.full((S, S), 9.); pts = np.array(pts, float)
    for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
        dx, dy = x1 - x0, y1 - y0; t_ = (((X - x0) * dx + (Y - y0) * dy) / (dx * dx + dy * dy)).clip(0, 1); d = np.minimum(d, np.hypot(X - x0 - t_ * dx, Y - y0 - t_ * dy))
    return d / w
fr = H * (Zp > .02); wob = 1 + .35 * blur(n1, 4) / blur(n1, 4).std() * .5
s1 = np.exp(-(path([(.022, .052), (.026, .030), (.031, .012)], .0022) * wob) ** 2) + np.exp(-(path([(.033, -.014), (.037, -.030), (.041, -.052)], .0024) * wob) ** 2)      # over the left eye, down the cheek
s2 = np.exp(-(path([(-.030, -.044), (-.022, -.058), (-.018, -.075), (-.021, -.092)], .0021) * wob) ** 2) + .8 * np.exp(-(path([(-.012, -.028), (.004, -.022), (.014, -.027)], .0018) * wob) ** 2)    # split lip and a cut across the nose
d3 = np.hypot((X + .045) * 1.0, (Y + .010) * .62) / .034; s3 = sm(1.15, .75, d3 + .16 * mott) * (.55 + .45 * np.clip(blur(n1, 3) / blur(n1, 3).std() * .8 + .3, 0, 1))      # a burn on the right side
marks = np.stack([s1 * fr, s2 * fr, s3 * H * (Zp > -.03), sk], -1).clip(0, 1); masks = np.stack([beard, brow, ao, lips], -1)
out += [masks, marks]
full = np.concatenate(out, 0); im = Image.fromarray((full * 255 + .5).astype(np.uint8), 'RGBA'); im = Image.merge('RGBA', [c.resize((S // 2, len(out) * S // 2), Image.BOX) for c in im.split()]); b = io.BytesIO(); im.save(b, 'WEBP', quality=90, alpha_quality=92, method=5, exact=True); open(OUT + '/skin.bin', 'wb').write(b.getvalue()); print('skin.bin', len(b.getvalue()))
pv = Image.new('RGB', (S * 3, S * 2))
for i in range(6): pv.paste(Image.fromarray((out[i][..., :3] * 255).astype(np.uint8)), (i % 3 * S, i // 3 * S))
pv.resize((S * 3 // 2, S)).save(OUT + '/../pic/atlas.png')
