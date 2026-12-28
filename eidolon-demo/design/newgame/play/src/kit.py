# a small kit for pictures of our own models (Blender 5 as a module). from kit import *
import bpy,sys,math,random,os
import numpy as np
from mathutils import Vector,Matrix
R='/home/user/game/';P=R+'eidolon-demo/props/';HERO=R+'eidolon-demo/hero_models/ione4r.glb'
def lin(h):return tuple(((int(h[i:i+2],16)/255+.055)/1.055)**2.4 if int(h[i:i+2],16)>10 else int(h[i:i+2],16)/255/12.92 for i in(0,2,4))
def start(w,h,samples=48,threads=2):
    bpy.ops.wm.read_factory_settings(use_empty=True);sc=bpy.context.scene;r=sc.render;r.engine='CYCLES';sc.cycles.samples=samples;sc.cycles.use_denoising=True
    r.resolution_x=w;r.resolution_y=h;r.threads_mode='FIXED';r.threads=threads;sc.cycles.max_bounces=6;sc.cycles.caustics_reflective=False;sc.cycles.caustics_refractive=False;sc.cycles.sample_clamp_indirect=4
    sc.view_settings.view_transform='AgX';sc.view_settings.look='AgX - Medium High Contrast';return sc
_m={}
def mat(name,col,rough=.6,metal=0,emit=0,noise=.0,scale=3,vein=0,sss=0,alpha=1,ao=1):
    """a plain painted stuff: colour with soft mottling (noise), hollows darker (ao), faint veins"""
    if name in _m:return _m[name]
    m=bpy.data.materials.new(name);m.use_nodes=True;nt=m.node_tree;N=nt.nodes;L=nt.links;b=N['Principled BSDF'];c=(*lin(col),1)
    b.inputs['Roughness'].default_value=rough;b.inputs['Metallic'].default_value=metal
    mix=N.new('ShaderNodeMix');mix.data_type='RGBA';mix.inputs[6].default_value=tuple(x*(1-noise) for x in c[:3])+(1,);mix.inputs[7].default_value=tuple(min(1,x*(1+noise)) for x in c[:3])+(1,)
    tc=N.new('ShaderNodeTexCoord');n=N.new('ShaderNodeTexNoise');n.inputs['Scale'].default_value=scale;n.inputs['Detail'].default_value=6;L.new(tc.outputs['Object'],n.inputs['Vector']);L.new(n.outputs[0],mix.inputs[0]);out=mix.outputs[2]
    if ao:
        a=N.new('ShaderNodeAmbientOcclusion');a.inputs['Distance'].default_value=.12;a.samples=4;p=N.new('ShaderNodeMath');p.operation='POWER';p.inputs[1].default_value=.8;L.new(a.outputs['AO'],p.inputs[0])
        mu=N.new('ShaderNodeMix');mu.data_type='RGBA';mu.blend_type='MULTIPLY';mu.inputs[0].default_value=1;L.new(out,mu.inputs[6]);L.new(p.outputs[0],mu.inputs[7]);out=mu.outputs[2]
    L.new(out,b.inputs['Base Color'])
    if emit:b.inputs['Emission Color'].default_value=c;b.inputs['Emission Strength'].default_value=emit
    if sss:b.inputs['Subsurface Weight'].default_value=sss;b.inputs['Subsurface Radius'].default_value=(.1,.06,.05);b.inputs['Subsurface Scale'].default_value=.4
    if alpha<1:b.inputs['Alpha'].default_value=alpha
    _m[name]=m;return m
