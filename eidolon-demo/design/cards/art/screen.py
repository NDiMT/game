import sys;sys.argv=['x'];sys.path.insert(0,'.')
from cards import *
import json
w,h=1080,1920;J=json.load(open('field.json'))
bg=backdrop('design/reflection/chapters/3_avenue.jpg',(.14,0,.86,1),w,int(w*.95),2,.95,1.1)
mir=bg.crop((330,0,540,bg.height)).transpose(Image.FLIP_LEFT_RIGHT);mk=Image.new('L',mir.size,255);ImageDraw.Draw(mk).rectangle([170,0,210,bg.height],fill=0);bg.paste(mir,(540,0),mk.filter(ImageFilter.GaussianBlur(14)))
I=Image.new('RGB',(w,h),(46,38,78));I.paste(bg,(0,-150))
f=Image.open('field.webp').convert('RGBA');I.paste(f,(0,0),f)
# a mist where the floor meets the sky
A=np.asarray(I)/255.;yy=np.arange(h)[:,None];G=np.asarray(Image.open('mask.webp').convert('L'))/255.
m=.84*np.exp(-(np.clip(np.abs(yy-452)-14,0,None)/np.where(yy<452,120.,78.))**2);m=np.maximum(m,.5*np.exp(-((yy-520)/120.)**2));xx=np.arange(w)[None];n=noise(w,h,3,11);M=np.clip(np.repeat(m,w,1)*(.82+.36*n),0,.95)*(1-G)
A=A*(1-M[...,None])+np.array([.90,.77,.86])*M[...,None]
e=np.zeros((h,w))
for ex,ey in((520,128),(559,128)):e+=np.exp(-((xx-ex)**2+(yy-ey)**2)/(2*8.**2))+.22*np.exp(-((xx-ex)**2+(yy-ey)**2)/(2*22.**2))
A=A*(1-np.clip(e,0,1)[...,None]*np.array([0,.75,.8]))+e[...,None]*np.array([.75,.06,.03])
# beams
def beam(p,q,wd,c,k):
    L=Image.new('L',(w,h),0);d=ImageDraw.Draw(L);N=40;P=[]
    for i in range(N+1):
        t=i/N;x=p[0]+(q[0]-p[0])*t;y=p[1]+(q[1]-p[1])*t-math.sin(t*math.pi)*14;P.append((x,y,wd*(.5+.7*t)))
    for a,b in zip(P,P[1:]):d.line([a[:2],b[:2]],fill=255,width=int(a[2]))
    g=np.asarray(L.filter(ImageFilter.GaussianBlur(16)))/255.;co=np.asarray(L.filter(ImageFilter.GaussianBlur(3)))/255.
    return (g*.75)[...,None]*np.array(c)*k+(co*.55)[...,None]*np.array([1,.95,.8])*k
tg=J['thh'][1];tg=[tg[0],tg[1]+30]
for i in (0,2):A=A+beam(J['meh'][i],tg,20,[1,.68,.25],1.1)
r2=(xx-tg[0])**2+(yy-tg[1])**2;A=A+(.8*np.exp(-r2/(2*20.**2))+.36*np.exp(-r2/(2*80.**2)))[...,None]*np.array([1,.78,.42])
for k_ in range(8):
    a=k_*math.pi/4+.2;u=(xx-tg[0])*math.cos(a)+(yy-tg[1])*math.sin(a);vv=-(xx-tg[0])*math.sin(a)+(yy-tg[1])*math.cos(a);A=A+(np.exp(-(vv/3.2)**2)*np.exp(-(u/70.)**2)*.42)[...,None]*np.array([1,.86,.6])
v=1-.38*np.clip((yy-1380)/420.,0,1);A=A*v[...,None]
I=Image.fromarray((np.clip(A,0,1)*255).astype('uint8'));S=2
O=Image.new('RGBA',(w*S,h*S),(0,0,0,0));d=ImageDraw.Draw(O)
def tag(x,y,a,b,mine,hot=0):
    ww,hh=196,58;c=(58,38,30,225) if mine else (24,24,52,225);e=(255,178,70,255) if mine else (96,140,255,255)
    d.rounded_rectangle([(x-ww/2)*S,(y)*S,(x+ww/2)*S,(y+hh)*S],24*S,fill=c,outline=e,width=3*S)
    sun(d,(x-62)*S,(y+hh/2)*S,17*S,(255,190,70,255),(255,236,176,255));d.text(((x-24)*S,(y+hh/2-1)*S),str(a),font=font(44*S,700),fill=(255,240,214),anchor='mm')
    block(d,(x+28)*S,(y+hh/2)*S,20*S,(150,142,170,255),(232,228,240,255));d.text(((x+67)*S,(y+hh/2-1)*S),str(b),font=font(44*S,700),fill=(255,240,214),anchor='mm')
