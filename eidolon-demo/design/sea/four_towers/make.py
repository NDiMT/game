"""Writes tower.json (five trials + the whole space), whole.json (one board, one sea) and game.json (the form eidolon-sea/tower.gd reads). python3 make.py"""
import json
from logic import *
from texts import TX
h=H; X=lambda a,y,b:[round(a,2),round(y,2),round(b,2)]
R=0.55                                                     # half a deck: every raft and lift is 1.1 x 1.1
AT={'door1':(-3,3),'raft1':(-1.5,3),'step1':(.5,3),'door2':(3,3),'raft2':(3,1.5),'walk2a':(3,0),'walk2b':(0,-3),'lift2':(-1.5,-3),'door3':(-3,-3),
    'raft3':(-3,-1.5),'ledge3':(-3,0),'upper3':(-3,0),'lift3':(-3,1.5),'door4':(-3,3),'court4':(-1.5,3),'foot4':(0,3),'niche4':(0,1.6),'lift4':(1.5,3),'float4':(1.5,-3.2),'door5':(3,3),
    'lift5':(3,1.5),'landing5':(3,0),'balcony5':(1.65,1.5),'crown5':(-.6,2.85),'raft5':(-.6,1.35),'gate':(-.6,-1.15)}
FLOOR={'door1':'floor of the round house on the left front tower, 1.0','step1':'stone landing on the front wall, 4.8','door2':'round house in the right front tower, 6.0','walk2a':'walk on the right wall, 12.3','walk2b':'walk on the back wall under the apse, 12.3',
    'door3':'round house on the left back tower, 9.0','ledge3':'ledge before the stair hall, 11.8','upper3':'edge of the upper gap, above the ledge, 14.4','door4':'round house on the left front tower, 14.4','court4':'front walk, 14.4','foot4':'front walk behind the bronze gate, 14.4',
    'niche4':'arched niche in the front wall, 14.4','door5':'round house in the right front tower, 17.6','landing5':'walk on the right wall, 17.6','balcony5':'head of the stair, the window behind the lift, 20.0','crown5':'crown walk, level with the rim of the crown basin, 22.1','gate':'floor of the shining gate on its round pier, 23.3'}
