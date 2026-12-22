# her, in real 3D: true light, true shadows, true depth. python3.11 -I scene.py <what> <out.png> <width> <samples> key=value...
import bpy, sys, math, numpy as np, os
from mathutils import Vector, Matrix
D=os.path.dirname(os.path.abspath(__file__))+'/'; a=sys.argv; what,out,RW,SPP=a[1],a[2],int(a[3]),int(a[4]); P=dict(q=1.0,hair=960.,ex=0.,ey=0.,sea=1560.,only='',key=1.); P.update({k:(float(v) if v.replace('.','',1).replace('-','',1).isdigit() else v) for k,v in (s.split('=') for s in a[5:])})
ALIVE=what=='sea'; EYE=5140.; S=.01                                    # the eye's distance, in painting pixels; a pixel is a centimetre
def W3(x,y,z): k=1-z/EYE; return np.stack([(x-768)*k*S,-z*S,(1376-y)*k*S],-1)     # from the eye, all lies as painted
bpy.ops.wm.read_factory_settings(use_empty=True); sc=bpy.context.scene
def mesh(name,v,f,uv=None,mat=None,smooth=True):
    me=bpy.data.meshes.new(name); me.vertices.add(len(v)); me.vertices.foreach_set('co',np.asarray(v,np.float32).ravel()); k=f.shape[1]; me.loops.add(f.size); me.loops.foreach_set('vertex_index',f.astype(np.int32).ravel()); me.polygons.add(len(f)); me.polygons.foreach_set('loop_start',np.arange(0,f.size,k,dtype=np.int32)); me.polygons.foreach_set('use_smooth',np.full(len(f),smooth))
    if uv is not None: l=me.uv_layers.new(name='u'); l.data.foreach_set('uv',np.asarray(uv,np.float32)[f.ravel()].ravel())
    me.update(calc_edges=True); o=bpy.data.objects.new(name,me); sc.collection.objects.link(o)
    if mat: me.materials.append(mat)
    return o
def grid(m):                       # quads of the kept pixels
    H,W=m.shape; i=-np.ones((H,W),np.int64); i[m]=np.arange(m.sum()); q=m[:-1,:-1]&m[1:,:-1]&m[:-1,1:]&m[1:,1:]; r,c=np.where(q); return i,np.stack([i[r,c],i[r+1,c],i[r+1,c+1],i[r,c+1]],-1)
def rim(m,i,v,back):               # the outline carried back, so the body has sides
    H,W=m.shape; F=[]; base=len(v); q=m[:-1,:-1]&m[1:,:-1]&m[:-1,1:]&m[1:,1:]; Q=np.zeros((H+1,W+1),bool); Q[1:H,1:W]=q
    b=set(); r,c=np.where(q)
    e=[]
    for (dy,dx,p,s) in ((-1,0,(0,1),(0,0)),(1,0,(1,0),(1,1)),(0,-1,(0,0),(1,0)),(0,1,(1,1),(0,1))):
        k=~Q[r+1+dy,c+1+dx]; e.append(np.stack([i[r[k]+p[0],c[k]+p[1]],i[r[k]+s[0],c[k]+s[1]]],-1))
    e=np.concatenate(e); u=np.unique(e); mp=-np.ones(len(v),np.int64); mp[u]=np.arange(len(u))+base; vb=back(v[u]); return np.concatenate([v,vb]),np.stack([e[:,1],e[:,0],mp[e[:,0]],mp[e[:,1]]],-1),u
def even(v,e,n=8,mv=(0,1)):
    n0=len(v); A=np.concatenate([e,e[:,::-1]]); cnt=np.bincount(A[:,0],minlength=n0).astype(float); k=cnt>0; o=v.copy()
    for _ in range(n):
        for c in mv: m=np.bincount(A[:,0],weights=o[A[:,1],c],minlength=n0); o[k,c]=.5*o[k,c]+.5*m[k]/cnt[k]
    return o
