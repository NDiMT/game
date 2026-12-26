"""count.py x.glb [y.glb] : faces by material and by node, where a building spends them"""
import sys, json, struct, numpy as np, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); from kit import MATS
def read(p):
    b = open(p, 'rb').read(); n = struct.unpack('<I', b[12:16])[0]; j = json.loads(b[20:20 + n]); B = b[28 + n:]; M, N = {}, {}
    def arr(i, k): a = j['accessors'][i]; v = j['bufferViews'][a['bufferView']]; return np.frombuffer(B, {5126: '<f4', 5125: '<u4', 5123: '<u2', 5121: 'u1'}[a['componentType']], a['count'] * k, v.get('byteOffset', 0) + a.get('byteOffset', 0)).reshape(-1, k)
    for q in j['nodes']:
        if 'mesh' not in q: continue
        for p in j['meshes'][q['mesh']]['primitives']:
            c = arr(p['attributes']['COLOR_0'], 4)[:, 0] % 64; f = arr(p['indices'], 1).reshape(-1, 3); N[q['name']] = N.get(q['name'], 0) + len(f)
            for m, k in zip(*np.unique(c[f[:, 0]], return_counts=True)): M[MATS[m][0]] = M.get(MATS[m][0], 0) + int(k)
    return M, N
R = [read(p) for p in sys.argv[1:]]
for k in (0, 1):
    for q in sorted(set().union(*[r[k] for r in R]), key=lambda q: -max(r[k].get(q, 0) for r in R)): print('%-16s' % q, *['%7d' % r[k].get(q, 0) for r in R])
    print('%-16s' % 'all', *['%7d' % sum(r[k].values()) for r in R], '\n')
