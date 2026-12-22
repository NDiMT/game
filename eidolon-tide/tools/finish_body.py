"""The sculpted body made ready for a phone: fewer faces, the shade of her folds in her vertices (COLOR.a), her living picture
laid on from the front (UV); where she turns away from the front, the nearest colour that faces it (COLOR.rgb), so nothing is
drawn out in streaks. usage: python3.11 -I finish_body.py -- in.ply out fit.json faces picture.jpg"""
import bpy, sys, json, numpy as np
a = sys.argv[sys.argv.index('--') + 1:]; src, out, fit, nf = a[0], a[1], json.load(open(a[2])), int(a[3])
bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.wm.ply_import(filepath=src, forward_axis='Y', up_axis='Z')      # (coordinates as they are)
ob = [o for o in bpy.context.scene.objects if o.type == 'MESH'][0]; bpy.context.view_layer.objects.active = ob; ob.select_set(True); me = ob.data
d = ob.modifiers.new('few', 'DECIMATE'); d.ratio = nf / len(me.polygons); d.use_collapse_triangulate = True; bpy.ops.object.modifier_apply(modifier='few'); print('faces', len(me.polygons))
for f in me.polygons: f.use_smooth = True
ca = me.color_attributes.new(name='ao', type='BYTE_COLOR', domain='POINT'); me.color_attributes.active_color = ca; m = bpy.data.materials.new('s'); m.use_nodes = True; me.materials.append(m)
sc = bpy.context.scene; sc.render.engine = 'CYCLES'; sc.cycles.device = 'CPU'; sc.cycles.samples = 48; sc.world = bpy.data.worlds.new('w'); sc.world.light_settings.distance = 0.16; bpy.ops.object.bake(type='AO', target='VERTEX_COLORS')
n = len(me.vertices); co = np.empty(n * 3, np.float32); me.vertices.foreach_get('co', co); co = co.reshape(-1, 3); no = np.empty(n * 3, np.float32); me.vertices.foreach_get('normal', no); no = no.reshape(-1, 3)
ao = np.empty(n * 4, np.float32); ca.data.foreach_get('color', ao); ao = ao.reshape(-1, 4)[:, 0]
tn = json.load(open(a[5])) if len(a) > 5 else None                                                           # (the side the picture was painted from: sculpt/turn.py)
if tn:
    r, u, f = (np.array(tn[k], np.float32) for k in 'ruf'); q0, q1 = co @ r, co @ u; no2 = no @ f
    uv = np.c_[tn['x0'] + (q0 - tn['lo'][0]) / (tn['hi'][0] - tn['lo'][0]) * (tn['x1'] - tn['x0']), tn['y0'] + (tn['hi'][1] - q1) / (tn['hi'][1] - tn['lo'][1]) * (tn['y1'] - tn['y0'])]
else:
    uv = np.c_[fit['x0'] + (co[:, 0] - fit['mx0']) / (fit['mx1'] - fit['mx0']) * (fit['x1'] - fit['x0']), fit['y0'] + (fit['my1'] - co[:, 1]) / (fit['my1'] - fit['my0']) * (fit['y1'] - fit['y0'])]; no2 = no[:, 2]
if len(a) > 6: import os; w = np.load(a[6]); gx, gy = (uv[:, 0] * w.shape[1]).astype(int).clip(0, w.shape[1] - 1), (uv[:, 1] * w.shape[0]).astype(int).clip(0, w.shape[0] - 1); uv = uv + w[gy, gx]   # (small shifts: sculpt/warp.py)
front = np.clip((no2 - 0.10) / 0.35, 0, 1)
im = bpy.data.images.load(a[4]); iw, ih = im.size; px = np.empty(iw * ih * 4, np.float32); im.pixels.foreach_get(px); px = px.reshape(ih, iw, 4)[::-1, :, :3]
q = 12; sm = px[: ih // q * q, : iw // q * q].reshape(ih // q, q, iw // q, q, 3).mean((1, 3))                # (the picture in broad strokes)
col = sm[np.clip((uv[:, 1] * ih / q).astype(int), 0, ih // q - 1), np.clip((uv[:, 0] * iw / q).astype(int), 0, iw // q - 1)]
from mathutils.kdtree import KDTree
ok = np.where(no2 > 0.45)[0]; kd = KDTree(len(ok))
for i in ok: kd.insert(co[i], int(i))
kd.balance(); far = np.where(no2 <= 0.45)[0]; near = np.array([[t[1] for t in kd.find_n(co[i], 4)] for i in far]); c2 = col.copy(); c2[far] = col[near].mean(1); col = c2
K = fit['K']; Y0 = fit['my0']; P = np.c_[co[:, 0] * K, (co[:, 1] - Y0) * K, co[:, 2] * K]
F = np.empty(len(me.polygons) * 3, np.int32); me.polygons.foreach_get('vertices', F); F = F.reshape(-1, 3)
np.savez(out + '.npz', P=P.astype(np.float32), N=no.astype(np.float32), UV=uv.astype(np.float32), C=np.c_[col, ao].astype(np.float32), F=F); print('ao', ao.min(), ao.mean(), 'front', front.mean(), 'colour', col.mean(0))
