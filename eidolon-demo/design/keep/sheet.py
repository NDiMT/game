"""the boards sheet: each board's start (shots from the page, s1.png ...) with its title and its swipes, in a grid.
usage: python3 -I design/keep/sheet.py <shots dir> <out.jpg>"""
import json, os, sys
from PIL import Image, ImageDraw, ImageFont
HERE = os.path.dirname(os.path.abspath(__file__))
shots, out = sys.argv[1], sys.argv[2]
boards = json.load(open(os.path.join(HERE, 'boards.json')))
F = '/usr/share/fonts/truetype/freefont/FreeSerif.ttf'
ft = ImageFont.truetype(F, 30); fs = ImageFont.truetype(F, 22)
ims = [Image.open(os.path.join(shots, f's{i + 1}.png')).convert('RGB') for i in range(len(boards))]
cw = max(i.width for i in ims); ch = max(i.height for i in ims) + 60; cols = 4; rows = (len(ims) + cols - 1) // cols
sheet = Image.new('RGB', (cols * cw + (cols + 1) * 16, rows * ch + (rows + 1) * 16 + 70), '#2a2030')
d = ImageDraw.Draw(sheet)
d.text((16, 18), 'Ο καθρέφτης που κρατά: οι πίνακες', font=ImageFont.truetype(F, 40), fill='#f3e9e1')
for n, (im, bd) in enumerate(zip(ims, boards)):
    x = 16 + (n % cols) * (cw + 16); y = 86 + (n // cols) * (ch + 16)
    d.text((x, y), f'{n + 1} · {bd["name"]}', font=ft, fill='#f3e9e1')
    d.text((x, y + 34), f'{len(bd["way"])} κινήσεις', font=fs, fill='#b9a9b9')
    sheet.paste(im, (x + (cw - im.width) // 2, y + 60))
sheet.save(out, quality=88)
print(out, sheet.size)
