"""The map: Pim drew it, in crayon, on the back of a timetable. One picture, 800 x 268 points; stops, tracks and the Gulp are put on it by the game"""
from parts import *
def crayon_map(px=1.5):
    W,H=int(800*px*2),int(268*px*2); k=px*2; r=random.Random(4); g=noise(W,H,2.2,1)+.55*noise(W,H,5,2); im=np.zeros((H,W,3),'float32')
    paper=np.array(rgb('#f4e3bb'),'float32'); im[:]=paper; im+=(noise(W,H,90,7)*16+noise(W,H,3,8)*9)[...,None]
    def draw(pts,w,c,press=.62,curve=True):
        q=spline([(x+r.uniform(-.7,.7),y+r.uniform(-.7,.7)) for x,y in pts],False,8) if curve and len(pts)>2 else straight(pts,False,6); m=Image.new('L',(W,H)); d=ImageDraw.Draw(m); l=[(x*k,y*k) for x,y in q]; d.line(l,fill=255,width=max(1,int(w*k)),joint='curve'); [d.ellipse((x-w*k/2,y-w*k/2,x+w*k/2,y+w*k/2),fill=255) for x,y in (l[0],l[-1])]
        b=m.getbbox(); 
        if not b: return
        x0,y0,x1,y1=max(0,b[0]-4),max(0,b[1]-4),b[2]+4,b[3]+4; a=np.asarray(m.crop((x0,y0,x1,y1)).filter(ImageFilter.GaussianBlur(k*.3)),dtype='float32')/255; gg=np.zeros_like(a)-9; s=g[y0:y1,x0:x1]; gg[:s.shape[0],:s.shape[1]]=s; cov=np.clip((gg+press*a-.18)*5,0,1)*a; cov=cov[:s.shape[0],:s.shape[1],None]; t=im[y0:y1,x0:x1]; t[:]=t*(1-cov*.9)+np.array(rgb(c),'float32')*cov*.9
    def fillz(x0,y0,x1,y1,c,step=4,w=2.6,press=.42,slant=10):
        q=[]; x=x0; i=0
        while x<x1: q.append((x+(slant if i%2 else 0)+r.uniform(-2,2),(y0 if i%2 else y1)+r.uniform(-3,3))); x+=step; i+=1
        draw(q,w,c,press,False)
    # ground, calm: two greens and the gold of corn
    for x0,y0,x1,y1,c in ((20,58,250,110,'#b9cf7a'),(210,140,430,215,'#a9c56b'),(420,60,640,120,'#c4d488'),(600,150,770,220,'#b0c870'),(60,175,200,235,'#c8d48a')): fillz(x0,y0,x1,y1,c,5,3.4,.36)
    # hills at the back and the sky over them
    draw([(10,52),(70,26),(130,44),(200,20),(290,46),(370,24),(450,44),(540,18),(640,42),(720,22),(790,46)],3,'#7f8cc9'); fillz(30,40,300,56,'#a9b4e2',5,2.2,.4); fillz(480,32,780,54,'#b6a4dc',5,2.2,.4)
    # the sun, with a face
    draw([(96+13*math.cos(a*.5),20+13*math.sin(a*.5)) for a in range(14)],3.2,'#f5a623'); fillz(88,12,104,29,'#ffd24a',2.4,2.4,.8,2); [draw([(96+18*math.cos(a),20+18*math.sin(a)),(96+25*math.cos(a),20+25*math.sin(a))],2.6,'#f5a623') for a in [i*.63 for i in range(10)]]; draw([(91,18),(91.5,19)],2.4,'#4a2c5c',1); draw([(100,18),(100.5,19)],2.4,'#4a2c5c',1); draw([(91,24),(96,27),(101,23.5)],1.8,'#4a2c5c',1)
    def barn(x,y,s=1): q=lambda a,b:(x+a*s,y+b*s); fillz(x+2*s,y-16*s,x+26*s,y-1,'#e0503c',2.6,2.6,.7,2); draw([q(0,0),q(0,-17),q(14,-29),q(28,-17),q(28,0),q(0,0)],2.4,'#8f2433',.9,False); draw([q(9,0),q(9,-10),q(19,-10),q(19,0)],2,'#fff6e0',1,False)
    barn(232,58); barn(664,60,.85)
    def corn(x,y): draw([(x,y),(x+r.uniform(-2,2),y-15)],2.2,'#6f9440',.8); draw([(x-.5,y-10),(x+.5,y-17)],4.2,'#f2b632',.9); draw([(x,y-3),(x-5,y-9)],1.8,'#6f9440',.8); draw([(x,y-5),(x+5,y-10)],1.8,'#6f9440',.8)
    for x0,n,y in ((24,9,258),(130,7,262),(330,14,260),(560,12,261),(716,6,258)): [corn(x0+i*10.5+r.uniform(-2,2),y+r.uniform(-3,3)) for i in range(n)]
    for x,y in ((330,64),(352,68),(520,62),(744,70)): draw([(x,y),(x,y-9)],2.6,'#8a5a3c',.9); fillz(x-9,y-26,x+8,y-9,'#5f9a4a',3,3,.8,3)
    def cow(x,y): draw([(x,y),(x+16,y-1),(x+17,y-10),(x+1,y-10),(x,y)],2.2,'#4a2c5c',.95,False); draw([(x+17,y-10),(x+23,y-13),(x+24,y-7),(x+17,y-6)],2.2,'#4a2c5c',.95,False); [draw([(x+a,y),(x+a,y+6)],2,'#4a2c5c',.95) for a in (2,6,12,15)]; fillz(x+4,y-8,x+10,y-3,'#4a2c5c',2,2,.9,1); draw([(x,y-9),(x-4,y-3)],1.6,'#4a2c5c',.9)
    cow(270,246); cow(508,232)
    def scare(x,y): draw([(x,y),(x,y-24)],2.4,'#8a5a3c',.9); draw([(x-11,y-16),(x+11,y-17)],2.6,'#c9452f',.95); draw([(x+4.5*math.cos(a),y-28+4.5*math.sin(a)) for a in [i*.8 for i in range(9)]],2.2,'#f2b632',.95); draw([(x-8,y-32),(x+8,y-33)],2.6,'#8a5a3c',.95); draw([(x-4,y-33),(x,y-40),(x+4,y-33)],2.6,'#8a5a3c',.95)
    scare(452,258)
    for x,y in ((170,18),(420,14),(600,12)): draw([(x-14,y+4),(x-8,y-4),(x,y-7),(x+9,y-4),(x+15,y+4),(x-14,y+4)],2.2,'#9ab8dc',.75)
    for x,y in ((380,22),(392,17),(404,23)): draw([(x-4,y-3),(x,y),(x+4,y-3)],1.8,'#4a2c5c',.9,False)
    # folds, a ring of tea, a thumb full of coal
    yy,xx=np.mgrid[0:H,0:W]; 
    for f in (.25,.5,.75): d=(xx/W-f)*800; im+=(np.exp(-(d-1.5)**2/3)*14-np.exp(-(d+1.2)**2/4)*22)[...,None]
    d=np.abs(yy/H-.5)*268; im-=(np.exp(-(d)**2/3)*12)[...,None]; d=np.abs(np.hypot(xx/k-706,yy/k-236)-23); im-=(np.exp(-d**2/2.2)*(.6+noise(W,H,60,3))*30)[...,None]*np.array([.5,.9,1.3],'float32')
    # torn all round, a line of ink under it
    p=Pic.__new__(Pic); p.k=k*8; p.W=W; p.H=H; p.r=r; p.seed=3; p.im=None; p.T=[]; e=[]; n=46
    for i in range(n): e.append((4+(792)*i/n,4.5+r.uniform(-1.4,1.8)))
    for i in range(16): e.append((795.5+r.uniform(-1.8,1.4),4+258*i/16))
    for i in range(n): e.append((796-792*i/n,262+r.uniform(-1.8,1.4)))
    for i in range(16): e.append((4.5+r.uniform(-1.4,1.8),262-258*i/16))
    m=Image.new('L',(W,H)); ImageDraw.Draw(m).polygon([(x*k,y*k) for x,y in e],fill=255); o=Image.new('RGBA',(W,H),INK+(0,)); ink=ImageChops.lighter(m.filter(ImageFilter.GaussianBlur(k*1.6)).point(lambda v:255 if v>20 else 0),ImageChops.offset(m,int(1.5*k),int(3.2*k))); o.paste(INK+(255,),(0,0),ink); edge=np.asarray(m.filter(ImageFilter.GaussianBlur(k*4)),dtype='float32')/255; im-=((1-edge)*70)[...,None]*np.array([.6,.9,1.2],'float32'); o.paste(Image.fromarray(im.clip(0,255).astype('uint8')),(0,0),m); return o.resize((W//2,H//2),Image.LANCZOS)
if __name__=='__main__': crayon_map(1.25).save('/tmp/claude-0/s/055610348836/scratchpad/train/build/FACE/map.png')
