# python3 -I posters2.py [1 2 3] : a poster a game from 3D pictures of its own play (play/<game>_*.jpg), English captions
import sys
from PIL import Image,ImageDraw,ImageFont
import numpy as np
D='/home/user/game/eidolon-demo/design/newgame/';F='/home/user/game/eidolon-demo/fonts/CormorantGaramond-Variable.ttf'
def font(s,w=650):
    f=ImageFont.truetype(F,s);f.set_variation_by_axes([w]);return f
def shade(im,h=115):
    a=np.asarray(im).astype(float);y=np.arange(im.height)[:,None,None];k=np.clip((y-(im.height-h))/h,0,1)**1.2*.8;return Image.fromarray((a*(1-k)+np.array([16,12,30])*k).astype('uint8'))
def poster(out,title,line,rows):
    W=1080;g=12;ims=[]
    for p,h,cy,cap in rows:
        im=Image.open(D+'play/'+p).convert('RGB');im=im.resize((W,round(im.height*W/im.width)),Image.LANCZOS)
        if h and im.height>h:t=int((im.height-h)*cy);im=im.crop((0,t,W,t+h))
        im=shade(im);d=ImageDraw.Draw(im);d.text((36,im.height-24),cap,font=font(50,640),fill=(255,244,226),anchor='ls',stroke_width=1,stroke_fill=(16,12,30));ims.append(im)
    top=250;H=top+sum(i.height+g for i in ims);I=Image.new('RGB',(W,H),(16,12,30));d=ImageDraw.Draw(I);f=font(112)
    while d.textlength(title,font=f)>W-72:f=font(f.size-2)
    d.text((36,122),title,font=f,fill=(255,244,226),anchor='ls');d.text((38,196),line,font=font(50,600),fill=(255,206,146),anchor='ls');y=top
    for i in ims:I.paste(i,(0,y));y+=i.height+g
    I.save(D+out,quality=90);print(out,I.size)
G={'1':('4_the_marble_thieves.jpg','THE MARBLE THIEVES','Nobody suspects a statue.',[('thieves_main.jpg',0,.6,'He looks. Lift your thumb: marble.'),('thieves_s1.jpg',0,.6,'He turns away. Run.'),('thieves_s2.jpg',0,.6,'He finds you, and carries you in.'),('thieves_s3.jpg',0,.6,'He counts. One of you must stay.'),('thieves_home.jpg',0,.5,'Bring them all home.')]),
'2':('5_the_eighth_giant.jpg','THE EIGHTH GIANT','Your thumb is the sea.',[('giants_main.jpg',0,.5,'Pull the sea down. She is stone.'),('giants_s1.jpg',0,.5,'The sea is up. She comes for you.'),('giants_s2.jpg',0,.5,'Her arm is your road.'),('giants_s3.jpg',0,.5,'A drowned city of giants.')]),
'3':('6_the_statue_fisher.jpg','THE STATUE FISHER','What you join by day walks at night.',[('fisher_main.jpg',0,.5,'You never know what comes up.'),('fisher_s1.jpg',0,.5,'Look under your boat.'),('fisher_s2.jpg',0,.5,'Join the pieces.'),('fisher_s3.jpg',0,.5,'Then night comes.')])}
for k in sys.argv[1:] or G:poster(*G[k])
