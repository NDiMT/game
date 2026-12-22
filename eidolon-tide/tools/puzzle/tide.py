"""The sea that is the thumb: the rules exactly, and a solver. The great one lives only in the water, the small one only
out of it. A board is seen from the front: columns x, heights y (0 at the bottom row).
  '#' stone    '.' air or water    'I' Ione    'G' the light (she wins by standing there)    'H' the great hand
  'R' a raft (moored: it only goes up and down)
The sea stands at s: the cells with y < s are under it.
Two gestures. DRAG: the sea goes up or down, height by height, to any height. TAP: Ione walks to a place she can reach.
IONE is alive only out of the water: covered (her y < s) she is stone and cannot walk. She walks to the column beside her
on the same height, or one step up or down; under her feet she needs stone, a raft or the hand.
A RAFT floats on top of the water (its cell is the highest one under the sea, so whoever stands on it is dry), stops under
whatever is over it (and over her, if she is on it), and when the sea leaves it, it lies on what is beneath it.
THE HAND lives only under the water; out of it, it is stone where the water left it. Under it, it comes to Ione's feet: to
the open water nearest the place right under her (it swims through open water only; it stays if nowhere is nearer). When
she stands on it and the water covers her, it lifts her, as high as the water goes: she just under the surface."""
import sys, json
from collections import deque
DIR=((0,1),(0,-1),(1,0),(-1,0))
class Board:
    def __init__(b, rows, name='', s0=None):
        b.name=name; rows=[r for r in rows if r.strip('\n')!='']; b.H=len(rows); b.W=max(len(r) for r in rows); b.rows=rows
        b.solid=set(); b.rx=[]; ry=[]; hand=None; b.goal=None; ione=None
        for j,r in enumerate(rows):
            y=b.H-1-j
            for x,c in enumerate(r):
                if c=='#': b.solid.add((x,y))
                elif c=='I': ione=(x,y)
                elif c=='G': b.goal=(x,y)
                elif c=='H': hand=(x,y)
                elif c=='R': b.rx.append(x); ry.append(y)
        b.start=(s0 if s0 is not None else 0, ione, hand, tuple(ry))
    # what holds her up at (x,y)?
    def free(b,c,hand,rafts):
        x,y=c
        return 0<=x<b.W and 0<=y<b.H and c not in b.solid and c!=hand and not any(b.rx[i]==x and r==y for i,r in enumerate(rafts))
    def sup(b,c,hand,rafts):
        x,y=c; u=(x,y-1)
        return u in b.solid or u==hand or any(b.rx[i]==x and r==y-1 for i,r in enumerate(rafts))
    def reach(b,hand_from,s,ione,rafts):
        """cells of open water the hand can swim to"""
        seen={hand_from}; q=deque([hand_from]); occ=set((b.rx[i],r) for i,r in enumerate(rafts)); occ.add(ione)
        while q:
            x,y=q.popleft()
            for dx,dy in DIR:
                n=(x+dx,y+dy)
                if n in seen or not(0<=n[0]<b.W and 0<=n[1]<s) or n in b.solid or n in occ: continue
                seen.add(n); q.append(n)
        return seen
    def hand_goes(b,s,ione,hand,rafts):
        if hand is None or hand[1]>=s: return ione,hand
        if ione==(hand[0],hand[1]+1):
            # she stands on it: covered, she is lifted to just under the surface
            while ione[1]<s-1 and b.free((ione[0],ione[1]+1),hand,rafts): hand=ione; ione=(ione[0],ione[1]+1)
            return ione,hand
        fx,fy=ione[0],ione[1]-1
        key=lambda c:(abs(c[0]-fx)+abs(c[1]-fy), abs(c[0]-fx), -c[1], c[0])
        best=min(b.reach(hand,s,ione,rafts),key=key)
        if key(best)[0]<key(hand)[0]: hand=best
        return ione,hand
    def step(b,st,up):
        s,ione,hand,rafts=st
        if up:
            if s>=b.H: return st
            s+=1; rafts=list(rafts)
            for i in sorted(range(len(rafts)),key=lambda i:-rafts[i]):
                while rafts[i]<s-1:
                    x=b.rx[i]; on=ione==(x,rafts[i]+1); top=(x,rafts[i]+(2 if on else 1))
                    if not b.free(top,hand,rafts) or (not on and top==ione): break
                    rafts[i]+=1
                    if on: ione=(x,ione[1]+1)
            ione,hand=b.hand_goes(s,ione,hand,tuple(rafts)); return (s,ione,hand,tuple(rafts))
        if s<=0: return st
        s-=1; rafts=list(rafts)
        for i in sorted(range(len(rafts)),key=lambda i:rafts[i]):
            while rafts[i]>max(s-1,0):
                x=b.rx[i]; on=ione==(x,rafts[i]+1)
                if not b.free((x,rafts[i]-1),hand,rafts): break
                rafts[i]-=1
                if on: ione=(x,ione[1]-1)
        ione,hand=b.hand_goes(s,ione,hand,tuple(rafts)); return (s,ione,hand,tuple(rafts))
    def walks(b,st):
        """places she can reach on foot now -> how she goes"""
        s,ione,hand,rafts=st; out={}
        if ione[1]<s: return out
        seen={ione:None}; q=deque([ione])
        while q:
            c=q.popleft()
            for dx in (1,-1):
                for dy in (0,1,-1):
                    n=(c[0]+dx,c[1]+dy)
                    if n in seen or n[1]<s or not b.free(n,hand,rafts) or not b.sup(n,hand,rafts): continue
                    if dy==1 and not b.free((c[0],c[1]+1),hand,rafts): continue
                    if dy==-1 and not b.free((n[0],n[1]+1),hand,rafts): continue
                    seen[n]=c; q.append(n)
        return {k:v for k,v in seen.items() if k!=ione}
    def won(b,st): return st[1]==b.goal
    def moves(b,st):
        """gestures: ('S',height) and ('W',(x,y)) -> state. The first way out of a height counts whichever way the sea passes."""
        out=[]; t=st
        while t[0]<b.H: t=b.step(t,True); out.append((('S',t[0]),t))
        t=st
        while t[0]>0: t=b.step(t,False); out.append((('S',t[0]),t))
        s,_,hand,rafts=st
        for c in b.walks(st): out.append((('W',c),(s,c,hand,rafts)))
        return out
    def solve(b,limit=200000):
        """shortest ways in gestures; two drags running are one gesture only if they go the same way, so a drag after a drag
        is allowed only when it turns"""
        st=b.start; dist={st:0}; pre={st:[]}; q=deque([st]); goal=None; ends=[]
        while q:
            u=q.popleft()
            if goal is not None and dist[u]>=goal: break
            for m,v in b.moves(u):
                if v==u: continue
                if v not in dist:
                    dist[v]=dist[u]+1; pre[v]=[(u,m)]; q.append(v)
                    if b.won(v) and goal is None: goal=dist[v]
                    if b.won(v): ends.append(v)
                elif dist[v]==dist[u]+1: pre[v].append((u,m))
            if len(dist)>limit: return None
        if goal is None: return dict(n=None,states=len(dist))
        ends=[e for e in dict.fromkeys(ends) if dist[e]==goal]
        from functools import lru_cache
        cnt={}
        def ways(v):
            if v==b.start: return 1
            if v in cnt: return cnt[v]
            cnt[v]=sum(ways(u) for u,_ in pre[v]); return cnt[v]
        way=[]; v=ends[0]
        while v!=b.start: u,m=pre[v][0]; way.append((m,v)); v=u
        return dict(n=goal,ways=sum(ways(e) for e in ends),way=way[::-1],states=len(dist))
    def show(b,st):
        s,ione,hand,rafts=st; o=[]
        for y in range(b.H-1,-1,-1):
            l=''
            for x in range(b.W):
                c=(x,y)
                if c in b.solid: ch='#'
                elif c==ione: ch='I' if y>=s else 'i'
                elif c==hand: ch='H' if y>=s else 'h'
                elif any(b.rx[i]==x and r==y for i,r in enumerate(rafts)): ch='='
                elif c==b.goal: ch='G'
                else: ch='~' if y<s else '.'
                l+=ch
            o.append(l)
        return o
def film(b):
    r=b.solve()
    if not r or not r.get('n'): print(b.name,'no way',r); return r
    print(f"{b.name}: {r['n']} gestures, {r['ways']} shortest ways, {r['states']} states")
    fr=[('start',b.start)]+r['way']; cols=[b.show(s) for _,s in fr]
    for k in range(0,len(fr),9):
        print('  '.join(f"{(m if m=='start' else m[0]+str(m[1])).replace(' ','')[:b.W+2]:<{b.W+2}}" for m,_ in fr[k:k+9]))
        for j in range(b.H): print('  '.join(f"{c[j]:<{b.W+2}}" for c in cols[k:k+9]))
    return r
if __name__=='__main__':
    film(Board(["......","....G.","....##","I.....","##....","##....","##..H.","######"],'first'))
    film(Board([".......","......G",".....##","I......","##.....","##.R...","##.#...","##.#.H.","#######"],'raft and hand'))
