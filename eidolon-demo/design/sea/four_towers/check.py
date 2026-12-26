"""Proofs beyond rules.py, on tower.json and whole.json as they stand.   python3 check.py"""
import json, itertools, contextlib, io, heapq
from rules import *
J=json.load(open('tower.json')); W=json.load(open('whole.json')); bad=0
def runs(l):
    r=[]
    for s in l:
        if r and s-r[-1][1]==1: r[-1][1]=s
        else: r.append([s,s])
    return r
def said(b,moves):
    f=io.StringIO()
    with contextlib.redirect_stdout(f): play(b,moves)
    return [l.strip() for l in f.getvalue().splitlines()]
def ways_of_shortest(b,k):          # every different shortest way, told apart by its taps and by up / down
    from collections import deque
    s0=(b.start(),0); cost={s0:0}; q=deque([s0]); sys.setrecursionlimit(20000)
    def out(n):
        st,d=n
        for e in (1,-1):
            x=b.sea(st,e)
            if x: yield (x,e),int(e!=d),('up' if e>0 else 'down') if e!=d else None
        for t,x in b.taps(st): yield (x,0),1,t
    while q:
        n=q.popleft()
        for m,w,_ in out(n):
            if cost[n]+w<cost.get(m,99): cost[m]=cost[n]+w; (q.append if w else q.appendleft)(m)
    memo={}
    def go(n):
        if n[0][0]==b.j['goal']: return {()} if cost[n]==k else set()
        if cost[n]>=k: return set()
        if n not in memo:
            memo[n]=set(); r=set()
            for m,w,t in out(n):
                if cost[n]+w==cost[m] and cost[m]<=k: r|={((t,)+p if t else p) for p in go(m)}
            memo[n]=r
        return memo[n]
    return go(s0)
for j in J['trials']:
    b=Board(j); p,k=solve(b); print('==',j['name'],'|',k,'moves')
    out=said(b,', '.join(j['solution'])); ok='THE GOAL' in out[-1]; bad+=not ok; print('   the solution in the file (%d moves, the sea in the middle of each window): %s'%(len(j['solution']),'reaches the goal' if ok else out[-1])); bad+=len(j['solution'])!=k
    f=frozenset(j['full']); worst=[]
    for w in j['ways']:
        mv=[n for n in(w['a'],w['b']) if 'on' in b.places[n]]
        if not mv and 'ruin' not in w and 'gate' not in w: continue
        for g in ([f,frozenset()] if j['pools'] else [f]):
            ok=[s for s in range(b.lo,b.hi+1) if b.fill(s,g)==g or True for h in [b.fill(s,g)] if b.open(w,s,h) and b.alive(w['a'],s,h) and b.alive(w['b'],s,h)]
            r=runs(ok); print('   %-20s basin %-5s: %s'%(w['a']+' - '+w['b'],'full' if g else ('empty' if j['pools'] else '-'),', '.join('sea %.1f to %.1f (%.1f m)'%(x/10,y/10,(y-x)/10) for x,y in r) or 'never'))
    # arrives with any sea, basins full or empty
    n=0; ms=set()
    for s0 in range(b.lo,b.hi+1,5):
        for g in itertools.chain.from_iterable(itertools.combinations(b.P,i) for i in range(len(b.P)+1)):
            q=dict(j,sea=[-2,25,s0/10],full=list(g)); c=Board(q); pp,kk=solve(c); se,de=reach(c); n+=1; ms.add(kk); bad+=pp is None or bool(de)
    print('   she may arrive with the sea at any height from %.1f to %.1f, basins full or empty (%d cases): solved in %s moves, never stuck'%(b.lo/10,b.hi/10,n,sorted(ms,key=str)))
    top=[m for m in b.places if not b.places[m].get('door') and b.alive(m,b.hi,b.fill(b.hi,f))]; print('   at the very top of the sea she lives only in a door; elsewhere at:',top or 'nowhere')
    r=ways_of_shortest(b,k); print('   different shortest ways:',len(r)); [print('      ',', '.join(x)) for x in sorted(r)[:6]]
    ys=sorted({round(q['y'],2) for q in j['places'].values() if 'y' in q}); print('   levels',ys,'nearest two %.1f apart'%min(y-x for x,y in zip(ys,ys[1:])))
print('== the first plans, played')
WRONG=[(0,'sea 0.5, tap raft1, sea 4.5, tap door2','the raft stands at its stop, the bridge is broken'),(0,'sea 0.5, tap raft1, sea 7','more sea without crossing'),
 (1,'tap raft2, sea 8.7, tap door3','level with the door, on the other side'),(1,'tap raft2, sea 12.7, sea 14','too long on the high walk'),
 (2,'sluice U, tap raft3, sea 11.6, tap lift3, sea 6, tap door4','trial 2 again: the ebb on the lift'),(2,'tap raft3','at first the raft is out of reach'),
 (3,'sea 18.4, sea 14, tap court4, tap lift4','fill from her own door'),(3,'tap court4, sluice V, tap foot4, sea 18','call the lift from its foot'),
 (4,'tap lift5, sea 18.2, sea 10','on the lift, the sea moved'),(4,'tap landing5, sluice X, sea 19','wait below for the lift'),(4,'tap landing5, sluice X, tap balcony5, tap crown5','climb after it'),(4,'tap landing5, sluice X, tap balcony5, sea 19.7, tap lift5, sea 21','up with the sea on the lift')]
for i,m,t in WRONG:
    out=said(Board(J['trials'][i]),m); print('  %d %-52s %-78s -> %s'%(i+1,t,m,out[-2] if 'not there' in out[-1] else out[-1])); bad+='THE GOAL' in out[-1]
print('== all five as one board, one sea from -2 to 25, all three basins full at first')
b=Board(W); p,k=solve(b); seen,dead=reach(b); print('  ',k,'moves; states',len(seen),'stuck for good',len(dead)); bad+=bool(dead)
print('   each door in turn made impassable:',{d:solve(Board(dict(W,ways=[w for w in W['ways'] if d not in(w['a'],w['b'])])))[1] for d in('door2','door3','door4','door5')})
for d,q in [('door2',''),('door3','U'),('door4','V'),('door5','X')]:
    st={(tuple(sorted(f))) for n,s,f in seen if n==d}; print('   at %s the basins can stand: %s'%(d,sorted(st)))
# the first time she reaches each door: which basins can be full then (doors reached for the first time, no going back past them)
def first(goal):                    # (the ways beyond that door taken away)
    n=int(goal[-1]); far={x for j in J['trials'][n-1:] for x in j['places'] if x!=goal}; b=Board(dict(W,ways=[w for w in W['ways'] if w['a'] not in far and w['b'] not in far])); s=b.start(); see={s}; q=[s]; r=set()
    for st in q:
        if st[0]==goal: r.add(st[2]); continue
        for x in [x for x in(b.sea(st,1),b.sea(st,-1)) if x]+[z for _,z in b.taps(st)]:
            if x not in see: see.add(x); q.append(x)
    return sorted(''.join(sorted(f)) for f in r)
for d in('door2','door3','door4','door5'): print('   the first time at %s full are: %s'%(d,first(d)))
print('BAD',bad)
