# her left arm, true anatomy: the CC0 body of MakeHuman / MPFB (as packed in "anny"), made a slender young woman's, only the arm kept,
# rounded once, with its bones and weights. python3.11 -I arm/build.py  -> arm/arm.npz
import bpy, numpy as np, json, gzip, sys
D='/tmp/claude-0/-home-user-game/9db9e6f7-f322-58a8-a673-ecffb8a05976/scratchpad/any/a/anny/data/mpfb2/'
O='/tmp/claude-0/-home-user-game/9db9e6f7-f322-58a8-a673-ecffb8a05976/scratchpad/wake/arm/'
V=[];F=[];g=None
for l in open(D+'3dobjs/base.obj'):
    p=l.split()
    if not p: continue
    if p[0]=='v': V.append([float(x) for x in p[1:4]])
    elif p[0]=='g': g=p[1]
    elif p[0]=='f' and g=='body': F.append([int(x.split('/')[0])-1 for x in p[1:]])
V=np.array(V)
def tgt(n,k):
    for l in gzip.open(D+'targets/'+n+'.target.gz','rt'):
        p=l.split()
        if len(p)==4 and p[0][0]!='#': V[int(p[0])]+=k*np.array([float(x) for x in p[1:]])
tgt('macrodetails/caucasian-female-young',1); tgt('macrodetails/universal-female-young-averagemuscle-averageweight',1)
for n,k in (('hands/l-hand-fingers-length-incr',.35),('hands/l-hand-fingers-diameter-decr',.35),('arms/l-lowerarm-muscle-decr',.25),('hands/measure-wrist-circ-decr',.12)): tgt(n,k)
V=np.stack([V[:,0],-V[:,2],V[:,1]],-1)          # x her left, y back, z up; decimetres
G=json.load(open(D+'mesh_metadata/basemesh_vertex_groups.json'))
def idx(n): return np.concatenate([np.arange(a,b+1) for a,b in G[n]]) if isinstance(G[n][0],list) else np.array(G[n])
R=json.load(open(D+'rigs/standard/rig.default.json')); Wt=json.load(open(D+'rigs/standard/weights.default.json'))['weights']
def pt(j): return V[idx(j['cube_name'])].mean(0) if j['strategy']=='CUBE' else V[j['vertex_indices']].mean(0)
bones=['upperarm01.L','upperarm02.L','lowerarm01.L','lowerarm02.L','wrist.L','metacarpal1.L','metacarpal2.L','metacarpal3.L','metacarpal4.L']+[f'finger{i}-{j}.L' for i in range(1,6) for j in range(1,4)]
head=np.array([pt(R[b]['head']) for b in bones]); tail=np.array([pt(R[b]['tail']) for b in bones]); par=[bones.index(R[b]['parent']) if R[b]['parent'] in bones else -1 for b in bones]
W=np.zeros((len(V),len(bones)+1))
for i,b in enumerate(bones):
    for v,k in Wt[b]: W[int(v),i]=k
for b in Wt:
    if b not in bones:
        for v,k in Wt[b]: W[int(v),-1]+=k
nb=13380; keep=np.zeros(len(V),bool); keep[:nb]=W[:nb,:-1].sum(1)>.35*np.maximum(W[:nb].sum(1),1e-6)
F=[f for f in F if all(keep[v] for v in f)]; used=np.unique(np.concatenate([np.array(f) for f in F])); mp=-np.ones(len(V),int); mp[used]=np.arange(len(used))
W=W[used][:,:-1]; W/=np.maximum(W.sum(1,keepdims=True),1e-9); P=V[used]; F=[[int(mp[v]) for v in f] for f in F]; print('arm',len(P),len(F),'length',np.linalg.norm(head[2]-head[0]),np.linalg.norm(head[4]-head[2]),'hand',np.linalg.norm(tail[11+3]-head[4]))
bpy.ops.wm.read_factory_settings(use_empty=True); me=bpy.data.meshes.new('a'); me.from_pydata(P.tolist(),[],F); ob=bpy.data.objects.new('a',me); bpy.context.scene.collection.objects.link(ob); bpy.context.view_layer.objects.active=ob
for i in range(len(bones)):
    q=ob.vertex_groups.new(name=bones[i])
    for v in np.where(W[:,i]>0)[0]: q.add([int(v)],float(W[v,i]),'REPLACE')
def level(n):
    m=ob.modifiers.new('s','SUBSURF'); m.levels=n; m.render_levels=n; dg=bpy.context.evaluated_depsgraph_get(); e=ob.evaluated_get(dg); M=e.to_mesh(preserve_all_data_layers=True,depsgraph=dg)
    co=np.zeros(len(M.vertices)*3); M.vertices.foreach_get('co',co); co=co.reshape(-1,3); w=np.zeros((len(co),len(bones)))
    for v in M.vertices:
        for x in v.groups: w[v.index,x.group]=x.weight
    q=np.array([list(p.vertices) for p in M.polygons if len(p.vertices)==4]); e.to_mesh_clear(); ob.modifiers.remove(m); w/=np.maximum(w.sum(1,keepdims=True),1e-9); return co,q,w
for n in (1,2): co,q,w=level(n); print('level',n,len(co),len(q)); np.savez(O+f'arm{n}.npz',v=co,f=q,w=w,head=head,tail=tail,par=np.array(par),names=np.array(bones))
