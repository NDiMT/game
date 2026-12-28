#!/usr/bin/env python3
# Paints the glass over the doors: python3 dark/things/signs.py <folder of dark/things/portraits.gd>   -> dark/things/tex/signs.png.bin
#   python3 dark/things/signs.py anvil      paints only the forge's window into the sheet that is there (needs no likenesses)
# Tiles, all with alpha 0 = nothing, 128 = lead or iron (lit by the room), 255 = glass (lit from behind). Order as in dark/things/signs.gd:
# row 0, 1: faces 64 x 76 (FACES); row 2: frames 64 x 76 (plain elite boss) and the eye of an encounter; row 3: what it pays 28 x 28 (PAYS), a ruby and a gold drop 7 x 9.
import sys,os,numpy as np
from PIL import Image,ImageFilter
D=sys.argv[1];HERE=os.path.dirname(os.path.abspath(__file__));W,H=64,76;S=6
rng=np.random.default_rng(4)
FACES=["slime","slimelet","bats","imp","hound","watcher","boulder","clerk","hollow","it","shrine","merchant","treasure","unknown"]
#        glass behind: low, high, halo;  body: shade, dark, middle, pale;  part of the likeness that is shown (x0,y0,x1,y1 of its box), size, shift
K={"slime":[(30,58,46),(96,150,84),(196,226,132),(8,12,14),(40,62,66),(116,142,132),(226,232,206),(0,.10,1,1),1.08,(0,0)],
"slimelet":[(30,58,46),(96,150,84),(196,226,132),(8,12,14),(40,62,66),(116,142,132),(226,232,206),(0,0,1,.95),1.0,(0,0)],
"bats":[(28,34,46),(74,88,106),(170,186,198),(14,8,16),(74,30,50),(170,92,88),(244,222,196),(.10,0,.95,1),1.22,(-2,2)],
"imp":[(88,46,14),(196,112,26),(255,206,96),(12,12,10),(30,64,48),(92,124,88),(232,216,170),(0,0,1,.80),1.06,(0,0)],
"hound":[(92,14,18),(196,38,30),(255,136,72),(12,8,10),(60,40,40),(148,112,96),(246,226,190),(.40,.12,1,.92),1.10,(0,0)],
"watcher":[(40,30,20),(120,84,40),(255,214,120),(14,12,18),(70,56,66),(156,132,116),(250,236,200),(0,0,1,.60),1.12,(0,0)],
"boulder":[(66,46,34),(150,104,62),(240,190,120),(12,11,14),(60,62,70),(132,132,134),(226,220,206),(0,0,1,.86),1.08,(0,0)],
"clerk":[(84,8,20),(170,18,32),(250,92,50),(10,9,13),(46,46,58),(126,120,124),(240,220,186),(.10,.0,1,.74),1.10,(0,0)],
"hollow":[(26,44,70),(72,112,150),(176,214,226),(10,10,14),(50,54,66),(134,132,136),(240,226,196),(0,0,1,.60),1.06,(0,0)],
"it":[(70,6,10),(150,20,18),(255,150,44),(10,7,12),(56,30,44),(158,96,76),(252,232,196),(0.04,0,.96,.86),1.14,(0,0)],
"shrine":[(14,34,84),(40,96,186),(150,220,255),(10,12,20),(44,54,76),(120,140,164),(236,246,255),(.12,0,.88,1),1.0,(0,0)],
"merchant":[(74,40,12),(170,98,30),(255,210,110),(12,9,10),(66,36,36),(150,108,74),(250,226,176),(.10,.05,.90,.62),1.0,(0,0)],
"treasure":[(70,40,10),(180,110,22),(255,222,110),(14,8,8),(90,50,20),(206,140,40),(255,240,170),(0,0,1,1),1.0,(0,0)]}
OWN={"slime":.55,"slimelet":.55,"bats":.6,"imp":.65,"hound":.6,"watcher":.85,"boulder":.5,"clerk":.75,"hollow":.7,"it":.6}      # how much of its own colours
def arch(x,y,w,h):                                              # pointed arch: half width w, foot at y=57, springing h under the point's own height
    sp=40.0;R=w*1.62;a=np.hypot(np.abs(x-32)-(w-R),np.minimum(y-sp,0))-R;return np.where(y<sp,a,np.maximum(np.abs(x-32)-w,y-57))
