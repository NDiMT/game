# the sea between the two: air above, water below, its skin seen a little from above, the light in it
import cv2, numpy as np, sys
rd=lambda f: (lambda i: i.astype(np.float32)/(65535. if i.dtype==np.uint16 else 255.))(cv2.imread(f,cv2.IMREAD_UNCHANGED))
_b={}
def back_(W,H,bx):
    if (W,H) not in _b: _b[(W,H)]=[cv2.resize(cv2.imread(f't3/{n}.png'),(W,H),interpolation=cv2.INTER_AREA).astype(np.float32)/255 for n in ('bg_a2','bg_s2')]
    if not bx: return _b[(W,H)]
    M=np.float32([[1.06,0,-.03*W+bx*W/1536],[0,1.06,-.03*H]]); return [cv2.warpAffine(i,M,(W,H),flags=cv2.INTER_LINEAR,borderMode=cv2.BORDER_REFLECT) for i in _b[(W,H)]]
def lay(A,S,L,T=1.,foam=1.,bx=0.):
    A,S=A.copy(),S.copy()
    for I in (A,S):                                    # the thin dark side seen at the very edge of the shape: taken in by a hair
        al=I[...,3]; e=cv2.erode(al,np.ones((3,3),np.uint8)); c_=cv2.dilate((I[...,:3]*(e[...,None]>.98)).astype(np.float32),np.ones((5,5),np.uint8)); I[...,:3]=np.where(e[...,None]>.98,I[...,:3],np.maximum(I[...,:3],c_*.96)); I[...,3]=cv2.GaussianBlur(e,(0,0),.7)
    H,W=A.shape[:2]; k=W/1536; BA,BS=back_(W,H,bx)
    yy,xx=np.mgrid[0:H,0:W].astype(np.float32); X,Y=xx/k,yy/k; ss=lambda a,b,x: np.clip((x-a)/(b-a),0,1)**2*(3-2*np.clip((x-a)/(b-a),0,1))
    rng=np.random.default_rng(5); lat=rng.random((256,256)).astype(np.float32)
    def n2(x,y):
        i,j=np.floor(x).astype(int),np.floor(y).astype(int); f,g=x-i,y-j; f=f*f*(3-2*f); g=g*g*(3-2*g); q=lambda a,b: lat[(j+b)%256,(i+a)%256]; return (q(0,0)*(1-f)+q(1,0)*f)*(1-g)+(q(0,1)*(1-f)+q(1,1)*f)*g
    fb=lambda x,y: n2(x,y)*.55+n2(x*2.1+7,y*2.1+3)*.3+n2(x*4.3+3,y*4.3+9)*.15
    samp=lambda I,x,y: cv2.remap(I,(x*k).astype(np.float32),(y*k).astype(np.float32),cv2.INTER_LINEAR,borderMode=cv2.BORDER_REFLECT)
    pre=lambda I: np.dstack([I[...,:3]*I[...,3:],I[...,3]]) if I.shape[2]==4 else I
    x0=X[0]; wv=(fb(x0*.0040+T*.3,x0*0+T*.7)-.5)*58+np.sin(x0*.0092+T)*7+np.sin(x0*.027+T*2.1)*2.6; ln=L+wv; hz=L-104                                  # the glass, and the far edge of the sea
    d=Y-ln[None]
    # ---- in the air
    sky=cv2.GaussianBlur(BS,(0,0),2.2*k); sky=np.clip(sky*np.array([1.02,.985,.97])[None,None],0,1); a=A[...,3:]; airc=(1-(1-np.clip(A[...,:3]*1.10,0,1))**1.10)*a+sky*(1-a) ; wetz=np.exp(-np.clip(L-Y-60,0,1e4)/330)[...,None]*a; g=fb(X*.016,Y*.010)[...,None]; airc=airc*(1-wetz*(.10+.16*g))*np.array([1.,.995,.985])[None,None]
    # ---- the skin of the sea, from its far edge to the glass
    v=np.clip((Y-hz)/np.maximum(ln[None]-hz,1),0,1); per=.09+v*.91; gx=(X-768)*.0062/per**.55; rip=fb(gx+20,v*7+T)-.5; rip2=fb(gx*2.3+31,v*15+T*2)-.5
    con=L-52; ry=2*con-Y+rip*70*v+rip2*30*v; rx=X+rip2*46*v; r_a=samp(pre(A),rx,np.clip(ry,0,2751)); r_s=samp(sky,rx,np.clip(hz-(Y-hz)*3.2-60,0,2751)); refl=r_a[...,:3]+r_s*(1-r_a[...,3:]); 
    deepc=np.array([.50,.41,.19])[None,None]; un=samp(pre(S),X+rip*34,Y+26+rip2*26); unc=un[...,:3]+samp(BA,X,np.clip(Y-L+190,0,2751))*(1-un[...,3:]); see=(.30+.45*v)[...,None]; skin=refl*(1-see)+(unc*.55+deepc*.45)*see; sp=ss(.10,.42,rip+rip2*.55)[...,None]; skin+=sp*np.array([.26,.36,.44])[None,None]*(.30+.6*ss(500,1536,X))[...,None]; skin-=ss(.12,.32,-rip)[...,None]*.07
    front=ss(con-7,con+7,Y+rip*22+wv[None]*.35)[...,None]*1.                        # past here the sea stands before her
    sk=np.maximum(front,(1-a))*ss(0,.10,v)[...,None]; top=airc*(1-sk)+skin*sk
    fl=np.exp(-((Y+wv[None]*.35+rip*22-con)/(5+5*fb(X*.05,Y*.05+3)))**2)*a[...,0]*ss(.36,.56,fb(X*.035+T,Y*.05)); top=top*(1-(fl*.75*foam)[...,None])+(fl*.75*foam)[...,None]
    # ---- under it
    dd=np.clip(d,0,None); wob=ss(0,120,dd); qx=X+(np.sin(Y*.0125+T)*4+(fb(X*.010,Y*.010+T)-.5)*14)*wob; qy=Y+(np.sin(X*.0098+T)*4+(fb(X*.011+5,Y*.010)-.5)*12)*wob; s_=samp(pre(S),qx,qy)
    bgy=np.where(Y>1900,Y,0); t=ss(0,900,dd); by=dd*1.25*(1-t)+np.maximum(Y,dd*1.25)*t; back=samp(BA,X+(fb(X*.008,Y*.02+T)-.5)*20,np.clip(by,0,2751))
    back=back*(1-.10)+np.array([.62,.52,.20])[None,None]*.10
    fog=(.13+.26*(1-np.exp(-dd/1500)))[...,None]; haz=np.array([.58,.42,.10])[None,None]*(1-.50*ss(100,1300,dd))[...,None]; u=s_[...,:3]*(1-fog*s_[...,3:])+haz*fog*s_[...,3:]+back*(1-s_[...,3:])
    rr=(X*.80+Y*.50); ray=ss(.47,.86,n2(rr*.0058+T,T+0*rr))*.65+ss(.55,.92,n2(rr*.016+3,rr*0+2.))*.35; ray*=np.exp(-dd/900)*ss(0,60,dd); u+=ray[...,None]*np.array([.20,.235,.17])[None,None]*(1-.35*s_[...,3:])
    gr=u.mean(2,keepdims=True); u=gr+(u-gr)*1.16; u=u*np.array([1.03,1.,.99])[None,None]; u+=np.exp(-dd/150)[...,None]*np.array([.17,.17,.09])[None,None]
    def bub(sz,dens,seed,k_):
        gx_,gy_=X/sz,(Y+(T-1)*(110+sz*1.6))/sz; i,j=np.floor(gx_),np.floor(gy_); h=lambda a: n2(i*1.0+a*17.13+seed,j*1.0+a*3.7+seed*5); f1,f2=gx_-i-.5-(h(1)-.5)*.6,gy_-j-.5-(h(2)-.5)*.6; R=.04+.12*h(3)**2; q=np.hypot(f1,f2); w_=1.4/(sz*k); on=(lat[(j.astype(int)*7+seed)%256,(i.astype(int)*13+seed*3)%256]<dens); return on*(ss(R+w_,R-w_,q)*(.18+.82*ss(R*.5,R,q))+.8*ss(R*.4,0,np.hypot(f1+R*.35,f2+R*.35)))*k_
    b=bub(70,.10,3,.6)+bub(38,.10,9,.5)+bub(130,.07,21,.7); u+=(b*ss(10,60,dd))[...,None]*np.array([.75,.72,.55])[None,None]
    c=np.where(d[...,None]>0,u,top)
    # ---- the edge of the water on the glass
    e=ss(0,3,d)*np.exp(-np.clip(d,0,None)/15); c=c*(1-.42*e[...,None])+np.array([.30,.25,.10])[None,None]*.22*e[...,None]; li=np.exp(-(d/2.7)**2)*.92; c=c*(1-li[...,None])+np.array([1.,.99,.95])[None,None]*li[...,None]; li2=np.exp(-((d-21-6*fb(X*.02,T+0*X))/3.4)**2)*.30; c+=li2[...,None]
    gl=cv2.GaussianBlur(np.clip(c-.80,0,1),(0,0),26*k); c=c+gl*.55; vg=1-.16*((X/768-1)**2*.6+(Y/1376-1)**2*.8)[...,None]; c=np.clip(c*vg,0,1); c=c*c*(3-2*c)*.22+c*.78
    return c
if __name__=='__main__':
    a=sys.argv; c=lay(rd(a[1]),rd(a[2]),float(a[4]),float(a[5]) if len(a)>5 else 1.); cv2.imwrite(a[3],(c*255+np.random.default_rng(1).random(c.shape)*.9).clip(0,255).astype(np.uint8),[cv2.IMWRITE_JPEG_QUALITY,94])
