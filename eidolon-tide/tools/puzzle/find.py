# looks for boards worth a player's time: ledges on her body, one hand, one or two rafts. Keeps those where every piece is
# needed, nothing is a trap for good, few ways through, and neither a blind sweeper nor a random thumb gets there.
import random, sys, math, json, time
from tide import Board
seed=int(sys.argv[1]); rafts=int(sys.argv[2]); hand=int(sys.argv[3]); T=float(sys.argv[4]); rnd=random.Random(seed)
def make():
    W=rnd.randint(5,7); H=rnd.randint(8,10); g=[['.']*W for _ in range(H)]       # g[y][x], y up
    for x in range(W): g[0][x]='#'
    for _ in range(rnd.randint(2,5)):            # solid blocks standing on the floor
        x=rnd.randrange(W); w=rnd.randint(1,2); h=rnd.randint(1,H-4)
        for i in range(x,min(W,x+w)):
            for y in range(h): g[y][i]='#'
    for _ in range(rnd.randint(1,4)):            # ledges in the air
        x=rnd.randrange(W); w=rnd.randint(1,3); y=rnd.randint(3,H-2)
        for i in range(x,min(W,x+w)): g[y][i]='#'
    return g,W,H
def place(g,W,H):
    stand=[(x,y) for x in range(W) for y in range(1,H) if g[y][x]=='.' and g[y-1][x]=='#']
    if len(stand)<4: return None
    i=rnd.choice(stand); go=rnd.choice(stand)
    if go==i or go[1]<i[1]+1: return None
    g=[r[:] for r in g]; g[i[1]][i[0]]='I'; g[go[1]][go[0]]='G'
    st=[c for c in stand if c not in(i,go)]; rnd.shuffle(st)
    k=rafts+hand
    if len(st)<k: return None
    xs=set()
    for n in range(rafts):
        c=st.pop()
        if c[0] in xs or c[1]>4: return None
        xs.add(c[0]); g[c[1]][c[0]]='R'
    if hand:
        c=st.pop()
        if c[1]>3: return None
        g[c[1]][c[0]]='H'
    return [''.join(r) for r in g[::-1]]
def without(rows,ch): return [r.replace(ch,'.') for r in rows]
def alive_share(b):
    # from how many reachable states is the light still reachable?
    from collections import deque, defaultdict
    q=deque([b.start]); seen={b.start}; rev=defaultdict(list); w=[]
    while q:
        u=q.popleft()
        if b.won(u): w.append(u); continue
        for m,v in b.moves(u):
            rev[v].append(u)
            if v not in seen: seen.add(v); q.append(v)
        if len(seen)>6000: return None
    ok=set(w); q=deque(w)
    while q:
        v=q.popleft()
        for u in rev[v]:
            if u not in ok: ok.add(u); q.append(u)
    return len(ok)/len(seen),len(seen)
def random_win(b,n=60,k=30):
    r=random.Random(5); w=0
    for _ in range(n):
        s=b.start
        for _ in range(k):
            m=b.moves(s)
            if not m: break
            a=[x for x in m if x[0][0]=='W']; c=[x for x in m if x[0][0]=='S']; s=r.choice(a if a and r.random()<.5 else c)[1]
            if b.won(s): w+=1; break
    return w/n
def sweep_win(b):
    # all the way up, walk as near the light as she can, all the way down, walk, ...
    s=b.start; g=b.goal
    for i in range(16):
        up=i%2==0
        for _ in range(b.H): 
            s=b.step(s,up); 
            c=[(abs(k[0]-g[0])+abs(k[1]-g[1]),k) for k in b.walks(s)]
            if c:
                d,k=min(c)
                if d<abs(s[1][0]-g[0])+abs(s[1][1]-g[1]): s=(s[0],k,s[2],s[3])
            if b.won(s): return True
    return False
best=[]; t=time.time(); n=0
while time.time()-t<T:
    g,W,H=make(); rows=place(g,W,H); n+=1
    if not rows: continue
    try: b=Board(rows)
    except Exception: continue
    r=b.solve(4000)
    if not r or not r['n'] or r['n']<6 or r['ways']>400: continue
    if sweep_win(b): continue
    if hand and Board(without(rows,'H')).solve(4000)['n']: continue
    bad=False
    for i in range(rafts):
        # each raft needed
        q=[list(x) for x in rows]; k=-1
        for y in range(len(q)):
            for x in range(W):
                if x<len(q[y]) and q[y][x]=='R':
                    k+=1
                    if k==i: q[y][x]='.'
        s2=Board([''.join(x) for x in q]).solve(4000)
        if s2 and s2['n']: bad=True
    if bad: continue
    a=alive_share(b)
    if not a: continue
    rw=random_win(b); walks=sum(1 for m,_ in r['way'] if m[0]=='W')
    sc=r['n']*1.0+walks*.6-math.log2(r['ways'])*.7+3*a[0]-6*rw
    best.append((round(sc,2),r['n'],r['ways'],round(a[0],2),a[1],round(rw,2),rows)); best.sort(key=lambda z:-z[0]); best=best[:12]
json.dump(best,open(f'found_{rafts}{hand}_{seed}.json','w')); print('tried',n,'kept',len(best),'best',best[0][:6] if best else None)
