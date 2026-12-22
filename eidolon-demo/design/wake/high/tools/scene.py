# her from the first camera, from above: python3.11 -I o/scene.py <marble|alive|mirror> <out.png> <width> <samples> key=value
import bpy, sys, math, os, numpy as np, cv2
from mathutils import Vector
D='/tmp/claude-0/-home-user-game/9db9e6f7-f322-58a8-a673-ecffb8a05976/scratchpad/wake/o/'; a=sys.argv; what,out,RW,SPP=a[1],a[2],int(a[3]),int(a[4]); P=dict(sun=2.6,fill=.78,her=0,yaw=0.,pit=26.,px=640.,py=1172.); P.update({k:float(v) for k,v in (s.split('=') for s in a[5:])}); S=.01
Z=np.load(D+'Z.npz'); z,m,h0,TH=Z['z'].astype(np.float64),Z['m'],float(Z['h0']),float(Z['TH']); H,W=m.shape; K=1536/W; ALIVE=what=='alive'; MIR=what=='mirror'
c,s=math.cos(TH),math.sin(TH)
def world(x,y,zz): Y=1376-y; X=x-768; up=Y*c+zz*s-h0; fw=zz*c-Y*s; return np.stack([X*S,-fw*S,(up*(-1 if MIR else 1))*S],-1)
bpy.ops.wm.read_factory_settings(use_empty=True); sc=bpy.context.scene
m=cv2.erode(m.astype(np.uint8),np.ones((3,3),np.uint8))>0; i=-np.ones((H,W),np.int64); i[m]=np.arange(m.sum()); q=m[:-1,:-1]&m[1:,:-1]&m[:-1,1:]&m[1:,1:]; r,cc=np.where(q); F=np.stack([i[r,cc],i[r+1,cc],i[r+1,cc+1],i[r,cc+1]],-1)
yy,xx=np.mgrid[0:H,0:W]; v=np.stack([(xx[m]+.5)*K,(yy[m]+.5)*K,z[m]],-1)
Q=np.zeros((H+1,W+1),bool); Q[1:H,1:W]=q; e=[]
for (dy,dx,p,t) in ((-1,0,(0,1),(0,0)),(1,0,(1,0),(1,1)),(0,-1,(0,0),(1,0)),(0,1,(1,1),(0,1))):
    k=~Q[r+1+dy,cc+1+dx]; e.append(np.stack([i[r[k]+p[0],cc[k]+p[1]],i[r[k]+t[0],cc[k]+t[1]]],-1))
e=np.concatenate(e); n0=len(v); A=np.concatenate([e,e[:,::-1]]); cnt=np.bincount(A[:,0],minlength=n0).astype(float); kk=cnt>0
for _ in range(24):                                 # her outline drawn in one smooth line
    for cx in (0,1): t=np.bincount(A[:,0],weights=v[A[:,1],cx],minlength=n0); v[kk,cx]=.5*v[kk,cx]+.5*t[kk]/cnt[kk]
u=np.unique(e); mp=-np.ones(n0,np.int64); mp[u]=np.arange(len(u))+n0; vb=v[u]+[0,0,-420]; V=np.concatenate([v,vb]); F=np.concatenate([F,np.stack([e[:,1],e[:,0],mp[e[:,0]],mp[e[:,1]]],-1)]); uv=np.stack([V[:,0]/1536,1-V[:,1]/2752],-1)
if MIR: F=F[:,::-1]
me=bpy.data.meshes.new('b'); P3=world(*V.T); me.vertices.add(len(P3)); me.vertices.foreach_set('co',P3.astype(np.float32).ravel()); me.loops.add(F.size); me.loops.foreach_set('vertex_index',F.astype(np.int32).ravel()); me.polygons.add(len(F)); me.polygons.foreach_set('loop_start',np.arange(0,F.size,4,dtype=np.int32)); me.polygons.foreach_set('use_smooth',np.ones(len(F),bool)); l=me.uv_layers.new(name='u'); l.data.foreach_set('uv',uv.astype(np.float32)[F.ravel()].ravel()); me.update(calc_edges=True); ob=bpy.data.objects.new('b',me); sc.collection.objects.link(ob)
mt=bpy.data.materials.new('m'); mt.use_nodes=True; N,L=mt.node_tree.nodes,mt.node_tree.links; b=N['Principled BSDF']; t=N.new('ShaderNodeTexImage'); t.image=bpy.data.images.load(D+('tex_a.png' if ALIVE else 'tex_s.png')); t.interpolation='Cubic'; t.extension='EXTEND'; L.new(t.outputs[0],b.inputs['Base Color'])
if ALIVE: b.inputs['Roughness'].default_value=.62; b.inputs['Specular IOR Level'].default_value=.3; b.inputs['Subsurface Weight'].default_value=.18; b.inputs['Subsurface Radius'].default_value=(.5,.2,.1); b.inputs['Subsurface Scale'].default_value=.4; b.inputs['Sheen Weight'].default_value=.2
else: b.inputs['Roughness'].default_value=.30; b.inputs['Specular IOR Level'].default_value=.45; b.inputs['Subsurface Weight'].default_value=.30; b.inputs['Subsurface Radius'].default_value=(.50,.36,.30); b.inputs['Subsurface Scale'].default_value=.30; b.inputs['Coat Weight'].default_value=.18; b.inputs['Coat Roughness'].default_value=.16
tp=N.new('ShaderNodeTexImage'); tp.image=bpy.data.images.load(D+('paint_a.png' if ALIVE else 'paint_s.png')); tp.interpolation='Cubic'; tp.extension='EXTEND'; em=N.new('ShaderNodeEmission'); em.inputs[1].default_value=P.get('pk',1.0); L.new(tp.outputs[0],em.inputs[0]); ms_=N.new('ShaderNodeMixShader'); ms_.inputs[0].default_value=P.get('true',.42); L.new(em.outputs[0],ms_.inputs[1]); L.new(b.outputs[0],ms_.inputs[2]); L.new(ms_.outputs[0],N['Material Output'].inputs[0])
me.materials.append(mt)
if P['her']:
    bpy.ops.import_scene.gltf(filepath='/home/user/game/eidolon-demo/hero_models/ione4r.glb'); ar=next(o for o in sc.objects if o.type=='ARMATURE'); ms=[o for o in sc.objects if o.type=='MESH' and o.find_armature()==ar]; hb=max(ms,key=lambda q:len(q.data.polygons))
    for o in ms: o.hide_render=o!=hb
    mh=bpy.data.materials.new('h'); mh.use_nodes=True; n_,l_=mh.node_tree.nodes,mh.node_tree.links; bh=n_['Principled BSDF']; ca=n_.new('ShaderNodeVertexColor'); ca.layer_name=hb.data.color_attributes[0].name; mx=n_.new('ShaderNodeMix'); mx.data_type='RGBA'; mx.inputs[6].default_value=(.86,.62,.48,1); mx.inputs[7].default_value=(.46,.085,.04,1); cl=n_.new('ShaderNodeMapRange'); cl.inputs[1].default_value=.4; cl.inputs[2].default_value=.6; l_.new(ca.outputs['Alpha'],cl.inputs[0]); l_.new(cl.outputs[0],mx.inputs[0]); l_.new(mx.outputs[2],bh.inputs['Base Color']); bh.inputs['Roughness'].default_value=.6; hb.data.materials.clear(); hb.data.materials.append(mh)
    for p in hb.data.polygons: p.use_smooth=True
    act={x.name:x for x in bpy.data.actions}['idle']; ar.animation_data_create(); ar.animation_data.action=act
    try: ar.animation_data.action_slot=act.slots[0]
    except Exception: pass
    sc.frame_set(0); pv=bpy.data.objects.new('pv',None); sc.collection.objects.link(pv); ar.parent=pv; x,y=P['px'],P['py']; zz=float(z[int(y/K),int(x/K)]); w=world(np.array(x),np.array(y),np.array(zz)); pv.location=Vector([float(q) for q in w]); kz=P.get('size',1.5)/.93; pv.scale=(kz,kz,-kz if MIR else kz); pv.rotation_euler=(0,0,math.radians(P.get('hy',300)))
