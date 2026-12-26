# water.py tex/water.png : the sea's one still pattern, 512 x 512, that goes on without a seam (a piece of TILE metres; sea.gdshaderinc lays it over the sea, fixed to the world). Then `--import`.
# Red: the net of light that a gentle swell, going all ways alike, throws together (true caustics: light bent by each slope of it, gathered), soft. Green: the swell itself, 0.5 its middle: large round shapes, no way of its own.
# All ways alike, so that from whichever side one looks the same shapes lie there, only turned; nothing in it needs to face the eye
import sys, numpy as np
from PIL import Image
N, TILE = 512, 21.0; rng = np.random.default_rng(int(sys.argv[2]) if len(sys.argv) > 2 else 7)
f = np.fft.fftfreq(N, 1.0 / N); KX, KY = np.meshgrid(f, f); K = np.hypot(KX, KY)      # waves in the piece
def field(lo, hi):                                                            # a swell of waves lo to hi metres long, going all ways, each by chance; its mean 0, its spread 1
    a, b = TILE / hi, TILE / lo; w = np.exp(-((K - 0.5 * (a + b)) / (0.36 * (b - a))) ** 2 * 0.5) * (K > 0.5); h = np.fft.ifft2(np.fft.fft2(rng.standard_normal((N, N))) * w).real; return h / h.std()
def soft(a, s): return np.fft.ifft2(np.fft.fft2(a) * np.exp(-2.0 * (np.pi * K * s / N) ** 2)).real      # s in texels
def net(h, deep, s):                                                          # light that falls through it, bent by its slopes, on a floor so deep below
    q = 6; u = np.arange(N * q) / q; F = np.fft.fft2(h); k = 2j * np.pi / N; gx, gy = np.fft.ifft2(F * KX * k).real, np.fft.ifft2(F * KY * k).real
    from scipy.ndimage import map_coordinates as mc
    Y, X = np.meshgrid(u, u, indexing='ij'); dx = mc(gx, [Y, X], order=1, mode='grid-wrap'); dy = mc(gy, [Y, X], order=1, mode='grid-wrap'); x, y = (X - deep * dx).ravel(), (Y - deep * dy).ravel()
    i, j = np.floor(x).astype(int), np.floor(y).astype(int); a, b = x - i, y - j; o = np.zeros((N, N))
    for di, wy in ((0, 1 - b), (1, b)):
        for dj, wx in ((0, 1 - a), (1, a)): o += np.bincount(((j + di) % N) * N + (i + dj) % N, wx * wy, N * N).reshape(N, N)
    return soft(o / q / q, s)
if __name__ == '__main__':
    h = field(3.2, 7.6); n = net(h, 185.0, 2.0); n = n / (n + 1.0); lo, hi = np.percentile(n, [1, 99.7]); n = np.clip((n - lo) / (hi - lo), 0, 1); g = field(3.0, 7.0)
    im = np.stack([n, np.clip(0.5 + g / 6.0, 0, 1), np.zeros_like(n)], -1); Image.fromarray(np.uint8(np.round(im * 255))).save(sys.argv[1], optimize=True); print('net mean %.2f spread %.2f' % (n.mean(), n.std()))
