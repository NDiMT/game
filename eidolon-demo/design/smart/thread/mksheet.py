# boards.png: each board at its start and at the moment of its idea, captioned (FreeSerif: the repo's Cormorant has no Greek)
from PIL import Image, ImageDraw, ImageFont
import os
H = os.path.dirname(os.path.abspath(__file__))
F = '/usr/share/fonts/truetype/freefont/'
ft, fc = ImageFont.truetype(F + 'FreeSerifBold.ttf', 34), ImageFont.truetype(F + 'FreeSerif.ttf', 25)
ROWS = [
 ('1 · Ο μίτος (8)', [(0, 0, 'Η αρχή'), (0, 5, 'Πέρασε πάνω από την πλάκα: ο μίτος την κρατά, η γέφυρα σηκώνεται')]),
 ('2 · Ο κύκλος (10)', [(1, 0, 'Η αρχή'), (1, 9, 'Γύρω από τον κύκλο: ο μίτος του έκλεισε τον δρόμο')]),
 ('3 · Τρία σε ένα (8)', [(2, 0, 'Η αρχή'), (2, 5, 'Ο μίτος στην πλάκα: κρατά τη γέφυρα, κλείνει τον διάδρομο')]),
 ('4 · Το τύλιγμα (12)', [(3, 0, 'Η αρχή'), (3, 3, 'Πάνω στη γέφυρα, κρατημένος από τον μίτο'), (3, 4, 'Ένα τύλιγμα: η γέφυρα βουλιάζει')]),
 ('5 · Ο ταύρος στην πλάκα (14)', [(4, 0, 'Η αρχή'), (4, 3, 'Πάνω στην πλάκα, κλεισμένος από το καρφί: κρατά τη γέφυρα για εκείνη'), (4, 8, 'Στην καρδιά· ο δρόμος πίσω περνά από τη γέφυρά του')]),
 ('6 · Ο λαβύρινθος (22)', [(5, 0, 'Η αρχή'), (5, 9, 'Τον έφερε στη γέφυρα και τον κλείδωσε εκεί'), (5, 15, 'Στην καρδιά'), (5, 18, 'Στον γυρισμό: η γέφυρα βουλιάζει μαζί του')]),
]
W = 520; rows = []
for title, shots in ROWS:
    ims = []
    for i, n, cap in shots:
        im = Image.open(os.path.join(H, f'sh_{i}_{n}.png')).convert('RGB'); im = im.resize((W, int(im.height * W / im.width)))
        c = Image.new('RGB', (W, im.height + 80), '#2a2030'); c.paste(im, (0, 0))
        d = ImageDraw.Draw(c); words = cap.split(); line = ''; y = im.height + 8
        for w in words:
            t = (line + ' ' + w).strip()
            if d.textlength(t, font=fc) > W - 10: d.text((5, y), line, font=fc, fill='#e9dfe6'); y += 30; line = w
            else: line = t
        d.text((5, y), line, font=fc, fill='#e9dfe6'); ims.append(c)
    hh = max(i.height for i in ims) + 56
    r = Image.new('RGB', (len(ims) * (W + 16) + 16, hh), '#2a2030'); d = ImageDraw.Draw(r)
    d.text((16, 10), title, font=ft, fill='#f3e9e1')
    for k, im in enumerate(ims): r.paste(im, (16 + k * (W + 16), 56))
    rows.append(r)
out = Image.new('RGB', (max(r.width for r in rows), sum(r.height for r in rows) + 16), '#2a2030'); y = 8
for r in rows: out.paste(r, (0, y)); y += r.height
out.save(os.path.join(H, 'boards.png')); print(out.size)