def put(path,m,h,yaw=0,at=(0,0,0),tilt=(0,0),cut=None,smooth=True,by='z'):
    """a .glb of ours, h metres tall (by='z') or long (by='max'), turned by yaw degrees about the up, its foot's middle at `at`; cut=(lo,hi) keeps only that part of its height (0..1); tilt = degrees about x and y"""
    b=set(bpy.data.objects);bpy.ops.import_scene.gltf(filepath=path if '/' in path else P+path+'.glb');new=[o for o in bpy.data.objects if o not in b];bpy.context.view_layer.update()
    ms=[o for o in new if o.type=='MESH' and not o.name.startswith('Icosphere')];pt=np.array([o.matrix_world@v.co for o in ms for v in o.data.vertices]);lo=pt.min(0);hi=pt.max(0);s=h/((hi-lo)[2] if by=='z' else (hi-lo).max())
    T=Matrix.Translation(at)@Matrix.Rotation(math.radians(yaw),4,'Z')@Matrix.Rotation(math.radians(tilt[0]),4,'X')@Matrix.Rotation(math.radians(tilt[1]),4,'Y')@Matrix.Scale(s,4)@Matrix.Translation(-Vector(((lo[0]+hi[0])/2,(lo[1]+hi[1])/2,lo[2])));res=[]
    for o in ms:
        d=o.data.copy()
        if cut:
            import bmesh
            z0=lo[2]+cut[0]*(hi-lo)[2];z1=lo[2]+cut[1]*(hi-lo)[2];bm=bmesh.new();bm.from_mesh(d);bm.transform(o.matrix_world)
            for z,n in((z0,(0,0,-1)),(z1,(0,0,1))):bmesh.ops.bisect_plane(bm,geom=bm.verts[:]+bm.edges[:]+bm.faces[:],plane_co=(0,0,z),plane_no=n,clear_outer=True)
            bm.to_mesh(d);bm.free();d.transform(T)
        else:d.transform(T@o.matrix_world)
        q=bpy.data.objects.new('s',d);bpy.context.scene.collection.objects.link(q)
        if m:d.materials.clear();d.materials.append(m)
        for p in d.polygons:p.use_smooth=smooth
        res.append(q)
    for o in new:bpy.data.objects.remove(o)
    return res
def hero(clip,frame,h=1.6,yaw=0,at=(0,0,0),marble=False):
    """Ione, 1 frame of a clip (idle 0-368, kneel 0-38, rise 0-192, turn_step 0-50, walk 0-50); she faces -y at yaw 0; marble=True: the cloth too is pale stone"""
    b=set(bpy.data.objects);bpy.ops.import_scene.gltf(filepath=HERO);new=[o for o in bpy.data.objects if o not in b];arm=next(o for o in new if o.type=='ARMATURE')
    act=next(a for a in bpy.data.actions if a.name.split('.')[0]==clip);arm.animation_data_create();arm.animation_data.action=act
    try:arm.animation_data.action_slot=act.slots[0]
    except Exception:pass
    bpy.context.scene.frame_set(int(frame));dg=bpy.context.evaluated_depsgraph_get();o=max((o for o in new if o.type=='MESH'),key=lambda o:len(o.data.polygons));ev=o.evaluated_get(dg);d=bpy.data.meshes.new_from_object(ev);d.transform(ev.matrix_world)
    v=np.array([p.co for p in d.vertices]);lo=v.min(0);hi=v.max(0);s=h/.99
    d.transform(Matrix.Translation(at)@Matrix.Rotation(math.radians(yaw),4,'Z')@Matrix.Scale(s,4)@Matrix.Translation(-Vector(((lo[0]+hi[0])/2,(lo[1]+hi[1])/2,lo[2]))))
    q=bpy.data.objects.new('ione',d);bpy.context.scene.collection.objects.link(q)
    m=bpy.data.materials.new('her');m.use_nodes=True;nt=m.node_tree;N=nt.nodes;L=nt.links;bs=N['Principled BSDF'];ca=N.new('ShaderNodeVertexColor');ca.layer_name=d.color_attributes[0].name
    mix=N.new('ShaderNodeMix');mix.data_type='RGBA';mix.inputs[6].default_value=(.86,.8,.76,1);mix.inputs[7].default_value=(.72,.6,.55,1) if marble else (.5,.12,.06,1);cl=N.new('ShaderNodeMapRange');cl.inputs[1].default_value=.4;cl.inputs[2].default_value=.6;L.new(ca.outputs['Alpha'],cl.inputs[0]);L.new(cl.outputs[0],mix.inputs[0])
    sp=N.new('ShaderNodeSeparateColor');L.new(ca.outputs['Color'],sp.inputs[0]);t=N.new('ShaderNodeMath');t.operation='MULTIPLY_ADD';t.inputs[1].default_value=.9;t.inputs[2].default_value=.5;L.new(sp.outputs[0],t.inputs[0]);m1=N.new('ShaderNodeMix');m1.data_type='RGBA';m1.blend_type='MULTIPLY';m1.inputs[0].default_value=1;L.new(mix.outputs[2],m1.inputs[6]);L.new(t.outputs[0],m1.inputs[7]);L.new(m1.outputs[2],bs.inputs['Base Color']);bs.inputs['Roughness'].default_value=.6
    d.materials.clear();d.materials.append(m)
    for p in d.polygons:p.use_smooth=True
    for o in new:bpy.data.objects.remove(o)
    for a in list(bpy.data.actions):bpy.data.actions.remove(a)
    return q
