# The sheet one reads (rpg/ui/paper.gd): old, folded twice, torn at its edge.  python3 paper.py ../paper.png.bin
import sys, numpy as np
from PIL import Image
R = np.random.default_rng(11); W, H = 420, 256
F = np.hypot(np.fft.fftfreq(H)[:, None], np.fft.fftfreq(W))
def cloud(s): n = np.fft.ifft2(np.fft.fft2(R.standard_normal((H, W))) * np.exp(-2 * (np.pi * s * F) ** 2)).real; return n / np.abs(n).max()
y, x = np.mgrid[0:H, 0:W]; edge = np.minimum(np.minimum(x, W - 1 - x), np.minimum(y, H - 1 - y)).astype(float)
tear = 6 + 5 * cloud(9) + 3.2 * cloud(2.2); inn = edge - tear
v = 0.80 + 0.085 * cloud(26) + 0.05 * cloud(7) + 0.035 * cloud(1.1)
v -= 0.30 * np.exp(-np.clip(inn, 0, None) / 13.0) + 0.16 * np.exp(-np.clip(inn, 0, None) / 3.0)
for a, at in ((x, W * 0.335), (x, W * 0.668), (y, H * 0.52)): d = a - at + 1.6 * cloud(16); v += 0.055 * np.exp(-((d - 1.6) / 1.3) ** 2) - 0.105 * np.exp(-((d + 0.6) / 1.1) ** 2) - 0.03 * np.exp(-(d / 14.0) ** 2)
for cx, cy, r in ((352, 205, 27), (60, 36, 12)): d = np.hypot(x - cx, y - cy) + 3 * cloud(8); v -= 0.055 * np.exp(-((d - r) / 1.7) ** 2) + 0.03 * (d < r)
v = np.round(np.clip(v, 0, 1) * 26) / 26                                   # few tones: it is painted like everything else
a, b, c = np.array([46, 30, 22.]), np.array([158, 122, 82.]), np.array([224, 199, 152.]); t = np.clip((v - 0.35) / 0.52, 0, 1)[..., None]
rgb = np.where(t < 0.5, a + (b - a) * t * 2, b + (c - b) * (t - 0.5) * 2); al = np.where(inn > 0, 255, 0)
Image.fromarray(np.dstack([rgb, al]).astype(np.uint8), "RGBA").quantize(64, method=2).convert("RGBA").save(sys.argv[1], "PNG", optimize=True)
