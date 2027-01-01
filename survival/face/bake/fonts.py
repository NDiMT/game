# python3 face/bake/fonts.py    our two letters: the outlines of Caladea Bold (Apache 2.0) and Carlito Bold (SIL OFL 1.1), every corner melted round like wax, redrawn as smooth curves -> face/fonts/head.ttf.bin "Ember Head", say.ttf.bin "Ember Say"
import numpy as np,sys,os
from PIL import Image,ImageDraw,ImageFilter
from fontTools.ttLib import TTFont
from fontTools.subset import Subsetter,Options
from fontTools.pens.ttGlyphPen import TTGlyphPen
from fontTools.pens.recordingPen import DecomposingRecordingPen
from fontTools.misc.bezierTools import splitCubicAtT
HERE=os.path.dirname(os.path.abspath(__file__));OUT=os.path.join(HERE,'../fonts');os.makedirs(OUT,exist_ok=True)
def flat(gs,n):
    p=DecomposingRecordingPen(gs);gs[n].draw(p);c=[];cur=[]
    for op,a in p.value:
        if op=='moveTo':cur=[a[0]]
        elif op=='lineTo':cur.append(a[0])
        elif op=='qCurveTo':
            a=list(a);pts=[cur[-1]] if cur else []
            if a[-1] is None:
                q=a[:-1];s=((q[0][0]+q[-1][0])/2,(q[0][1]+q[-1][1])/2);cur=[s];pts=[s];a=q+[s]
            off=a[:-1];end=a[-1]
            for i,o in enumerate(off):
                e=end if i==len(off)-1 else ((o[0]+off[i+1][0])/2,(o[1]+off[i+1][1])/2);s=cur[-1]
                for t in np.linspace(.125,1,8):cur.append(((1-t)**2*s[0]+2*t*(1-t)*o[0]+t*t*e[0],(1-t)**2*s[1]+2*t*(1-t)*o[1]+t*t*e[1]))
        elif op=='curveTo':
            s=cur[-1];a=list(a)
            for t in np.linspace(.1,1,10):cur.append(tuple((1-t)**3*s[k]+3*t*(1-t)**2*a[0][k]+3*t*t*(1-t)*a[1][k]+t**3*a[2][k] for k in(0,1)))
        elif op in('closePath','endPath'):
            if len(cur)>2:c.append(cur)
            cur=[]
    return c
def area(p):p=np.array(p);q=np.roll(p,-1,0);return .5*np.sum(p[:,0]*q[:,1]-q[:,0]*p[:,1])
def trace(a,lv):  # marching squares -> closed loops
    h,w=a.shape;b=a>=lv;seg={}
    ys,xs=np.nonzero((b[:-1,:-1]!=b[1:,:-1])|(b[:-1,:-1]!=b[:-1,1:])|(b[1:,1:]!=b[1:,:-1])|(b[1:,1:]!=b[:-1,1:]))
    f=lambda u,v:(lv-u)/(v-u)
    for y,x in zip(ys.tolist(),xs.tolist()):
        A,B,C,D=a[y,x],a[y,x+1],a[y+1,x+1],a[y+1,x];k=(A>=lv)|(B>=lv)<<1|(C>=lv)<<2|(D>=lv)<<3
        T=(('h',y,x),(x+f(A,B) if (A>=lv)!=(B>=lv) else 0,y));R=(('v',y,x+1),(x+1,y+f(B,C) if (B>=lv)!=(C>=lv) else 0));U=(('h',y+1,x),(x+f(D,C) if (D>=lv)!=(C>=lv) else 0,y+1));L=(('v',y,x),(x,y+f(A,D) if (A>=lv)!=(D>=lv) else 0))
        for s,e in {1:[(L,T)],2:[(T,R)],3:[(L,R)],4:[(R,U)],5:[(L,T),(R,U)],6:[(T,U)],7:[(L,U)],8:[(U,L)],9:[(U,T)],10:[(T,R),(U,L)],11:[(U,R)],12:[(R,L)],13:[(R,T)],14:[(T,L)]}[int(k)]:seg[s[0]]=(s[1],e[0])
    out=[]
    while seg:
        k0=next(iter(seg));k=k0;l=[]
        while k in seg:p,k2=seg.pop(k);l.append(p);k=k2
        if len(l)>6:out.append(np.array(l))
    return out
