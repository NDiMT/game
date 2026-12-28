# Reads the CC0 MakeHuman data (npm ara3d-data packs, targets.npz of PyPI makehuman). Data only, never their code.
import gzip, json, struct
import numpy as np
def pack(p):
    b = gzip.decompress(open(p, 'rb').read()); assert b[:4] == b'MHP1'; n = struct.unpack('<I', b[4:8])[0]
    h = json.loads(b[8:8 + n]); at = 8 + n; out = {'meta': h['meta']}
    T = {'Uint32Array': '<u4', 'Float32Array': '<f4', 'Uint8Array': 'u1', 'Uint16Array': '<u2', 'Int16Array': '<i2', 'Int32Array': '<i4', 'Int8Array': 'i1'}
    for a in h['arrays']: out[a['name']] = np.frombuffer(b, T[a['type']], a['length'], at + a['offset'])
    return out
class Data:                             # everything in decimetres, y up, z ahead, x > 0 = the person's left
    def __init__(s, dl):
        s.ara = dl + '/ara_x/package/assets/'; b = s.base = pack(s.ara + 'base.pack'); s.v = b['positions'].reshape(-1, 3).astype(float)
        s.f = b['faceVerts'].reshape(-1, 4).astype(int); s.t = b['faceUVs'].reshape(-1, 4).astype(int); s.uv = b['uvs'].reshape(-1, 2).astype(float); s.joints = b['meta']['joints']; s.bones = [x['name'] for x in b['meta']['bones']]
        n = len(s.v); s.w = np.zeros((n, len(s.bones))); o = b['wOff']; i = np.repeat(np.arange(len(o) - 1), np.diff(o)); ok = i < n; s.w[i[ok], b['wBone'][ok]] = b['wVal'][ok]
        z = np.load(dl + '/mh_x/makehuman/data/targets.npz', allow_pickle=False); s.z = z; s.key = {k[8:].replace('.npy', '').replace('.index', ''): k for k in z.files if '.index' in k}
    def target(s, name):
        d = np.zeros_like(s.v)
        if name not in s.key: raise KeyError(name)
        k = s.key[name]; i = s.z[k]
        if len(i): d[i] = s.z[k.replace('.index', '.vector')] * 1e-3
        return d
    def mix(s, w):                      # {name: weight}; "x/y-z": -.4 takes the -decr twin, "@l@r" = both sides
        d = np.zeros_like(s.v)
        for k, a in w.items():
            for n in ([k.replace('@', 'l'), k.replace('@', 'r')] if '@' in k else [k]):
                for up, dn in (('-incr', '-decr'), ('-up', '-down'), ('-out', '-in'), ('-forward', '-backward'), ('-convex', '-concave'), ('-compress', '-uncompress'), ('', '')):
                    if n + up in s.key: d += abs(a) * s.target(n + (up if a > 0 else dn)); break
                else: raise KeyError(n)
        return d
    def joint(s, v, n): return v[s.joints[n]].mean(0)
def proxy(p, v):                        # a thing of MakeHuman laid on the shape v
    a = pack(p); r = a['refs'].reshape(-1, 3).astype(int); w = a['weights'].reshape(-1, 3); o = a['offsets'].reshape(-1, 3).astype(float); sc = a['meta'].get('scale')
    k = np.array([abs(v[s[0], i] - v[s[1], i]) / s[2] if s else 1. for i, s in enumerate(sc)]) if sc else np.ones(3)
    return dict(v=(v[r] * w[:, :, None]).sum(1) + o * k, f=a['faceVerts'].reshape(-1, 4).astype(int), t=a['faceUVs'].reshape(-1, 4).astype(int), uv=a['uvs'].reshape(-1, 2).astype(float), refs=r, w=w, o=o, k=k, meta=a['meta'])
