"""python3 dark/ui/bake/bake.py [kit [names of icons that have changed]]   -> dark/ui/atlas.png.bin (one picture for the whole interface) and dark/ui/atlas.json (where what is).
Icons: icons.py, what they are made of: parts.py, the light on them: paint.py, small letters: letters.py. The big letters are cut from two open fonts (fonts/*-OFL.txt)."""
import sys, os, json, numpy as np
from PIL import Image, ImageDraw, ImageFont
from concurrent.futures import ProcessPoolExecutor
import icons
from paint import Icon, RAMP, GLOW, KEY
HERE = os.path.dirname(os.path.abspath(__file__)); W = 1280
rng = np.random.default_rng(4)

def icon(a): n, s = a; i = Icon(s, seed=sum(map(ord, n))); icons.ALL[n](i); return i.render()
def depth(m, k):                                                              # how far inside, up to k
    d = np.zeros(m.shape); a = m.copy()
    for t in range(k): d += a; q = a.copy(); q[1:] &= a[:-1]; q[:-1] &= a[1:]; q[:, 1:] &= a[:, :-1]; q[:, :-1] &= a[:, 1:]; a = q if t % 2 == 0 else (q & np.roll(np.roll(a, 1, 0), 1, 1) & np.roll(np.roll(a, -1, 0), -1, 1) & np.roll(np.roll(a, 1, 0), -1, 1) & np.roll(np.roll(a, -1, 0), 1, 1))
    return d
def relief(mask, mat, bevel=6, ss=4, h=1., outline=True, noise=.06, top=.0, seed=1, lift=0.):       # a cut-out of metal, `ss` samples a pixel, bevel in samples
    d = depth(mask, bevel); d = d + 0; b = d.copy()
    for _ in range(2): b = (b + np.roll(b, 1, 0) + np.roll(b, -1, 0) + np.roll(b, 1, 1) + np.roll(b, -1, 1)) / 5
    gy, gx = np.gradient(b); n = np.stack([-gx * h, -gy * h, np.ones_like(b)], -1); n /= np.linalg.norm(n, axis=-1, keepdims=True); v = np.clip(n @ KEY, 0, 1); r = 2 * v[..., None] * n - KEY
    v = .06 + v * .78 + np.clip(r[..., 2], 0, 1) ** 9 * .28; H, L = mask.shape[0] // ss, mask.shape[1] // ss; pool = lambda a: a[:H * ss, :L * ss].reshape(H, ss, L, ss).mean((1, 3)); c = pool(mask * 1.); vv = pool(v * mask) / np.maximum(c, 1e-6)
    vv += (np.random.default_rng(seed).random((H, L)) - .5) * noise + top * (.5 - np.arange(H)[:, None] / H) + lift; on = c >= .5; R = RAMP[mat] if isinstance(mat, str) else mat; out = np.zeros((H, L, 4), np.uint8); out[on, :3] = R[np.clip((vv[on] * len(R)).astype(int), 0, len(R) - 1)]; out[on, 3] = 255
    if outline:
        e = np.zeros_like(on)
        for dy in (-1, 0, 1):
            for dx in (-1, 0, 1): e |= np.roll(np.roll(on, dy, 0), dx, 1)
        e &= ~on; out[e] = (6, 5, 8, 255)
    return out
def over(a, b, x=0, y=0): h, w = b.shape[:2]; q = a[y:y + h, x:x + w]; al = b[:q.shape[0], :q.shape[1], 3:] / 255.; q[..., :3] = (q[..., :3] * (1 - al) + b[:q.shape[0], :q.shape[1], :3] * al).astype(np.uint8); q[..., 3] = np.maximum(q[..., 3], b[:q.shape[0], :q.shape[1], 3]); return a

# ------------------------------------------------------------------ letters
def serif(all_):
    o = {}
    for ch, (top, rows) in all_.items():
        w = max(map(len, rows)); a = np.zeros((15, w + 2), bool)
        for y, r in enumerate(rows):
            for x, c in enumerate(r): a[1 + top + y, 1 + x] = c == "#"
        e = np.zeros_like(a)
        for dy in (-1, 0, 1):
            for dx in (-1, 0, 1): e |= np.roll(np.roll(a, dy, 0), dx, 1)
        im = np.zeros((*a.shape, 4), np.uint8); im[e] = (0, 0, 0, 255); im[a] = (255, 255, 255, 255); o[ch] = (im, w + 1)
    return o
