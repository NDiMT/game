from PIL import Image, ImageDraw, ImageFont
D='/home/user/game/eidolon-demo/design/absolute/'; S='shots/'
F=lambda s:ImageFont.truetype('/usr/share/fonts/truetype/freefont/FreeSerif.ttf',s)
items=[(S+'g1.jpg','Ένα νησάκι. Τραβάς τη θάλασσα\nκάτω με τον αντίχειρα.'),(S+'g2.jpg','Το νησάκι είναι το κεφάλι της.\nΈξω από το νερό γίνεται πέτρα.'),(S+'g3.jpg','Μέσα στο νερό είναι ζωντανή.\nΤο όριο το κρατάς εσύ.'),
(S+'g4.jpg','Η μικρή ζει μόνο έξω από το νερό.\nΠατάει στην πέτρινη παλάμη.'),(S+'g5.jpg','Ανεβάζεις τη θάλασσα: το χέρι ζει\nκαι την πάει, κι αυτή είναι πέτρα.'),(S+'g6.jpg','Κατεβάζεις: τώρα είναι\nμπροστά στον ναό.'),
(D+'SLEEP_2.png','Όλος ο χάρτης είναι αυτή.\nΣτην αρχή κοιμάται…'),(D+'STAND_4.png','…και σιγά σιγά σηκώνεται όρθια,\nμε κτίσματα πάνω της.'),(D+'END_final.png','Ποτέ δεν ζουν μαζί. Μόνο στο τέλος,\nόταν αφήσεις τη θάλασσα ακίνητη.')]
w,h=560,996; g=26; cap=104; top=150
W=3*w+4*g; H=top+3*(h+cap+g)+10
s=Image.new('RGB',(W,H),(43,33,48)); d=ImageDraw.Draw(s)
t='Η μεγάλη ζει μόνο μέσα στο νερό. Η μικρή μόνο έξω. Η θάλασσα είναι ο αντίχειράς σου.'
f=F(44); d.text(((W-d.textlength(t,font=f))/2,50),t,font=f,fill=(243,230,214))
for i,(p,c) in enumerate(items):
    im=Image.open(p).convert('RGB'); r=im.width/im.height
    if r>w/h: nw=int(im.height*w/h); im=im.crop(((im.width-nw)//2,0,(im.width-nw)//2+nw,im.height))
    else: nh=int(im.width*h/w); im=im.crop((0,(im.height-nh)//2,im.width,(im.height-nh)//2+nh))
    x=g+(i%3)*(w+g); y=top+(i//3)*(h+cap+g); s.paste(im.resize((w,h),Image.LANCZOS),(x,y))
    for k,l in enumerate(c.split('\n')):
        ff=F(33); d.text((x+(w-d.textlength(l,font=ff))/2,y+h+12+k*40),l,font=ff,fill=(243,230,214))
s.save(D+'sheet.jpg',quality=90); print(s.size); s.resize((W//2,H//2)).save('sheet_s.jpg',quality=88)