def edges(m,i):
    H,W=m.shape; q=m[:-1,:-1]&m[1:,:-1]&m[:-1,1:]&m[1:,1:]; r,c=np.where(q); Q=np.zeros((H+1,W+1),bool); Q[1:H,1:W]=q; e=[]
    for (dy,dx,p,s) in ((-1,0,(0,1),(0,0)),(1,0,(1,0),(1,1)),(0,-1,(0,0),(1,0)),(0,1,(1,1),(0,1))):
        k=~Q[r+1+dy,c+1+dx]; e.append(np.stack([i[r[k]+p[0],c[k]+p[1]],i[r[k]+s[0],c[k]+s[1]]],-1))
    return np.concatenate(e)
def img(f,cs='sRGB'): im=bpy.data.images.load(D+f); im.colorspace_settings.name=cs; return im
def M(name): m=bpy.data.materials.new(name); m.use_nodes=True; return m,m.node_tree.nodes,m.node_tree.links,m.node_tree.nodes['Principled BSDF']
def tex(N,f,cs='sRGB'): t=N.new('ShaderNodeTexImage'); t.image=img(f,cs); t.interpolation='Cubic'; t.extension='EXTEND'; return t
def marble(f):
    m,N,L,b=M('marble'); t=tex(N,f); g=N.new('ShaderNodeHueSaturation'); g.inputs['Saturation'].default_value=.9; g.inputs['Value'].default_value=.93; L.new(t.outputs[0],g.inputs['Color']); L.new(g.outputs[0],b.inputs['Base Color']); b.inputs['Roughness'].default_value=.38; b.inputs['Subsurface Weight'].default_value=.35; b.inputs['Subsurface Radius'].default_value=(.30,.20,.14); b.inputs['Subsurface Scale'].default_value=.5; b.inputs['Specular IOR Level'].default_value=.5
    n=N.new('ShaderNodeTexNoise'); n.inputs['Scale'].default_value=9; n.inputs['Detail'].default_value=6; c=N.new('ShaderNodeTexCoord'); L.new(c.outputs['Object'],n.inputs['Vector']); u=N.new('ShaderNodeBump'); u.inputs['Strength'].default_value=.10; u.inputs['Distance'].default_value=.02; L.new(n.outputs[0],u.inputs['Height']); L.new(u.outputs[0],b.inputs['Normal']); return m
def living(f,skin=False):
    m,N,L,b=M('alive'); t=tex(N,f); L.new(t.outputs[0],b.inputs['Base Color']); b.inputs['Roughness'].default_value=.55; b.inputs['Specular IOR Level'].default_value=.35; b.inputs['Subsurface Weight'].default_value=.35 if skin else .06; b.inputs['Subsurface Radius'].default_value=(.5,.18,.09); b.inputs['Subsurface Scale'].default_value=.35; b.inputs['Sheen Weight'].default_value=0 if skin else .25; return m
import cv2
# ---- the body
z=np.load(D+'t3/Z_body.npz'); Zb,mb=z['z'].astype(np.float64),z['m']; H,W=mb.shape; K=1536/W; mb=cv2.erode(mb.astype(np.uint8),np.ones((3,3),np.uint8))>0; Zb=Zb-np.median(Zb[mb])
yy,xx=np.mgrid[0:H,0:W]; x,y=(xx+.5)*K,(yy+.5)*K; i,f=grid(mb); pz=Zb[mb]; v=np.stack([x[mb],y[mb],pz],-1); v=even(v,edges(mb,i),14); v,fr,u=rim(mb,i,v,lambda p: p*[1,1,1]+[0,0,-520]); uv=np.stack([v[:,0]/1536,1-v[:,1]/2752],-1)
bm=living('t3/tex_body_a.png') if ALIVE else marble('t3/tex_body_s.png'); body=mesh('body',W3(*v.T),np.concatenate([f,fr]),uv,bm)
def zat(px,py): return float(Zb[int(py/K),int(px/K)])
ss_=lambda a,b,x: np.clip((x-a)/(b-a),0,1)**2*(3-2*np.clip((x-a)/(b-a),0,1))
# ---- the arm: its front from the painting, its back its own front turned over; bent at the elbow and the wrist
S0,E0,W0=np.array([405.,905.]),np.array([436.,1478.]),np.array([925.,1556.]); KEY=[[0,E0,W0],[.34,(436,1478),(925,1360)],[.62,(436,1478),(880,1158)],[1,(436,1478),(808,880)],[1.25,(418,1400),(588,808)],[1.5,(600,1290),(880,745)],[1.7,(760,1210),(1075,650)],[2,(866,1150),(1140,468)]]
qq=P['q']; j=0
while j<len(KEY)-2 and qq>KEY[j+1][0]: j+=1
kk=(qq-KEY[j][0])/(KEY[j+1][0]-KEY[j][0]); E1=np.array(KEY[j][1])*(1-kk)+np.array(KEY[j+1][1])*kk; W1=np.array(KEY[j][2])*(1-kk)+np.array(KEY[j+1][2])*kk
zs=zat(470,930)+30; zS,zE,zW=zs,zs+130+130*min(qq,1),zs+330+110*min(qq,1)
def bone(p,p0,p1,q0,q1,w):
    d=p1-p0; l=np.hypot(*d); u=d/l; e=q1-q0; g=np.hypot(*e); s=e/g; r=p-p0; t=r@u; c=r@np.array([-u[1],u[0]]); return q0+np.outer(t*g/l,s)+np.outer(c*w,np.array([-s[1],s[0]])),t/l