# ---- the ways: the points between the two ends (each: x, y, z, on what); 'ruined' = [first, last] of the stretches that are a ruin (0 = from a to the first point); 'hop' = the stretch that is a step over a gap
y=h; WAY={
 ('door1','raft1'):([(-2.22,1.0,3,'sill of door 1')],None,1),
 ('raft1','step1'):([(-.9,4.8,3,'edge of the raft'),(.25,4.8,3,'end of the broken bridge')],[1,1],None),
 ('step1','door2'):([(.8,4.8,3,'foot of the front stair'),(2.2,6.0,3,'head of the front stair')],None,None),
 ('door2','raft2'):([(3,6.0,2.22,'sill of door 2')],None,1),
 ('raft2','walk2a'):([(3,12.3,.55,'edge of the walk')],None,0),
 ('walk2a','walk2b'):([(3,12.3,-.55,'edge of the walk'),(3,12.3,-2.25,'top of the right back tower'),(3,12.3,-3,'middle of the tower top'),(2.25,12.3,-3,'edge of the tower top'),(.55,12.3,-3,'edge of the back walk')],[1,3],None),
 ('walk2b','lift2'):([(-.55,12.3,-3,'edge of the back walk')],None,1),
 ('lift2','door3'):([(-2.22,9.0,-3,'sill of door 3')],None,0),
 ('door3','raft3'):([(-3,9.0,-2.22,'sill of door 3, inside the basin wall')],None,1),
 ('raft3','ledge3'):([(-3,11.8,-.55,'edge of the ledge')],None,0),
 ('ledge3','lift3'):([(-3,11.8,.55,'edge of the ledge')],None,1),
 ('ledge3','upper3'):([(-2.2,11.8,.3,'threshold of the stair hall'),(-1.7,11.8,.3,'floor of the hall'),(-1.7,11.8,.15,'foot of the first flight'),(-1.7,13.1,-1.4,'head of the first flight'),(-1.7,13.1,-1.7,'turn of the stair'),(-.7,13.1,-1.7,'turn of the stair'),(-.7,13.1,-1.4,'foot of the second flight'),(-.7,14.4,.15,'head of the second flight'),(-.7,14.4,.35,'upper floor of the hall'),(-1.7,14.4,.35,'upper floor of the hall'),(-2.2,14.4,.3,'threshold above')],None,None),
 ('upper3','lift3'):([(-3,14.4,.55,'edge of the gap')],None,1),
 ('lift3','door4'):([(-3,14.4,2.22,'sill of door 4')],None,0),
 ('door4','court4'):([(-2.2,14.4,3,'sill of door 4')],None,None),
 ('court4','foot4'):([(-.95,14.4,3,'before the bronze gate'),(-.55,14.4,3,'behind the bronze gate')],None,None),
 ('foot4','niche4'):([(0,14.4,2.2,'threshold of the niche')],None,None),
 ('foot4','lift4'):([(.55,14.4,3,'edge of the front walk')],None,1),
 ('lift4','door5'):([(2.22,17.6,3,'sill of door 5')],None,0),
 ('door5','lift5'):([(3,17.6,2.22,'sill of door 5')],None,1),
 ('lift5','landing5'):([(3,17.6,.55,'edge of the walk')],None,0),
 ('landing5','balcony5'):([(3,17.6,-1.75,'end of the walk'),(1.65,17.6,-1.75,'foot of the arcade stair'),(1.65,17.6,-1.65,'first step'),(1.65,20.0,1.05,'head of the arcade stair')],None,None),
 ('balcony5','lift5'):([(2.2,20.0,1.5,'sill of the window')],None,1),
 ('lift5','crown5'):([(3,22.1,2.22,'top of the right front tower'),(3,22.1,2.95,'top of the right front tower'),(2.3,22.1,2.9,'crown walk')],None,0),
 ('crown5','raft5'):([(-.6,22.1,2.05,'rim of the crown basin')],None,1),
 ('raft5','gate'):([(-.6,23.0,.75,'edge of the raft'),(-.6,23.0,-.25,'end of the broken bridge'),(-.6,23.3,-.42,'step of the gate')],[1,1],None)}
RECT={'U':[-4.3,-2.2,-2.2,-.75],'V':[-2.0,-4.2,2.0,-2.2],'X':[-2.0,-2.0,.85,2.0]}
box=lambda n,x0,x1,y0,y1,z0,z1,part,**k:dict(name=n,kind='box',x=[x0,x1],y=[y0,y1],z=[z0,z1],part=part,**k)
cyl=lambda n,x,z,r,y0,y1,part,kind='cylinder',**k:dict(name=n,kind=kind,at=[x,z],r=r,y=[y0,y1],part=part,**k)
def house(n,x,z,y0,part='door'): return cyl(n,x,z,.8,y0,y0+2.3,part,'tube',r_in=.64,openings=[dict(bearing=b,width=.86,height=1.95) for b in (0,90,180,270)])
def stair(n,x0,x1,y0,y1,z0,z1,steps,axis,solid,part='stair'):    # rises from (z0 or x0) to (z1 or x1)
    out=[]
    for i in range(steps):
        a,b=i/steps,(i+1)/steps; yt=y0+(y1-y0)*(i+1)/steps; yb=y0 if solid else yt-.32
        if axis=='z': q=sorted([z0+(z1-z0)*a,z0+(z1-z0)*b]); out.append(box('%s step %d'%(n,i+1),x0,x1,round(yb,3),round(yt,3),round(q[0],3),round(q[1],3),part))
        else: q=sorted([x0+(x1-x0)*a,x0+(x1-x0)*b]); out.append(box('%s step %d'%(n,i+1),round(q[0],3),round(q[1],3),round(yb,3),round(yt,3),z0,z1,part))
    return out