Y,X=np.mgrid[0:H,0:W]+0.5
IN=arch(X,Y,25.0,0)
def glass(k):
    lo,hi,ha=[np.array(c,float) for c in K[k][:3]];out=np.zeros((H,W,4),np.uint8)
    u=(X-32+ (Y-10))/9.0;v=(X-32-(Y-10))/9.0;iu,iv=np.floor(u),np.floor(v);r=np.abs(np.sin(iu*12.9+iv*78.2)*43758.5)%1
    t=np.clip(1.15-Y/62,0,1)*.75+r*.42-.06;c=lo+(hi-lo)*np.clip(t,0,1)[...,None]
    halo=np.hypot(X-32,Y-26);q=np.clip((19-halo)/3,0,1)*(.55+.45*r);c=c+(ha-c)*(q*.9)[...,None];ring=np.abs(halo-20)<1.0
    lead=((u-iu)<.12)|((v-iv)<.12);lead&=halo>19;c[lead]*=.22;c[ring]=c[ring]*.0+ha*.55
    m=IN<0;out[m,:3]=np.clip(c[m]*.92,0,255);out[m,3]=255;return out,m
def likeness(k):
    p=os.path.join(D,k+".png")
    if not os.path.exists(p):print("no likeness of",k);return None
    a=np.asarray(Image.open(p).convert("RGB")).astype(float);key=(a[...,2]>200)&(a[...,0]<60)&(a[...,1]<60);m=~key
    ys,xs=np.where(m);y0,y1,x0,x1=ys.min(),ys.max()+1,xs.min(),xs.max()+1;q=K[k][7];w,h=x1-x0,y1-y0;x0,x1,y0,y1=int(x0+q[0]*w),int(x0+q[2]*w),int(y0+q[1]*h),int(y0+q[3]*h)
    a,m=a[y0:y1,x0:x1],m[y0:y1,x0:x1];ys,xs=np.where(m);a,m=a[ys.min():ys.max()+1,xs.min():xs.max()+1],m[ys.min():ys.max()+1,xs.min():xs.max()+1];return a,m
def face(k):
    out,inside=glass(k);l=likeness(k)
    if l is None:return out
    a,m=l;h,w=m.shape;f=min(47/w,49/h)*K[k][8];tw,th=max(1,round(w*f)),max(1,round(h*f));cut=K[k][7][3]<1
    A=np.asarray(Image.fromarray((a*m[...,None]).astype(np.uint8)).resize((tw,th),Image.BOX)).astype(float);M=np.asarray(Image.fromarray((m*255).astype(np.uint8)).resize((tw,th),Image.BOX)).astype(float)/255
    A/=np.maximum(M,.05)[...,None];on=M>.38;L=A@[.35,.5,.15];v=np.sort(L[on]);lo,hi=v[int(len(v)*.04)],v[int(len(v)*.97)];L=np.clip((L-lo)/(hi-lo+1),0,1)
    b=np.asarray(Image.fromarray((L*255).astype(np.uint8)).filter(ImageFilter.MedianFilter(3))).astype(float)/255;L=L*.6+b*.4
    red=(A[...,0]>A[...,1]*1.75+12)&on;ramp=np.array(K[k][3:7],float)*np.array([.7,.50,.58,.74])[:,None];idx=np.digitize(L,[.20,.48,.78]);c=ramp[idx]
    if k in OWN:                                                    # in their own colours: hue of the likeness, light of the four steps
        t=A/np.maximum(A@[.3,.59,.11],8)[...,None];t=np.clip(1+(t-1)*1.9,.12,2.6);v2=np.array([8,34,84,176.])[idx][...,None];c=c*(1-OWN[k])+np.clip(v2*t,0,255)*OWN[k]
    if k not in("shrine","treasure","it"):c[red]=np.where((L[red]>.4)[...,None],np.array([236,52,34.]),np.array([124,14,20.]))
    hot=(A[...,0]>225)&(A[...,1]>150)&on
    if k in("shrine","merchant","treasure","watcher"):c[hot]=(255,244,200)
    if k=="merchant":
        au=(A[...,0]>A[...,2]*2.1)&(L>.38)&on;c[au]=np.where((L[au]>.62)[...,None],np.array([255,214,96.]),np.array([206,134,34.]))
    x0=32-tw//2+K[k][9][0];y0=(57-th if cut or k not in("bats","watcher") else 30-th//2)+K[k][9][1]
    big=np.zeros((H,W),bool);col=np.zeros((H,W,3))
    for y in range(th):
        for x in range(tw):
            if on[y,x] and 0<=y+y0<H and 0<=x+x0<W:big[y+y0,x+x0]=True;col[y+y0,x+x0]=c[y,x]
    big&=inside;g=big.copy();g[1:]|=big[:-1];g[:-1]|=big[1:];g[:,1:]|=big[:,:-1];g[:,:-1]|=big[:,1:];rim=g&~big&inside
    out[rim,:3]=(10,8,12);out[big,:3]=col[big].astype(np.uint8)
    if k=="watcher":                                                # the eye that keeps the count
        x,y=X-31.5,Y-21.5;r=np.hypot(x,y);al=np.abs(y)+x*x*.085;out[(al<6.6),:3]=(12,8,12);out[al<5.4,:3]=(255,236,176);out[r<3.6,:3]=(236,120,26);out[r<2.1,:3]=(10,6,8)
        for i in range(8):
            a=i*np.pi/4+.39;c,q=np.cos(a),np.sin(a);t=x*c+y*q;out[(t>8.6)&(t<12)&(np.abs(-x*q+y*c)<.7),:3]=(255,226,140)
    if k=="merchant":                                               # his face is a coin: it must be the first thing one sees
        x,y=X-35.5,Y-27.5;r=np.hypot(x,y);out[r<8.4,:3]=(12,9,10);m=r<7.4;out[m,:3]=np.where((x-y*0.6-r*.4)[...,None]<-3,np.array([255,226,130]),np.where((x+y)[...,None]>4,np.array([150,88,22]),np.array([226,154,44])))[m]
        e=(np.abs(np.abs(x)-3)<1.6)&(np.abs(y+1)<.8)|(np.abs(x)<2.2)&(np.abs(y-4)<.6)|(np.abs(x)<.6)&(y>-1)&(y<2.4);out[e,:3]=(60,26,10)
    return out