def sun(col,e,ang,d): l=bpy.data.lights.new('s','SUN'); l.energy=e; l.angle=ang; l.color=col; o=bpy.data.objects.new('s',l); sc.collection.objects.link(o); d=Vector(d); d.z*=(-1 if MIR else 1); o.rotation_euler=d.to_track_quat('-Z','Y').to_euler()
sun((1,.84,.70),P['sun'],.14,(-.86,.02,-.44)); sun((.93,.90,1),P['sun']*.10,.9,(.35,.75,-.55))
w=bpy.data.worlds.new('w'); sc.world=w; w.use_nodes=True; N,L=w.node_tree.nodes,w.node_tree.links; bg=N['Background']; tc=N.new('ShaderNodeTexCoord'); sp=N.new('ShaderNodeSeparateXYZ'); L.new(tc.outputs['Generated'],sp.inputs[0]); mp=N.new('ShaderNodeMapRange'); mp.inputs[1].default_value=1 if MIR else -1; mp.inputs[2].default_value=-1 if MIR else 1; L.new(sp.outputs[2],mp.inputs[0]); cr=N.new('ShaderNodeValToRGB'); L.new(mp.outputs[0],cr.inputs[0]); L.new(cr.outputs[0],bg.inputs[0]); el=cr.color_ramp.elements; el[0].color=(.34,.33,.60,1); el[1].color=(.62,.68,.95,1); x=el.new(.52); x.color=(.70,.62,.80,1); bg.inputs[1].default_value=P['fill']
cm=bpy.data.cameras.new('c'); co=bpy.data.objects.new('c',cm); sc.collection.objects.link(co); sc.camera=co; cm.type='ORTHO'; cm.sensor_fit='VERTICAL'; cm.ortho_scale=2752*S; cm.clip_end=2000
# the eye may go a little round her: about the middle of her body
pt=math.radians(P['pit']); yw=math.radians(P['yaw']); mid=Vector([float(q) for q in world(np.array(768.),np.array(1376.),np.array(-330.))])
if MIR: mid.z=-mid.z
f=Vector((-math.sin(yw)*math.cos(pt),math.cos(yw)*math.cos(pt),-math.sin(pt))); co.location=mid-f*600; co.rotation_euler=(math.pi/2-pt,0,yw)
TALL=5200
if MIR: up_=co.rotation_euler.to_matrix()@Vector((0,1,0)); co.location-=up_*((TALL-2752)/2*S); cm.ortho_scale=TALL*S
R=sc.render; R.engine='CYCLES'; sc.cycles.device='CPU'; sc.cycles.samples=SPP; sc.cycles.use_denoising=True; sc.cycles.max_bounces=5; sc.cycles.use_adaptive_sampling=True; sc.cycles.adaptive_threshold=.03; R.film_transparent=True; R.resolution_x=RW; R.resolution_y=round(RW*(TALL if MIR else 2752)/1536); sc.view_settings.view_transform='Standard'; R.image_settings.color_mode='RGBA'; R.image_settings.color_depth='16'; R.filepath=os.path.abspath(out); R.threads_mode='FIXED'; R.threads=4
bpy.ops.render.render(write_still=True)
