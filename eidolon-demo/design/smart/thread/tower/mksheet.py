# boards.jpg: the way in whole-tower stills, captioned in Greek (FreeSerif: the repo's Cormorant has no Greek)
from PIL import Image, ImageDraw, ImageFont
import os
H = os.path.dirname(os.path.abspath(__file__))
F = '/usr/share/fonts/truetype/freefont/'
ft, fb, fc = ImageFont.truetype(F + 'FreeSerifBold.ttf', 44), ImageFont.truetype(F + 'FreeSerifBold.ttf', 27), ImageFont.truetype(F + 'FreeSerif.ttf', 25)
CAP = [
 (0, 'Η αρχή', 'Το καρφί στη βάση (όροφος 1). Ο Μινώταυρος στην κορυφή του διαδρόμου του (όροφος 2).'),
 (3, '3 · Γύρω από το καρφί', 'Πάνω από την πλάκα c: η γέφυρα C στον όροφο 3 σηκώνεται. Ο ίσιος δρόμος δεν θα την κρατούσε.'),
 (8, '8 · Πάνω από τον Μινώταυρο', 'Σε ακολούθησε σειρά τη σειρά στον διάδρομό του και μένει πάνω, εκεί που τον άφησες.'),
 (11, '11 · Η πλάκα a', 'Γύρω από την πλάκα, όχι κατευθείαν: η γέφυρα A στον όροφο 2, ανάμεσα σε εκείνον και στη σκάλα σου, σηκώνεται.'),
 (14, '14 · Πίσω κάτω', 'Από τη σκάλα πίσω στον όροφο 2: πατά στη γέφυρα A και ο μίτος στην κορυφή της σκάλας τον κλείνει εκεί.'),
 (21, '21 · Η πλάκα b', 'Δεύτερο πέρασμα του ορόφου 3, πάνω από τη γέφυρα C: η b σηκώνει τη γέφυρα της κορυφής.'),
 (23, '23 · Η καρδιά', 'Η χρυσή καρδιά. Τώρα έξω: όλος ο μίτος πίσω ως το καρφί.'),
 (30, '30 · Ο γυρισμός', 'Πάλι στον όροφο 2: ο Μινώταυρος ξυπνά, αλλά είναι ακόμη κλεισμένος στη γέφυρα.'),
 (36, '36 · Το τύλιγμα της πλάκας a', 'Στον όροφο 3 ο μίτος φεύγει από την πλάκα: η γέφυρα A βουλιάζει με τον Μινώταυρο έναν όροφο πιο κάτω.'),
 (46, '45 · Έξω', 'Ο διάδρομος, όπου θα σε έπιανε στη βάση της σκάλας, είναι άδειος. Ένα βήμα ακόμη, στο καρφί.'),
]
W = 520; tiles = []
for n, title, cap in CAP:
    im = Image.open(os.path.join(H, 'st_%d.png' % n)).convert('RGB'); im = im.resize((W, int(im.height * W / im.width)))
    c = Image.new('RGB', (W, im.height + 150), '#2a2030'); c.paste(im, (0, 0)); d = ImageDraw.Draw(c)
    d.text((6, im.height + 8), title, font=fb, fill='#f3e9e1')
    y = im.height + 44; line = ''
    for w in cap.split():
        t = (line + ' ' + w).strip()
        if d.textlength(t, font=fc) > W - 12: d.text((6, y), line, font=fc, fill='#d9cfd8'); y += 29; line = w
        else: line = t
    d.text((6, y), line, font=fc, fill='#d9cfd8'); tiles.append(c)
cols = 5; th = max(t.height for t in tiles); rows = (len(tiles) + cols - 1) // cols
out = Image.new('RGB', (cols * (W + 16) + 16, rows * (th + 16) + 90), '#2a2030'); d = ImageDraw.Draw(out)
d.text((16, 18), 'Ο πύργος του μίτου · η λύση σε 46 κινήσεις', font=ft, fill='#f3e9e1')
for i, t in enumerate(tiles): out.paste(t, (16 + (i % cols) * (W + 16), 80 + (i // cols) * (th + 16)))
out.save(os.path.join(H, 'boards.jpg'), quality=88); print(out.size)
