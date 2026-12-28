# python3.11 -I art.py -- out.png W H samples threads model material yaw framing(json)
import bpy,sys,math,json,mathutils as M
a=sys.argv[sys.argv.index('--')+1:]; out,RW,RH,SM,TH=a[0],*map(int,a[1:5]); C=json.loads(a[5])
D='/home/user/game/eidolon-demo/props/'; Wd='/home/user/game/eidolon-world/assets/models/props/'
bpy.ops.wm.read_factory_settings(use_empty=True); sc=bpy.context.scene
def lin(h): return tuple(((int(h[i:i+2],16)/255+.055)/1.055)**2.4 if int(h[i:i+2],16)>10 else int(h[i:i+2],16)/255/12.92 for i in (0,2,4))
# material: ramp over (texture lightness * hollows): dark, mid, light ; then the surface
MT=dict(
 marble=dict(r=['6d5a5e','d9cfc8','fbf6ee'],rough=.42,sss=.12,vein='b9a9a6'),
 night=dict(r=['050509','1b1a26','4a4860'],rough=.22,vein='d8a83e',veinw=.035,veinm=1),
 bronze=dict(r=['2fae8f','7a5426','f0b050'],rough=.32,metal=.95,patina=1),
 clay=dict(r=['4a1c12','b5573a','e39a6c'],rough=.75),
 alabaster=dict(r=['7a4ad0','c9a4f4','f6eaff'],rough=.3,sss=.6,glow=.5),
 raw=dict(r=['3f2c17','b98a45','f0d090'],rough=.9),
 gold=dict(r=['5a2c08','d9962a','ffe28a'],rough=.25,metal=1),
 moss=dict(r=['1f2a1c','6f7a5c','c9c4a6'],rough=.9,moss=1),
 glass=dict(r=['08040e','24102f','5a3270'],rough=.2,vein='cdb6ea',veinw=.007),
 rose=dict(r=['4a1220','b5566a','f3c3b6'],rough=.34,sss=.08,vein='f7e2d8',veinw=.012),
)
def mat(k):
    p=MT[k]; m=bpy.data.materials.new(k); m.use_nodes=True; nt=m.node_tree; N=nt.nodes; L=nt.links; b=N['Principled BSDF']; return m,p,nt,N,L,b
