# untemple.py in.glb out.glb : the small round temple taken off her head; nothing else of her changes (every point kept has the very bytes it had).
# What is left open lies inside the round base of the gate (gate.py), which stands deep in her veil.
import json, struct, sys, numpy as np
b = open(sys.argv[1], 'rb').read(); n = struct.unpack('<I', b[12:16])[0]; J = json.loads(b[20:20 + n]); B = b[28 + n:]
T = {5126: '<f4', 5125: '<u4', 5123: '<u2', 5121: 'u1'}; K = dict(SCALAR=1, VEC2=2, VEC3=3, VEC4=4); pr = J['meshes'][0]['primitives'][0]
def get(i): a = J['accessors'][i]; v = J['bufferViews'][a['bufferView']]; return np.frombuffer(B, T[a['componentType']], a['count'] * K[a['type']], v.get('byteOffset', 0) + a.get('byteOffset', 0)).reshape(a['count'], -1)
P = get(pr['attributes']['POSITION']); F = get(pr['indices']).reshape(-1, 3)
C = np.array([-.90, -.06])                          # the gate's base: its middle, as in gate.py
F2 = F[(P[F][:, :, 1] <= 8.24).all(1)]                                                              # every face that reaches over the veil's own top goes
# what hung on the temple alone, cut loose now, goes too: only the pieces that reach under y 7.9 stay
from scipy.sparse import coo_matrix; from scipy.sparse.csgraph import connected_components
_, w = np.unique((P * 2e3).round().astype(np.int64), axis=0, return_inverse=True); w = w.ravel(); e = np.r_[w[F2[:, :2]], w[F2[:, 1:]]]; m = w.max() + 1
_, c = connected_components(coo_matrix((np.ones(len(e)), (e[:, 0], e[:, 1])), (m, m)), directed=False); low = np.full(c.max() + 1, 99.0); np.minimum.at(low, c[w], P[:, 1]); F2 = F2[low[c[w[F2[:, 0]]]] < 7.9]
u, j = np.unique(F2, return_inverse=True); j = j.reshape(-1, 3).astype('<u4')
blob, views, acc = b'', [], []
def put(a, old, target):
    global blob
    s = a.tobytes(); s += b'\0' * (-len(s) % 4); views.append(dict(buffer=0, byteOffset=len(blob), byteLength=len(s), target=target)); blob += s
    d = {k: v for k, v in J['accessors'][old].items() if k not in ('byteOffset', 'min', 'max')}; d['bufferView'] = len(views) - 1; d['count'] = a.size if d['type'] == 'SCALAR' else len(a)
    if d['type'] == 'VEC3' and 'min' in J['accessors'][old]: d['min'] = a.min(0).tolist(); d['max'] = a.max(0).tolist()
    acc.append(d); return len(acc) - 1
pr['attributes'] = {k: put(get(i)[u], i, 34962) for k, i in pr['attributes'].items()}; pr['indices'] = put(j, pr['indices'], 34963)
J['accessors'] = acc; J['bufferViews'] = views; J['buffers'] = [dict(byteLength=len(blob))]; s = json.dumps(J).encode(); s += b' ' * (-len(s) % 4)
open(sys.argv[2], 'wb').write(struct.pack('<III', 0x46546C67, 2, 28 + len(s) + len(blob)) + struct.pack('<II', len(s), 0x4E4F534A) + s + struct.pack('<II', len(blob), 0x004E4942) + blob)
q = P[u]; print('faces', len(F), '->', len(F2), 'points', len(P), '->', len(u), 'highest left %.3f' % q[:, 1].max()); h = q[q[:, 1] > 7.7]; e = np.sort(np.r_[w[F2[:, [0, 1]]], w[F2[:, [1, 2]]], w[F2[:, [2, 0]]]], 1); e, k = np.unique(e, axis=0, return_counts=True); rim = np.unique(e[k == 1]); R = np.zeros(m, bool); R[rim] = True
o = P[R[w] & np.isin(np.arange(len(P)), u)]; o = o[o[:, 1] > 7.5]; d = np.hypot(o[:, 0] - C[0], o[:, 2] - C[1]); print('open edge: from the middle of the base %.3f to %.3f, height %.3f to %.3f' % (d.min(), d.max(), o[:, 1].min(), o[:, 1].max()))
