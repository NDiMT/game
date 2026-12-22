"""The sculpted body seen square from the side its living picture is to be painted from, on green, and how each point of it falls
on that picture (the same keys as turn.py). The image model then paints this very statue alive, so the picture lies on the forms.
usage: python3.11 -I portrait.py -- body.ply out.png turn.json [turn] [pitch]"""
import bpy, sys, math, json
import numpy as np
from mathutils import Vector
a = sys.argv[sys.argv.index('--') + 1:]; src, out, js = a[:3]; yaw, pit = math.radians(float(a[3]) if len(a) > 3 else -20), math.radians(float(a[4]) if len(a) > 4 else 6)
f = np.array([math.sin(yaw) * math.cos(pit), math.sin(pit), math.cos(yaw) * math.cos(pit)]); r = np.array([math.cos(yaw), 0, -math.sin(yaw)]); u = np.cross(f, r)
bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.wm.ply_import(filepath=src, forward_axis='Y', up_axis='Z'); sc = bpy.context.scene
ob = [o for o in sc.objects if o.type == 'MESH'][0]; me = ob.data
for p in me.polygons: p.use_smooth = True
v = np.empty(len(me.vertices) * 3, np.float32); me.vertices.foreach_get('co', v); v = v.reshape(-1, 3); q = np.c_[v @ r, v @ u]; lo, hi = q.min(0), q.max(0); c = (lo + hi) / 2; W = float((hi - lo).max() * 1.12)
m = bpy.data.materials.new('m'); m.use_nodes = True; b = m.node_tree.nodes['Principled BSDF']; b.inputs['Base Color'].default_value = (.80, .79, .78, 1); b.inputs['Roughness'].default_value = .65; me.materials.clear(); me.materials.append(m)
w = bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True; w.node_tree.nodes['Background'].inputs[0].default_value = (.80, .85, 1, 1); w.node_tree.nodes['Background'].inputs[1].default_value = .55
s = bpy.data.lights.new('s', 'SUN'); s.energy = 2.6; s.angle = .25; s.color = (1, .95, .88); so = bpy.data.objects.new('s', s); sc.collection.objects.link(so); so.rotation_euler = Vector(-(f * .7 + r * .55 + u * .8)).to_track_quat('-Z', 'Y').to_euler()
cd = bpy.data.cameras.new('c'); cd.type = 'ORTHO'; cd.ortho_scale = W; co = bpy.data.objects.new('c', cd); sc.collection.objects.link(co); sc.camera = co
from mathutils import Matrix
co.matrix_world = Matrix.Translation(Vector(r * c[0] + u * c[1] + f * 6)) @ Matrix((r, u, f)).transposed().to_4x4()
sc.render.engine = 'CYCLES'; sc.cycles.samples = 40; sc.cycles.use_denoising = True; sc.render.resolution_x = sc.render.resolution_y = 1536; sc.view_settings.view_transform = 'Standard'; sc.render.film_transparent = True; sc.render.filepath = out; bpy.ops.render.render(write_still=True)
from PIL import Image
i = Image.open(out).convert('RGBA'); g = Image.new('RGBA', i.size, (0, 190, 0, 255)); g.alpha_composite(i); g.convert('RGB').save(out)
json.dump(dict(r=r.tolist(), u=u.tolist(), f=f.tolist(), lo=lo.tolist(), hi=hi.tolist(), x0=.5 + (lo[0] - c[0]) / W, x1=.5 + (hi[0] - c[0]) / W, y0=.5 - (hi[1] - c[1]) / W, y1=.5 - (lo[1] - c[1]) / W), open(js, 'w'), default=float)