def unknown():
    K["unknown"]=[(12,16,26),(26,36,54),(40,58,84)];out,inside=glass("unknown");out[...,:3]=(out[...,:3]*.55).astype(np.uint8)
    q=["..xxxxxxx..",".xxxxxxxxx.","xxxx...xxxx","xxx.....xxx","xxx.....xxx","........xxx","......xxxx.",".....xxxx..","....xxxx...","....xxx....","....xxx....","....xxx....","...........","...........","....xxx....","...xxxxx...","....xxx...."]
    for y,r in enumerate(q):
        for x,ch in enumerate(r):
            if ch=="x":
                for d in range(2):
                    for e in range(2):out[14+y*2+d,21+x*2+e,:3]=(186,176,206) if y<9 else (150,132,190)
    n=np.zeros((H,W),bool);b=out[...,0]>200;n[1:]|=b[:-1];n[:-1]|=b[1:];n[:,1:]|=b[:,:-1];n[:,:-1]|=b[:,1:];out[n&~b&inside,:3]=(6,4,10)
    for cx,cy,r in[(14,44,5),(49,33,4),(44,52,4)]:out[(np.hypot(X-cx,(Y-cy)*1.3)+((X*7+Y*3)%3)<r)&inside]=(0,0,0,0)
    return out
def eye():                                                      # an encounter: somebody looks back, and that is all one learns
    K["eye"]=[(24,14,30),(66,34,62),(150,92,96)];out,inside=glass("eye");out[...,:3]=(out[...,:3]*.62).astype(np.uint8);x,y=X-32,Y-30.0
    up,lo=11.5-x*x*.029,9.0-x*x*.0225;lid=(y>-up-3.2)&(y<lo+3.0)&(np.abs(x)<22.5)&inside;m=(y>-up)&(y<lo)&(np.abs(x)<20)&inside;out[lid,:3]=(9,6,12);sh=np.clip(1-np.hypot(x,y*1.3)/24+.25*(y>0),0,1);out[m,:3]=(np.array([112,92,84.])+(np.array([250,238,206.])-np.array([112,92,84.]))*sh[...,None])[m]
    for a,l in((2.75,13),(3.3,11),(.35,13),(-.2,11),(2.45,10),(.75,10)):                      # veins
        for t in np.linspace(9.5,9.5+l,40):
            q=int(32+np.cos(a)*t+.8*np.sin(t*1.3)),int(30+np.sin(a)*t*.62)
            if 0<=q[0]<W and m[q[1],q[0]]:out[q[1],q[0],:3]=(178,44,36)
    r=np.hypot(x,y+.5);i=(r<8.6)&m;ray=.5+.5*np.sin(np.arctan2(y+.5,x)*13);out[i,:3]=(np.array([128,58,8.])+(np.array([255,186,54.])-np.array([128,58,8.]))*np.clip(1.15-r/8.6+.3*ray,0,1)[...,None])[i];out[(r>=7.7)&i,:3]=(52,18,12)
    p=(np.hypot(x*2.1,(y+.5)*.98)<6.4)&m;out[p,:3]=(6,3,8);out[(np.hypot(x+3.4,y+4.0)<1.7)&m,:3]=(255,252,236)
    for j in range(-3,4):                                         # lashes
        bx=j*5.6;by=-(11.5-bx*bx*.029)-3
        for t in range(6):
            q=int(round(32+bx+j*.42*t)),int(round(30+by-t))
            for d in range(2 if t<3 else 1):
                if 0<=q[1]<H and 0<=q[0]+d<W and inside[q[1],q[0]+d]:out[q[1],q[0]+d,:3]=(9,6,12) if t<5 else (90,60,72)
    t=(np.hypot((x-13)*1.5,(y-15)*.8)<3.0)&inside;out[t,:3]=(96,150,190);out[(np.hypot((x-12.4)*1.6,(y-14)*.9)<1.3)&inside,:3]=(224,244,255)      # one tear
    return out
