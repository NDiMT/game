# python3 tools/cloth.py   the cut shadows: drawn as outlines, kept as distance to the edge. tex/cloth.bin = 4 pictures of 256 x 256 side by side (goose, key, oak, dog), .5 = edge, 24 texels each way
import numpy as np, os
from PIL import Image, ImageDraw
root=os.path.join(os.path.dirname(os.path.abspath(__file__)),"..","tex"); K=4; M=256*K
def smooth(P,n=14,closed=True):
    P=np.array(P,float); m=len(P); Q=[]
    for i in range(m if closed else m-1):
        g=lambda j:P[j%m] if closed else P[min(max(j,0),m-1)]
        p0,p1,p2,p3=g(i-1),g(i),g(i+1),g(i+2)
        for t in np.linspace(0,1,n,endpoint=False): Q.append(.5*((2*p1)+(-p0+p2)*t+(2*p0-5*p1+4*p2-p3)*t*t+(-p0+3*p1-3*p2+p3)*t**3))
    return [tuple(q*M) for q in Q]
def poly(d,P,v=255,s=True): d.polygon(smooth(P) if s else [(x*M,y*M) for x,y in P],fill=v)
def line(d,P,w0,w1,v=255,closed=False):
    Q=smooth(P,20,False)
    for i,(x,y) in enumerate(Q): r=(w0+(w1-w0)*i/len(Q))*M/2; d.ellipse([x-r,y-r,x+r,y+r],fill=v)
def goose():     # hangs by its feet end: flying, neck stretched out, wings up
    im=Image.new("L",(M,M)); d=ImageDraw.Draw(im)
    poly(d,[(.30,.50),(.42,.43),(.58,.42),(.72,.47),(.86,.43),(.93,.50),(.84,.56),(.70,.63),(.52,.67),(.36,.62)])            # body, tail
    line(d,[(.36,.55),(.25,.50),(.20,.38),(.19,.26),(.15,.20)],.125,.058)                                                    # neck
    poly(d,[(.20,.14),(.14,.13),(.09,.17),(.03,.215),(.02,.235),(.09,.235),(.16,.25),(.215,.20)])                            # head, bill
    poly(d,[(.44,.48),(.46,.30),(.55,.14),(.70,.04),(.80,.03)]+[(.755,.09),(.86,.10),(.79,.165),(.885,.20),(.78,.245),(.86,.30),(.755,.33),(.80,.39),(.69,.42),(.60,.48)],s=False)  # wing of feathers
    poly(d,[(.50,.58),(.60,.57),(.68,.70),(.70,.83),(.66,.80),(.645,.88),(.60,.80),(.57,.86),(.54,.76)],s=False)              # the other wing, down
    line(d,[(.44,.64),(.42,.71),(.385,.755)],.062,.050); poly(d,[(.41,.74),(.31,.80),(.36,.81),(.375,.845),(.42,.80)],s=False)
    line(d,[(.50,.66),(.495,.74),(.475,.80)],.062,.050); poly(d,[(.50,.79),(.415,.865),(.46,.865),(.48,.90),(.525,.85)],s=False)
    return im
def key():
    im=Image.new("L",(M,M)); d=ImageDraw.Draw(im); line(d,[(.5,.30),(.505,.55),(.49,.93)],.10,.085)
    for x,y,r in [(.5,.185,.155),(.36,.22,.105),(.64,.22,.105),(.5,.10,.09)]: d.ellipse([(x-r)*M,(y-r)*M,(x+r)*M,(y+r)*M],fill=255)
    for x,y,r in [(.5,.185,.062),(.375,.225,.046),(.625,.225,.046)]: d.ellipse([(x-r)*M,(y-r)*M,(x+r)*M,(y+r)*M],fill=0)
    d.rectangle([.415*M,.365*M,.585*M,.40*M],fill=255); d.rectangle([.43*M,.43*M,.57*M,.455*M],fill=255)
    poly(d,[(.49,.66),(.73,.665),(.73,.745),(.655,.745),(.655,.715),(.60,.715),(.60,.775),(.49,.775)],s=False)
    poly(d,[(.49,.80),(.70,.805),(.70,.925),(.615,.925),(.615,.865),(.57,.865),(.57,.92),(.49,.92)],s=False); return im
