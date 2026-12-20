"""Thin a built world's rock for a phone (it is drawn twice, once for the eye and once for the reflection): every
mesh whose name holds the given word is decimated to the given ratio; the rest is left as built.
usage: python3.11 -I tools/decimate.py -- <in.glb> <out.glb> <word> <ratio>"""
import bpy, sys
a = sys.argv[sys.argv.index('--') + 1:]
src, dst, word, ratio = a[0], a[1], a[2], float(a[3])
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=src)
for o in bpy.context.scene.objects:
    if o.type == 'MESH' and word in o.name.lower():
        n0 = len(o.data.polygons)
        m = o.modifiers.new('dec', 'DECIMATE'); m.ratio = ratio
        bpy.context.view_layer.objects.active = o; bpy.ops.object.modifier_apply(modifier='dec')
        print('DECIMATED', o.name, n0, '->', len(o.data.polygons))
bpy.ops.export_scene.gltf(filepath=dst, export_format='GLB', export_vertex_color='ACTIVE', export_apply=True)
print('DONE')
