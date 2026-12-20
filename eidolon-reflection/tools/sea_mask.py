"""The sea's mask over the world's box: shallow water 1 (the shallows, the cove, the lagoon), deep 0, softly blurred.
usage: python3 -I tools/sea_mask.py   (reads world/walk.json, writes world/sea_mask.png)"""
import json, os
from PIL import Image, ImageDraw, ImageFilter
HERE = os.path.dirname(os.path.abspath(__file__)); W = os.path.join(HERE, '..', 'world')
w = json.load(open(os.path.join(W, 'walk.json')))
X0, Z0, BW, BD, PX = -32.0, -82.0, 64.0, 92.0, 4.0      # (the box, and pixels a metre)
im = Image.new('L', (int(BW * PX), int(BD * PX)), 0); dr = ImageDraw.Draw(im)
for k in ('shallows', 'cove', 'lagoon'):
    dr.polygon([((x - X0) * PX, (z - Z0) * PX) for x, z in w[k]], fill=255)
for f in w['floors'].values():      # (about every low floor the water is shallow too)
    if f['h'] < 1.0: dr.polygon([((x - X0) * PX, (z - Z0) * PX) for x, z in f['xz']], fill=255)
im = im.filter(ImageFilter.GaussianBlur(14))
im.save(os.path.join(W, 'sea_mask.png')); print(im.size)
