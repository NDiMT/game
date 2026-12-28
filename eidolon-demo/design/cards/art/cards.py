from PIL import Image,ImageDraw,ImageFont,ImageFilter,ImageChops,ImageEnhance
import numpy as np,math,sys,os
P='/home/user/game/eidolon-demo/';F=P+'fonts/CormorantGaramond-Variable.ttf';IT=P+'fonts/CormorantGaramond-SemiBoldItalic.ttf'
def font(s,w=600,it=False):
    if it: return ImageFont.truetype(IT,s)
    f=ImageFont.truetype(F,s); f.set_variation_by_axes([w]); return f
W,H=744,1039
_t=ImageDraw.ImageDraw.text;_l=ImageDraw.ImageDraw.textlength
ImageDraw.ImageDraw.text=lambda self,xy,t,**k:_t(self,xy,t,features=['lnum'],**k)
ImageDraw.ImageDraw.textlength=lambda self,t,**k:_l(self,t,features=['lnum'],**k)
FAM=dict(marble=('efe6da','b98f4a','3a2f36'),clay=('b9603f','f0c9a6','3a1710'),alabaster=('b9a4dc','f4ecff','2c2148'),limestone=('c9ad7c','6d5230','33261a'),night=('1f1d2b','d8a83e','0e0d16'),bronze=('2f7f73','e0b060','10302c'),rose=('b8626c','fbe3d6','3a1019'),thing=('8a6a44','f0d9a8','2a1c12'))
rgb=lambda h:tuple(int(h[i:i+2],16) for i in (0,2,4))
rs=np.random.RandomState(3)
def noise(w,h,sc,seed):
    r=np.random.RandomState(seed);o=np.zeros((h,w));a=1
    for k in range(5):
        n=max(2,int(sc*2**k));im=Image.fromarray((r.rand(max(2,n*h//w+1),n)*255).astype('uint8')).resize((w,h),Image.BICUBIC);o+=np.asarray(im)/255.*a;a*=.55
    o-=o.min();return o/o.max()
def stone(w,h,c,seed,vein=None,k=.16):
    n=noise(w,h,3,seed);b=np.array(rgb(c))/255.;im=b[None,None]*(1+k*(n-.5)*2)[...,None]
    if vein:
        v=np.abs(noise(w,h,2,seed+9)-.5);m=np.clip(1-v/.012,0,1)[...,None]*.75;im=im*(1-m)+np.array(rgb(vein))/255.*m
    return Image.fromarray((np.clip(im,0,1)*255).astype('uint8'))
def rr(w,h,r,inset=0):
    m=Image.new('L',(w*2,h*2),0);ImageDraw.Draw(m).rounded_rectangle([inset*2,inset*2,(w-inset)*2-1,(h-inset)*2-1],r*2,fill=255);return m.resize((w,h),Image.LANCZOS)
def sun(d,x,y,r,c1,c2):
    for i in range(12):
        a=i*math.pi/6;d.polygon([(x+math.cos(a-.14)*r*.96,y+math.sin(a-.14)*r*.96),(x+math.cos(a)*r*1.32,y+math.sin(a)*r*1.32),(x+math.cos(a+.14)*r*.96,y+math.sin(a+.14)*r*.96)],fill=c1)
    d.ellipse([x-r,y-r,x+r,y+r],fill=c1);d.ellipse([x-r*.84,y-r*.84,x+r*.84,y+r*.84],fill=c2)
def block(d,x,y,r,c1,c2):
    def pts(q):
        P=[(x-q,y-q*.92),(x,y-q*1.12),(x+q,y-q*.92)]
        for i in range(13):
            t=i/12;P.append((x+q*math.cos(t*math.pi/2)**.8,y+q*(-.1+1.32*math.sin(t*math.pi/2))))
        for i in range(12,-1,-1):
            t=i/12;P.append((x-q*math.cos(t*math.pi/2)**.8,y+q*(-.1+1.32*math.sin(t*math.pi/2))))
        return P
    d.polygon(pts(r*1.1),fill=c1);d.polygon(pts(r*.9),fill=c2)
def coin(d,x,y,r):
    for i in range(16):
        a=i*math.pi/8;q=r*1.02;d.ellipse([x+math.cos(a)*q-r*.17,y+math.sin(a)*q-r*.17,x+math.cos(a)*q+r*.17,y+math.sin(a)*q+r*.17],fill=(20,70,84,255))
    d.ellipse([x-r,y-r,x+r,y+r],fill=(20,70,84,255));d.ellipse([x-r*.84,y-r*.84,x+r*.84,y+r*.84],fill=(196,240,238,255))
def wrap(d,t,f,w):
    o=[]
    for para in t.split('\n'):
        l=''
        for a in para.split(' '):
            if d.textlength((l+' '+a).strip(),font=f)>w:o.append(l);l=a
            else:l=(l+' '+a).strip()
        o.append(l)
    return o
def backdrop(f,b,w,h,blur=2.5,dark=1.,sat=1.):
    im=Image.open(P+f).convert('RGB');iw,ih=im.size;x0,y0,x1,y1=b;cw,ch=(x1-x0)*iw,(y1-y0)*ih;s=max(w/cw,h/ch);nw,nh=w/s,h/s;cx=(x0+x1)/2*iw;cy=(y0+y1)/2*ih;c=im.crop((int(cx-nw/2),int(cy-nh/2),int(cx+nw/2),int(cy+nh/2))).resize((w,h),Image.LANCZOS).filter(ImageFilter.GaussianBlur(blur))
    return ImageEnhance.Color(ImageEnhance.Brightness(c).enhance(dark)).enhance(sat)
def card(art,name,cost,fam,typ,text,flav,pt,bg,src='hi',lift=0,scale=1.0,fs=43):
    a,b,c=FAM[fam];im=stone(W,H,a,len(name)*7,vein=(b if fam in('night','marble','alabaster') else None))
    d=ImageDraw.Draw(im);bw=26
    # art
    iw,ih=W-2*bw,H-2*bw;A=backdrop(*bg[:2],iw,ih,*bg[2:]).convert('RGBA')
    st=Image.open(f'{src}/{art}.webp').convert('RGBA');s=scale*iw/st.width*1.04;st=st.resize((int(st.width*s),int(st.height*s)),Image.LANCZOS);x=(iw-st.width)//2;y=int(66+lift)
    al=st.split()[3];gl=Image.new('L',(iw,ih),0);gl.paste(al,(x,y));halo=gl.filter(ImageFilter.GaussianBlur(26)).point(lambda v:int(v*.55));A.paste(Image.new('RGBA',A.size,(255,240,214,255) if fam in('night','clay','bronze') else (40,26,60,255)),(0,0),halo)
    A.paste(st,(x,y),st)
    yy,xx=np.mgrid[0:ih,0:iw];v=np.clip(1-((xx/iw-.5)**2*1.1+(yy/ih-.42)**2*.9),0,1);v=.55+.45*np.clip(v*1.25,0,1);ar=np.asarray(A.convert('RGB'))/255.*v[...,None];A=Image.fromarray((ar*255).astype('uint8'))
    im.paste(A,(bw,bw),rr(iw,ih,22))
    # frame edge
    d.rounded_rectangle([bw-3,bw-3,W-bw+2,H-bw+2],24,outline=rgb(b),width=4)
    # name slab
    def slab(y0,y1,seed,op=1.):
        w=W-2*bw-20;h=y1-y0;S=stone(w,h,a,seed,k=.1);m=rr(w,h,14)
        if op<1:m=m.point(lambda v:int(v*op))
        sh=Image.new('L',(W,H),0);sh.paste(rr(w,h,14),(bw+10,y0+6));sh=sh.filter(ImageFilter.GaussianBlur(7)).point(lambda v:int(v*.6));im.paste(Image.new('RGB',(W,H),(20,10,24)),(0,0),sh);im.paste(S,(bw+10,y0),m);ImageDraw.Draw(im).rounded_rectangle([bw+10,y0,W-bw-11,y1],14,outline=rgb(b),width=3)
    dark=sum(rgb(a))<330;ink=(250,240,220) if dark else rgb(c);ink2=(226,208,180) if dark else tuple(int(v*1.25) for v in rgb(c))
    slab(bw+10,bw+84,5);d=ImageDraw.Draw(im);f=font(50,700)
    while d.textlength(name,font=f)>W-2*bw-(140 if cost is not None else 70):f=font(f.size-2,700)
    d.text((bw+(106 if cost is not None else 34),bw+47),name,font=f,fill=ink,anchor='lm')
    big=Image.new('RGBA',(W*2,H*2),(0,0,0,0));bd=ImageDraw.Draw(big);cost is None or coin(bd,(bw+58)*2,(bw+47)*2,54)
    f1=font(fs+(0 if cost is not None else 13),600 if cost is not None else 700);f2=font(fs-7,it=cost is not None);lh_=fs+(0 if cost is not None else 13);wd=W-2*bw-76
    L=wrap(d,text,f1,wd) if text else [];L2=wrap(d,flav,f2,wd) if flav else [];lh=int(lh_*1.02);hh=56+18+lh*len(L)+(12 if L and L2 else 0)+int((fs-7)*1.02)*len(L2)+(88 if pt else 22);y0=H-bw-10-hh
    slab(y0,H-bw-10,8,.95);d=ImageDraw.Draw(im);d.text((bw+32,y0+31),typ,font=font(33,700),fill=ink2,anchor='lm');d.line([bw+28,y0+56,W-bw-28,y0+56],fill=rgb(b),width=2);yt=y0+66
    for l in L:d.text((bw+34,yt),l,font=f1,fill=ink);yt+=lh
    if L and L2:yt+=12
    for l in L2:d.text((bw+34,yt),l,font=f2,fill=ink2);yt+=int((fs-7)*1.02)
    if pt:
        sun(bd,(W-bw-150)*2,(H-bw-50)*2,60,(255,190,70,255),(255,236,176,255));block(bd,(W-bw-62)*2,(H-bw-50)*2,68,(120,112,140,255),(232,228,240,255))
    big=big.resize((W,H),Image.LANCZOS);im.paste(big,(0,0),big);d=ImageDraw.Draw(im);cost is None or d.text((bw+58,bw+45),str(cost),font=font(46,700),fill=(12,48,60),anchor='mm')
    if pt:d.text((W-bw-150,H-bw-52),str(pt[0]),font=font(50,700),fill=(110,52,8),anchor='mm');d.text((W-bw-62,H-bw-52),str(pt[1]),font=font(50,700),fill=(46,40,66),anchor='mm')
    o=im.convert('RGBA');o.putalpha(rr(W,H,34));return o
CARDS=[
 ('bust','The Veiled',None,'alabaster','Alabaster','“No one may answer.”','In their turn: hides one of yours from a light.',None,('design/reflection/chapters/5_storm.jpg',(0,0,.4,.8),2.5,.9,1.1)),
 ('head','The Siren',None,'rose','Rose granite','“Come to me.”','Even one who is awake.',None,('design/adventure/5_giant.jpg',(.55,0,1,.8),4,.95,1.1)),
 ('twins','The Twins',None,'marble','Gilded marble','“And the one beside you.”','',None,('goveil/backdrop.jpg',(.2,.05,1,.6),2.5,.95,1.1)),
 ('colossus','The Colossus',None,'bronze','Bronze','“All of you.”','Stands only between two others.',None,('design/reflection/chapters/3_avenue.jpg',(.6,0,1,.85),2.5,1,1.15)),
 ('gorgon','The Gorgon',None,'night','Black stone','“Be stone.”','However strong. Stands only with no one beside her.',None,('design/journey/3_seabed.jpg',(.55,0,.8,.8),3,.95,1.1)),
 ('unfin','The Unfinished',None,'limestone','Limestone','“Say that again.”','Repeats the one before her.',None,('design/adventure/2_workshop.jpg',(.62,0,1,.9),2,.85,1.05)),
 ('headless','The Headless',None,'clay','Clay','“And go on.”','What passes him goes on to the Great One.',None,('design/thousand/4_together.jpg',(0,0,.42,.75),3,.82,1.3)),
 ('mourner','The Mourner',None,'night','Black stone','“Stronger, for each of us asleep.”','',None,('design/thousand/4_together.jpg',(0,0,.42,.75),3,.95,1.4)),
 ('kneel','The Kneeling One',None,'marble','Marble','She says nothing.','In their turn: takes a light upon herself.',None,('goveil/backdrop.jpg',(0,.05,1,.7),2,1,1.1)),
 ('lamp','Lamp',None,'thing','A simple thing','“Stay awake.”','Whoever this light passes does not sleep.',None,('design/adventure/6_oracle.jpg',(.45,0,.95,.9),2.2,.85,1.05)),
 ('bells','Wind Bells',None,'thing','A simple thing','“Wake.”','To the two beside them.',None,('design/level5/backdrop_temple.jpg',(0,.05,1,.62),2,.9,1.15)),
]
if __name__=='__main__':
    src=sys.argv[1] if len(sys.argv)>1 else 'hi';out=sys.argv[2] if len(sys.argv)>2 else 'sheet.jpg';os.makedirs('c',exist_ok=True)
    for c in CARDS:
        if os.path.exists(f'{src}/{c[0]}.webp'): card(*c,src=src).save(f'c/{c[0]}.png')