def thin(p,tol):
    # closed Douglas-Peucker, then a smooth curve through: the kept points become the off-curve ones
    i=int(np.argmax(((p-p[0])**2).sum(1)))
    def dp(a,b):
        if b-a<2:return[]
        q=p[a:b+1] if b<len(p) else np.vstack([p[a:],p[:1]]);d=q[-1]-q[0];L=np.hypot(*d)+1e-9;e=np.abs((q[1:-1,0]-q[0,0])*d[1]-(q[1:-1,1]-q[0,1])*d[0])/L;j=int(np.argmax(e))
        if e[j]<tol:return[]
        m=a+1+j;return dp(a,m)+[m]+dp(m,b)
    return [0]+dp(0,i)+[i]+dp(i,len(p))
def melt(src,dst,name,r,fat,chars,lic):
    f=TTFont(src);o=Options();o.layout_features=['kern','liga'] if 'Head' not in name else ['kern'];o.hinting=False;o.name_IDs=['*'];o.notdef_outline=True;s=Subsetter(o);s.populate(unicodes=[ord(c) for c in chars]);s.subset(f)
    gs=f.getGlyphSet();upm=f['head'].unitsPerEm;K=512/upm*1.0;glyf=f['glyf'];new={};n=0
    for g in f.getGlyphOrder():
        c=flat(gs,g)
        if not c:continue
        P=np.vstack([np.array(x) for x in c]);x0,y0=P.min(0)-90*upm/1000;x1,y1=P.max(0)+90*upm/1000;S=2;W,H=int((x1-x0)*K*S),int((y1-y0)*K*S);a=np.zeros((H,W),bool)
        big=sorted(c,key=lambda q:-abs(area(q)));sg=np.sign(area(big[0]))
        for q in big:
            im=Image.new('1',(W,H));ImageDraw.Draw(im).polygon([((x-x0)*K*S,(y-y0)*K*S) for x,y in q],fill=1);m=np.array(im);a=(a|m) if np.sign(area(q))==sg else (a&~m)
        im=Image.fromarray((a*255).astype('uint8')).resize((W//S,H//S),Image.BOX)
        for rr in(r,r*.5):im=im.filter(ImageFilter.GaussianBlur(rr*K*upm/1000));im=im.point(lambda v,t=fat:max(0,min(255,int((v-t)*6+128))))
        im=im.filter(ImageFilter.GaussianBlur(1.6));z=np.pad(np.array(im).astype(float),2);pen=TTGlyphPen(None)
        for l in trace(z,127.5):
            if abs(area(l))<30:continue
            l=(np.roll(l,1,0)+2*l+np.roll(l,-1,0))/4;ix=thin(l,.55);q=l[ix]
            # through the points: implied on-curve at the middles pulls inside the corners, so push each off-curve point out
            M=(np.roll(q,1,0)+np.roll(q,-1,0))/2;q=q+(q-M)*.16 if len(q)>5 else q
            u=[(int(round((x-2+.5)/K+x0)),int(round((y-2+.5)/K+y0))) for x,y in q][::-1]
            pen.qCurveTo(*u,None);pen.closePath();n+=len(u)
        new[g]=pen.glyph()
    for g,q in new.items():glyf[g]=q
    hm=f['hmtx']
    for g,q in new.items():
        q.recalcBounds(glyf);hm[g]=(hm[g][0],q.xMin if hasattr(q,'xMin') else 0)
    for t in('fpgm','prep','cvt ','gasp','hdmx','VDMX','LTSH','DSIG','GDEF','meta'):
        if t in f:del f[t]
    for q in f['name'].names:
        v={1:name,2:'Regular',3:name+' 1.0',4:name,6:name.replace(' ',''),13:lic,0:q.toUnicode()+' Outlines melted round for ALL HANDS BELOW; not the original.',16:name,17:'Regular'}.get(q.nameID)
        if v:q.string=v
        elif q.nameID in(5,):q.string='Version 1.0'
        elif q.nameID not in(8,9,11,12,14):q.string=' '
    f.save(os.path.join(OUT,dst));print(dst,os.path.getsize(os.path.join(OUT,dst)),'points',n,len(new))
C=''.join(map(chr,range(32,127)))+'·×–—‘’“”…•→←↑↓°½¼¾é'
melt(sys.argv[1],'head.ttf.bin','Ember Head',13,112,C,'Apache License 2.0, from Caladea Bold')
melt(sys.argv[2],'say.ttf.bin','Ember Say',8,120,C,'SIL Open Font License 1.1, from Carlito Bold')
