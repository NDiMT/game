"""weapons.sh calls it: from the pictures of the models to dark/ui/bake/weapons.png, five elements across, a family a row, 192 a piece. pieces() gives them to bake.py as "w:<family>[:<element>]@<size>"."""
import os, sys, numpy as np
from PIL import Image
from armour import small
HERE = os.path.dirname(os.path.abspath(__file__)); FAMS = "axe greatsword repeater chakram orb lantern mace2 icon".split(); ELEM = ["", ":fire", ":frost", ":spark", ":rot"]; BIG = 192; NEAR = {"axe": .66, "greatsword": .70, "mace2": .60, "icon": .80}
def pieces():
    im = np.asarray(Image.open(os.path.join(HERE, "weapons.png")).convert("RGBA")).astype(float); P = {}
    for y, f in enumerate(FAMS):
        for x, e in enumerate(ELEM):
            q = im[y * BIG:(y + 1) * BIG, x * BIG:(x + 1) * BIG]
            for s in ((56, 40, 30, 24) if not e else (56,)): P["w:%s%s@%d" % (f, e, s)] = small(q[..., :3], q[..., 3] / 255, s)
    return P
if __name__ == "__main__":
    b, w = (np.asarray(Image.open("%s/%s.png" % (sys.argv[1], c)).convert("RGB")).astype(float) for c in ("000000", "ffffff")); n = b.shape[1] // 5; out = np.zeros((8 * BIG, 5 * BIG, 4), np.uint8)
    for y in range(8):
        for x in range(5):
            q, u = (k[y * n:(y + 1) * n, x * n:(x + 1) * n] for k in (b, w)); a = np.where(1 - np.clip((u - q).mean(-1) / 200, 0, 1) >= .5, 1, 0); ys, xs = np.nonzero(a); y0, y1, x0, x1 = ys.min(), ys.max() + 1, xs.min(), xs.max() + 1; m = max(y1 - y0, x1 - x0) + 4; cy, cx = (y0 + y1) // 2, (x0 + x1) // 2
            if FAMS[y] in NEAR: k = NEAR[FAMS[y]]; m0 = m; m = int(m * k); cy = y0 + m // 2 - 2; cx = x1 - m // 2 + 2; cx, cy = (x0 + m // 2 - 2, y1 - m // 2 + 2) if FAMS[y] == "greatsword" else (cx, cy)      # the head is what one knows it by
            Q = np.pad(np.dstack([q, a * 255]), ((n, n), (n, n), (0, 0)))[cy + n - m // 2:cy + n - m // 2 + m, cx + n - m // 2:cx + n - m // 2 + m].copy(); on = Q[..., 3] > 0; v = Q[..., :3][on]; k = 220. / max(np.percentile(v.max(-1), 95), 40); Q[..., :3] = np.clip(255 * np.clip(Q[..., :3] * k / 255, 0, 1) ** .80, 0, 255)
            out[y * BIG:(y + 1) * BIG, x * BIG:(x + 1) * BIG] = np.asarray(Image.fromarray(Q.astype(np.uint8)).resize((BIG, BIG), Image.BOX))
    Image.fromarray(out).save(os.path.join(HERE, "weapons.png"), optimize=True)
