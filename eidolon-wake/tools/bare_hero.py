"""Ione's model without the picture nobody reads (her colours are in her points): python3 -I tools/bare_hero.py in.glb out.glb"""
import sys, json, struct
b = open(sys.argv[1], 'rb').read(); n = struct.unpack('<I', b[12:16])[0]; j = json.loads(b[20:20 + n]); B = b[28 + n:]; iv = {i['bufferView'] for i in j.get('images', []) if 'bufferView' in i}
for k in ('images', 'textures', 'samplers', 'materials'): j.pop(k, None)
for m in j['meshes']:
    for p in m['primitives']: p.pop('material', None)
out, mp, nv = b'', {}, []
for i, v in enumerate(j['bufferViews']):
    if i in iv: continue
    o = v.get('byteOffset', 0); d = B[o:o + v['byteLength']]; out += b'\0' * (-len(out) % 4); mp[i] = len(nv); nv.append(dict(v, byteOffset=len(out))); out += d
out += b'\0' * (-len(out) % 4); j['bufferViews'] = nv; j['buffers'] = [dict(byteLength=len(out))]
for a in j['accessors']:
    if 'bufferView' in a: a['bufferView'] = mp[a['bufferView']]
s = json.dumps(j).encode(); s += b' ' * (-len(s) % 4); open(sys.argv[2], 'wb').write(struct.pack('<III', 0x46546C67, 2, 28 + len(s) + len(out)) + struct.pack('<II', len(s), 0x4E4F534A) + s + struct.pack('<II', len(out), 0x004E4942) + out); print(len(b), '->', 28 + len(s) + len(out))
