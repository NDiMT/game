"""The living painting made ready to lie on the body: its figure found on its flat ground, checked against the statue's own render
(and shifted or stretched the little it has drifted), its colours drawn out past its outline, its lowest folds kept.
usage: lay.py painting.png portrait.png out.jpg"""
import sys, numpy as np
from PIL import Image
from scipy import ndimage as nd
P = np.asarray(Image.open(sys.argv[2]).convert('RGB').resize((1024, 1024))).astype(float); A = np.asarray(Image.open(sys.argv[1]).convert('RGB').resize((1024, 1024), Image.LANCZOS)).astype(float)
def mask(x):
    bg = np.median(np.r_[x[:20].reshape(-1, 3), x[-20:].reshape(-1, 3), x[:, :20].reshape(-1, 3), x[:, -20:].reshape(-1, 3)], 0); m = np.abs(x - bg).sum(-1) > 70; m = nd.binary_opening(m, iterations=1); l, n = nd.label(m); m = l == 1 + int(np.argmax(nd.sum(m, l, range(1, n + 1)))); return nd.binary_fill_holes(m)
mp, ma = mask(P), mask(A); box = lambda m: (np.where(m.any(0))[0][[0, -1]], np.where(m.any(1))[0][[0, -1]]); print('statue', *box(mp), 'painting', *box(ma), 'iou', round((mp & ma).sum() / (mp | ma).sum(), 4))
best = (0, None)
for sx in (0.99, 1.0, 1.01):
    for sy in (0.99, 1.0, 1.01):
        for dx in range(-8, 9, 2):
            for dy in range(-8, 9, 2):
                y, x = np.mgrid[0:1024:4, 0:1024:4]; u = ((x - 512) / sx + 512 - dx).round().astype(int).clip(0, 1023); v = ((y - 512) / sy + 512 - dy).round().astype(int).clip(0, 1023); q = ma[v, u]; w = mp[::4, ::4]; s = (q & w).sum() / (q | w).sum()
                if s > best[0]: best = (s, (sx, sy, dx, dy))
s, (sx, sy, dx, dy) = best; print('laid', round(s, 4), best[1]); y, x = np.mgrid[0:1024, 0:1024].astype(float); u, v = (x - 512) / sx + 512 - dx, (y - 512) / sy + 512 - dy
A = np.stack([nd.map_coordinates(A[..., k], [v, u], order=1, mode='nearest') for k in range(3)], -1); m = nd.map_coordinates(ma.astype(float), [v, u], order=1) > 0.5
core = nd.binary_erosion(m, iterations=5); i = nd.distance_transform_edt(~core, return_distances=False, return_indices=True); c = A[i[0], i[1]]; Image.fromarray(c.clip(0, 255).astype(np.uint8)).save(sys.argv[3], quality=92)
