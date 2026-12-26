#!/usr/bin/env python3
# sky.py <out.png> [preview.png] : THE SKY, one whole round of it (then --import). Across: the bearing, the sun in the middle of the picture (0.5), the moon at its ends; down: how high over the place
# where the sea is lost in the air (HI .. LO metres). rgb: the air itself; alpha: wide soft banks of cloud, looked up apart, for they lie nearer than the sky and drift. shaders/sky.gdshaderinc reads it.
import sys, numpy as np
from PIL import Image
W, H, HI, LO = 512, 256, 24.0, -6.0
# the air at each bearing (degrees to the right of the sun): high up, in the middle, low by the sea. At home (-20 .. 20) as it always was: rose at the left, lilac at the right
KEYS = {-20: [(1.0, .82, .715), (.985, .90, .83), (.88, .925, .885)],
        20: [(.835, .745, .915), (.875, .845, .925), (.80, .885, .915)],
        62: [(.775, .720, .925), (.900, .840, .930), (.80, .885, .925)],
        100: [(.700, .700, .920), (.905, .825, .915), (.785, .880, .930)],      # the sun away to the left: violet, its rose low down
        150: [(.605, .690, .895), (.880, .800, .905), (.745, .865, .935)],
        190: [(.590, .705, .895), (.900, .815, .900), (.735, .865, .940)],      # over against it: the deep of the sky, a belt of rose, the moon
        232: [(.735, .725, .885), (.955, .835, .875), (.795, .885, .925)],
        268: [(.945, .745, .795), (.990, .870, .835), (.870, .915, .905)],      # the sun away to the right: coral and honey
        305: [(1.0, .785, .720), (1.0, .895, .815), (.890, .925, .885)]}
K = sorted(KEYS); K = [K[-1] - 360] + K + [K[0] + 360]; C = np.array([KEYS[(k + 20) % 360 - 20] for k in K])      # (key, height, rgb)
s = (np.arange(W) + .5) / W * 360 - 180; s = np.where(s < K[0], s + 360, s)
def ramp(s):      # evenly from key to key, at rest in each (as the home sky lies between its two)
    i = np.clip(np.searchsorted(K, s) - 1, 0, len(K) - 2); a, b = np.array(K)[i], np.array(K)[i + 1]; t = (s - a) / (b - a); t = .35 * t + .65 * t * t * (3 - 2 * t); return C[i] * (1 - t)[:, None, None] + C[i + 1] * t[:, None, None]
sm = lambda a, b, x: (lambda t: t * t * (3 - 2 * t))(np.clip((x - a) / (b - a), 0, 1))
up = HI - (np.arange(H) + .5) / H * (HI - LO); R = ramp(s); U = up[:, None, None]
rgb = R[None, :, 1] + (R[None, :, 0] - R[None, :, 1]) * sm(1.5, 13., U); rgb += (R[None, :, 2] - rgb) * sm(6., -4., U)
# the banks: each some long low lenses grown together, its outline clear above, melting away below, thin to nothing at both ends
rng = np.random.default_rng(8); X = (np.arange(W * 2) + .5) / W * 180 - 180; A = np.zeros((H * 2, W * 2)); upc = (HI - (np.arange(H * 2) + .5) / (H * 2) * (HI - LO))[:, None]
BANKS = [(-68, 8.4, 1.1), (-37, 4.8, .9), (33, 9.0, .8), (58, 4.8, 1.1), (98, 7.8, 1.15), (128, 4.2, .9), (152, 9.4, .9), (-172, 5.4, 1.1), (-138, 8.8, 1.), (-104, 4.6, 1.15), (4, 2.3, .8)]      # its bearing, its height, its size
for b, h, g in BANKS:
    B = 0; m = rng.choice([-1, 1])
    for dx, dh, dw, dt in [(0, 0, 27, .62), (rng.uniform(-12, -5), .26, rng.uniform(9, 15), rng.uniform(.5, .8)), (rng.uniform(1, 6), .34, rng.uniform(8, 12), rng.uniform(.6, .95)), (rng.uniform(13, 18), rng.uniform(-.45, -.2), 18, .42), (rng.uniform(-22, -15), rng.uniform(-.5, .2), 14, .36)]:
        w, t, c, hh = g * dw, g * dt, b + dx * g * m, h + dh * g; d = ((X - c + 180) % 360 - 180) / w; e = np.clip(1 - d * d, 0, 1)
        top = (hh + t * e)[None]; bot = (hh - .30 * t * e)[None]; B = np.maximum(B, sm(.13, -.17, upc - top) * sm(-1.3 * g, .5 * g, upc - bot) * sm(0, .6, e)[None])
    A = np.maximum(A, B * .8)
k = np.array([1, 4, 6, 4, 1]) / 16.
for ax in (0, 1):
    P = np.concatenate([A[:, -4:], A, A[:, :4]], 1) if ax else np.pad(A, ((4, 4), (0, 0)), 'edge'); A = sum(k[i] * np.take(P, np.arange(A.shape[ax]) + i + 2, ax) for i in range(5))
A = A.reshape(H, 2, W, 2).mean((1, 3)); A *= sm(HI, HI - 6, up)[:, None]
Image.fromarray((np.dstack([rgb, A]).clip(0, 1) * 254.99 + rng.random((H, W, 4))).clip(0, 255).astype(np.uint8)).save(sys.argv[1])      # (each step from one tone to the next strewn, or it would show as an upright line)
if len(sys.argv) > 2:
    c = rgb + (np.array([1., .97, .945]) - rgb) * A[..., None] * .5; Image.fromarray((c.clip(0, 1) * 255).astype(np.uint8)).resize((1600, 480), 3).save(sys.argv[2])
