# the still milky sea at any height, seen from above; the living woman seen through it
import cv2, numpy as np, sys
D='/tmp/claude-0/-home-user-game/9db9e6f7-f322-58a8-a673-ecffb8a05976/scratchpad/wake/o/'
rd=lambda f: (lambda i: i.astype(np.float32)/(65535. if i.dtype==np.uint16 else 255.))(cv2.imread(f,cv2.IMREAD_UNCHANGED))
rng=np.random.default_rng(5); lat=rng.random((256,256)).astype(np.float32)
def n2(x,y):
    i,j=np.floor(x).astype(int),np.floor(y).astype(int); f,g=x-i,y-j; f=f*f*f*(f*(f*6-15)+10); g=g*g*g*(g*(g*6-15)+10); q=lambda a,b: lat[(j+b)%256,(i+a)%256]; return (q(0,0)*(1-f)+q(1,0)*f)*(1-g)+(q(0,1)*(1-f)+q(1,1)*f)*g
fb=lambda x,y: n2(x,y)*.62+n2(x*2.03+7,y*2.03+3)*.27+n2(x*4.1+3,y*4.1+9)*.11
def ss(a,b,x): t=np.clip((x-a)/(b-a),0,1); return t*t*(3-2*t)
Z=np.load(D+'Z.npz'); TH=float(Z['TH']); K0=1536/960
def height(W,H):
    z,m=Z['z'],Z['m']; Y=(1720/2-np.arange(1720)[:,None])*K0; h=(Y*np.cos(TH)+z*np.sin(TH))-float(Z['h0']); _,l=cv2.distanceTransformWithLabels((~m).astype(np.uint8),cv2.DIST_L2,5,labelType=cv2.DIST_LABEL_PIXEL); v=np.zeros(l.max()+1,np.float32); v[l[m]]=h[m]; e=np.where(m,h,v[l]).astype(np.float32); return cv2.resize(e,(W,H),interpolation=cv2.INTER_LINEAR)