def anvil():                                                    # the forge: an anvil before the fire, and the glowing iron on it
    K["forge"]=[(120,38,8),(214,104,20),(255,216,120)];out,inside=glass("forge")
    q=[".......................kkkkkkk....",".......................khhhhhk....",".......................khsssdk....",".......................khsssdk....","..............*........khsssdk....","....*.......*....*.....khsssdk....","..........*...*........kkkkkkk....",".......*....*...*...*...kwwk......","...*......*..*.*..*.....kwwk......",".........*..*.*..*......kwwk......",
       "...ggggggggggggyyyyyyyggkwwkg.....","...gyyyyyyyyyyyyyyyyyyyykwwkg.....","kkkkkkkkkkkkkkkkkkkkkkkkkkkkkkkkkk","khhhhhhhhhhhhhhhhhhhhhhhhhhhhhhhhk","kddssssssssssssssssssssssssssssssk",".kkdddsssssssssssssssssssssssddddk","...kkkddddsssssssssssssssddddkkkkk","......kkkkdddsssssssssdddkkkk.....",
       ".........kkkdsssssssddkk..........","...........khsssssssdk............","...........khsssssssdk............","..........kkhsssssssdkk...........",".........khhssssssssddk...........",".......kkhhsssssssssssddkk........",".....kkhhsssssssssssssssddkk......",".....khhssssssdkkkkkdsssssdk......",".....kssssssdkk.....kkdsssdk......",".....kkkkkkkk.........kkkkkk......"]
    C={"k":(12,9,12),"h":(236,226,206),"s":(112,116,132),"d":(54,54,68),"w":(128,72,34),"g":(255,132,28),"y":(255,240,170),"*":(255,236,150)}
    for y,r in enumerate(q):
        for x,ch in enumerate(r):
            Yy,Xx=26+y,15+x
            if ch!="." and inside[Yy,Xx]:out[Yy,Xx,:3]=C[ch]
    return out