CORE=2.2
VOIDS=[box('stair hall (open to the left through one wide arcade)',-2.2,-.2,11.8,16.6,-2.0,.6,'void'),box('niche 4',-.5,.5,14.4,16.5,1.1,2.2,'void'),
       box('stair arcade (open to the right)',1.05,2.2,17.6,22.1,-2.1,2.1,'void'),box('crown basin X',-2.0,.85,17.6,22.1,-2.0,2.0,'void')]
M=[cyl('foot, a broad round step (stands on rocks)',0,0,4.9,-9,-1.9,'base'),box('second step',-2.35,2.35,-1.9,-.9,-2.35,2.35,'base'),
   dict(box('core',-CORE,CORE,-.9,22.1,-CORE,CORE,'core'),voids=VOIDS),
   # four round towers at the corners, each to another height: they climb round with her
   cyl('left front tower, foot',-3,3,.8,-1.9,1.0,'tower'),house('door 1',-3,3,1.0),cyl('left front tower, shaft',-3,3,.8,3.3,14.4,'tower'),house('door 4',-3,3,14.4),cyl('left front tower, roof',-3,3,.85,16.7,18.5,'roof','cone'),
   cyl('right front tower, foot',3,3,.8,-1.9,6.0,'tower'),house('door 2',3,3,6.0),cyl('right front tower, shaft',3,3,.8,8.3,17.6,'tower'),house('door 5',3,3,17.6),cyl('right front tower, head (its top is part of the crown walk)',3,3,.8,19.9,22.1,'tower'),
   cyl('left back tower, shaft',-3,-3,.8,-1.9,9.0,'tower'),house('door 3',-3,-3,9.0),cyl('left back tower, roof',-3,-3,.85,11.3,13.1,'roof','cone'),
   cyl('right back tower (its flat top is part of the high walk)',3,-3,.8,-1.9,12.3,'tower'),
   # front
   box('landing step1',.25,.8,4.5,4.8,2.2,3.5,'walk'),*stair('front stair',.8,2.24,4.8,6.0,2.2,3.5,6,'x',False),
   box('front walk',-2.3,.55,14.1,14.4,2.2,3.55,'walk'),box('gate 4 post',-.85,-.65,14.4,18.5,2.2,2.42,'frame'),box('gate 4 post',-.85,-.65,14.4,18.5,3.42,3.6,'frame'),box('gate 4 lintel',-.85,-.65,18.3,18.5,2.2,3.6,'frame'),
   box('crown walk',-1.15,2.4,21.8,22.1,2.2,3.5,'walk'),
   # right
   box('walk2a',2.2,3.55,12.0,12.3,-.55,.55,'walk'),box('landing 5',2.2,3.55,17.3,17.6,-2.1,.55,'walk'),*stair('arcade stair',1.05,2.2,17.6,20.0,-1.65,1.05,12,'z',True),box('head of the arcade stair',1.05,2.2,17.6,20.0,1.05,2.1,'stair'),
   *[cyl('arcade column',2.1,z,.08,17.6,22.1,'column') for z in (-1.2,-.1,.86)],box('roof of the arcade',.85,2.3,22.1,22.3,-2.2,2.2,'walk'),
   # back
   box('walk2b',-.55,.55,12.0,12.3,-3.55,-2.2,'walk'),
   box('apse V, floor',-2.18,2.18,14.45,14.8,-4.38,-2.2,'basin'),box('apse V, wall',-2.18,-2.0,14.8,18.0,-4.38,-2.2,'basin'),box('apse V, wall',2.0,2.18,14.8,18.0,-4.38,-2.2,'basin'),box('apse V, wall',-2.0,2.0,14.8,18.0,-4.38,-4.2,'basin'),
   *[cyl('tall column under the apse',x,-4.2,.18,-1.9,14.45,'column') for x in (-.72,1.95)],
   # left
   box('buttress under U',-4.5,-2.2,-1.9,8.65,-2.35,-.6,'core'),box('basin U, floor',-4.5,-2.2,8.65,9.0,-2.35,-.6,'basin'),box('basin U, wall',-4.5,-4.3,9.0,10.1,-2.35,-.6,'basin'),box('basin U, wall',-4.3,-2.2,9.0,10.1,-.75,-.6,'basin'),
   box('basin U, wall beside door 3',-4.3,-3.43,9.0,10.1,-2.35,-2.2,'basin'),box('basin U, wall beside door 3',-2.57,-2.2,9.0,10.1,-2.35,-2.2,'basin'),
   box('ledge 3',-3.55,-2.2,11.5,11.8,-.55,.55,'walk'),box('upper 3',-3.55,-2.2,14.1,14.4,-.55,.55,'walk'),
   *stair('hall stair, first flight',-2.15,-1.25,11.8,13.1,.15,-1.4,7,'z',True),box('turn of the hall stair',-2.2,-.2,11.8,13.1,-2.0,-1.4,'stair'),*stair('hall stair, second flight',-1.15,-.2,13.1,14.4,-1.4,.15,7,'z',False),box('upper floor of the hall',-2.2,-.2,14.1,14.4,.15,.6,'walk'),
   *[cyl('hall column',-2.1,z,.08,11.8,16.6,'column') for z in (-1.95,-.68)],
   # crown
   cyl('pier of the shining gate, out of the crown basin',-.6,-1.15,.85,17.6,23.3,'tower'),cyl('the shining gate',-.6,-1.15,.85,23.3,25.6,'gate','tube',r_in=.66,openings=[dict(bearing=0,width=.9,height=1.95),dict(bearing=90,width=.7,height=1.8),dict(bearing=270,width=.7,height=1.8)]),cyl('roof of the shining gate',-.6,-1.15,.95,25.6,27.4,'roof','cone'),
   cyl('crane post',.95,1.35,.07,22.3,25.3,'machine'),box('crane beam',-.05,2.5,25.3,25.45,1.28,1.42,'machine')]
