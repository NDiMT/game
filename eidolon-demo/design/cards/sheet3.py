from PIL import Image,ImageDraw,ImageFont,ImageFilter
import json
F='/usr/share/fonts/truetype/freefont/FreeSerif.ttf';FB='/usr/share/fonts/truetype/freefont/FreeSerifBold.ttf'
f=lambda s,b=0:ImageFont.truetype(FB if b else F,s)
W,h=1000,1230;cap=190;top=150
S=Image.new('RGB',(W,top+3*(h+cap)),(38,33,52));d=ImageDraw.Draw(S)
d.text((44,34),'Το φως παίρνει τα αγάλματα',font=f(62,1),fill=(250,238,214));
C=[('1. Πριν','Χρυσό: το φως σου. Μπλε: το δικό του.','Οι σκούροι φύλακες κλείνουν τον δρόμο προς τον Μεγάλο.'),
('2. Βάζεις έναν Κολοσσό στη μέση','Φωτίζει διπλά. Οι τρεις θέσεις γύρω του γίνονται χρυσές,','και οι τέσσερις που τις αγγίζουν έρχονται μαζί σου.'),
('3. Αλυσίδα','Άδειασαν θέσεις, το φως προχώρησε και πήρε και την πέμπτη.','Τώρα αγγίζει τον Μεγάλο: χάνει μία από τις τρεις φλόγες του.')]
for i in range(3):
    im=Image.open(f'v{i}.png').convert('RGB');p=json.load(open(f'v{i}.json'));x,y=p['2,5']
    ly=Image.new('RGBA',im.size,(0,0,0,0));q=ImageDraw.Draw(ly)
    yy=y-185
    for k in range(3):
        cx=x+112+k*46;on=k<(2 if i==2 else 3)
        if on:q.ellipse((cx-24,yy-24,cx+24,yy+24),fill=(140,170,255,120))
    ly=ly.filter(ImageFilter.GaussianBlur(9));q=ImageDraw.Draw(ly)
    for k in range(3):
        cx=x+112+k*46;on=k<(2 if i==2 else 3)
        q.polygon([(cx,yy-26),(cx+13,yy-2),(cx+10,yy+13),(cx,yy+18),(cx-10,yy+13),(cx-13,yy-2)],fill=(232,238,255,255) if on else (70,68,100,255))
    im.paste(ly,(0,0),ly)
    Y=top+i*(h+cap);S.paste(im,(0,Y));t,a,b=C[i]
    d.text((44,Y+h+16),t,font=f(46,1),fill=(255,214,138));d.text((44,Y+h+76),a,font=f(35),fill=(238,230,236));d.text((44,Y+h+120),b,font=f(35),fill=(238,230,236))
S.save('light_rule.jpg',quality=90);S.resize((W//2,S.height//2)).save('lr_s.png');print(S.size)