ss=lambda a,b,x: np.clip((x-a)/(b-a),0,1)**2*(3-2*np.clip((x-a)/(b-a),0,1))
def skin(v):                       # v: painted x, y and height over the arm's own middle
    p=v[:,:2]; U,tu=bone(p,S0,E0,S0,E1,1.); F,tf=bone(p,E0,W0,E1,W1,1.); Hh=p-W0+W1; du=(E0-S0)/np.hypot(*(E0-S0)); df=(W0-E0)/np.hypot(*(W0-E0)); bis=(df+du); bis/=np.hypot(*bis)
    we=ss(-75,75,(p-E0)@bis); ww=ss(-55,45,(p-W0)@df); xy=U*(1-we)[:,None]+(F*(1-ww)[:,None]+Hh*ww[:,None])*we[:,None]
    zc=(zS+(zE-zS)*np.clip(tu,-.1,1))*(1-we)+((zE+(zW-zE)*np.clip(tf,0,1))*(1-ww)+zW*ww)*we; return np.c_[xy,zc+v[:,2]]
A=np.load(D+'t3/Z_arm.npz'); Za,ma=A['z'].astype(np.float64),A['m']; ha,wa=ma.shape; ka=1060/wa; ma=cv2.erode(ma.astype(np.uint8),np.ones((3,3),np.uint8))>0; dt=cv2.distanceTransform(ma.astype(np.uint8),cv2.DIST_L2,5)*ka
# height over the outline: the outline's own height, carried in, taken away
b0=ma&(dt<ka*2.5); d_,lb=cv2.distanceTransformWithLabels((~b0).astype(np.uint8),cv2.DIST_L2,5,labelType=cv2.DIST_LABEL_PIXEL); lv=np.zeros(lb.max()+1); lv[lb[b0]]=Za[b0]; base=cv2.GaussianBlur(lv[lb].astype(np.float32),(0,0),38/ka); up=np.maximum(Za-base,0); up=np.where(ma,up,0); up=np.minimum(up,np.sqrt(np.maximum(dt,0)*260)); fl=np.sqrt(np.maximum(dt,0)*70); bl=lambda q,s: cv2.GaussianBlur(np.where(ma,q,0).astype(np.float32),(0,0),s)/np.maximum(cv2.GaussianBlur(ma.astype(np.float32),(0,0),s),.05); fl=np.minimum(bl(fl,9/ka),np.sqrt(np.maximum(dt,0)*150)); up=np.where(ma,np.sqrt(up**2*.92+fl**2*.55),0); wd=ss_(6,60,dt); up=np.where(ma,bl(up,3.2/ka)*(1-wd)+bl(up,7/ka)*wd,0); up=np.minimum(up,np.sqrt(np.maximum(dt,0)*300)); 
ya,xa=np.mgrid[0:ha,0:wa]; ax,ay=260+(xa+.5)*ka,780+(ya+.5)*ka; ia,fa=grid(ma); va=np.stack([ax[ma],ay[ma],up[ma]],-1); va=even(va,edges(ma,ia),10); vb=va*[1,1,-.85]; n=len(va)
uva=np.stack([va[:,0]/1536,1-va[:,1]/2752],-1); V=np.concatenate([va,vb]); Fb=fa[:,::-1]+n; _,fr,_=rim(ma,ia,va,lambda p:p); 
q_=ma[:-1,:-1]&ma[1:,:-1]&ma[:-1,1:]&ma[1:,1:]
e=[]; r,c=np.where(q_); Q=np.zeros((ha+1,wa+1),bool); Q[1:ha,1:wa]=q_
for (dy,dx,p,s) in ((-1,0,(0,1),(0,0)),(1,0,(1,0),(1,1)),(0,-1,(0,0),(1,0)),(0,1,(1,1),(0,1))):
    k=~Q[r+1+dy,c+1+dx]; e.append(np.stack([ia[r[k]+p[0],c[k]+p[1]],ia[r[k]+s[0],c[k]+s[1]]],-1))