def box(at,size,m,bev=.02,yaw=0):
    """size = full x, y, z; at = the middle of its foot"""
    bpy.ops.mesh.primitive_cube_add(size=1,location=(at[0],at[1],at[2]+size[2]/2),rotation=(0,0,math.radians(yaw)));o=bpy.context.object;o.scale=size;bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
    if bev:b=o.modifiers.new('b','BEVEL');b.width=bev;b.segments=2
    o.data.materials.append(m);return o
def cyl(a,b,r,m,r2=None,n=20):
    a=Vector(a);b=Vector(b);d=b-a;bpy.ops.mesh.primitive_cone_add(vertices=n,radius1=r,radius2=r if r2 is None else r2,depth=d.length,location=(a+b)/2,rotation=d.to_track_quat('Z','Y').to_euler());o=bpy.context.object;o.data.materials.append(m)
    for p in o.data.polygons:p.use_smooth=len(p.vertices)==4
    return o
def ball(at,r,m,sc=(1,1,1)):
    bpy.ops.mesh.primitive_uv_sphere_add(radius=r,location=at,segments=24,ring_count=12);o=bpy.context.object;o.scale=sc;o.data.materials.append(m)
    for p in o.data.polygons:p.use_smooth=True
    return o
def light(kind,at,e,col='ffffff',size=.1,to=None):
    l=bpy.data.objects.new('l',bpy.data.lights.new('l',kind));bpy.context.scene.collection.objects.link(l);l.location=at;l.data.energy=e;l.data.color=lin(col)
    if kind=='SUN':l.data.angle=size
    elif kind=='AREA':l.data.size=size
    else:l.data.shadow_soft_size=size
    if to is not None:l.rotation_euler=(Vector(to)-Vector(at)).to_track_quat('-Z','Y').to_euler()
    return l
def lantern(at,e=60,s=1.):
    """a bronze lantern hanging from the point `at`"""
    br=mat('lbronze','6b4a2a',.35,.9);x,y,z=at;g=mat('lglass','ffc873',.4,emit=14,ao=0)
    cyl((x,y,z-.10*s),(x,y,z),.006*s,br);cyl((x,y,z-.17*s),(x,y,z-.10*s),.085*s,br,.012*s);cyl((x,y,z-.40*s),(x,y,z-.37*s),.08*s,br)
    for i in range(6):
        t=i*math.pi/3;cyl((x+.07*s*math.cos(t),y+.07*s*math.sin(t),z-.38*s),(x+.07*s*math.cos(t),y+.07*s*math.sin(t),z-.16*s),.006*s,br)
    ball((x,y,z-.28*s),.035*s,g,(1,1,1.6));light('POINT',(x,y,z-.27*s),e,'ffb45e',.05*s)
def world(top,hor,low=None,strength=1.,sun=None):
    """a painted sky: colour at the zenith, at the horizon, under it"""
    w=bpy.data.worlds.new('w');bpy.context.scene.world=w;w.use_nodes=True;nt=w.node_tree;N=nt.nodes;L=nt.links;g=N.new('ShaderNodeTexCoord');s=N.new('ShaderNodeSeparateXYZ');L.new(g.outputs['Generated'],s.inputs[0]);r=N.new('ShaderNodeValToRGB');mp=N.new('ShaderNodeMapRange');mp.inputs[1].default_value=-1;L.new(s.outputs[2],mp.inputs[0]);L.new(mp.outputs[0],r.inputs[0])
    e=r.color_ramp.elements;e[0].position=.46;e[0].color=(*lin(low or hor),1);e[1].position=.82;e[1].color=(*lin(top),1);x=e.new(.505);x.color=(*lin(hor),1);b=N['Background'];L.new(r.outputs[0],b.inputs[0]);b.inputs[1].default_value=strength
