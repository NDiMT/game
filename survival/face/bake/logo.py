# python3 face/bake/logo.py <out folder>     ALL HANDS BELOW: our own letters as glowing wax and brass, the O is the porthole of a ship's lamp with five small lights round it; one of them is out. -> logo.rgba (float linear premultiplied, 1024 x 512)
import numpy as np,sys,os
from PIL import Image,ImageDraw,ImageFont,ImageFilter
HERE=os.path.dirname(os.path.abspath(__file__));F=os.path.join(HERE,'../fonts/head.ttf.bin');S=2;W,H=1024*S,512*S
lin=lambda h:np.array([((int(h[i:i+2],16)/255+.055)/1.055)**2.4 if int(h[i:i+2],16)>10 else int(h[i:i+2],16)/255/12.92 for i in(1,3,5)])
ss=lambda a,b,x:(lambda t:t*t*(3-2*t))(np.clip((x-a)/(b-a),0,1))
def box1(a,r,ax):
    a=np.moveaxis(a,ax,0);n=int(r);p=np.pad(a,((n+1,n),(0,0)),mode='edge');c=np.cumsum(p,0,dtype=np.float64);o=(c[2*n+1:]-c[:-2*n-1])/(2*n+1);return np.moveaxis(o.astype(np.float32),0,ax)
def blur(a,r):
    n=max(1,round(r*.92))
    for _ in range(3):a=box1(box1(a,n,0),n,1)
    return a
def arc(text,size,cx,base,bend,track,skip=None,grow=None):
    # letters on a gentle hill, each one turned a little
    f=ImageFont.truetype(F,size);w=[f.getlength(c)+track for c in text];tot=sum(w)-track;x=cx-tot/2;im=Image.new('L',(W,H));pos={}
    for i,c in enumerate(text):
        u=(x+w[i]/2-cx)/(W/2);y=base+bend*u*u;a=-np.degrees(np.arctan(2*bend*u/(W/2)))
        if i==skip:pos=(x+w[i]/2-track/2,y)
        elif c!=' ':
            g=Image.new('L',(size*2,size*2));ImageDraw.Draw(g).text((size,size*1.5),c,font=f,fill=255,anchor='ms');g=g.rotate(a,Image.BICUBIC,center=(size,size*1.5))
            im.paste(255,(int(x+w[i]/2-track/2-size),int(y-size*1.5)),g)
        x+=w[i]
    return np.asarray(im).astype(np.float32)/255,pos
yy,xx=np.mgrid[0:H,0:W].astype(np.float32)
top,_=arc('ALL HANDS',156*S,W/2,196*S,34*S,9*S)
bot,po=arc('BELOW',276*S,W/2,446*S,40*S,7*S,skip=3)
def melt(a,r):return ss(.35,.65,blur(a,r))
top=melt(top,3*S);bot=melt(bot,4*S)
def relief(a,R):  # pillow: how deep inside, as a rounded height
    h=np.zeros_like(a)
    for k,w in((.25,.22),(.5,.26),(1,.30),(2,.22)):h+=w*np.clip(blur(a,R*k)*2-1,0,1)**.55
    return h*a
def light(a,R,depth,c0,c1,metal=0,y0=0,y1=1,glow=None):
    h=blur(relief(a,R),1.2*S)*depth;gy,gx=np.gradient(h);n=np.stack([-gx,gy,np.full_like(h,1)],-1);n/=np.linalg.norm(n,axis=-1,keepdims=True)
    K=np.array([-.5,.72,.55]);K/=np.linalg.norm(K);d=np.clip(n@K,0,1);hv=K+[0,0,1];hv/=np.linalg.norm(hv);sp=np.clip(n@hv,0,1)
    t=ss(y0,y1,yy)[...,None];c=c0*(1-t)+c1*t;up=(.5+.5*n[...,1])[...,None];f=((1-n[...,2])**2)[...,None]
    col=c*(np.array([1.55,1.36,1.12])*d[...,None]+np.array([.5,.58,.92])*up+np.array([.62,.36,.4])*(1-up)*.9)+(sp**90)[...,None]*np.array([1.,.96,.88])*.8+(sp**14)[...,None]*c*.5
    col+=f*c*.9*np.array([1,.8,.7]);return 1-np.exp(-col*1.25)
img=np.zeros((H,W,3),np.float32);al=np.zeros((H,W),np.float32)
def lay(col,a):
    global img,al
    img=img*(1-a[...,None])+col*a[...,None];al=al*(1-a)+a