e=np.concatenate(e); Fs=np.stack([e[:,1],e[:,0],e[:,0]+n,e[:,1]+n],-1); PV=skin(V)
am=living('t3/tex_whole_a.png',True) if ALIVE else marble('t3/tex_whole_s.png'); arm=mesh('arm',W3(*PV.T),np.concatenate([fa,Fb,Fs]),np.concatenate([uva,uva]),am)
# ---- the lock of hair: strands wound together along its line
def lock():
    L_=dict(x=905.,y=735.,len=724.); N=240; st=L_['len']/N; x,y=L_['x'],L_['y']; h=P['hair']; hang=h>=1448; bend=h-y-34; c=[]
    for k in range(N+1):
        l=k*st; th=0 if hang else math.pi/2*float(ss(bend-165,bend+165,l)); f=max(0,l-bend-120); th+=(.05*math.sin(l*.008+.6)*float(ss(150,600,l)) if hang else .16*math.sin(f*.014+.3)*float(ss(0,160,f))); c.append((x,y,th)); x+=math.sin(th)*st; y+=math.cos(th)*st
    c=np.array(c); q=np.load(D+'t3/Z_lock.npz'); u_,m=cv2.resize(q['up'],None,fx=.5,fy=.5,interpolation=cv2.INTER_AREA).astype(np.float64),q['m'][::2,::2]; m=cv2.erode(m.astype(np.uint8),np.ones((3,3),np.uint8))>0; hh,ww=m.shape; R_,C_=np.mgrid[0:hh,0:ww]; lx=np.arange(N+1)*st; o=(C_+.5-ww/2)*1.12; f=lambda k: np.interp(R_+.5,lx,c[:,k]); X,Y,T=f(0),f(1),f(2)
    z0=zat(850,800)+80; px,py=X+np.cos(T)*o,Y-np.sin(T)*o; zz=z0+R_*.06; i,f1=grid(m); v1=np.stack([px[m],py[m],(zz+u_*1.7)[m]],-1); v1=even(v1,edges(m,i),6); v2=np.c_[v1[:,:2],(zz-u_*1.1)[m]]; n=len(v1); uv=np.stack([(C_[m]+.5)/ww,1-(R_[m]+.5)/hh],-1)
    q_=m[:-1,:-1]&m[1:,:-1]&m[:-1,1:]&m[1:,1:]; r,cc=np.where(q_); Q=np.zeros((hh+1,ww+1),bool); Q[1:hh,1:ww]=q_; e=[]
    for (dy,dx,p,s_) in ((-1,0,(0,1),(0,0)),(1,0,(1,0),(1,1)),(0,-1,(0,0),(1,0)),(0,1,(1,1),(0,1))):
        k=~Q[r+1+dy,cc+1+dx]; e.append(np.stack([i[r[k]+p[0],cc[k]+p[1]],i[r[k]+s_[0],cc[k]+s_[1]]],-1))
    e=np.concatenate(e)
    if ALIVE:
        ml,Nn,Ln,bs=M('hair'); t=tex(Nn,'t3/tex_lock_a.png'); Ln.new(t.outputs[0],bs.inputs['Base Color']); bs.inputs['Roughness'].default_value=.36; bs.inputs['Specular IOR Level'].default_value=.6
    else: ml=marble('t3/tex_lock_s.png')
    return mesh('lock',W3(*np.concatenate([v1,v2]).T),np.concatenate([f1,f1[:,::-1]+n,np.stack([e[:,1],e[:,0],e[:,0]+n,e[:,1]+n],-1)]),np.concatenate([uv,uv]),ml)
