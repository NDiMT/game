"""npz -> glb, plain (TEXCOORD_1.x: how squarely a point faced the side its picture was painted from): POSITION, NORMAL, TEXCOORD_0, COLOR_0 (rgb her living colour, a the shade of her folds); with J, W, bones: a skinned one"""
import sys, json, struct, numpy as np
def write(path, P, N, UV, C, F, skin=None, name='body', front=(0, 0, 1)):
    q = np.clip((N @ np.array(front, float) - 0.08) / 0.37, 0, 1); T = np.c_[q * q * (3 - 2 * q), q * 0].astype('<f4')
    col = np.clip(C * 255, 0, 255).astype(np.uint8); blobs, views, acc = b'', [], []
    def put(a, comp, typ, target=None, norm=False, mm=False):
        nonlocal blobs
        b = a.tobytes(); b += b'\0' * (-len(b) % 4); views.append(dict(buffer=0, byteOffset=len(blobs), byteLength=len(b), **({'target': target} if target else {}))); blobs += b
        d = dict(bufferView=len(views) - 1, componentType=comp, count=len(a) if typ != 'SCALAR' else a.size, type=typ)
        if norm: d['normalized'] = True
        if mm: d['min'] = a.min(0).tolist(); d['max'] = a.max(0).tolist()
        acc.append(d); return len(acc) - 1
    at = dict(POSITION=put(P.astype('<f4'), 5126, 'VEC3', 34962, mm=True), NORMAL=put(N.astype('<f4'), 5126, 'VEC3', 34962), TEXCOORD_0=put(UV.astype('<f4'), 5126, 'VEC2', 34962), TEXCOORD_1=put(T, 5126, 'VEC2', 34962), COLOR_0=put(col, 5121, 'VEC4', 34962, norm=True))
    nodes = [dict(name=name, mesh=0)]; g = dict(asset=dict(version='2.0'), scene=0, scenes=[dict(nodes=[0])], nodes=nodes, meshes=[dict(name=name, primitives=[dict(attributes=at)])])
    if skin:
        at['JOINTS_0'] = put(skin['J'].astype(np.uint8), 5121, 'VEC4', 34962); at['WEIGHTS_0'] = put(skin['W'].astype('<f4'), 5126, 'VEC4', 34962); js = []
        inv = []
        for i, (nm, head) in enumerate(skin['bones']): nodes.append(dict(name=nm, translation=[float(v) for v in head])); js.append(i + 1); M = np.eye(4, dtype='<f4'); M[:3, 3] = -np.array(head); inv.append(M.T)
        g['skins'] = [dict(joints=js, inverseBindMatrices=put(np.array(inv, '<f4').reshape(len(js), 16), 5126, 'MAT4'))]; nodes[0]['skin'] = 0; g['scenes'][0]['nodes'] = [0] + js
    g['meshes'][0]['primitives'][0]['indices'] = put(F.astype('<u4').reshape(-1), 5125, 'SCALAR', 34963)
    g['accessors'] = acc; g['bufferViews'] = views; g['buffers'] = [dict(byteLength=len(blobs))]; j = json.dumps(g).encode(); j += b' ' * (-len(j) % 4)
    open(path, 'wb').write(struct.pack('<III', 0x46546C67, 2, 12 + 8 + len(j) + 8 + len(blobs)) + struct.pack('<II', len(j), 0x4E4F534A) + j + struct.pack('<II', len(blobs), 0x004E4942) + blobs)
if __name__ == '__main__':
    d = np.load(sys.argv[1]); write(sys.argv[2], d['P'], d['N'], d['UV'], d['C'], d['F'], front=json.load(open(sys.argv[3]))['f'] if len(sys.argv) > 3 else (0, 0, 1)); print('wrote', sys.argv[2], len(d['P']), len(d['F']))