def camera(at,to,fov=35,shift=(0,0),dof=None,f=2.8):
    c=bpy.data.objects.new('c',bpy.data.cameras.new('c'));sc=bpy.context.scene;sc.collection.objects.link(c);sc.camera=c;c.location=at;c.rotation_euler=(Vector(to)-Vector(at)).to_track_quat('-Z','Y').to_euler();c.data.angle=math.radians(fov);c.data.shift_x,c.data.shift_y=shift;c.data.clip_end=5000
    if dof is not None:c.data.dof.use_dof=True;c.data.dof.focus_distance=(Vector(dof)-Vector(at)).length;c.data.dof.aperture_fstop=f
    return c
def haze(density,size=(40,40,12),at=(0,0,0),col='c8b8d8'):
    """thin mist in a box; costs time: keep density .01 to .05"""
    bpy.ops.mesh.primitive_cube_add(size=1,location=(at[0],at[1],at[2]+size[2]/2));o=bpy.context.object;o.scale=size;m=bpy.data.materials.new('haze');m.use_nodes=True;nt=m.node_tree;nt.nodes.clear();v=nt.nodes.new('ShaderNodeVolumeScatter');v.inputs['Color'].default_value=(*lin(col),1);v.inputs['Density'].default_value=density;v.inputs['Anisotropy'].default_value=.3;u=nt.nodes.new('ShaderNodeOutputMaterial');nt.links.new(v.outputs[0],u.inputs['Volume']);o.data.materials.append(m);return o
def sea(z=0,col='1d4a5a',size=400,wave=.05,scale=1.2,clear=0.,rough=.06,depthcol=None):
    """still water; clear 0 = only its colour and what it mirrors, up to 1 = one sees into it"""
    bpy.ops.mesh.primitive_plane_add(size=size,location=(0,0,z));o=bpy.context.object;m=bpy.data.materials.new('sea');m.use_nodes=True;nt=m.node_tree;N=nt.nodes;L=nt.links;N.clear();u=N.new('ShaderNodeOutputMaterial')
    tc=N.new('ShaderNodeTexCoord');n=N.new('ShaderNodeTexNoise');n.inputs['Scale'].default_value=scale;n.inputs['Detail'].default_value=3;L.new(tc.outputs['Object'],n.inputs['Vector']);b=N.new('ShaderNodeBump');b.inputs['Strength'].default_value=1;b.inputs['Distance'].default_value=wave;L.new(n.outputs[0],b.inputs['Height'])
    gl=N.new('ShaderNodeBsdfGlossy');gl.inputs['Roughness'].default_value=rough;L.new(b.outputs[0],gl.inputs['Normal']);df=N.new('ShaderNodeBsdfDiffuse');df.inputs[0].default_value=(*lin(col),1);tr=N.new('ShaderNodeBsdfTransparent');tr.inputs[0].default_value=(*[x**.35 for x in lin(col)],1);mx=N.new('ShaderNodeMixShader');mx.inputs[0].default_value=clear;L.new(df.outputs[0],mx.inputs[1]);L.new(tr.outputs[0],mx.inputs[2])
    fr=N.new('ShaderNodeFresnel');fr.inputs[0].default_value=1.33;L.new(b.outputs[0],fr.inputs['Normal']);m2=N.new('ShaderNodeMixShader');L.new(fr.outputs[0],m2.inputs[0]);L.new(mx.outputs[0],m2.inputs[1]);L.new(gl.outputs[0],m2.inputs[2]);L.new(m2.outputs[0],u.inputs[0]);o.data.materials.append(m);return o
def rope(pts,r,m):
    c=bpy.data.curves.new('r','CURVE');c.dimensions='3D';s=c.splines.new('NURBS');s.points.add(len(pts)-1)
    for i,p in enumerate(pts):s.points[i].co=(*p,1)
    s.use_endpoint_u=True;c.bevel_depth=r;o=bpy.data.objects.new('rope',c);bpy.context.scene.collection.objects.link(o);c.materials.append(m);return o
def render(path):bpy.context.scene.render.filepath=os.path.abspath(path);bpy.ops.render.render(write_still=True)
