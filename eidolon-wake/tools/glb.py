"""plain arrays -> glb: POSITION, NORMAL, TEXCOORD_0, TEXCOORD_1, COLOR_0; with bones, a skinned one (every bone a root of its own: the game gives each its whole place)"""
import json, struct, numpy as np
def write(path, P, N, UV, UV2, C, F, bones=None, J=None, W=None, name='body'):
    blob, views, acc = b'', [], []
    def put(a, comp, typ, target=None, norm=False, mm=False):
        nonlocal blob
        b = a.tobytes(); b += b'\0' * (-len(b) % 4); views.append(dict(buffer=0, byteOffset=len(blob), byteLength=len(b), **({'target': target} if target else {}))); blob += b
        d = dict(bufferView=len(views) - 1, componentType=comp, count=len(a) if typ != 'SCALAR' else a.size, type=typ)
        if norm: d['normalized'] = True
        if mm: d['min'] = a.min(0).tolist(); d['max'] = a.max(0).tolist()
        acc.append(d); return len(acc) - 1
    f = lambda a: np.asarray(a).astype('<f4')
    at = dict(POSITION=put(f(P), 5126, 'VEC3', 34962, mm=True), NORMAL=put(f(N), 5126, 'VEC3', 34962), TEXCOORD_0=put(f(UV), 5126, 'VEC2', 34962), TEXCOORD_1=put(f(UV2), 5126, 'VEC2', 34962), COLOR_0=put((np.clip(C, 0, 1) * 255 + .5).astype(np.uint8), 5121, 'VEC4', 34962, norm=True))
    nodes = [dict(name=name, mesh=0)]; g = dict(asset=dict(version='2.0'), scene=0, scenes=[dict(nodes=[0])], nodes=nodes, meshes=[dict(name=name, primitives=[dict(attributes=at)])])
    if bones:
        at['JOINTS_0'] = put(J.astype(np.uint8), 5121, 'VEC4', 34962); at['WEIGHTS_0'] = put(f(W), 5126, 'VEC4', 34962); js, inv = [], []
        for i, (nm, h) in enumerate(bones): nodes.append(dict(name=nm, translation=[float(v) for v in h])); js.append(i + 1); M = np.eye(4, dtype='<f4'); M[:3, 3] = -np.array(h); inv.append(M.T)
        g['skins'] = [dict(joints=js, inverseBindMatrices=put(np.array(inv, '<f4').reshape(len(js), 16), 5126, 'MAT4'))]; nodes[0]['skin'] = 0; g['scenes'][0]['nodes'] = [0] + js
    g['meshes'][0]['primitives'][0]['indices'] = put(np.asarray(F).astype('<u4').reshape(-1), 5125, 'SCALAR', 34963)
    g['accessors'] = acc; g['bufferViews'] = views; g['buffers'] = [dict(byteLength=len(blob))]; j = json.dumps(g).encode(); j += b' ' * (-len(j) % 4)
    open(path, 'wb').write(struct.pack('<III', 0x46546C67, 2, 12 + 8 + len(j) + 8 + len(blob)) + struct.pack('<II', len(j), 0x4E4F534A) + j + struct.pack('<II', len(blob), 0x004E4942) + blob); print(path, len(P), 'points', len(F), 'faces', round((len(blob)) / 1e6, 2), 'MB')
