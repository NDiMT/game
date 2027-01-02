# python3 face/bake/atlas.py <raw items> <kit> <logo folder>     everything on one sheet (2048 x 2048, lossy WebP with clean alpha) -> face/atlas.webp.bin, face/atlas.json {name: [x, y, w, h]}; sizes in pixels of the sheet
import sys,glob,os,json,io,numpy as np
from PIL import Image
HERE=os.path.dirname(os.path.abspath(__file__));raw,kit,lg=sys.argv[1:4];SKIP={'b_farm_bed_growing','b_farm_bed_ripe','b_snare_set_caught','b_pack_down','b_pot_cooking','s_trapwright','s_wake_light'}
L=[]
def dark(q,w):  # a soft dark seam round the small pictures, so a pale thing stands on a pale ground
    a=q[...,3];n=a.shape[0];r=max(1,round(n*w));p=np.pad(a,r);o=np.zeros_like(a)
    for dy in range(-r,r+1):
        for dx in range(-r,r+1):
            if dx*dx+dy*dy<=r*r+.5:o=np.maximum(o,p[r+dy:r+dy+n,r+dx:r+dx+n])
    o=np.maximum(a,o*.8);q=q.copy();k=(o-a)[...,None];q[...,:3]+=k*np.array([.016,.008,.03]);q[...,3]=o;return q
for d in(raw,kit):
    for f in sorted(glob.glob(d+'/*.rgba')):
        n=os.path.basename(f)[:-5];s=128
        if '@' in n:n,s=n.split('@');s=int(s)
        if n in SKIP:continue
        q=np.fromfile(f,np.float32).reshape(s,s,4)
        if d==raw or n[:2] in('u_','s_'):q=dark(q,.016)
        L.append((n,q))
L.append(('logo',np.fromfile(lg+'/logo.rgba',np.float32).reshape(512,1024,4)[52:500]))
L.append(('white',np.ones((8,8,4),np.float32)))
yy,xx=np.mgrid[-1:1:64j,-1:1:64j];g=np.clip(1-np.hypot(xx,yy),0,1)**1.7;L.append(('glow',np.dstack([g]*4).astype(np.float32)))
g=np.exp(-((np.hypot(xx,yy)-.72)/.13)**2);L.append(('halo',np.dstack([g]*4).astype(np.float32)))
e=np.maximum(np.abs(xx),np.abs(yy));R=.45;qx=np.maximum(np.abs(xx)-.62+R,0);qy=np.maximum(np.abs(yy)-.62+R,0);sd=np.hypot(qx,qy)-R;g=np.exp(-np.clip(sd,0,1)**2/.03)*(1-np.clip(-sd/.5,0,1)*.0);L.append(('soft',np.dstack([g]*4).astype(np.float32)))
L.sort(key=lambda t:(-t[1].shape[0],t[0]));S=2048;A=np.zeros((S,S,4),np.float32);J={};sky=np.zeros(S,int)
for n,q in L:
    H,W=q.shape[0]+4,q.shape[1]+4;b=None
    for x in range(0,S-W+1,4):
        y=int(sky[x:x+W].max())
        if y+H<=S and (b is None or y<b[1]):b=(x,y)
    if b is None:sys.exit('full at '+n)
    x,y=b;sky[x:x+W]=y+H;A[y+2:y+H-2,x+2:x+W-2]=q;J[n]=[x+2,y+2,W-4,H-4]
a=np.clip(A[...,3:],0,1);c=np.clip(A[...,:3]/np.maximum(a,1e-4),0,1)
# colours bleed outward under the clear parts, so no dark rim when it is drawn small
w=(a>.02).astype(np.float32);cc=c*w
for _ in range(6):
    sc=sum(np.roll(np.roll(cc,i,0),j,1) for i in(-1,0,1) for j in(-1,0,1));sw=sum(np.roll(np.roll(w,i,0),j,1) for i in(-1,0,1) for j in(-1,0,1));fill=(w==0)&(sw>0);cc=np.where(fill,sc/np.maximum(sw,1e-6),cc);w=np.where(fill,1,w)
c=np.where(cc<=.0031308,cc*12.92,1.055*np.maximum(cc,1e-6)**(1/2.4)-.055)
im=Image.fromarray((np.concatenate([np.clip(c,0,1),a],2)*255+.5).astype('uint8'),'RGBA');b=io.BytesIO();im.save(b,'WEBP',quality=78,alpha_quality=80,method=6,exact=True)
open(os.path.join(HERE,'../atlas.webp.bin'),'wb').write(b.getvalue());json.dump(J,open(os.path.join(HERE,'../atlas.json'),'w'),separators=(',',':'));print(len(J),'down to',int(sky.max()),'of',S,len(b.getvalue())//1024,'KB');im.save(lg+'/atlas.png')
