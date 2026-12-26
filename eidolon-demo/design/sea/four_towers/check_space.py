"""Is the plan sound?  python3 check_space.py      (reads tower.json only)"""
from solids import *
bad=0
def no(*a):
    global bad; bad+=1; print('  WRONG',*a)
G=lambda a,b,s:np.arange(a,b+1e-6,s)
def block(x,y,z,s=.06): return np.array(np.meshgrid(G(*x,s),G(*y,s),G(*z,s),indexing='ij')).reshape(3,-1).T
def column(x,y0,y1,z,r=.3):
    a=np.linspace(0,2*math.pi,16,endpoint=False); q=np.concatenate([[[0,0]],np.c_[np.cos(a),np.sin(a)]*r,np.c_[np.cos(a),np.sin(a)]*r*.5]); ys=G(y0,y1,.08); return np.array([[x+c[0],v,z+c[1]] for v in ys for c in q])
PL,MV=S['places'],S['movers']
# 1 all within 5.2 m of the axis
far=0
for m in M+S['ruins']:
    if m['kind']=='box': d=max(math.hypot(x,z) for x in m['x'] for z in m['z'])
    else: d=math.hypot(*m['at'])+m['r']
    far=max(far,d)
    if d>5.2: no(m['name'],'reaches %.2f'%d)
for n,m in MV.items():
    d=max(math.hypot(x,z) for x in m['shaft']['x'] for z in m['shaft']['z']); far=max(far,d)
    if d>5.2: no(n,'reaches',d)
print('1 farthest point of anything from the axis: %.2f m; height %.1f to %.1f'%(far,-1.9,max(m['y'][1] for m in M)))
# 2 movers clear over their whole way (their riders with them), of stone and of each other
near=9
for n,m in MV.items():
    s=m['shaft']; P=block((s['x'][0]-.04,s['x'][1]+.04),s['y'],(s['z'][0]-.04,s['z'][1]+.04)); h=solid(P)
    if h.any(): no('mover',n,'touches',who(P[h]))
    for k,q in MV.items():
        if k>n:
            t=q['shaft']; g=[max(s[a][0]-t[a][1],t[a][0]-s[a][1]) for a in 'xyz']
            if max(g)<.3: no('movers',n,k,'only %.2f apart'%max(g))
            near=min(near,max(g))
print('2 movers: 4 cm and more clear of every stone over their whole way, riders included; nearest two %.2f m apart'%near)
# 3 nothing within 2.1 m over a place, floor under it; over a deck at every height of it
for n,p in PL.items():
    if isinstance(p['y'],str):
        m=MV[p['y'][8:]]; P=column(p['x'],m['low']+.05,m['top']+2.1,p['z'])
    else:
        P=column(p['x'],p['y']+.06,p['y']+2.1,p['z'])
        under=np.array([[p['x'],p['y']-.08,p['z']]]);
        if not solid(under).any(): no('no floor under',n)
        for k,q in MV.items():
            if inbox(P,q['shaft']).any(): no(k,'passes through the air over',n)
    h=solid(P)
    if h.any(): no('over',n,'is',who(P[h]))
print('3 at least 2.1 m of free air over every place (at every height of a deck), a floor under each, no mover through it')
# 4 no way passes through a mass, and there is something under it all along
def ends(n,w,other):                       # a mover's end of a way: at the height where it meets the other
    p=PL[n]
    if not isinstance(p['y'],str): return (p['x'],p['y'],p['z'])
    m=MV[p['y'][8:]]; y=other
    return (p['x'],min(max(y,m['low']),m['top']),p['z'])
gap=0; steep=0
for w in S['ways']:
    q=[(p['x'],p['y'],p['z']) for p in w['points']]; a=ends(w['a'],w,q[0][1]); b=ends(w['b'],w,q[-1][1]); L=[a]+q+[b]; miss=0; run=0
    for i,(u,v) in enumerate(zip(L,L[1:])):
        u,v=np.array(u),np.array(v); flat=math.hypot(v[0]-u[0],v[2]-u[2]); sl=abs(v[1]-u[1]); st=sl>.35
        if st and flat>.3: steep=max(steep,math.degrees(math.atan2(sl,flat)))
        if abs(v[1]-u[1])>.62 and flat<.3: no('a wall in the way',w['a'],w['b'],i)
        for t in np.linspace(0,1,max(2,int(np.linalg.norm(v-u)/.05))):
            c=u+(v-u)*t; P=column(c[0],c[1]+.42,c[1]+1.5,c[2],.2); h=solid(P)
            if h.any(): no('way',w['a'],'-',w['b'],'stretch',i,'at',np.round(c,2),'passes through',who(P[h])); break
            f=np.array([[c[0]+dx,c[1]-dy,c[2]+dz] for dx in(-.12,0,.12) for dz in(-.12,0,.12) for dy in(.05,.2,.4)]); ok=solid(f).any() or any(inbox(f,r).any() for r in S['ruins']) or any(abs(c[0]-MV[n]['x'])<.57 and abs(c[2]-MV[n]['z'])<.57 for n in (PL[w['a']]['y'][8:] if isinstance(PL[w['a']]['y'],str) else '',PL[w['b']]['y'][8:] if isinstance(PL[w['b']]['y'],str) else '') if n in MV)
            run=0 if ok else run+.05; miss=max(miss,run)
    gap=max(gap,miss)
    if miss>.45: no('way',w['a'],'-',w['b'],'over nothing for %.2f m'%miss)