RUINS=[dict(way='raft1-step1',whole_when='water 4.8 to 5.75',**{k:v for k,v in box('broken bridge 1',-.9,.25,4.6,4.8,2.5,3.5,'ruin').items()}),
   dict(way='walk2a-walk2b',whole_when='sea 12.3 to 13.25',**box('broken walk 2, right side',2.5,3.5,12.1,12.3,-2.25,-.55,'ruin')),dict(way='walk2a-walk2b',whole_when='sea 12.3 to 13.25',**box('broken walk 2, back',.55,2.25,12.1,12.3,-3.5,-2.5,'ruin')),
   dict(way='raft5-gate',whole_when='sea 23.0 to 23.95',**box('broken bridge 5',-1.05,-.15,22.8,23.0,-.32,.75,'ruin'))]
def mover_space(movers):
    side={'raft1':'front wall (z 2.2)','raft2':'right wall (x 2.2)','lift2':'back wall (z -2.2)','raft3':'inside basin U, then up the left wall (x -2.2)','lift3':'left wall (x -2.2)','float4':'inside the apse basin V','lift4':'front wall (z 2.2)','raft5':'inside the crown basin X, then free above it between two posts','lift5':'right wall (x 2.2), past the window'}
    out={}
    for m,q in movers.items():
        half=.42 if m=='float4' else R; out[m]=dict(kind=q['kind'],x=AT[m][0],z=AT[m][1],size=[2*half,.25,2*half],low=q['low'],top=q['top'],rides=m!='float4',on=side[m],
          shaft=dict(x=[round(AT[m][0]-half,2),round(AT[m][0]+half,2)],z=[round(AT[m][1]-half,2),round(AT[m][1]+half,2)],y=[round(q['low']-.25,2),round(q['top']+(2.1 if m!='float4' else .5),2)]))
        if q['kind']=='counter': out[m].update(of=q['of'])
    out['raft1']['rest']='two brackets under the deck on the wall; it leaves them when the sea passes -1.2'; out['raft2']['rest']='two brackets at 5.4'
    out['raft5']['mast']=dict(x=-1.1,z=1.35,height=4.1,note='a thin mast with a small sail at its left edge: when the basin is empty and the raft lies 4.5 m down, its top still stands just over the line of the rim, seen from every side')
    return out
