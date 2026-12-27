#!/usr/bin/env python3
"""The icon of the app, out of the game's own pictures: python3 tools/android/icon.py (Pillow). front.png and back.png (432x432, Android cuts its own shape out of them: the middle 264 are always seen), icon.png (192x192)."""
import io, json, os
from PIL import Image, ImageDraw, ImageFilter
H = os.path.dirname(os.path.abspath(__file__)); U = os.path.join(H, "../../dark/ui"); raw = open(U + "/atlas.png.bin", "rb").read(); im = Image.open(io.BytesIO(raw[raw.index(b"\x89PNG"):])).convert("RGBA"); at = json.load(open(U + "/atlas.json"))["at"]
cut = lambda n: im.crop((at[n][0], at[n][1], at[n][0] + at[n][2], at[n][1] + at[n][3]))
back = Image.new("RGB", (432, 432), (9, 7, 10)); d = ImageDraw.Draw(back)
for r in range(210, 0, -6): k = (1 - r / 210) ** 1.6; d.ellipse((216 - r, 216 - r, 216 + r, 216 + r), fill=(int(9 + 120 * k), int(7 + 46 * k), int(10 + 12 * k)))
back = back.resize((108, 108), Image.BILINEAR).resize((432, 432), Image.NEAREST)
f = cut("c:knight@56" if "c:knight@56" in at else "hood@56"); f = f.crop(f.getbbox()); k = 4; f = f.resize((f.width * k, f.height * k), Image.NEAREST); front = Image.new("RGBA", (432, 432)); front.alpha_composite(f, ((432 - f.width) // 2, (432 - f.height) // 2))
back.save(H + "/back.png", optimize=True); front.save(H + "/front.png", optimize=True); one = back.convert("RGBA"); one.alpha_composite(front); one.crop((72, 72, 360, 360)).resize((192, 192), Image.NEAREST).save(H + "/icon.png", optimize=True)