def frame(kind):
    o=np.zeros((H,W,4),np.uint8);d=IN;band=(d>=0)&(d<3.6);n=np.where(d<1.2,.55,np.where(d<2.4,1.0,.42));base=np.array({"plain":(96,86,78),"elite":(150,40,34),"boss":(172,132,60)}[kind],float)
    o[band,:3]=np.clip(base*n[...,None],0,255)[band];o[band,3]=128
    bar=(np.abs(Y-58.5)<2.2)&(np.abs(X-32)<30.5);o[bar,:3]=np.clip(base*np.where(Y<58,1.0,.5)[...,None],0,255)[bar];o[bar,3]=128
    def dot(x,y,r,c):m=np.hypot(X-x,Y-y)<r;o[m,:3]=c;o[m,3]=128
    def spike(x,y,dx,dy,l,w,c):
        t=((X-x)*dx+(Y-y)*dy)/l;s=np.abs(-(X-x)*dy+(Y-y)*dx);m=(t>=0)&(t<=1)&(s<w*(1-t)+.35);o[m,:3]=np.clip(np.array(c)*np.where(s[m]<w*.3,1.12,.72)[...,None],0,255);o[m,3]=128
    bone=(226,212,180);gold=(226,166,62)
    if kind=="plain":
        spike(32,3.5,0,-1,4,1.8,base*1.25);dot(5.5,34,2.4,base*1.2);dot(58.5,34,2.4,base*1.2)
    if kind=="elite":                                              # thorns all round, a crown at the point
        for i in range(-3,4):
            if i:y=14+6.8*abs(i)*1.55;w=np.interp(y,[6,14,24,34,50],[6,15.5,24,27.5,28]);spike(32+np.sign(i)*w,y,np.sign(i)*.80,-.6,8,2.3,bone)
        for i,h in zip((-9,-4.5,0,4.5,9),(6,7,9,7,6)):spike(32+i,8.5+abs(i)*.28,0,-1,h,1.7,gold)
        m=(np.abs(Y-8.5-np.abs(X-32)*.28)<1.6)&(np.abs(X-32)<11);o[m,:3]=gold;o[m,3]=128;dot(32,8.5,1.5,(236,40,30))
    if kind=="boss":                                               # the frame is a mouth
        for i in range(9):
            t=i/8;x=9+46*t;spike(x,56.5,0,-1,[7,10,6,9,7,9,6,10,7][i],2.6,bone)
        for s in(-1,1):
            for y,l in((46,7),(38,8),(30,7),(22,7)):w=np.interp(y,[14,24,34,50],[14,22.5,25.5,25.5]);spike(32+s*w,y,-s*.94,.34,l,2.5,bone)
        for i,h in zip((-10,-5,0,5,10),(5,7,8,7,5)):spike(32+i,8.0+abs(i)*.3,0,-1,h,2.0,gold)
    return o