def oak():
    im=Image.new("L",(M,M)); d=ImageDraw.Draw(im); r=np.random.default_rng(5)
    line(d,[(.5,.97),(.49,.80),(.50,.62),(.47,.45)],.15,.07)
    for P in ([(.44,.975),(.36,.985)],[(.55,.975),(.66,.985)]): line(d,[(.5,.90),P[0],P[1]],.09,.02)
    for P in ([(.5,.66),(.38,.54),(.24,.50)],[(.5,.62),(.63,.52),(.78,.48)],[(.49,.55),(.56,.38),(.60,.24)],[(.49,.5),(.38,.34),(.34,.22)]): line(d,P,.06,.03)
    for x,y,s in [(.20,.47,.125),(.33,.33,.14),(.36,.18,.125),(.52,.12,.12),(.66,.19,.13),(.79,.33,.125),(.82,.48,.11),(.66,.38,.12),(.50,.28,.13)]:
        for k in range(10):
            a=k*.628+r.uniform(0,.5); q=s*r.uniform(.50,.72); cx=x+np.cos(a)*s*.66; cy=y+np.sin(a)*s*.55; d.ellipse([(cx-q*.55)*M,(cy-q*.5)*M,(cx+q*.55)*M,(cy+q*.5)*M],fill=255)
        d.ellipse([(x-s*.7)*M,(y-s*.6)*M,(x+s*.7)*M,(y+s*.6)*M],fill=255)
    for x,y,s in [(.30,.44,.022),(.44,.40,.030),(.58,.45,.026),(.71,.42,.022),(.43,.22,.020),(.59,.26,.018)]: d.ellipse([(x-s)*M,(y-s*.8)*M,(x+s)*M,(y+s*.8)*M],fill=0)
    return im
def dog():       # feet at the bottom, looks left and up; the tail is a part of the cloth that swings (the shader bends x > .78)
    im=Image.new("L",(M,M)); d=ImageDraw.Draw(im)
    poly(d,[(.27,.44),(.36,.40),(.52,.43),(.68,.42),(.78,.45),(.81,.54),(.76,.63),(.62,.63),(.48,.665),(.34,.66),(.26,.56)])
    poly(d,[(.27,.58),(.22,.44),(.20,.34),(.30,.28),(.40,.36),(.42,.50),(.38,.60)])                                        # neck, shaggy breast
    poly(d,[(.37,.34),(.36,.24),(.31,.175),(.245,.165),(.205,.185),(.15,.175),(.095,.155),(.060,.175),(.062,.215),(.10,.245),(.085,.262),(.105,.290),(.165,.305),(.21,.34),(.24,.40)])   # blunt muzzle, a little open, brow, skull
    poly(d,[(.30,.20),(.315,.115),(.355,.055),(.385,.085),(.395,.17),(.375,.25)]); poly(d,[(.345,.20),(.395,.135),(.455,.115),(.455,.16),(.43,.22),(.385,.27)])      # one ear up, one tipped over
    for P,a,b in [([(.33,.60),(.315,.74),(.30,.93)],.10,.058),([(.43,.60),(.44,.76),(.425,.93)],.085,.05),([(.72,.52),(.77,.68),(.72,.78),(.755,.93)],.15,.055),([(.64,.56),(.655,.70),(.61,.80),(.64,.93)],.12,.05)]: line(d,P,a,b)
    for x in (.285,.41,.74,.625): poly(d,[(x+.04,.90),(x+.045,.965),(x-.05,.97),(x-.06,.945),(x-.02,.91)])
    line(d,[(.77,.48),(.86,.44),(.91,.34),(.90,.22),(.93,.15)],.075,.04)
    for x,y,a in [(.24,.52,2.6),(.27,.60,2.4),(.33,.66,2.),(.45,.67,1.8),(.56,.66,1.4),(.80,.58,.6),(.90,.33,2.9),(.93,.27,.2),(.50,.43,-1.4),(.64,.42,-1.3),(.41,.42,-1.2)]:   # tufts
        c,s=np.cos(a)*.055,np.sin(a)*.055; x-=c*.35; y-=s*.35; poly(d,[(x-s*.75,y+c*.75),(x+s*.75,y-c*.75),(x+c*1.1,y+s*1.1)],s=False)
    return im
def dist(im):    # brute, on the border only
    a=np.array(im)>127; e=np.zeros_like(a); e[1:,:]|=a[1:,:]!=a[:-1,:]; e[:,1:]|=a[:,1:]!=a[:,:-1]; ys,xs=np.nonzero(e); ys=ys[::2]/K;xs=xs[::2]/K
    o=np.zeros((256,256)); c=np.arange(256)+.5
    for y in range(256): d=(xs[None]-c[:,None])**2+(ys[None]-(y+.5))**2; o[y]=np.sqrt(d.min(1))
    s=a[K//2::K,K//2::K]; return np.clip(.5+np.where(s,o,-o)/48,0,1)
L=[dist(f()) for f in (goose,key,oak,dog)]; A=(np.concatenate(L,1)*255).astype(np.uint8); A.tofile(root+"/cloth.bin")
Image.fromarray(np.where(A>127,40+A//2,230).astype(np.uint8)).save("/tmp/claude-0/s/055610348836/scratchpad/survival/relic_cloth.png")
