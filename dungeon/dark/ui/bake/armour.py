"""armour.sh calls it: from the pictures of the pieces to dark/ui/bake/armour.png, twelve sets across, helm chest hands feet down, 56 a piece. pieces() gives them to bake.py as "a:<slot>:<set>@<size>"."""
import os, sys, numpy as np
from PIL import Image
HERE = os.path.dirname(os.path.abspath(__file__)); SETS = "oath siege moss crow ash star candle bone rag king drown gold".split(); SLOTS = ["helm", "chest", "hands", "feet"]; BIG = 224
def small(rgb, a, s):                                                  # fewer, harder pixels, a dark line round them
    k = s - 2; im = lambda x: np.asarray(Image.fromarray(x).resize((k, k), Image.BOX)).astype(float); al = im((a * 255).astype(np.uint8)) / 255; c = np.stack([im((rgb[..., j] * a).astype(np.uint8)) for j in range(3)], -1) / np.maximum(al, .02)[..., None]
    on = np.zeros((s, s), bool); on[1:-1, 1:-1] = al > .42; o = np.zeros((s, s, 4), np.uint8); o[1:-1, 1:-1, :3] = np.clip(c, 0, 255); o[~on] = 0; o[on, 3] = 255; e = np.zeros_like(on)
    for dy in (-1, 0, 1):
        for dx in (-1, 0, 1): e |= np.roll(np.roll(on, dy, 0), dx, 1)
    o[e & ~on] = (6, 5, 8, 255); return o
def pieces():
    im = np.asarray(Image.open(os.path.join(HERE, "armour.png")).convert("RGBA")).astype(float); P = {}
    for y, sl in enumerate(SLOTS):
        for x, n in enumerate(SETS):
            q = im[y * BIG:(y + 1) * BIG, x * BIG:(x + 1) * BIG]
            for s in (56, 40, 30, 24): P["a:%s:%s@%d" % (sl, n, s)] = small(q[..., :3], q[..., 3] / 255, s)
    return P
if __name__ == "__main__":
    t = sys.argv[1]; out = np.zeros((4 * BIG, 12 * BIG, 4), np.uint8)
    for y, sl in enumerate(SLOTS):
        b, w = (np.asarray(Image.open("%s/%s-%s.png" % (t, sl, c)).convert("RGB")).astype(float) for c in ("000000", "ffffff")); n = b.shape[0]
        for x in range(12):
            q, u = b[:, x * n:(x + 1) * n], w[:, x * n:(x + 1) * n]; a = 1 - np.clip((u - q).mean(-1) / 200, 0, 1); a[a < .5] = 0; a[a >= .5] = 1
            ys, xs = np.nonzero(a); 
            if sl == "hands": a[ys.min() + int((xs.max() - xs.min()) * 1.06):] = 0; ys, xs = np.nonzero(a)      # not the whole arm
            y0, y1, x0, x1 = ys.min(), ys.max() + 1, xs.min(), xs.max() + 1; m = max(y1 - y0, x1 - x0) + 4; cy, cx = (y0 + y1) // 2, (x0 + x1) // 2; pad = n
            Q = np.pad(np.dstack([q, a * 255]), ((pad, pad), (pad, pad), (0, 0)))[cy + pad - m // 2:cy + pad - m // 2 + m, cx + pad - m // 2:cx + pad - m // 2 + m].copy()
            on = Q[..., 3] > 0; v = Q[..., :3][on]; k = 214. / max(np.percentile(v.max(-1), 96), 40); Q[..., :3] = np.clip(255 * (np.clip(Q[..., :3] * k / 255, 0, 1)) ** .82, 0, 255)      # every one as light as the others
            out[y * BIG:(y + 1) * BIG, x * BIG:(x + 1) * BIG] = np.asarray(Image.fromarray(Q.astype(np.uint8)).resize((BIG, BIG), Image.BOX))
    Image.fromarray(out).save(os.path.join(HERE, "armour.png"), optimize=True)