ICON={"skill":["........x........","........x........",".......xxx.......",".......xxx.......","..x....xxx....x..","...xx.xxxxx.xx...","....xxxxxxxxx....","...xxxxoooxxxx...","xxxxxxooooxxxxxxx","...xxxxoooxxxx...","....xxxxxxxxx....","...xx.xxxxx.xx...","..x....xxx....x..",".......xxx.......",".......xxx.......","........x........","........x........"],
"item":[".....xxxxxxx.....","......xoooox.....","......xoxoox.....",".......xoox......","......xxxxxx.....","....xxxx..xxxx...","...xxx......xxx..","..xxx........xxx.","..xx..........xx.","..xx..........xx.","..xx..........xx.","..xx..........xx.","..xxx........xxx.","...xxx......xxx..","....xxxx..xxxx...","......xxxxxx.....","................."],
"weapon":["..............xxx",".............xxxx","............xxxx.","...........xxxx..","..........xxxx...",".........xxxx....","........xxxx.....",".......xxxx......","..x...xxxx.......","..xx.xxxx........","...xxxxx.........","....xxx..........","...xxxxx.........","..ooo.xxx........",".ooo....x........","oooo.............",".oo.............."],
"gold":["......xxxxxx.....","....xxoooooxxx...","...xoooooooooox..","...xoooxxxoooox..","....xxoooooxxxx..","...xxxxxxxxxoxx..","..xoooooooxxxx...","..xxoooooxxxxx...","....xxxxxxxoooxx.",".xxxxxxxxxoooooox","xooooooooxxoooxxx","xooooooooooxxxxox",".xxoooooxxxoooox.","..xxxxxxxxxxxxx..",".xooooooooooox...",".xxxoooooooxx....","....xxxxxxx......"],
"life":["....ooo...ooo....","...oxxxo.oxxxo...","..oxxxxxoxxxxxo..","..oxx.xxxxxxxxo..","..oxx.xxxxxxxxo..","..oxxxxxxxxxxxo..","..oxxxxxxxxxxxo..","...oxxxxxxxxxo...","...oxxxxxxxxxo...","....oxxxxxxxo....","....oxxxxxxxo....",".....oxxxxxo.....","......oxxxo......","......oxxxo......",".......oxo.......",".......oxo.......","........o........"],
"":["................."]*17,
"?":["......xxxxx......",".....xxxxxxx.....","....xxx...xxx....","....xx.....xx....","....xx.....xx....","...........xx....","..........xxx....",".........xxx.....","........xxx......",".......xxx.......",".......xxx.......",".......xxx.......",".................",".......xxx.......",".......xxx.......",".......xxx.......","................."]}
PAY={"skill":[(14,30,110),(34,74,200),(244,232,255),(255,196,70)],"item":[(8,62,50),(22,132,96),(232,255,226),(255,96,60)],"weapon":[(40,38,40),(98,94,92),(250,250,244),(255,176,60)],"gold":[(92,48,6),(176,98,12),(120,58,4),(255,222,104)],"life":[(70,4,14),(110,8,22),(255,60,52),(255,206,186)],"?":[(20,16,36),(44,34,74),(226,214,255),(255,255,255)]}
def medal(p):
    y,x=np.mgrid[0:28,0:28]+.5;r=np.hypot(x-14,y-14);o=np.zeros((28,28,4),np.uint8);a,b,c1,c2=[np.array(c,float) for c in PAY[p]]
    ang=np.floor((np.arctan2(y-14,x-14)/np.pi+1)*6);j=(np.sin(ang*37.7)*4375.5)%1;c=a+(b-a)*np.clip(1.25-r/11+j*.35-.2,0,1)[...,None];m=r<11.6;o[m,:3]=np.clip(c,0,255)[m];o[m,3]=255
    e=(r>=11.6)&(r<14);o[e,:3]=np.where((r<12.7)[...,None],np.array([214,150,54]),np.array([112,70,26]))[e];o[e,3]=128
    ic=ICON[p];on=np.zeros((28,28),bool)
    for q,row in enumerate(ic):
        for w,ch in enumerate(row):
            if ch!=".":on[q+5,w+5]=True
    n=on.copy();n[1:]|=on[:-1];n[:-1]|=on[1:];n[:,1:]|=on[:,:-1];n[:,:-1]|=on[:,1:];n&=~on&(r<12);o[n,:3]=(8,5,12)
    for q,row in enumerate(ic):
        for w,ch in enumerate(row):
            if ch!=".":o[q+5,w+5,:3]=c1 if ch=="x" else c2;o[q+5,w+5,3]=255
    return o
def drop(c):
    y,x=np.mgrid[0:9,0:7]+.5;d=np.abs(x-3.5)/3.2+np.abs(y-4.5)/4.4;o=np.zeros((9,7,4),np.uint8);o[d<1.0]=(16,10,12,128);m=d<.72;o[m,:3]=c;o[m,3]=255;o[3,2:4]=(255,236,200,255);return o
OUT=os.path.join(HERE,"tex","signs.png.bin")
if D=="anvil":
    sheet=np.array(Image.open(OUT).convert("RGBA"));sheet[2*H:3*H,4*W:5*W]=anvil();Image.fromarray(sheet).save(OUT,"PNG",optimize=True);sys.exit()
sheet=np.zeros((H*3+28,W*7,4),np.uint8)
for i,k in enumerate(FACES):sheet[i//7*H:i//7*H+H,i%7*W:i%7*W+W]=unknown() if k=="unknown" else face(k)
for i,k in enumerate(["plain","elite","boss"]):sheet[2*H:3*H,i*W:i*W+W]=frame(k)
sheet[2*H:3*H,3*W:4*W]=eye()                                      # behind the frames, where there was room: face 17
sheet[2*H:3*H,4*W:5*W]=anvil()                                    # and the forge: face 18
for i,k in enumerate(["skill","item","weapon","gold","life","?"]):sheet[3*H:,i*28:i*28+28]=medal(k)
sheet[3*H:3*H+9,168:175]=drop((236,30,26));sheet[3*H:3*H+9,175:182]=drop((255,178,40))
Image.fromarray(sheet).save("/tmp/signs_.png");os.replace("/tmp/signs_.png",os.path.join(HERE,"tex/signs.png.bin"))
if len(sys.argv)>2:
    b=Image.new("RGB",(W*7*3,(H*3+28)*3),(30,30,34));q=Image.fromarray(sheet).resize(b.size,Image.NEAREST);b.paste(q,(0,0),q.split()[3].point(lambda v:255 if v else 0));b.save(sys.argv[2])