def cut(font, size, chars, mat, axis=None, ss=4, bevel=6, gap=1, h=1., top=.0):              # letters as metal
    f = ImageFont.truetype(os.path.join(HERE, "fonts", font), size * ss); axis and f.set_variation_by_axes([axis]); up, down = f.getmetrics(); o = {}
    for ch in chars:
        l, t, r, b = f.getbbox(ch); w = int(np.ceil((r - l) / ss)) + 2; H = int(np.ceil((up + down) / ss)) + 2; im = Image.new("L", (w * ss, H * ss), 0); ImageDraw.Draw(im).text((ss - l, ss), ch, 255, font=f); o[ch] = (relief(np.array(im) > 110 - top * 200, mat, bevel, ss, h, seed=ord(ch), lift=top), w - 2 + gap)
    return o, int(round(up / ss)) + 1
def title(a="THE LOW SKY"):                                                         # the name of the game (rpg/ui/front.gd TITLE), forged and worn. The O of LOW is the round place without stars
    ss = 4; w, h = 420, 74; im = Image.new("L", (w * ss, h * ss), 0); d = ImageDraw.Draw(im); x = 0.; fs = {}
    for z in (62, 48): fs[z] = ImageFont.truetype(os.path.join(HERE, "fonts/Cinzel.ttf"), z * ss); fs[z].set_variation_by_axes([800])
    runs = [(ch, fs[62] if k == 0 or a[k - 1] == " " else fs[48]) for k, ch in enumerate(a)]; whole = sum(d.textlength(c, font=f) + (2 * ss if c != " " else -1 * ss) for c, f in runs); x = (w * ss - whole) / 2
    for c, f in runs: d.text((x, 60 * ss), c, 255, font=f, anchor="ls"); x += d.textlength(c, font=f) + (2 * ss if c != " " else -1 * ss)
    m = np.asarray(im) > 110
    r = np.random.default_rng(3); n = r.random((h // 3 + 2, w // 3 + 2)); yy, xx = np.mgrid[0:h * ss, 0:w * ss] / ss; fy, fx = yy / 3, xx / 3; y0, x0 = fy.astype(int), fx.astype(int); ty, tx = fy - y0, fx - x0; q = (n[y0, x0] * (1 - tx) + n[y0, x0 + 1] * tx) * (1 - ty) + (n[y0 + 1, x0] * (1 - tx) + n[y0 + 1, x0 + 1] * tx) * ty
    worn = m & ~((q > .84) & (depth(m, 8) < 7)); out = relief(worn, "gold", 11, ss, .9, noise=.10, top=.22, seed=2); hh, ww = out.shape[:2]; on = out[..., 3] == 255; gold = on & (out[..., :3].sum(-1) > 30)
    for _ in range(9):                                                        # cracks
        x, y = r.integers(20, ww - 20), r.integers(16, hh - 20); dx = r.choice([-1, 1])
        for _k in range(r.integers(6, 15)):
            if 0 < y < hh and 0 < x < ww and gold[y, x]: out[y, x, :3] = out[y, x, :3] * .3
            y += 1; x += dx * r.integers(0, 2)
    k = np.clip((40 - np.arange(hh)[:, None]) / 28., 0, 1) * np.ones((1, ww)); k = np.round(k * 5) / 5; top = gold & ~np.roll(gold, 1, 0); c = out[..., :3].astype(float); c += k[..., None] * gold[..., None] * np.array([-22, 0, 44]); c[top] += (np.array([30, 48, 84]) * (.35 + .65 * k[..., None]))[top]; out[..., :3] = np.clip(c, 0, 255); return out      # the night on it from above

# ------------------------------------------------------------------ metal, cloth, bone
def ring(d, mat="iron", well=True, studs=6):                                     # a medallion, d wide
    ss = 4; m = d * ss; y, x = (np.mgrid[0:m, 0:m] + .5) / ss - d / 2; q = np.hypot(x, y); w = max(2.6, d * .075); out = np.zeros((d, d, 4), np.uint8); yy, xx = np.mgrid[0:d, 0:d] + .5 - d / 2; r = np.hypot(xx, yy)
    if well: on = r < d / 2 - 1; out[on] = (9, 8, 12, 176); k = on & (r > d / 2 - 1 - w - 2); out[k] = (4, 4, 6, 225); s = on & (r < d / 2 - w - 2) & (yy > d * .22); out[s] = (17, 15, 20, 176)
    a = relief((q < d / 2 - 1) & (q > d / 2 - 1 - w), mat, int(w * 2), ss, 1.1, noise=.1, seed=d); over(out, a)
    for k in range(studs): t = 6.283 * k / studs + .26; i = Icon(7, seed=k); i.ball(20, 20, 14, "brass" if mat != "brass" else "gold"); p = i.render(); over(out, p, int(round(d / 2 + np.cos(t) * (d / 2 - 1 - w / 2) - 3.5)), int(round(d / 2 + np.sin(t) * (d / 2 - 1 - w / 2) - 3.5)))
    return out
def cloth(w, h, base, seed=1, folds=5, hem=True, deep=1.):                            # hanging cloth: folds, weave, a ragged hem with threads
    r = np.random.default_rng(seed); x = np.arange(w); ph = r.random(4) * 6.28; f = .5 + .27 * np.sin(x / w * 6.283 * folds / 2 + ph[0]) + .17 * np.sin(x / w * 6.283 * folds + ph[1]) + .09 * np.sin(x / w * 6.283 * folds * 2.3 + ph[2]); y = np.arange(h)[:, None]; v = f[None, :] * .37 * deep + .12 + .10 * np.clip(1 - y / 26., 0, 1) - .05 * y / h
    v = v + ((x[None] + y) % 2) * .020 + ((y % 3 == 0) * .012) + (r.random((h, w)) - .5) * .05; edge = np.minimum(x, w - 1 - x)[None]; v = v - .16 * (edge < 1) + .05 * (edge == 1); R = RAMP[base]; out = np.zeros((h, w, 4), np.uint8); out[..., :3] = R[np.clip((v * len(R)).astype(int), 0, len(R) - 1)]; out[..., 3] = 255
    if hem:
        n = np.interp(x, np.linspace(0, w, w // 5 + 2), r.random(w // 5 + 2)); low = h - 1 - (n * 9 + r.random(w) * 2 + 3 * (r.random(w) > .86)).astype(int)
        for k in x: out[low[k]:, k, 3] = 0; out[max(low[k] - 1, 0), k, :3] = out[max(low[k] - 1, 0), k, :3] * .6
        for _ in range(w // 9): k = r.integers(3, w - 3); l = r.integers(3, 8); out[low[k]:min(low[k] + l, h), k] = (*R[2].astype(int), 255)
    return out
def rod(w, mat, dark=False):                                                    # what a cloth hangs from
    s = 40. / 14; n = w; ss = 4; m = np.zeros((14 * ss, n * ss), bool); y, x = np.mgrid[0:14 * ss, 0:n * ss] / ss; m |= (abs(y - 7) < 2.3) & (x > 4) & (x < n - 4)
    for c in (6, n - 7): m |= np.hypot(x - c, y - 7) < 5.2
    for c in (0.8, n - 1.8): m |= np.hypot((x - c) / .8, y - 7) < 2.2
    for c in np.linspace(24, n - 25, 4): m |= (abs(x - c) < 2.6) & (abs(y - 7) < 3.5)
    return relief(m, mat, 9, ss, .9, noise=.12, seed=w)
def frame(mat, w=48, h=48, t=3, studs=True, inside=None):                           # nine pieces, corners of 16
    ss = 4; y, x = np.mgrid[0:h * ss, 0:w * ss] / ss; e = np.minimum(np.minimum(x, w - x), np.minimum(y, h - y)) - 1; m = (e > 0) & (e < t)
    for cx in (0, w):
        for cy in (0, h): u, v = abs(x - cx), abs(y - cy); m |= (u + v < 12) & (u > 1) & (v > 1) & ~((u > 5.5) & (v > 5.5)) if studs else (u < 0)
    a = relief(m, mat, 7, ss, .9, noise=.12, seed=len(mat)); out = np.zeros_like(a)
    if inside is not None: out[1:-1, 1:-1] = inside
    over(out, a)
    if studs:
        for cx in (5, w - 6):
            for cy in (5, h - 6): i = Icon(5); i.ball(20, 20, 17, "brass" if mat != "brass" else "gold"); over(out, i.render(), cx - 2, cy - 2)
    return out
def vertebra(state, w=11, h=14):                                                 # life is a spine
    i = Icon(h, ss=6, seed=3); m, t = ("bone", .10) if state == "full" else ("blood", .05) if state == "hurt" else ("black", .10)
    i.cap(12, 23, 28, 23, 7.4, 7.4, m, 0, tint=t); i.ball(12, 23, 8.4, m, .6, .62, 1, tint=t); i.ball(28, 23, 8.4, m, .6, .62, 1, tint=t); i.poly([(15.4, 18), (13, 3), (18.4, 1.6), (24.6, 17)], m, 1, 3, 3, tint=t); i.poly([(15, 28), (17, 38), (24, 38), (25, 28)], m, -1, 3, 3, tint=t - .1); return i.render()[:, 1:1 + w + 1]
def plain(im): return im
def bar(w=196, h=16):                                                          # the trough for the life of what is big
    ss = 4; y, x = np.mgrid[0:h * ss, 0:w * ss] / ss; c = h / 2; m = (abs(y - c) < 4.6) & (x > 8) & (x < w - 8); hole = (abs(y - c) < 2.6) & (x > 12) & (x < w - 12)
    for q, s in ((9, -1), (w - 9, 1)): u = (x - q) * s; m |= (abs(y - c) < np.clip(7.4 - abs(u + 2) * 1.05, 0, 9)); m |= (u > -1) & (u < 8.4) & (abs(y - c) < (8.4 - u) * .34)
    for k in np.linspace(12 + (w - 24) / 4, w - 12 - (w - 24) / 4, 3): m |= (abs(x - k) < 1.6) & (abs(y - c) < 5.6); 
    a = relief(m & ~hole, "iron", 8, ss, 1., noise=.12, seed=5); q = np.zeros_like(a); yy, xx = np.mgrid[0:h, 0:w] + .5; on = (abs(yy - c) < 3.6) & (xx > 11) & (xx < w - 11); q[on] = (12, 7, 9, 230); return over(q, a)
def molten(w=172, h=5):                                                        # what stands in it
    r = np.random.default_rng(8); x = np.arange(w); n = np.interp(x, np.arange(0, w + 7, 7), r.random(w // 7 + 2)[:len(np.arange(0, w + 7, 7))]); o = np.zeros((h, w, 4), np.uint8); R = np.array([[84, 10, 10], [132, 18, 14], [176, 30, 18], [214, 62, 24], [244, 120, 46]])
    for y in range(h): v = (.80, .62, .44, .28, .10)[y] + (n - .5) * .5; o[y, :, :3] = R[np.clip((v * 5).astype(int), 0, 4)]
    o[..., 3] = 255; return o
def taper(state, n=12):                                                        # one room of the way: a candle, not yet lit, lit, burnt down
    i = Icon(n, ss=6)
    if state == "done": i.cap(20, 36, 20, 28, 6, 6, "wax", tint=-.14); i.ball(20, 36, 11, "wax", 0, 1, .34, tint=-.2)
    elif state == "now": i.cap(20, 37, 20, 23, 5.4, 5.4, "wax"); i.flame(20, 23, 21, 7.4)
    else: i.cap(20, 37, 20, 17, 5.4, 5.4, "oldbone", tint=-.10); i.cap(20, 14, 20, 11, 1.4, 1.4, "ink")
    return i.render()

def pieces():
    P = {}; P["title"] = title()
    for d in (34, 36, 38, 40, 42, 44, 46, 48, 50, 52, 54, 56, 58, 60, 64, 68, 72, 76): P["ring%d" % d] = ring(d, "iron"); 
    for m in ("iron", "bronze", "gold", "rust"): P["frame:" + m] = frame({"rust": "blood"}.get(m, m)); P["rod:" + m] = rod(120, {"rust": "blood"}.get(m, m))
    dark = np.zeros((46, 46, 4), np.uint8); q = cloth(46, 46, "cloth", 9, 0, False, 0.); dark[...] = q; dark[..., :3] = dark[..., :3] * .72; dark[..., 3] = 236
    P["plate"] = frame("iron", inside=dark); P["plate:gold"] = frame("brass", inside=dark); P["slot"] = frame("black", t=2.4, studs=False, inside=dark)
    for k, b, s in (("plain", "cloth", 3), ("odd", "cloth", 5), ("fine", "cloth", 7), ("cursed", "red", 11)):
        a = cloth(112, 190, b, s, 5); c = {"plain": None, "odd": "bronze", "fine": "gold", "cursed": "blood"}[k]
        if k == "cursed": a[..., :3] = a[..., :3] * .55
        if c:                                                                  # a woven border
            R = RAMP[c]
            for x in (4, 107):
                for y in range(4, 172): 
                    if a[y, x, 3] and (y % 6 not in (0, 1) or k == "odd"): a[y, x, :3] = R[5 - (y % 4 == 0) - (y % 2)]; 
                    if k == "fine" and y % 6 in (2, 3): a[y, x + (1 if x < 50 else -1), :3] = R[4]
        P["cloth:" + k] = a
    P["cloth:wide"] = cloth(330, 236, "cloth", 21, 8, True, .8)
    d = 64; y, x = np.mgrid[0:d, 0:d] + .5 - d / 2; k = np.clip(1 - np.hypot(x, y) / (d / 2), 0, 1) ** 1.5; k = np.round(k * 7) / 7; g = np.zeros((d, d, 4), np.uint8); g[..., :3] = 255; g[..., 3] = k * 200; P["glow"] = g
    for s in ("full", "hurt", "gone"): P["bone:" + s] = vertebra(s)
    i = Icon(14, ss=6, seed=6); i.poly([(8, 9), (32, 9), (33, 26), (20, 37), (7, 26)], "steel", 0, 4, 4); i.path([(20, 11), (20, 33)], 1.2, "steel", 4); i.ball(20, 20, 3.4, "brass", 6); P["bone:guard"] = i.render()[:, 1:13]
    for n, d, m in (("base", 72, "black"), ("base", 60, "black"), ("base", 88, "black"), ("knob", 30, "bone"), ("knob", 36, "bone"), ("knob", 44, "bone")):
        if n == "base": a = ring(d, m, True, 0); a[..., 3] = a[..., 3] * .62; a[a[..., 3] > 120, 3] = 150
        else: i = Icon(d); i.ball(20, 20, 18.6, "oldbone", 0, 1, .30); i.ring(20, 20, 12, 1.2, "oldbone", 1, 4); a = i.render(); a[..., 3] = a[..., 3] * .86
        P["%s%d" % (n, d)] = a
    P["key"] = frame("iron", 18, 18, 2, False, dark[:16, :16]); y, x = np.mgrid[0:19, 0:40]; t = np.zeros((19, 40, 4), np.uint8); e = np.minimum(x, 39 - x) - abs(y - 9) * .55; t[e > -1] = (8, 7, 10, 214); q = (e > 0) & ((y == 1) | (y == 17)); t[q] = (96, 74, 40, 235); t[(y == 0) | (y == 18)] = 0; P["tag"] = t
    P["bar"] = bar(); P["molten"] = molten()
    for s in ("done", "now", "next"): P["way:" + s] = taper(s)
    P["white"] = np.full((4, 4, 4), 255, np.uint8)
    return P

if __name__ == "__main__":
    pics = pieces(); names = list(icons.ALL)
    small = [n for n in names if n[:2] in ("s:", "c:", "d:") or (n[:2] == "w:" and n.count(":") == 1)]
    turn = [n for n in names if n[:7] in ("threat:",) or n[:6] == "wound:"]; ways = [n for n in names if n[:4] == "way:"]; signs = [n for n in names if n[:2] == "p:"]; things = [n for n in names if ":" not in n or n[0] == "!" or n[:2] == "t:"]
    jobs = [(n, 56) for n in things + [n for n in names if n[:2] == "w:"]] + [(n, 28) for n in things] + [(n, 44) for n in turn] + [(n, 15) for n in ways] + [(n, s) for s in (20, 26) for n in signs] + [(n, s) for s in (24, 30) for n in small] + [(n, 40) for n in names if n in small or n in things or n[:2] == "w:"] + [("p:help", 40), ("p:hand", 40), ("p:hold", 40), ("c:king", 14), ("c:skull", 14), ("d:gold", 14), ("d:life", 14), ("c:skull", 18), ("c:king", 18)] + [("c:" + c, 18) for c in ("knight", "ranger", "mage", "cleric")]
    keep = os.path.join(os.environ.get("TMPDIR", "/tmp"), "dead_party_icons.npz"); old = dict(np.load(keep)) if "kit" in sys.argv and os.path.exists(keep) else {}      # "kit": the icons of last time, only what is missing anew
    todo = [j for j in jobs if "%s@%d" % j not in old or j[0] in sys.argv]
    with ProcessPoolExecutor(2) as ex:
        for (n, s), a in zip(todo, ex.map(icon, todo, chunksize=8)): old["%s@%d" % (n, s)] = a
    for j in jobs: pics["%s@%d" % j] = old["%s@%d" % j]
    np.savez(keep, **old)
    import armour; pics.update(armour.pieces())                               # "a:<slot>:<set>": pictures of the real pieces, see armour.sh
    import weapons; pics.update(weapons.pieces())                             # "w:<fam>[:<elem>]" of the eight later families: pictures of the real models, see weapons.sh
    fonts = {}                                                                 # words are written by the machine (dark/ui/kit.gd HANDS); of metal are only figures
    CAPS = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789.,'!?:-+"; 
    for n, file, size, chars, axis, bev, gap in (("big", "Cinzel.ttf", 40, "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789", 900, 8, 2),):
        g, base = cut(file, size, chars, "gold", axis, 4, bev, gap, 1., .16 if n == "caps2" else .05 if n == "caps" else 0.); fonts[n] = {"line": size, "base": base, "g": {}}
        for ch, (im, adv) in g.items():
            ys = np.nonzero(im[..., 3].any(1))[0]; t = int(ys[0]) if len(ys) else 0; pics["f:%s:%s" % (n, ch)] = im[t:ys[-1] + 1] if len(ys) else im[:1]; fonts[n]["g"][ch] = [0, 0, im.shape[1], 0, adv, t]
    # the tall ones first, each where it lies highest: no side longer than 2048, which every phone's browser can take
    sky = np.zeros(W + 1, int); place = {}
    for k in sorted(pics, key=lambda k: (-pics[k].shape[0], -pics[k].shape[1])):
        h, w = pics[k].shape[:2]; tops = np.lib.stride_tricks.sliding_window_view(sky, w + 1).max(1) if w < W else np.array([sky.max()]); x = int(tops.argmin()); y = int(tops[x]); place[k] = (x, y, w, h); sky[x:x + w + 1] = y + h + 1
    H = max(y + h for _, y, _, h in place.values()); assert H <= 2048, "the atlas is %d high" % H
    sheet = np.zeros((H, W, 4), np.uint8)
    for k, (x, y, w, h) in place.items(): sheet[y:y + h, x:x + w] = pics[k]
    out = {"size": [W, H], "at": {}, "fonts": fonts}
    for k, p in place.items():
        if k.startswith("f:"): _, f, ch = k.split(":", 2); g = fonts[f]["g"][ch]; g[:4] = p
        else: out["at"][k] = p
    im = Image.fromarray(sheet); im.save(os.path.join(HERE, "..", "atlas.png"), optimize=True); os.replace(os.path.join(HERE, "..", "atlas.png"), os.path.join(HERE, "..", "atlas.png.bin")); json.dump(out, open(os.path.join(HERE, "..", "atlas.json"), "w"), separators=(",", ":")); print("atlas", W, H, os.path.getsize(os.path.join(HERE, "..", "atlas.png.bin")) // 1024, "K", len(place))
