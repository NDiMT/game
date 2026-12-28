# python3.11 -I field.py -- state.json out.png W H samples
import bpy,sys,math,json,mathutils as M
a=sys.argv[sys.argv.index('--')+1:]; st=json.load(open(a[0])); out=a[1]; RW,RH=int(a[2]),int(a[3]); SM=int(a[4])
P='/home/user/game/eidolon-demo/'
MOD=dict(kneeling='props/statue_kneeling.glb',standing='props/statue_standing.glb',welcome='props/statue_welcome.glb',seated='props/statue_seated.glb',unfinished='props/statue_unfinished.glb',guardian='props/statue_guardian.glb',goddess='props/statue_goddess.glb',broken='props/broken_statue.glb',colossus='props/iv_colossus.glb',bust='props/observer.glb',veiled='props/observer_veiled.glb',head='props/iv_head.glb')
bpy.ops.wm.read_factory_settings(use_empty=True); sc=bpy.context.scene
def hexc(h): 
    return tuple(((int(h[i:i+2],16)/255+.055)/1.055)**2.4 if int(h[i:i+2],16)>10 else int(h[i:i+2],16)/255/12.92 for i in (0,2,4))
def mat(n,c,r=.6,em=0,al=1,sub=0):
    m=bpy.data.materials.new(n); m.use_nodes=True; b=m.node_tree.nodes['Principled BSDF']
    b.inputs['Base Color'].default_value=(*hexc(c),1); b.inputs['Roughness'].default_value=r
    b.inputs['Alpha'].default_value=al
    if em: b.inputs['Emission Color'].default_value=(*hexc(c),1); b.inputs['Emission Strength'].default_value=em
    return m
C=st['colors']; mats={k:mat(k,*v) if isinstance(v,list) else mat(k,v) for k,v in C.items()}
nx,ny=st['size']; g=st.get('gap',.06)
def box(x0,y0,z0,x1,y1,z1,m,bev=.03):
    bpy.ops.mesh.primitive_cube_add(size=1,location=((x0+x1)/2,(y0+y1)/2,(z0+z1)/2)); o=bpy.context.object; o.scale=(x1-x0,y1-y0,z1-z0)
    bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
    if bev: b=o.modifiers.new('b','BEVEL'); b.width=bev; b.segments=3
    o.data.materials.append(mats[m]); 
    for p in o.data.polygons: p.use_smooth=True
    return o
import random; R=random.Random(4)
box(-.18,-.18,-.62,nx+.18,ny+.18,-.13,'plinth',.05); box(-.45,-.45,-1.1,nx+.45,ny+.45,-.5,'plinth2',.06)
for i in range(nx):
    for j in range(ny):
        k='tileA' if (i+j)%2 else 'tileB'
        box(i+g/2,j+g/2,-.2,i+1-g/2,j+1-g/2,0+R.uniform(-.008,.008),k,.025)
for c in st.get('marks',[]):
    x,y,k=c; box(x+.09,y+.09,0,x+.91,y+.91,.012,k,.0)
cache={}
def load(n):
    if n in cache: return cache[n]
    b4=set(bpy.data.objects); bpy.ops.import_scene.gltf(filepath=P+MOD[n]); new=[o for o in bpy.data.objects if o not in b4]
    bpy.context.view_layer.update(); ms=[o for o in new if o.type=='MESH']
    for o in ms: o.data=o.data.copy(); o.data.transform(o.matrix_world)
    vs=[v.co for o in ms for v in o.data.vertices]; lo=M.Vector([min(p[k] for p in vs) for k in range(3)]); hi=M.Vector([max(p[k] for p in vs) for k in range(3)])
    for o in ms: o.data.transform(M.Matrix.Translation(-M.Vector(((lo.x+hi.x)/2,(lo.y+hi.y)/2,lo.z)))); 
    cache[n]=([o.data for o in ms],hi-lo)
    for o in new: bpy.data.objects.remove(o)
    return cache[n]
