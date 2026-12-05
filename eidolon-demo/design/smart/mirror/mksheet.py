"""boards.png: each board at its start and at its decisive moment, with its name, its length and its idea."""
import json, textwrap
from PIL import Image, ImageDraw, ImageFont
B = json.load(open('boards.json'))
F = '/usr/share/fonts/truetype/dejavu/'
fb, fr, fs = ImageFont.truetype(F + 'DejaVuSans-Bold.ttf', 30), ImageFont.truetype(F + 'DejaVuSans.ttf', 23), ImageFont.truetype(F + 'DejaVuSans.ttf', 20)
MOM = ['πριν μπει στον Ν', 'πριν βγει από το α', 'πριν βγει από το νησί', 'πριν βγει από το νησί', 'μέσα στον κόσμο που κρατά']
rows = []
for i, bd in enumerate(B):
    a, b = Image.open(f'sh_{i}_a.png'), Image.open(f'sh_{i}_b.png')
    s = 340 / a.height
    a, b = a.resize((int(a.width * s), 340)), b.resize((int(b.width * s), 340))
    rows.append((bd, a, b))
W = 40 + max(r[1].width + r[2].width for r in rows) + 30 + 40
H = 70 + sum(340 + 190 for r in rows)
img = Image.new('RGB', (W, H), (42, 32, 48)); d = ImageDraw.Draw(img)
d.text((40, 22), 'Ο καθρέφτης στον καθρέφτη · οι πέντε πίνακες', font=fb, fill=(243, 233, 225))
y = 80
for i, (bd, a, b) in enumerate(rows):
    d.text((40, y), f'{i + 1} · {bd["name"]} · {len(bd["way"])} κινήσεις', font=fb, fill=(212, 138, 104))
    for k, line in enumerate(textwrap.wrap(bd['idea_el'], 60)[:3]):
        d.text((40, y + 40 + k * 27), line, font=fr, fill=(214, 200, 210))
    img.paste(a, (40, y + 130)); img.paste(b, (40 + a.width + 30, y + 130))
    d.text((40, y + 130 + 346), 'αρχή', font=fs, fill=(185, 169, 185))
    d.text((40 + a.width + 30, y + 130 + 346), MOM[i], font=fs, fill=(185, 169, 185))
    y += 340 + 190
img.save('boards.png', optimize=True)
print('boards.png', img.size)