CHAINS=[dict(joins=['raft2','lift2'],wheels=[[2.32,14.2,1.5],[-1.5,14.2,-2.32]],line=[[2.45,'raft2',1.5],[2.32,14.2,1.5],[2.32,14.2,-2.32],[-1.5,14.2,-2.32],[-1.5,'lift2',-2.45]],hugs='the right wall, the corner, the back wall, under the apse'),
   dict(joins=['raft3','lift3'],wheels=[[-2.32,16.8,-1.5],[-2.32,16.8,1.5]],line=[[-2.45,'raft3',-1.5],[-2.32,16.8,-1.5],[-2.32,16.8,1.5],[-2.45,'lift3',1.5]],hugs='the left wall, over the stair hall'),
   dict(joins=['float4','lift4'],wheels=[[1.5,22.55,-2.35],[1.5,22.55,2.3]],line=[[1.5,'float4',-3.2],[1.5,20.6,-3.2],[1.5,22.55,-2.35],[1.5,22.55,2.3],[1.5,'lift4',2.38]],hugs='out of the apse, up the back wall, over the roof of the arcade, down a groove in the front wall (a slot in the crown walk against the wall)',also='at 18.9 on the front wall an axle runs left from this chain to a second small wheel at x -0.75: the bronze gate hangs from it and moves with lift 4'),
   dict(joins=['raft5','lift5'],wheels=[[0.0,25.55,1.35],[2.42,25.55,1.35]],line=[[-.02,'raft5',1.35],[0.0,25.55,1.35],[2.42,25.55,1.35],[2.42,'lift5',1.35]],hugs='the crane over the crown')]
SLUICES={'U':dict(leaf=[-4.5,9.15,-1.5],pours='out of the front of basin U, 8 m down the buttress into the sea',rings=[dict(at='door3',ring=[-2.45,10.1,-2.45],how='a ring on a chain inside the door, toward the basin'),dict(at='ledge3',ring=[-2.3,13.0,-.45],how='the same chain, its upper end, on the wall by the ledge')]),
   'V':dict(leaf=[0,14.95,-4.38],pours='out of the back of the apse, 14 m into the sea, between the two tall columns',rings=[dict(at='court4',ring=[-1.5,15.6,2.3],how='a bronze wheel on the front wall'),dict(at='lift4',ring=[1.05,'lift4 + 1.2',2.35],how='a cord hanging all along the lift, within reach only of who stands on it')]),
   'X':dict(leaf=[-2.2,17.75,-1.45],pours='out of the left side, into basin U seven metres below, and over it into the sea (basin U has no more part to play then)',rings=[dict(at='landing5',ring=[2.3,18.8,.35],how='a bronze wheel on the right wall by the edge of the walk')])}
