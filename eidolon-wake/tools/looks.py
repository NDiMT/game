"""the paintings -> the game's pictures: her colours carried past her outline (no sky in her edge), the face with half open and open eyes as a small picture of its own, the empty sea.
python3 -I tools/looks.py <paint dir> tex/"""
import cv2, numpy as np, sys
D, O = sys.argv[1] + '/', sys.argv[2] + '/'; m = cv2.imread(D + 'mask.png', 0) > 127; k = cv2.erode(m.astype(np.uint8), np.ones((7, 7), np.uint8)) > 0
d, l = cv2.distanceTransformWithLabels((~k).astype(np.uint8), cv2.DIST_L2, 5, labelType=cv2.DIST_LABEL_PIXEL)
def carry(I):
    v = np.zeros((l.max() + 1, 3), np.float32); v[l[k]] = I[k]; C = np.where(k[..., None], I, v[l]); far = cv2.resize(cv2.GaussianBlur(cv2.resize(C, None, fx=.1, fy=.1, interpolation=cv2.INTER_AREA), (0, 0), 5), (C.shape[1], C.shape[0])); w = np.clip((d - 14) / 40, 0, 1)[..., None]; return C * (1 - w) + far * w
w = lambda n, I, q: cv2.imwrite(O + n, (I + .5).clip(0, 255).astype(np.uint8), [cv2.IMWRITE_WEBP_QUALITY, q])
rd = lambda n: cv2.imread(D + n).astype(np.float32)
A = rd('alive.png'); B = rd('alive_red.png'); yy = np.arange(A.shape[0])[:, None, None]; q = np.clip((yy - 1330) / 160., 0, 1); q = q * q * (3 - 2 * q); lo = lambda I: cv2.GaussianBlur(I[1330:1490], (0, 0), 30).mean((0, 1)); A = A * (1 - q) + (B + (lo(A) - lo(B)) * .5) * q      # from her waist down all red cloth, no hem to end on
w('marble.webp', carry(rd('marble.png')), 93); w('alive.webp', carry(A), 91)
x0, y0, x1, y1 = 600, 560, 1048, 1008                                          # her face: lids, brows, mouth
for n in ('eyes_half', 'eyes_open'):                                          # only what differs, laid at the same tone as the sleeping face about it
    E = rd(n + '.png'); g = lambda I: cv2.GaussianBlur(I[y0:y1, x0:x1], (0, 0), 46); w(n + '.webp', E[y0:y1, x0:x1] + (g(A) - g(E)) * .8, 93)
b = cv2.GaussianBlur(cv2.copyMakeBorder(rd('sea.png'), 160, 160, 160, 160, cv2.BORDER_REFLECT), (0, 0), 44)[160:-160, 160:-160]; b = cv2.resize(b, (768, 1376), interpolation=cv2.INTER_AREA); w('sea.webp', b + np.random.default_rng(2).normal(size=b.shape[:2] + (1,)) * .7, 100)
v = cv2.imread(D + 'vein.png').astype(np.float32); v = v / np.maximum(cv2.GaussianBlur(v, (0, 0), 160), 1) * v.mean((0, 1)); w('vein.webp', v, 92)
