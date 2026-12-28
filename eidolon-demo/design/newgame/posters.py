# python3 -I posters.py : a poster a game, made of our own paintings (design/), for the owner to see each world at a glance
from PIL import Image,ImageDraw,ImageFont,ImageFilter
import numpy as np
D='/home/user/game/eidolon-demo/design/';F='/home/user/game/eidolon-demo/fonts/CormorantGaramond-Variable.ttf'
def font(s,w=600):
    f=ImageFont.truetype(F,s);f.set_variation_by_axes([w]);return f
def cover(p,w,h,cx=.5,cy=.5):
    im=Image.open(D+p).convert('RGB');s=max(w/im.width,h/im.height);im=im.resize((round(im.width*s),round(im.height*s)),Image.LANCZOS);x=int((im.width-w)*cx);y=int((im.height-h)*cy);return im.crop((x,y,x+w,y+h))
def fade(im,h0,q=.86):
    a=np.asarray(im)/255.;y=np.arange(im.height)[:,None,None]/im.height;k=np.clip((y-h0)/(1-h0),0,1)**1.1*q;return Image.fromarray(((a*(1-k)+np.array([24,18,42])/255.*k)*255).astype('uint8'))
def poster(out,title,line,main,scenes):
    W,g=1080,14;mh=800;ph=640;sh=300;rows=(len(scenes)+1)//2;H=mh+rows*(sh+g)+g;I=Image.new('RGB',(W,H),(24,18,42))
    I.paste(fade(cover(main[0],W,ph,*main[1:]),.7,1.),(0,0));d=ImageDraw.Draw(I);f=font(104,650)
    while d.textlength(title,font=f)>W-90:f=font(f.size-3,650)
    d.text((46,mh-128),title,font=f,fill=(255,244,226),anchor='ls',stroke_width=0);y=mh-72
    for l in line.split('\n'):d.text((48,y),l,font=font(42,600),fill=(255,214,160),anchor='ls');y+=48
    w=(W-3*g)//2
    for i,(p,cx,cy,t) in enumerate(scenes):
        im=fade(cover(p,w,sh,cx,cy),.55);e=ImageDraw.Draw(im);e.text((20,sh-22),t,font=font(37,650),fill=(255,244,226),anchor='ls');I.paste(im,(g+(i%2)*(w+g),mh+g+(i//2)*(sh+g)))
    I.save(out,quality=91);print(out,I.size)
poster('1_a_thousand_faces.jpg','A THOUSAND FACES','Roam the islands. Win living statues.\nBring them home, or let them go.',('thousand/1_waking.jpg',.5,.5),
 [('thousand/2_procession.jpg',.6,.6,'Your company walks with you'),('adventure/5_giant.jpg',.5,.4,'The giant of Naxos wakes'),('adventure/3_seabed.jpg',.5,.6,'The drowned court'),('reflection/chapters/5_storm.jpg',.6,.4,'The Guardian of Glass')])
poster('2_the_thousand_days.jpg','THE THOUSAND DAYS','Every morning he carves you again.\nEvery day you try to reach the sea.',('adventure/2_workshop.jpg',.5,.5),
 [('newplay/3_chisel.jpg',.4,.5,'Morning: the white quarry'),('bodies/3_colossus.jpg',.5,.45,'Noon: the colossus'),('spine/frame5.jpg',.5,.6,'Sunset: the hall of faces'),('spine/frame6.jpg',.5,.6,'Night: the one who breaks you')])
poster('3_the_island_of_masks.jpg','THE ISLAND OF MASKS','One island, no loading, no arrows.\nA hammer strikes on the summit.',('adventure/1_harbour.jpg',.5,.5),
 [('spine/frame2.jpg',.5,.6,'The house of masks'),('adventure/6_oracle.jpg',.5,.5,'The cave under the island'),('spine/frame4.jpg',.5,.6,'The goddess without arms'),('journey/4_climb.jpg',.6,.4,'The stair to the hammer')])