def space(b):
    pools,movers,P,ways,sl=b
    sp={'units':'metres; x right, y up, z toward the eye at bearing 0; the axis of the building is x = z = 0','bearing':'where the eye stands, seen from above: 0 at +z, 90 at +x, 180 at -z, 270 at -x; the eye at home is at 45','reach':'everything within 5.2 of the axis','size':'height -1.9 (foot) to 27.4 (roof of the gate)',
     'places':{},'ways':[],'movers':mover_space(movers),'pools':{},'doors':{},'gates':{},'chains':CHAINS,'sluices':SLUICES,'ruins':RUINS,'masses':M}
    for n,p in P.items(): sp['places'][n]=dict(x=AT[n][0],y=p.get('y','deck of '+p.get('on','')),z=AT[n][1],floor=FLOOR.get(n,'deck of '+n))
    for w in ways:
        pts,ru,hop=WAY[(w['a'],w['b'])]; sp['ways'].append(dict(a=w['a'],b=w['b'],points=[dict(x=q[0],y=q[1],z=q[2],on=q[3]) for q in pts],ruined=ru,hop=hop,**({'ruin':w['ruin']} if 'ruin' in w else {}),**({'gate':'gate4'} if 'gate' in w else {})))
    walls={'U':'stone 0.2 thick; its outer wall pierced by three small arched windows of clear glass','V':'stone 0.18 thick, a band of small round windows of clear glass','X':'the walls of the core itself; rim level with the crown walk; three tall narrow windows of clear glass on the left side'}
    for p,q in pools.items(): sp['pools'][p]=dict(rect=RECT[p],bottom=q['bottom'],rim=q['rim'],walls=walls[p],full_at_first=True,sluice=SLUICES[p]['leaf'],**({'island':'the round pier of the gate, r 0.85 at (-0.6, -1.15)'} if p=='X' else {}))
    faces={'door1':'0','door2':'45','door3':'270','door4':'270 and 0','door5':'0 and 90'}
    for n in ('door1','door2','door3','door4','door5'): sp['doors'][n]=dict(house='round, r 0.8, 2.3 high',arches=[0,90,180,270],arch=[.86,1.95],faces=faces[n],light='warm light in every arch; it holds the water out')
    sp['doors']['niche4']=dict(house='an arch in the front wall, 1.0 wide, 1.1 deep, 2.1 high',arches=[0],arch=[1.0,2.1],faces='0',light='the same light')
    sp['gates']['gate4']=dict(leaf=dict(x=[-.79,-.71],z=[2.42,3.42],height=1.9),stands_at=[-.75,14.4,2.92],between=['court4','foot4'],shut='leaf bottom at 14.4',open='leaf bottom at 16.4',moves='with lift 4, on the same chain: raised = clamp(lift4 - 15.2, 0, 2.0)',rule='open while float4 stands at 15.9 or lower')
    sp['gates']['gate']=dict(leaf=None,stands_at=[-.6,23.3,-1.15],faces='0',note='the shining gate: always open, always lit')
    return sp
SHELL=['name','bearing','seen_also']
def main():
    b=board(); pools,movers,P,ways,sl=b
    for p in pools: pools[p]['rect']=RECT[p]
    for n in P: P[n]['at']=list(AT[n])
    for m in movers: movers[m]['at']=list(AT[m])
    out=[]
    for j,t in zip(trials(),TX):
        n=t.pop('name'); j['name']=n
        for k in j['places']: j['places'][k]['at']=list(AT[k])
        for k in j['movers']: j['movers'][k]['at']=list(AT[k])
        for k in j['pools']: j['pools'][k]['rect']=RECT[k]
        j['bearing']=t['bearing']; j['solution']=t.pop('solution'); j['notes']=t; out.append(j)
    J={'name':'The House of Four Towers','about':'One building, five trials, from the sea to the shining gate. All three basins stand full when the game begins (whole.json "full"); "full" in a trial says how its basins stand when she comes out of its door. One sea for all, free over its whole range. rules.py in this folder solves it.','trials':out,'space':space(b)}
    json.dump(J,open('tower.json','w'),indent=1)
    w=whole(); w['pools'],w['movers'],w['places']=pools,movers,P; json.dump(w,open('whole.json','w'),indent=1)
    # the game's own form: one graph, points and ruined stretches in the ways, sluices in the places
    g=json.loads(json.dumps(w)); g['name']=J['name']; g['sluices_note']='sluice is in the places'
    for n,p in g.pop('sluices').items(): g['places'][n]['sluice']=p
    for x in g['ways']:
        pts,ru,hop=WAY[(x['a'],x['b'])]; x['pts']=[[q[0],q[1],q[2]] for q in pts]
        if ru: x['ruined']=ru
        if hop is not None: x['hop']=hop
    g['trials']=[{'name':j['name'],'start':j['start'],'goal':j['goal'],'sea':j['sea'][2],'full':[p for p in 'UVX' if p in j['full'] or p>max(j['full']+['T' if j is out[0] or j is out[1] else ''])],'solution':j['solution'],'bearing':j['bearing']} for j in out]
    json.dump(g,open('game.json','w'),indent=1)
if __name__=='__main__': main()
