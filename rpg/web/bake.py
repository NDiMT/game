#!/usr/bin/env python3
"""The pictures of the loading page, out of the game's own: python3 web/bake.py <picture of the title's room without buttons> (Pillow, fontTools, brotli).
title.webp: the name as the title page writes it (rpg/ui/front.gd: letters "big" of dark/ui/atlas, 3 apart). room.webp: the room behind it, small, few colours. letters.woff2: Cinzel (OFL, dark/ui/bake/fonts/Cinzel-OFL.txt), one weight, only the letters a line of text needs."""
import io, json, os, sys
from PIL import Image
H = os.path.dirname(os.path.abspath(__file__)); U = os.path.join(H, "../dark/ui")
raw = open(U + "/atlas.png.bin", "rb").read(); im = Image.open(io.BytesIO(raw[raw.index(b"\x89PNG"):])).convert("RGBA"); f = json.load(open(U + "/atlas.json"))["fonts"]["big"]
g = [f["g"][c] for c in "UNBURIED"]; top = min(q[5] if len(q) > 5 else 0 for q in g); out = Image.new("RGBA", (sum(q[4] + 3 for q in g) + 2, max(q[3] for q in g) + 8)); x = 0
for q in g: k = im.crop((q[0], q[1], q[0] + q[2], q[1] + q[3])); out.alpha_composite(k, (x, (q[5] if len(q) > 5 else 0) - top)); x += q[4] + 3
out = out.crop(out.getbbox()); print("name", out.size); out.save(H + "/title.webp", lossless=True, method=6, quality=100)
if len(sys.argv) > 1: im = Image.open(sys.argv[1]).convert("RGB"); im.resize((422, round(422 * im.height / im.width)), Image.LANCZOS).save(H + "/room.webp", quality=52, method=6)
try:
    from fontTools import subset
    from fontTools.ttLib import TTFont
    from fontTools.varLib import instancer
except ImportError: sys.exit("letters.woff2 stays as it is: fontTools is missing")
f = instancer.instantiateVariableFont(TTFont(U + "/bake/fonts/Cinzel.ttf"), {"wght": 700}); o = subset.Options(); o.layout_features = ["kern"]; o.flavor = "woff2"; o.name_IDs = [0, 1, 13, 14]
s = subset.Subsetter(o); s.populate(text="ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789 .,:()'%"); s.subset(f); f.flavor = "woff2"; f.save(H + "/letters.woff2")
for n in ("title.webp", "room.webp", "letters.woff2"): print(n, os.path.getsize(H + "/" + n))