YAW=dict(up=90,down=-90,left=180,right=0)
for s in st['statues']:
    ds,sz=load(s['m']); h=s.get('h',1.25); k=h/sz.z; w=max(sz.x,sz.y)*k
    if w>.86: k*=.86/w
    x,y=s['at']; bz=.1
    box(x+.16,y+.16,0,x+.84,y+.84,bz,s['base'],.03)
    for d in ds:
        d=d.copy(); d.materials.clear(); d.materials.append(mats[s['mat']])
        for p in d.polygons: p.material_index=0
        o=bpy.data.objects.new('s',d); sc.collection.objects.link(o)
        o.location=(x+.5,y+.5,bz+s.get('lift',0)); o.scale=(k,)*3; o.rotation_euler=(0,0,math.radians(YAW[s['to']]+s.get('turn',0)))
def strip(x0,y0,x1,y1,wd,m):
    dx,dy=x1-x0,y1-y0; L=math.hypot(dx,dy); nx_,ny_=-dy/L*wd,dx/L*wd
    me=bpy.data.meshes.new('q'); me.from_pydata([(x0-nx_*.35,y0-ny_*.35,.02),(x0+nx_*.35,y0+ny_*.35,.02),(x1+nx_,y1+ny_,.02),(x1-nx_,y1-ny_,.02)],[],[(0,1,2,3)])
    o=bpy.data.objects.new('q',me); sc.collection.objects.link(o); me.materials.append(mats[m]); o.visible_shadow=False
for b in st.get('looks',[]): strip(*b[:4],b[5] if len(b)>5 else .2,b[4])
# water
bpy.ops.mesh.primitive_plane_add(size=80,location=(nx/2,ny/2,-.95)); bpy.context.object.data.materials.append(mats['sea'])
cam=bpy.data.objects.new('c',bpy.data.cameras.new('c')); sc.collection.objects.link(cam); sc.camera=cam
el=math.radians(st.get('pitch',48)); T=M.Vector((nx/2,ny/2+st.get('shift',0),.35)); D=30
cam.location=T+M.Vector((0,-math.cos(el)*D,math.sin(el)*D)); cam.rotation_euler=(math.pi/2-el,0,0)
cam.data.type='PERSP'; cam.data.sensor_fit='HORIZONTAL'; cam.data.angle=2*math.atan(st.get('wide',nx+1.0)/2/D); cam.data.clip_end=300
sun=bpy.data.objects.new('s',bpy.data.lights.new('s','SUN')); sc.collection.objects.link(sun); sun.rotation_euler=(math.radians(48),math.radians(-14),math.radians(-38)); sun.data.energy=st.get('sun',3.2); sun.data.angle=.12; sun.data.color=(1,.9,.78)
w=bpy.data.worlds.new('w'); sc.world=w; w.use_nodes=True; w.node_tree.nodes['Background'].inputs[0].default_value=(*hexc(st.get('sky','b9b4d6')),1); w.node_tree.nodes['Background'].inputs[1].default_value=st.get('amb',.75)
sc.render.engine='CYCLES'; sc.cycles.samples=SM; sc.cycles.use_denoising=True; sc.cycles.max_bounces=5; sc.cycles.transparent_max_bounces=12; sc.render.threads_mode='FIXED'; sc.render.threads=int(a[5]) if len(a)>5 else 2
sc.render.resolution_x=RW; sc.render.resolution_y=RH; sc.view_settings.view_transform='Standard'; sc.render.filepath=out; bpy.ops.render.render(write_still=True)
from bpy_extras.object_utils import world_to_camera_view as wc
pts={f'{i},{j}':[round(q*z,1) for q,z in zip((lambda v:(v.x,1-v.y))(wc(sc,cam,M.Vector((i+.5,j+.5,0)))),(RW,RH))] for i in range(nx) for j in range(ny)}
json.dump(pts,open(out[:-4]+'.json','w'))