if P.get('lock',1): lock()
# ---- the small one
PALM=np.array([W1[0]+195,W1[1]+36]); 
if P.get('her',1):
    bpy.ops.import_scene.gltf(filepath='/home/user/game/eidolon-demo/hero_models/ione4r.glb'); ar=next(o for o in sc.objects if o.type=='ARMATURE'); ms=[o for o in sc.objects if o.type=='MESH' and o.parent==ar or (o.type=='MESH' and o.find_armature()==ar)]; hb=max(ms,key=lambda m:len(m.data.polygons))
    for o in ms:
        if o!=hb: o.hide_render=True
    m,N,L,b=M('her'); ca=N.new('ShaderNodeVertexColor'); ca.layer_name=hb.data.color_attributes[0].name; mx=N.new('ShaderNodeMix'); mx.data_type='RGBA'; mx.inputs[6].default_value=(.80,.50,.36,1); mx.inputs[7].default_value=(.42,.075,.03,1); cl=N.new('ShaderNodeMapRange'); cl.inputs[1].default_value=.4; cl.inputs[2].default_value=.6; L.new(ca.outputs['Alpha'],cl.inputs[0]); L.new(cl.outputs[0],mx.inputs[0]); L.new(mx.outputs[2],b.inputs['Base Color']); b.inputs['Roughness'].default_value=.6; b.inputs['Subsurface Weight'].default_value=.2; b.inputs['Subsurface Radius'].default_value=(.05,.02,.01); hb.data.materials.clear(); hb.data.materials.append(m)
    for p in hb.data.polygons: p.use_smooth=True
    act={x.name:x for x in bpy.data.actions}[P.get('clip','idle')]; ar.animation_data_create(); ar.animation_data.action=act
    try: ar.animation_data.action_slot=act.slots[0]
    except Exception: pass
    sc.frame_set(int(P.get('fr',0))); pv=bpy.data.objects.new('pv',None); sc.collection.objects.link(pv); ar.parent=pv; kz=P.get('size',1.62)/.93; hz=zW+float(np.nanmax(up[ma&(np.abs(ax-1120)<30)&(np.abs(ay-1590)<40)]))*.45; w=W3(np.array(PALM[0]),np.array(PALM[1]-2),np.array(hz)); pv.location=Vector([float(t) for t in w]); pv.scale=(kz,)*3; pv.rotation_euler=(0,0,math.radians(P.get('yaw',285)))
