# shore.py models tex/shore.png : how far each place on the sea is from her, for every height of the sea (body, gate, and both arms as they float at that
# height). 64 tiles of 96 x 96, 0.15 a texel, middle at x 0, z 0, the lowest sea first; a tone g is the distance d by g = (d + 0.3) / (d + 1.8), finest at the line.
# Red: from her very outline (the foam). Green: from a band drawn tight about all of her there, body and hands (the rings that go out from her: never a notch in them).
# Run it again whenever the body, the gate or the arms are made anew; then godot --headless --path . --import
import sys, json, struct, numpy as np
from PIL import Image
M, out = sys.argv[1:3]; N, C, LO, ST, NL = 96, 0.15, -6.0, 14.6 / 63, 64
def glb(p):
    b = open(p, 'rb').read(); n = struct.unpack('<I', b[12:16])[0]; j = json.loads(b[20:20 + n]); B = b[28 + n:]; T = []
    def acc(i):
        a = j['accessors'][i]; v = j['bufferViews'][a['bufferView']]; t = {5126: '<f4', 5125: '<u4', 5123: '<u2'}[a['componentType']]; k = {'SCALAR': 1, 'VEC3': 3}[a['type']]
        return np.frombuffer(B, t, a['count'] * k, v.get('byteOffset', 0) + a.get('byteOffset', 0)).reshape(-1, k)
    for m in j['meshes']:
        for q in m['primitives']: T.append(acc(q['attributes']['POSITION']).astype(np.float32)[acc(q['indices']).reshape(-1, 3).astype(int)])
    assert all(not set(q) & {'matrix', 'scale', 'rotation'} for q in j['nodes']); return np.concatenate(T)
class Arm:
    def __init__(s, a):
        J = json.load(open(f'{M}/arms.json'))[a]; b = open(f'{M}/arm_{a}.bin', 'rb').read(); n, f, r, h = struct.unpack('<4i', b[:16]); o = 16
        s.F = np.frombuffer(b, '<i4', f * 3, o).reshape(-1, 3); o += f * 12 + n * 4; s.P = np.frombuffer(b, '<f2', 1024 * r * h * 4, o).reshape(h, -1, 4)[:, :n, :3].astype(np.float32) + np.array([q['e'] for q in J['at']], np.float32)[:, None]; s.lo, s.top = J['low'], J['top']
    def at(s, y): x = (np.clip(y, s.lo, s.top) - s.lo) / (s.top - s.lo) * (len(s.P) - 1); i = min(int(x), len(s.P) - 2); return (s.P[i] * (1 - x + i) + s.P[i + 1] * (x - i))[s.F]
def cut(T, y):                                                                # where the triangles meet the level y: pieces of line
    d = T[..., 1] - y - 1e-5; k = (d > 0).sum(1); T, d, k = T[(k == 1) | (k == 2)], d[(k == 1) | (k == 2)], k[(k == 1) | (k == 2)]; one = np.where(k == 1, d.argmax(1), d.argmin(1)); I = np.arange(len(T)); P = []
    for q in (1, 2): b = (one + q) % 3; t = (d[I, one] / (d[I, one] - d[I, b]))[:, None]; P.append((T[I, one] + (T[I, b] - T[I, one]) * t)[:, [0, 2]])
    return P
G = 2 * N - 1; ax = (np.arange(G) - (G - 1) / 2) * C / 2; Z, X = np.meshgrid(ax, ax, indexing='ij'); Q = np.stack([X, Z], -1).reshape(-1, 2).astype(np.float32)
def dist(a, b):
    r = np.full(len(Q), 99.0, np.float32); e = b - a; L = np.maximum((e * e).sum(1), 1e-9)
    for i in range(0, len(a), 256):
        w = Q[:, None] - a[None, i:i + 256]; t = np.clip((w * e[None, i:i + 256]).sum(-1) / L[None, i:i + 256], 0, 1); w -= t[..., None] * e[None, i:i + 256]; r = np.minimum(r, np.sqrt((w * w).sum(-1)).min(1))
    return r.reshape(G, G)
def hull(p):                                                                  # the tight band's corners, in order
    p = p[np.lexsort((p[:, 1], p[:, 0]))]; H = []
    for q in (p, p[::-1]):
        h = []
        for v in q:
            while len(h) > 1 and (h[-1][0] - h[-2][0]) * (v[1] - h[-2][1]) - (h[-1][1] - h[-2][1]) * (v[0] - h[-2][0]) <= 0: h.pop()
            h.append(v)
        H += h[:-1]
    return np.array(H, np.float32)
def soft(t, n=11): q = np.pad(t, ((n + 1, n), (0, 0)), "edge").cumsum(0); return (q[2 * n + 1:] - q[:-2 * n - 1]) / (2 * n + 1)      # its corners rounded
def grow(m): r = m.copy(); r[1:] |= m[:-1]; r[:-1] |= m[1:]; r[:, 1:] |= m[:, :-1]; r[:, :-1] |= m[:, 1:]; return r
body = np.concatenate([glb(f'{M}/great.glb'), glb(f'{M}/gate.glb')]); A = [Arm('l'), Arm('r')]; W = np.zeros((8 * N, 8 * N, 3), np.uint8)
for l in range(NL):
    y = LO + ST * l; a, b = map(np.concatenate, zip(*[cut(T, y) for T in [body] + [q.at(y + 0.30) for q in A]])); d = dist(a.astype(np.float32), b.astype(np.float32)); wall = d < 0.055; o = np.zeros_like(wall); o[0] = o[-1] = o[:, 0] = o[:, -1] = True
    while True:                                                               # what the water can come to from outside is outside
        n = grow(o) & ~wall
        if (n == o).all(): break
        o = n
    i = ~o & ~wall; oo, ii = o.copy(), i.copy()
    for _ in range(3): po, pi = grow(oo), grow(ii); f = wall & ~oo & ~ii; oo |= f & po; ii |= f & pi & ~po
    h = hull(np.concatenate([a, b])); e = np.roll(h, -1, 0); n = np.stack([e[:, 1] - h[:, 1], h[:, 0] - e[:, 0]], 1); n /= np.maximum(np.linalg.norm(n, axis=1), 1e-9)[:, None]; ins = (((Q[:, None] - h[None]) * n[None]).sum(-1).max(1) < 1e-6).reshape(G, G)
    r, c = divmod(l, 8)
    t = np.where(ins, -1, 1) * dist(h, e)
    for _ in range(3): t = soft(soft(t).T).T
    for k, q in enumerate([np.where(ii, -d, d), t]): q = np.maximum(q[::2, ::2], -0.3); W[r * N:r * N + N, c * N:c * N + N, k] = np.round((q + 0.3) / (q + 1.8) * 255)
    if l % 8 == 0: print(l, round(y, 2), len(a), 'reach x %.1f %.1f z %.1f %.1f' % (a[:, 0].min(), a[:, 0].max(), a[:, 1].min(), a[:, 1].max()), flush=True)
Image.fromarray(W).save(out, optimize=True)