def build(k,img):
    m,p,nt,N,L,b=mat(k)
    ao=N.new('ShaderNodeAmbientOcclusion'); ao.inputs['Distance'].default_value=.09; ao.samples=8
    val=ao.outputs['AO']; pw=N.new('ShaderNodeMath'); pw.operation='POWER'; pw.inputs[1].default_value=1.5; L.new(val,pw.inputs[0]); val=pw.outputs[0]
    if img:
        t=N.new('ShaderNodeTexImage'); t.image=img; bw=N.new('ShaderNodeRGBToBW'); L.new(t.outputs[0],bw.inputs[0])
        g=N.new('ShaderNodeMapRange'); g.inputs['From Min'].default_value=.12; g.inputs['From Max'].default_value=.62; L.new(bw.outputs[0],g.inputs[0])
        mu=N.new('ShaderNodeMath'); mu.operation='MULTIPLY'; L.new(g.outputs[0],mu.inputs[0]); L.new(val,mu.inputs[1]); mx=N.new('ShaderNodeMath'); mx.operation='ADD'; ml=N.new('ShaderNodeMath'); ml.operation='MULTIPLY'; ml.inputs[1].default_value=.35; L.new(val,ml.inputs[0]); m2=N.new('ShaderNodeMath'); m2.operation='MULTIPLY'; m2.inputs[1].default_value=.65; L.new(mu.outputs[0],m2.inputs[0]); L.new(ml.outputs[0],mx.inputs[0]); L.new(m2.outputs[0],mx.inputs[1]); val=mx.outputs[0]
    tc=N.new('ShaderNodeTexCoord'); no=N.new('ShaderNodeTexNoise'); no.inputs['Scale'].default_value=3; no.inputs['Detail'].default_value=9; L.new(tc.outputs['Object'],no.inputs['Vector'])
    ad=N.new('ShaderNodeMath'); ad.operation='MULTIPLY_ADD'; ad.inputs[1].default_value=.35 if k in('bronze','moss','raw') else .14; ad.inputs[2].default_value=0; 
    sb=N.new('ShaderNodeMath'); sb.operation='SUBTRACT'; sb.inputs[1].default_value=.5; L.new(no.outputs[0],sb.inputs[0]); L.new(sb.outputs[0],ad.inputs[0]); L.new(val,ad.inputs[2])
    r=N.new('ShaderNodeValToRGB'); e=r.color_ramp.elements; e[0].position=.12; e[0].color=(*lin(p['r'][0]),1); e[1].position=.95; e[1].color=(*lin(p['r'][2]),1); x=e.new(.55); x.color=(*lin(p['r'][1]),1); L.new(ad.outputs[0],r.inputs[0]); col=r.outputs[0]
    if p.get('vein'):
        w=N.new('ShaderNodeTexNoise'); w.inputs['Scale'].default_value=2.2; w.inputs['Detail'].default_value=7; w.inputs['Distortion'].default_value=1.2; L.new(tc.outputs['Object'],w.inputs['Vector'])
        s1=N.new('ShaderNodeMath'); s1.operation='SUBTRACT'; s1.inputs[1].default_value=.5; L.new(w.outputs[0],s1.inputs[0]); ab=N.new('ShaderNodeMath'); ab.operation='ABSOLUTE'; L.new(s1.outputs[0],ab.inputs[0]); vr=N.new('ShaderNodeMapRange'); vr.inputs['From Min'].default_value=0; vr.inputs['From Max'].default_value=p.get('veinw',.02); vr.inputs['To Min'].default_value=1; vr.inputs['To Max'].default_value=0; L.new(ab.outputs[0],vr.inputs[0])
        if p.get('veinm'):
            c2=N.new('ShaderNodeMath'); c2.operation='GREATER_THAN'; c2.inputs[1].default_value=.62; L.new(vr.outputs[0],c2.inputs[0]); f=c2.outputs[0]; L.new(f,b.inputs['Metallic'])
        else:
            c2=N.new('ShaderNodeMath'); c2.operation='MULTIPLY'; c2.inputs[1].default_value=.5; L.new(vr.outputs[0],c2.inputs[0]); f=c2.outputs[0]
        mi=N.new('ShaderNodeMix'); mi.data_type='RGBA'; L.new(f,mi.inputs[0]); L.new(col,mi.inputs[6]); mi.inputs[7].default_value=(*lin(p['vein']),1); col=mi.outputs[2]
    L.new(col,b.inputs['Base Color']); b.inputs['Roughness'].default_value=p['rough']
    if p.get('metal'):
        if p.get('patina'):
            q=N.new('ShaderNodeMapRange'); q.inputs['From Min'].default_value=.3; q.inputs['From Max'].default_value=.55; L.new(ad.outputs[0],q.inputs[0]); L.new(q.outputs[0],b.inputs['Metallic']); q2=N.new('ShaderNodeMapRange'); q2.inputs['From Min'].default_value=.3; q2.inputs['From Max'].default_value=.6; q2.inputs['To Min'].default_value=.8; q2.inputs['To Max'].default_value=.27; L.new(ad.outputs[0],q2.inputs[0]); L.new(q2.outputs[0],b.inputs['Roughness'])
        else: b.inputs['Metallic'].default_value=p['metal']
    if p.get('sss'): b.inputs['Subsurface Weight'].default_value=p['sss']; b.inputs['Subsurface Radius'].default_value=(.12,.07,.05); b.inputs['Subsurface Scale'].default_value=.6
    if p.get('trans'): b.inputs['Transmission Weight'].default_value=p['trans']; b.inputs['IOR'].default_value=1.35
    if p.get('glow'): L.new(col,b.inputs['Emission Color']); b.inputs['Emission Strength'].default_value=p['glow']
    bu=N.new('ShaderNodeBump'); bu.inputs['Strength'].default_value=.25 if k in('raw','moss','clay') else .08; bu.inputs['Distance'].default_value=.03; n2=N.new('ShaderNodeTexNoise'); n2.inputs['Scale'].default_value=28; n2.inputs['Detail'].default_value=6; L.new(tc.outputs['Object'],n2.inputs['Vector']); L.new(n2.outputs[0],bu.inputs['Height']); L.new(bu.outputs[0],b.inputs['Normal'])
    return m
