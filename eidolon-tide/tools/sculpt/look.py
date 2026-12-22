# look at a mesh from a few sides: python3.11 -I look.py -- in.ply out.jpg [ratio] [yaws]
import bpy, sys, math
from mathutils import Vector
a=sys.argv[sys.argv.index('--')+1:]; src,out=a[0],a[1]; yaws=[float(v) for v in (a[2] if len(a)>2 else '0,-25,90,180').split(',')]; pitch=float(a[3]) if len(a)>3 else 12
bpy.ops.wm.read_factory_settings(use_empty=True)
if src.endswith('.ply'): bpy.ops.wm.ply_import(filepath=src,forward_axis='NEGATIVE_Z',up_axis='Y')
else: bpy.ops.import_scene.gltf(filepath=src)
sc=bpy.context.scene; ob=[o for o in sc.objects if o.type=='MESH'][0]; print('FACES',len(ob.data.polygons))
for p in ob.data.polygons: p.use_smooth=True
m=bpy.data.materials.new('m'); m.use_nodes=True; b=m.node_tree.nodes['Principled BSDF']; b.inputs['Base Color'].default_value=(.86,.84,.86,1); b.inputs['Roughness'].default_value=.6; ob.data.materials.clear(); ob.data.materials.append(m)
w=bpy.data.worlds.new('w'); sc.world=w; w.use_nodes=True; w.node_tree.nodes['Background'].inputs[0].default_value=(.55,.6,.8,1); w.node_tree.nodes['Background'].inputs[1].default_value=.5
s=bpy.data.lights.new('s','SUN'); s.energy=3; s.angle=.1; s.color=(1,.92,.82); so=bpy.data.objects.new('s',s); sc.collection.objects.link(so)
c=bpy.data.cameras.new('c'); c.type='ORTHO'; c.ortho_scale=2.15; co=bpy.data.objects.new('c',c); sc.collection.objects.link(co); sc.camera=co
sc.render.engine='CYCLES'; sc.cycles.samples=16; sc.cycles.use_denoising=True; sc.render.resolution_x=420; sc.render.resolution_y=520; sc.view_settings.view_transform='Standard'; sc.render.film_transparent=False
import numpy as np
P=math.radians(pitch); fs=[]
for i,y in enumerate(yaws):
    r=math.radians(y); d=Vector((-math.sin(r)*math.cos(P),math.cos(r)*math.cos(P),-math.sin(P))); co.location=-d*6; co.rotation_euler=d.to_track_quat('-Z','Y').to_euler(); right=co.rotation_euler.to_matrix()@Vector((1,0,0)); up=co.rotation_euler.to_matrix()@Vector((0,1,0))
    so.rotation_euler=(d*0.55-right*0.8-up*0.75).to_track_quat('-Z','Y').to_euler(); sc.render.filepath=f'{out}.{i}.png'; bpy.ops.render.render(write_still=True); fs.append(f'{out}.{i}.png')
from PIL import Image
S=Image.new('RGB',(420*len(fs),520)); [S.paste(Image.open(f).convert('RGB'),(420*i,0)) for i,f in enumerate(fs)]; S.save(out,quality=90)
