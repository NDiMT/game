"""veiled.py : the veiled woman of the first game's sea (its props/observer_veiled.glb, the owner's own model), made light for the house's niche: python3.11 tools/tower/veiled.py <observer_veiled.glb> [faces]
-> tools/tower/veiled.npz (P 1 high from her foot at 0, facing z; N taken from the fine model; F). Only needed again to change her"""
import sys, os, numpy as np, bpy
from scipy.spatial import cKDTree
bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=sys.argv[1]); o = [q for q in bpy.data.objects if q.type == 'MESH'][0]; bpy.context.view_layer.objects.active = o; o.select_set(True)
def get(m):
    m.calc_loop_triangles(); P = np.array([o.matrix_world @ v.co for v in m.vertices]); F = np.array([t.vertices[:] for t in m.loop_triangles]); return np.c_[P[:, 1], P[:, 2], P[:, 0]], F      # (she looks along x; here along z, y up)
m = bpy.ops.mesh; bpy.ops.object.mode_set(mode='EDIT'); m.select_all(action='SELECT'); m.remove_doubles(threshold=1e-4); bpy.ops.object.mode_set(mode='OBJECT'); P0, F0 = get(o.data)
d = o.modifiers.new('d', 'DECIMATE'); d.ratio = (int(sys.argv[2]) if len(sys.argv) > 2 else 3000) / len(F0); P, F = get(o.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh())
c = np.cross(P0[F0[:, 1]] - P0[F0[:, 0]], P0[F0[:, 2]] - P0[F0[:, 0]]); N0 = np.zeros_like(P0); [np.add.at(N0, F0[:, k], c) for k in range(3)]; N0 /= np.linalg.norm(N0, axis=1, keepdims=True) + 1e-12
g = np.cross(P[F[:, 1]] - P[F[:, 0]], P[F[:, 2]] - P[F[:, 0]]); out = np.sign((g * (P[F].mean(1) - P.mean(0))).sum()); k = cKDTree(P0).query(P, 6)[1]; N = N0[k].mean(1); N /= np.linalg.norm(N, axis=1, keepdims=True) + 1e-12
lo, hi = P.min(0), P.max(0); P = (P - [(lo[0] + hi[0]) / 2, lo[1], (lo[2] + hi[2]) / 2]) / (hi[1] - lo[1]); print(len(F), 'faces', 'size', np.ptp(P, 0).round(3), 'winding', out)
np.savez_compressed(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'veiled.npz'), P=P.astype('f4'), N=N.astype('f4'), F=F.astype('i4'))
