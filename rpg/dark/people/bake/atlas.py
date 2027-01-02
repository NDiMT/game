# Where a piece of skin lies in our pictures (1024 x 1024, y down). The head stands upright and its face takes most of the room; left and right limbs share one piece.
import numpy as np
S = 1024; HH = 704
def _spread(lo, hi, mid, a, sig, size):
    x = np.linspace(lo, hi, 2001); d = 1 + a * np.exp(-((x - mid) / sig) ** 2); c = np.concatenate([[0], np.cumsum((d[1:] + d[:-1]) / 2)]); return x, c / c[-1] * size
VX, VP = _spread(.143, .824, .4835, 2.3, .095, S - 8); UX, UP = _spread(.636, .999, .868, 1.5, .075, HH - 6)
def head(uv): return np.stack([np.interp(uv[:, 1], VX, VP) + 4, np.interp(uv[:, 0], UX, UP) + 3], 1)
def head_back(p): return np.stack([np.interp(p[:, 1] - 3, UP, UX), np.interp(p[:, 0] - 4, VP, VX)], 1)
# the rest: [u0, v0, u1, v1] of theirs -> [x, y, w, h] of ours; upright as it is
BOX = {'neck': ((.110, .645, .651, .980), (4, HH + 6, 300, 178)), 'hand': ((.568, .009, .765, .198), (310, HH + 6, 300, 288)), 'foot': ((.196, .008, .368, .171), (616, HH + 6, 180, 172)), 'fore': ((.636, .755, .757, .880), (804, HH + 6, 160, 150)), 'shin': ((.478, .134, .640, .312), (804, HH + 164, 160, 140)), 'mouth': ((.756, .010, .926, .138), (4, HH + 190, 150, 120))}
def box(uv, k): (a, b, c, d), (x, y, w, h) = BOX[k]; return np.stack([x + (uv[:, 0] - a) / (c - a) * w, y + (d - uv[:, 1]) / (d - b) * h], 1)
def box_back(p, k): (a, b, c, d), (x, y, w, h) = BOX[k]; return np.stack([a + (p[:, 0] - x) / w * (c - a), d - (p[:, 1] - y) / h * (d - b)], 1)
MIRROR = {'hand': 1.1235, 'foot': .389, 'fore': .761, 'shin': .761}
def which(uv, prt):
    k = np.full(len(uv), '', object); hd = (uv[:, 0] > .6405) & (uv[:, 1] > .1485) & (uv[:, 1] < .82) & np.isin(prt, [0]); k[hd] = 'head'; k[np.isin(prt, [0, 1]) & ~hd] = 'neck'; k[prt == 2] = 'mouth'
    a = prt == 3; h = a & (uv[:, 1] < .1985); k[h] = 'hand'; k[a & ~h] = 'fore'; a = prt == 4; h = a & (uv[:, 1] < .1695) & (uv[:, 0] < .367); k[h] = 'foot'; k[a & ~h] = 'shin'; return k
def place(uv, prt, x, wed, isx):
    k = which(uv, prt); o = np.zeros_like(uv)
    for n in ('head', 'neck', 'mouth', 'hand', 'foot', 'fore', 'shin'):
        m = (k == n) & ~isx
        if not m.any(): continue
        u = uv[m].copy()
        if n in MIRROR: lo, hi = BOX[n][0][0], BOX[n][0][2]; mid = MIRROR[n] / 2; r = u[:, 0] < mid if (lo + hi) / 2 > mid else u[:, 0] > mid; u[r, 0] = MIRROR[n] - u[r, 0]
        p = head(u) if n == 'head' else box(u, n); o[m] = p / S
        if n != 'head': b = BOX[n][1]; print(n, m.sum(), 'in', u.min(0).round(3), u.max(0).round(3), 'px', p.min(0).round(), p.max(0).round(), 'box', b)
        else: print('head', p.min(0).round(), p.max(0).round())
    return o