def load(path,k,h,yaw,at=(0,0,0),keep=False):
    b4=set(bpy.data.objects); bpy.ops.import_scene.gltf(filepath=path); new=[o for o in bpy.data.objects if o not in b4]; bpy.context.view_layer.update(); ms=[o for o in new if o.type=='MESH']; res=[]
    pts=[o.matrix_world@v.co for o in ms for v in o.data.vertices]; lo=M.Vector([min(p[i] for p in pts) for i in range(3)]); hi=M.Vector([max(p[i] for p in pts) for i in range(3)]); s=h/(hi.z-lo.z)
    T=M.Matrix.Translation(at)@M.Matrix.Rotation(math.radians(yaw),4,'Z')@M.Matrix.Scale(s,4)@M.Matrix.Translation(-M.Vector(((lo.x+hi.x)/2,(lo.y+hi.y)/2,lo.z)))
    for o in ms:
        d=o.data.copy(); d.transform(T@o.matrix_world); q=bpy.data.objects.new('s',d); sc.collection.objects.link(q); res.append(q)
        for i,mm in enumerate(list(d.materials)):
            if keep: continue
            img=None
            if mm and mm.use_nodes:
                b=mm.node_tree.nodes.get('Principled BSDF')
                if b and b.inputs['Base Color'].is_linked:
                    st=[b.inputs['Base Color'].links[0].from_node]
                    while st:
                        z=st.pop()
                        if z.type=='TEX_IMAGE': img=z.image; break
                        st+= [l.from_node for i2 in z.inputs for l in i2.links]
            d.materials[i]=build(k,img)
        if not d.materials: d.materials.append(build(k,None))
        if C.get('smooth',1):
            for p in d.polygons: p.use_smooth=True
    for o in new: bpy.data.objects.remove(o)
    return res
for s in C['s']: load((Wd if s.get('w') else D)+s['m']+'.glb',s['k'],s.get('h',2),s.get('yaw',0),s.get('at',(0,0,0)),s.get('keep',0))
for g in C.get('glow',[]):
    bpy.ops.mesh.primitive_uv_sphere_add(radius=g['r'],location=g['at'],segments=24,ring_count=12); o=bpy.context.object; m=bpy.data.materials.new('g'); m.use_nodes=True; b=m.node_tree.nodes['Principled BSDF']; b.inputs['Emission Color'].default_value=(*lin(g['c']),1); b.inputs['Emission Strength'].default_value=g['e']; o.data.materials.append(m); o.scale=g.get('sc',(1,1,1))
    if g.get('lamp'): l=bpy.data.objects.new('l',bpy.data.lights.new('l','POINT')); sc.collection.objects.link(l); l.location=(g['at'][0],g['at'][1]-.1,g['at'][2]); l.data.energy=g['lamp']; l.data.color=lin(g['c']); l.data.shadow_soft_size=.1
cam=bpy.data.objects.new('c',bpy.data.cameras.new('c')); sc.collection.objects.link(cam); sc.camera=cam
tz=C.get('tz',1.0); el=math.radians(C.get('el',4)); dist=C.get('dist',9); T=M.Vector((C.get('tx',0),0,tz)); cam.location=T+M.Vector((0,-math.cos(el)*dist,math.sin(el)*dist)); cam.rotation_euler=(math.pi/2-el,0,0); cam.data.sensor_fit='VERTICAL'; cam.data.angle=2*math.atan(C.get('see',2.4)/2/dist)
def area(loc,e,c,size=2): 
    l=bpy.data.objects.new('a',bpy.data.lights.new('a','AREA')); sc.collection.objects.link(l); l.location=loc; l.data.energy=e; l.data.color=lin(c); l.data.size=size; l.rotation_euler=(M.Vector((0,0,tz))-M.Vector(loc)).to_track_quat('-Z','Y').to_euler()
K=C.get('key',['fff0d8',260]); R=C.get('rim',['a8b8ff',320]); F=C.get('fill',['b8b0d8',40])
area((-3*C.get('side',1),-3.2,tz+2.6),K[1],K[0],1.2); area((2.6*C.get('side',1),2.6,tz+1.4),R[1],R[0],1.4); area((3*C.get('side',1),-4,tz-.4),F[1],F[0],3)
w=bpy.data.worlds.new('w'); sc.world=w; w.use_nodes=True; w.node_tree.nodes['Background'].inputs[0].default_value=(*lin(C.get('sky','8c86b0')),1); w.node_tree.nodes['Background'].inputs[1].default_value=C.get('amb',.35)
sc.render.film_transparent=True; sc.render.engine='CYCLES'; sc.cycles.samples=SM; sc.cycles.use_denoising=True; sc.cycles.max_bounces=6; sc.render.threads_mode='FIXED'; sc.render.threads=TH
sc.render.resolution_x=RW; sc.render.resolution_y=RH; sc.view_settings.view_transform='AgX' if C.get('agx',1) else 'Standard'; sc.view_settings.look='AgX - Medium High Contrast' if C.get('agx',1) else 'None'; sc.render.image_settings.color_mode='RGBA'; sc.render.filepath=out; bpy.ops.render.render(write_still=True)