def lay(M,A,R,HT,bg,s,T=0.):
    """M marble, A alive, R marble turned over about the lowest sea; HT her height over it; s how high the sea stands"""
    H,W=M.shape[:2]; k=W/1536; yy,xx=np.mgrid[0:H,0:W].astype(np.float32); X,Y=xx/k,yy/k; c,sn=np.cos(TH),np.sin(TH)
    pre=lambda I: np.dstack([I[...,:3]*I[...,3:],I[...,3]]); samp=lambda I,x,y: cv2.remap(I,(x*k).astype(np.float32),(y*k).astype(np.float32),cv2.INTER_LINEAR,borderMode=cv2.BORDER_CONSTANT)
    swell=(fb(X*.0045+T*.10,Y*.011+T*.16)-.5); sw=s+swell*13                               # the sea breathes, hardly
    HM=HT; over=ss(-2.2/k,2.2/k,HM-sw)*M[...,3]                                                    # 1 where she stands out of it
    # ---- the sea by itself
    r1,r2=fb(X*.0032+T*.06,Y*.0085-T*.10)-.5,fb(X*.0075-T*.05,Y*.021+T*.08)-.5; sea=cv2.remap(bg,(xx+r2*22*k).astype(np.float32),(yy+(r1*46+r2*12)*k).astype(np.float32),cv2.INTER_LINEAR,borderMode=cv2.BORDER_REFLECT)
    low=ss(500,2500,Y)[...,None]; sea=sea+(r1*.055+r2*.035)[...,None]*low*np.array([.9,.95,1.05])[None,None]
    # ---- under it: alive, softer and milkier the deeper she is
    dep=np.clip(sw-HM,0,None); d1=ss(0,260,dep); ox,oy=(r1*26+r2*16)*d1,(r2*26+r1*14)*d1; PA=pre(A); lv=[PA]+[cv2.GaussianBlur(PA,(0,0),q*k) for q in (3.2,8,18)]; q=np.clip(dep/330,0,2.999); o=np.zeros_like(PA)
    for i in range(3): w=(np.clip(1-np.abs(q-i),0,1) if i<2 else np.clip(q-1,0,1)); pass
    a0=samp(lv[0],X+ox,Y+oy); a1=samp(lv[1],X+ox,Y+oy); a2=samp(lv[2],X+ox,Y+oy); a3=samp(lv[3],X+ox,Y+oy); f=lambda a,b: ss(a,b,dep)[...,None]; u=a0*(1-f(20,240))+a1*f(20,240); u=u*(1-f(240,700))+a2*f(240,700); u=u*(1-f(700,1300))+a3*f(700,1300)
    milk=.17+.71*(1-np.exp(-np.clip(dep-10,0,None)/560)); al=u[...,3:]; body=u[...,:3]/np.maximum(al,1e-3); tint=sea*np.array([1.0,.985,.985])[None,None]; body=body*np.array([1.03,.97,.95])[None,None]; c_=body*(1-milk[...,None])+tint*milk[...,None]; under=sea*(1-al)+c_*al
    ed=ss(0,60,dep)*(1-ss(60,520,dep)); under=under+(ed*.035)[...,None]*al
    # ---- her image on it: the marble that stands out, turned over
    sh=2*s*c; 
    my=Y+sh+(r1*60+r2*34); mx_=X+(r2*30+r1*16); rf=samp(cv2.GaussianBlur(pre(R),(0,0),1.6*k),mx_,my); hy=samp(np.dstack([REFH]*3+[np.ones_like(REFH)]).astype(np.float32),mx_,my)[...,0] if REFH is not None else np.zeros_like(X)
    show=ss(s-6,s+26,hy)[...,None]*rf[...,3:]; far=np.exp(-np.clip(hy-s,0,None)/1100)[...,None]; ra=(.66*(1-al)+.13*al)*show*far; rc=rf[...,:3]/np.maximum(rf[...,3:],1e-3); rc=rc*np.array([.99,.94,.92])[None,None]*.93+sea*.07; water=under*(1-ra)+rc*ra
    # ---- the light on it
    g=np.clip(r1+r2*.4,0,1)*ss(200,1500,X)*ss(700,1500,Y); water=water+(g*.10)[...,None]*np.array([.78,.88,1.])[None,None]
    # ---- where it meets her: one soft white line, and its fainter sisters on the water
    U=(HM>sw)&(M[...,3]>.5); dist,lab=cv2.distanceTransformWithLabels((~U).astype(np.uint8),cv2.DIST_L2,5,labelType=cv2.DIST_LABEL_PIXEL); hv=np.zeros(lab.max()+1,np.float32); hv[lab[U]]=HM[U]; near=np.exp(-((hv[lab]-s)/46)**2); dist=dist/k; near=cv2.GaussianBlur(near.astype(np.float32),(0,0),5*k)
    n=fb(X*.0065+T*.12,Y*.0095-T*.1); n3=fb(X*.013+3,Y*.017+T*.22); sd=1-.92*ss(0,22,(1-(M[...,3]>.5))*np.minimum(dist,99)); ln=np.exp(-((dist-3.5-5*n3)/(5.4+5*n3))**2)*(.50+.42*ss(.25,.65,n3)); l2=np.exp(-((dist-34-60*(n-.35))/(4.2+3*n3))**2)*ss(.34,.60,fb(X*.0045+9,Y*.007+T*.05))*.34*sd; l3=np.exp(-((dist-96-120*(n-.4))/4.6)**2)*ss(.42,.66,fb(X*.0035+21,Y*.006))*.20*sd; fo=np.clip(ln+l2+l3,0,1)*near*(1-over)
    haze=np.exp(-dist/34)*near*.16; water=water*(1-haze[...,None])+haze[...,None]*np.array([1.,.985,.985])[None,None]
    water=water*(1-fo[...,None])+fo[...,None]*np.array([1.,.99,.985])[None,None]
    # ---- out of it: marble, still wet and bright near the line
    up=np.clip(HM-sw,0,None); mb=M[...,:3]; wet=np.exp(-up/90)[...,None]; gl=np.exp(-up/26)[...,None]; mb=mb*(1-wet*np.array([.02,.06,.07])[None,None])+gl*.11; bounce=np.exp(-up/420)[...,None]*.035; mb=mb+bounce*np.array([1.,.85,.92])[None,None]
    o=water*(1-over[...,None])+mb*over[...,None]
    # ---- the morning over all: a little light from the right, a little mist
    sun=np.exp(-(((X-1560)/620)**2+((Y-430)/760)**2))[...,None]; o=o+sun*.045*np.array([.70,.86,1.])[None,None]; b=cv2.GaussianBlur(np.clip(o-.90,0,1).astype(np.float32),(0,0),22*k); o=o+b*.35
    return np.clip(o,0,1)
REFH=None
if __name__=='__main__':
    a=sys.argv; M,A,R=rd(a[1]),rd(a[2]),rd(a[3]); H,W=M.shape[:2]; HT=height(W,H); bg=cv2.GaussianBlur(cv2.resize(cv2.imread(a[4]),(W,H),interpolation=cv2.INTER_AREA).astype(np.float32)/255,(0,0),float(a[7])*W/1536 if len(a)>7 else 34*W/1536)
    # height of what is seen in the turned-over picture
    hr=cv2.imread(D+'mh.exr',cv2.IMREAD_UNCHANGED) if False else None; REFH=np.load(D+'mirror_h.npy'); REFH=cv2.resize(REFH,(R.shape[1],R.shape[0]),interpolation=cv2.INTER_LINEAR)
    o=lay(M,A,R,HT,bg,float(a[6])); cv2.imwrite(a[5],(o*255+rng.random(o.shape)*.9).clip(0,255).astype(np.uint8),[cv2.IMWRITE_JPEG_QUALITY,95])