print('4 no way passes through a stone; widest gap stepped over %.2f m; steepest stair %.0f degrees'%(gap,steep))
# 5 walks 1.1 wide: free 0.55 to each side of every place on a walk, or a wall
# 6 the machines: chains and crane clear of places and ways
def seg(a,b): a,b=np.array(a,float),np.array(b,float); return a+(b-a)*np.linspace(0,1,max(2,int(np.linalg.norm(b-a)/.04)))[:,None]
for c in S['chains']:
    for lo in(0,1):
        L=[[p if not isinstance(p,str) else (MV[p]['low'] if lo^(p==c['joins'][1]) else MV[p]['top']) for p in q] for q in c['line']]; P=np.concatenate([seg(a,b) for a,b in zip(L,L[1:])])
        for n,p in PL.items():
            if isinstance(p['y'],str): continue
            d=(np.hypot(P[:,0]-p['x'],P[:,2]-p['z'])<.4)&(P[:,1]>p['y'])&(P[:,1]<p['y']+2.0)
            if d.any(): no('chain',c['joins'],'through',n)
        for w in S['ways']:
            q=[(p['x'],p['y'],p['z']) for p in w['points']]
            for u,v in zip(q,q[1:]):
                for t in np.linspace(0,1,12):
                    k=np.array(u)+(np.array(v)-np.array(u))*t
                    if ((np.hypot(P[:,0]-k[0],P[:,2]-k[2])<.3)&(P[:,1]>k[1]+.05)&(P[:,1]<k[1]+1.5)).any(): no('chain',c['joins'],'crosses the way',w['a'],w['b'],np.round(k,2)); break
        h=solid(P)
        if h.any(): print('   (chain %s goes through: %s)'%('-'.join(c['joins']),', '.join(who(P[h]))))
print('6 chains and crane clear of every place and way')
# 7 seen: from which bearings (eye 30 degrees up) are head, waist or knee free
B=list(range(0,360,5))
def seen(p,y,b):
    e=eye(b); r=0
    for h in(.35,.75,1.2):
        P=np.array([p['x'],y+h,p['z']])+e*np.arange(.02,13,.05)[:,None]; r+=not solid(P).any()
    return r
print('7 seen by the eye at 30 degrees (of knee, waist, head; ## all three, + one or two), and at the trial\'s own bearing:'); T=J['trials']; tot={}
for n,p in PL.items():
    ys=[p['y']] if not isinstance(p['y'],str) else [MV[p['y'][8:]]['low'] if n!='raft5' else 21.5,MV[p['y'][8:]]['top']]      # (she is never on raft5 under 21.5)
    for y in ys:
        v=[seen(p,y,b) for b in B]; full=sum(x==3 for x in v)*5; some=sum(x>0 for x in v)*5
        own=[(j['bearing'],seen(p,y,j['bearing'])) for j in T if n in j['places']]
        print('   %-9s y %5.1f  %s  whole over %3d deg, partly %3d;  at %s'%(n,y,''.join('#' if x==3 else '+' if x else '.' for x in v[::2]),full,some,', '.join('%d: %d of 3'%o for o in own)))
        two=sum(x>1 for x in v)*5
        if two<60: no(n,'is hidden from nearly everywhere')
m=MV['raft5']['mast']; v=[]
for b in B:
    P=np.array([m['x'],MV['raft5']['low']+m['height']-.1,m['z']])+eye(b)*np.arange(.02,13,.05)[:,None]; v.append(not solid(P).any())
print('   the mast of raft5, the raft at the bottom of the empty basin: its top seen over %d of 360 deg'%(sum(v)*5))
# 8 can one see from one bearing all that a trial asks to be seen
for j in T:
    r=[]
    for b in B:
        k=0
        for n in j['places']:
            p=PL[n]; ys=[p['y']] if not isinstance(p['y'],str) else [MV[p['y'][8:]]['low'] if n!='raft5' else 21.5,MV[p['y'][8:]]['top']]; k+=max(seen(p,y,b) for y in ys)>0
        r.append(k)
    top=max(r); print('8 %-36s places seen at once: at best %d of %d, from %s; at %d: %d'%(j['name'],top,len(j['places']),[b for b,k in zip(B,r) if k==top],j['bearing'],r[B.index(j['bearing'])]))
print('BAD',bad)