ox,oy=po;r=97*S;oy=oy-98*S
d=np.hypot(xx-ox,yy-oy)
disc=ss(r+1.5*S,r-1.5*S,d)
all_=np.maximum(np.maximum(top,bot),disc)
# one dark wax body behind everything, so it reads on any land
back=ss(.10,.30,blur(all_,8*S));back=np.maximum(back,ss(.10,.3,blur(np.roll(all_,9*S,0),8*S)))
lay(light(back,10*S,26*S,lin('#4a2c56'),lin('#241838'),y0=60*S,y1=470*S)*.75,back)
glow=np.exp(-np.maximum(d-r,0)/(16*S))*.3
img+=(glow*al)[...,None]*lin('#ff9a3c')
lay(light(top,15*S,30*S,lin('#ffd878'),lin('#f08a4a'),y0=60*S,y1=190*S),top)
lay(light(bot,24*S,46*S,lin('#ffc85a'),lin('#e04f5c'),y0=215*S,y1=430*S),bot)
# the lamp
ringa=disc*ss(r*.74-1.5*S,r*.74+1.5*S,d);u=(d-r*.87)/(r*.13);nz=np.sqrt(np.clip(1-u*u,0.02,1));dx,dy=(xx-ox)/(d+1e-3),-(yy-oy)/(d+1e-3);nn=np.stack([dx*u,dy*u,nz],-1);K=np.array([-.5,.72,.55]);K/=np.linalg.norm(K);df=np.clip(nn@K,0,1);hv=K+[0,0,1];hv/=np.linalg.norm(hv);sp=np.clip(nn@hv,0,1)
br=lin('#e6a43c')*(df[...,None]*1.7+.35+.5*(.5+.5*nn[...,1:2]))+(sp**40)[...,None]*np.array([1,.95,.8])
lay(1-np.exp(-br*1.25),ringa)
inn=ss(r*.75+1.5*S,r*.75-1.5*S,d);g=np.clip(d/(r*.75),0,1)[...,None];gl=lin('#fff6c8')*(1-ss(0,.75,g))*1.2+lin('#ffb040')*ss(0,.7,g)*(1-ss(.6,1,g))*1.0+lin('#d8503c')*ss(.55,1,g)*.9
lay(np.clip(gl+.05,0,1),inn)
# the hand in the light
def blob(x0,y0,x1,y1,r0,r1):
    vx,vy=x1-x0,y1-y0;t=np.clip(((xx-x0)*vx+(yy-y0)*vy)/(vx*vx+vy*vy+1e-6),0,1);return np.hypot(xx-x0-vx*t,yy-y0-vy*t)-(r0+(r1-r0)*t)
q=r*.01;sd=blob(ox,oy+34*q,ox,oy+74*q,17*q,12*q);tips=[]
for i,(a,l,w) in enumerate(((-62,46,6.4),(-25,70,6.2),(-2,78,6.6),(20,72,6.2),(42,58,5.6))):
    a=np.radians(a);bx,by=ox+np.sin(a)*13*q,oy+34*q-np.cos(a)*10*q;tx,ty=ox+np.sin(a)*l*q,oy+34*q-np.cos(a)*l*q;k=5*q;e=blob(bx,by,tx,ty,w*q*1.1,w*q*.85);h=np.clip(.5+.5*(e-sd)/k,0,1);sd=e*(1-h)+sd*h-k*h*(1-h);tips.append((tx,ty))
ha=ss(1.2*S,-1.2*S,sd)*inn;lay(np.broadcast_to(lin('#3a1c3c'),(H,W,3))*(1+ .6*ss(-10*q,0,sd)[...,None]),ha*.94)
for i,(tx,ty) in enumerate(tips):
    e=np.hypot(xx-tx,yy-ty);on=i!=3
    if on:lay(np.broadcast_to(lin('#fff4c0'),(H,W,3)),ss(6*q,3.6*q,e));img+=(np.exp(-e/(5*q))*.45*al)[...,None]*lin('#ffd070')
    else:lay(np.broadcast_to(lin('#1c1028'),(H,W,3)),ss(4.6*q,3*q,e))
gsp=np.exp(-(((xx-ox+r*.36)*.8+(yy-oy+r*.38)*.6)**2/(2*(r*.07)**2)+((xx-ox+r*.36)*.6-(yy-oy+r*.38)*.8)**2/(2*(r*.17)**2)))*inn*.55;img+=gsp[...,None]
img=np.clip(img,0,1)*1.0;o=np.concatenate([img,al[...,None]],-1);o[...,:3]=np.minimum(o[...,:3],o[...,3:]);o=o.reshape(H//S,S,W//S,S,4).mean((1,3)).astype(np.float32)
o.tofile(os.path.join(sys.argv[1],'logo.rgba'));c=np.clip(o[...,:3]+(1-o[...,3:])*np.array([.16,.2,.24]),0,1)**(1/2.2);Image.fromarray((c*255).astype('uint8')).save(os.path.join(sys.argv[1],'logo.png'))