# ---- light
def sun(col,e,ang,d): l=bpy.data.lights.new('s','SUN'); l.energy=e; l.angle=ang; l.color=col; o=bpy.data.objects.new('s',l); sc.collection.objects.link(o); o.rotation_euler=Vector(d).to_track_quat('-Z','Y').to_euler(); return l
w=bpy.data.worlds.new('w'); sc.world=w; w.use_nodes=True; N=w.node_tree.nodes; L=w.node_tree.links; bg=N['Background']
tc=N.new('ShaderNodeTexCoord'); sp=N.new('ShaderNodeSeparateXYZ'); L.new(tc.outputs['Generated'],sp.inputs[0]); cr=N.new('ShaderNodeValToRGB'); mp=N.new('ShaderNodeMapRange'); mp.inputs[1].default_value=-1; L.new(sp.outputs[2],mp.inputs[0]); L.new(mp.outputs[0],cr.inputs[0]); L.new(cr.outputs[0],bg.inputs[0]); el=cr.color_ramp.elements
if ALIVE:
    el[0].color=(.012,.06,.10,1); el[1].color=(.42,.95,1.05,1); e2=el.new(.55); e2.color=(.05,.24,.32,1); bg.inputs[1].default_value=P.get('fill',.62)
    d=Vector((-.60,.34,-.72)).normalized(); sun((1,.92,.79),9.6*P['key'],.012,d)
    bpy.ops.mesh.primitive_plane_add(size=120,location=Vector((0,0,0))-d*45); go=bpy.context.object; go.rotation_euler=d.to_track_quat('-Z','Y').to_euler(); go.visible_camera=False; go.visible_diffuse=False; go.visible_glossy=False; go.visible_transmission=False
    m=bpy.data.materials.new('gobo'); m.use_nodes=True; n_=m.node_tree.nodes; l_=m.node_tree.links; n_.clear(); o_=n_.new('ShaderNodeOutputMaterial'); tr=n_.new('ShaderNodeBsdfTransparent'); l_.new(tr.outputs[0],o_.inputs[0]); tc_=n_.new('ShaderNodeTexCoord')
    ns=n_.new('ShaderNodeTexNoise'); ns.inputs['Scale'].default_value=.16; ns.inputs['Detail'].default_value=2; ad=n_.new('ShaderNodeVectorMath'); ad.operation='MULTIPLY_ADD'; ad.inputs[1].default_value=(3.2,3.2,3.2); l_.new(tc_.outputs['Object'],ns.inputs['Vector']); l_.new(ns.outputs['Color'],ad.inputs[0]); l_.new(tc_.outputs['Object'],ad.inputs[2])
    vo=n_.new('ShaderNodeTexVoronoi'); vo.feature='SMOOTH_F1'; vo.inputs['Scale'].default_value=.40; vo.inputs['Smoothness'].default_value=.25; l_.new(ad.outputs[0],vo.inputs['Vector']); mr=n_.new('ShaderNodeMapRange'); mr.interpolation_type='SMOOTHERSTEP'; mr.inputs[1].default_value=.30; mr.inputs[2].default_value=.82; mr.inputs[3].default_value=.26; mr.inputs[4].default_value=1.; l_.new(vo.outputs['Distance'],mr.inputs[0]); l_.new(mr.outputs[0],tr.inputs[0]); go.data.materials.append(m)
else:
    el[0].color=(.22,.24,.36,1); el[1].color=(.50,.60,.86,1); e2=el.new(.5); e2.color=(.62,.52,.62,1); bg.inputs[1].default_value=P.get('fill',.34)
    sun((1,.79,.56),4.1*P['key'],.03,(-.86,.30,-.42))
# ---- the eye: it always looks level; the picture is shifted, never tilted, so she stays where she is as it moves
c=bpy.data.cameras.new('c'); co=bpy.data.objects.new('c',c); sc.collection.objects.link(co); sc.camera=co; ex,ey=P['ex'],P['ey']; co.location=(ex*S,-EYE*S,ey*S); co.rotation_euler=(math.pi/2,0,0); c.sensor_fit='VERTICAL'; c.lens_unit='FOV'; c.angle=2*math.atan(1376/EYE); c.shift_x=-ex/2752; c.shift_y=-ey/2752; c.clip_end=1000
r=sc.render; r.engine='CYCLES'; sc.cycles.device='CPU'; sc.cycles.samples=SPP; sc.cycles.use_denoising=True; sc.cycles.max_bounces=5; sc.cycles.use_adaptive_sampling=True; sc.cycles.adaptive_threshold=.03; r.film_transparent=True; r.resolution_x=RW; r.resolution_y=round(RW*2752/1536); sc.view_settings.view_transform='Standard'; r.image_settings.color_mode='RGBA'; r.image_settings.color_depth='16'; r.filepath=os.path.abspath(out)
r.threads_mode='FIXED'; r.threads=4
if P.get('blend'): bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath(P['blend']))
bpy.ops.render.render(write_still=True)