for k_,a,b in((0,1,2),(2,3,3),(3,7,7)):x,y=J['me'][k_];tag(x,y+12,a,b,1)
for k_,a,b in((0,1,8),(1,1,4),(2,3,4)):x,y=J['th'][k_];tag(x,y+10,a,b,0)
bx0,by0,bx1,by1=34,556,372,676;px,py=tg[0]-34,tg[1]-96
d.polygon([((bx1-70)*S,(by1-6)*S),((bx1-8)*S,(by1-40)*S),(px*S,py*S)],fill=(255,196,90,255));d.rounded_rectangle([bx0*S,by0*S,bx1*S,by1*S],30*S,fill=(70,40,14,245),outline=(255,196,90,255),width=3*S)
d.text(((bx0+bx1)/2*S,(by0+36)*S),'1 + 3 = 4',font=font(52*S,700),fill=(255,226,150),anchor='mm');d.text(((bx0+bx1)/2*S,(by0+84)*S),'She comes to you',font=font(40*S,700),fill=(255,244,222),anchor='mm')
def flame(x,y,r,c1,c2):
    P=[(0,-1.5),(.42,-.75),(.72,-.05),(.66,.55),(.3,.95),(0,1.02),(-.3,.95),(-.66,.55),(-.72,-.05),(-.34,-.6)];
    for q,c in((1,c1),(.58,c2)):d.polygon([((x+a*r*q)*S,(y+(b+(.32 if q<1 else 0))*r*q)*S) for a,b in P],fill=c)
def flames(x,y,n,c1,c2,e):
    d.rounded_rectangle([(x-86)*S,(y-46)*S,(x+86)*S,(y+46)*S],40*S,fill=(24,18,40,225),outline=e,width=3*S);flame(x-38,y,24,c1,c2);d.text(((x+30)*S,(y-2)*S),str(n),font=font(62*S,700),fill=(255,244,222),anchor='mm')
flames(J['great'][0]+250,150,9,(168,120,255,255),(240,226,255,255),(150,120,255,255))
O=O.resize((w,h),Image.LANCZOS);I.paste(O,(0,0),O)
# the hand
H_=['headless','lamp','head','bells']
for i,n in enumerate(H_):
    c=Image.open(f'c/{n}.png');cw=300;c=c.resize((cw,int(cw*c.height/c.width)),Image.LANCZOS);a=(1.5-i)*4.5;c=c.rotate(a,expand=True,resample=Image.BICUBIC);x=int(w/2+(i-1.5)*236-c.width/2)+0;y=int(1592+abs(i-1.5)**2*13)
    sh=Image.new('L',(w,h),0);sh.paste(c.split()[3],(x,y+10));I.paste(Image.new('RGB',(w,h),(12,8,24)),(0,0),sh.filter(ImageFilter.GaussianBlur(14)).point(lambda v:int(v*.7)));I.paste(c,(x,y),c)
O=Image.new('RGBA',(w*S,h*S),(0,0,0,0));d=ImageDraw.Draw(O)
flames(112,1526,7,(255,140,40,255),(255,232,150,255),(255,178,70,255))
d.rounded_rectangle([(w-108-92)*S,(1526-46)*S,(w-108+92)*S,(1526+46)*S],40*S,fill=(14,40,52,235),outline=(120,214,214,255),width=3*S);coin(d,(w-108-44)*S,1526*S,27*S);d.text(((w-108+28)*S,1524*S),'5',font=font(62*S,700),fill=(255,244,222),anchor='mm')
O=O.resize((w,h),Image.LANCZOS);I.paste(O,(0,0),O)
I.save('../battle_screen.jpg',quality=92)
