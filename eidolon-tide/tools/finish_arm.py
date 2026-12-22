"""Her arm: two bones (fore at the elbow, hand at the wrist), the palm's place found by rays, written with its skin.
usage: python finish_arm.py <arm.npz from finish_body> <arm.ply> <fit.json> <models dir>"""
import sys, json, numpy as np, trimesh
from glb import write
d = np.load(sys.argv[1]); fit = json.load(open(sys.argv[3])); out = sys.argv[4]; P, N, UV, C, F = d['P'], d['N'], d['UV'], d['C'], d['F']
x0, x1 = P[:, 0].min(), P[:, 0].max(); L = x1 - x0; m = trimesh.Trimesh(P, F, process=False)
def sect(x, w=0.02): s = P[np.abs(P[:, 0] - x) < w * L]; return s
wx = x0 + 0.55 * L; w = sect(wx); wrist = np.array([wx, (w[:, 1].min() + w[:, 1].max()) / 2, (w[:, 2].min() + w[:, 2].max()) / 2])
e = sect(x0 + 0.93 * L, 0.04); elbow = np.array([x0 + 0.93 * L, (e[:, 1].min() + e[:, 1].max()) / 2, (e[:, 2].min() + e[:, 2].max()) / 2])
px = x0 + 0.33 * L; h = sect(px); best = []
for z in np.linspace(h[:, 2].min(), h[:, 2].max(), 15)[4:-4]:
    q, _, _ = m.ray.intersects_location([[px, P[:, 1].max() + 1, z]], [[0, -1, 0]], multiple_hits=False)
    if len(q): best.append(q[0])
palm = np.mean(best, 0)
ax = (elbow - wrist) / np.linalg.norm(elbow - wrist); tt = (P - wrist) @ ax; k = np.clip((tt - 0.62 * np.linalg.norm(elbow - wrist)) / (0.5 * np.linalg.norm(elbow - wrist)), 0, 1); k = 1 - 0.62 * k * k * (3 - 2 * k)
foot = wrist + tt[:, None] * ax; P = np.where((tt > 0)[:, None], foot + (P - foot) * k[:, None], P).astype(np.float32)      # (toward the elbow it draws in, so nothing of it comes out through her cloak)
s = 0.10 * L; along = (P[:, 0] - wx) * 0.75 + (wrist[1] - P[:, 1]) * 0.65; t = np.clip((along + s) / (2 * s), 0, 1); fw = t * t * (3 - 2 * t)
J = np.zeros((len(P), 4), np.uint8); J[:, 1] = 1; W = np.zeros((len(P), 4), np.float32); W[:, 0] = fw; W[:, 1] = 1 - fw
write(out + '/arm.glb', P, N, UV, C, F, dict(J=J, W=W, bones=[('fore', elbow), ('hand', wrist)]), 'arm')
S = json.load(open(out + '/stage.json')); S['palm'] = palm.round(4).tolist(); json.dump(S, open(out + '/stage.json', 'w'), indent=1)
print('arm', len(F), 'length', round(float(L), 2), 'wrist', wrist.round(2), 'elbow', elbow.round(2), 'palm', palm.round(2), 'forearm', round(float(np.linalg.norm(elbow - wrist)), 2))
