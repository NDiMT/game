"""boards.jpg: the way through the tower in whole-tower stills, with Greek captions in FreeSerif."""
import textwrap
from PIL import Image, ImageDraw, ImageFont
F = '/usr/share/fonts/truetype/freefont/'
ft, fb, fr = ImageFont.truetype(F + 'FreeSerifBold.ttf', 40), ImageFont.truetype(F + 'FreeSerifBold.ttf', 27), ImageFont.truetype(F + 'FreeSerif.ttf', 24)
STILLS = [
    (0, 'Αρχή', 'Ο καθρέφτης του πύργου (Ν) είναι μέσα στο α, και το α στέκεται στο στηθαίο του πρώτου δώματος: η πόρτα της θάλασσας βγάζει εκεί.'),
    (6, 'Η πόρτα ανεβάζει', 'Έξω από την πόρτα της θάλασσας: μέσα στο α, κι από το α βγήκε στο πρώτο δώμα.'),
    (11, 'Κλείδωσε το κουτί', 'Πήρε το α από πάνω και το έστησε στο στηθαίο του δεύτερου δώματος· από πάνω, εκείνο το στηθαίο μόνο σε αφήνει να περάσεις. Η πόρτα βγάζει τώρα εκεί.'),
    (18, 'Τον πύργο στα χέρια', 'Από το πηγάδι στην αποβάθρα, ξανά έξω από την πόρτα: περνώντας μέσα από το α, πήρε μαζί της τον πύργο.'),
    (25, 'Δεύτερο κουτί', 'Τον πύργο μέσα στο β, και το β στο στηθαίο της κορυφής. Η πόρτα της θάλασσας βγάζει τώρα στην κορυφή, μέσα από το β.'),
    (34, 'Στην κορυφή', 'Ξανά κάτω και έξω από την πόρτα: μέσα στο β πήρε πάλι τον πύργο και βγήκε στην κορυφή κρατώντας τον.'),
    (35, 'Ο πύργος μέσα στον εαυτό του', 'Ο καθρέφτης του πύργου στη βάση του ιερού, πάνω στον ίδιο τον πύργο: η πόρτα της θάλασσας βγάζει τώρα μέσα στο ιερό.'),
    (38, 'Το ιερό', 'Από το πηγάδι στην αποβάθρα, έξω από την πόρτα της θάλασσας, και βρέθηκε στο ιερό της κορυφής.'),
]
cw = 520
ims = []
for k, title, cap in STILLS:
    im = Image.open(f'st_{k}.png').convert('RGB'); s = cw / im.width
    ims.append((k, title, cap, im.resize((cw, int(im.height * s)), Image.LANCZOS)))
ih = ims[0][3].height
cols, gap, top = 2, 36, 100
cell_h = ih + 150
W = cols * cw + (cols + 1) * gap
H = top + 4 * (cell_h + gap)
img = Image.new('RGB', (W, H), (42, 32, 48)); d = ImageDraw.Draw(img)
d.text((gap, 30), 'Ο πύργος του καθρέφτη · η λύση σε 39 κινήσεις', font=ft, fill=(243, 233, 225))
for n, (k, title, cap, im) in enumerate(ims):
    x = gap + (n % cols) * (cw + gap); y = top + (n // cols) * (cell_h + gap)
    img.paste(im, (x, y))
    d.text((x, y + ih + 10), f'{n + 1} · {title} (κίνηση {k})', font=fb, fill=(212, 138, 104))
    for j, line in enumerate(textwrap.wrap(cap, 44)[:4]):
        d.text((x, y + ih + 46 + j * 27), line, font=fr, fill=(214, 200, 210))
img.save('boards.jpg', quality=88)
print('boards.jpg', img.size)
