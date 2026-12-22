import bpy, sys, math, os
from mathutils import Vector
out=sys.argv[-1]
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath='/home/user/game/eidolon-demo/hero_models/ione4r.glb')
sc=bpy.context.scene
arm=next(o for o in sc.objects if o.type=='ARMATURE')
body=max((m for m in sc.objects if m.type=='MESH'),key=lambda m:len(m.data.polygons))
for o in sc.objects:
    if o.type=='MESH' and o!=body: o.hide_render=True
mat=bpy.data.materials.new('her'); mat.use_nodes=True; nt=mat.node_tree; N=nt.nodes; bs=N['Principled BSDF']
ca=N.new('ShaderNodeVertexColor'); ca.layer_name=body.data.color_attributes[0].name
mix=N.new('ShaderNodeMix'); mix.data_type='RGBA'; mix.inputs[6].default_value=(.96,.93,.9,1); mix.inputs[7].default_value=(.62,.2,.11,1)
cl=N.new('ShaderNodeMapRange'); cl.inputs[1].default_value=.4; cl.inputs[2].default_value=.6
nt.links.new(ca.outputs['Alpha'],cl.inputs[0]); nt.links.new(cl.outputs[0],mix.inputs[0]); nt.links.new(mix.outputs[2],bs.inputs['Base Color']); bs.inputs['Roughness'].default_value=.8
body.data.materials.clear(); body.data.materials.append(mat)
for p in body.data.polygons: p.use_smooth=True
piv=bpy.data.objects.new('piv',None); sc.collection.objects.link(piv); arm.parent=piv
sun=bpy.data.lights.new('s','SUN'); sun.energy=2.1; sun.angle=.3; sun.color=(1,.88,.76); so=bpy.data.objects.new('s',sun); sc.collection.objects.link(so)
so.rotation_euler=Vector((-.75,.15,-.6)).to_track_quat('-Z','Y').to_euler()   # from the right, a little before her
w=bpy.data.worlds.new('w'); sc.world=w; w.use_nodes=True; w.node_tree.nodes['Background'].inputs[0].default_value=(.62,.66,.9,1); w.node_tree.nodes['Background'].inputs[1].default_value=.55
cam=bpy.data.cameras.new('c'); cam.type='ORTHO'; cam.ortho_scale=2.1; co=bpy.data.objects.new('c',cam); sc.collection.objects.link(co); sc.camera=co
P=math.radians(26); d=Vector((0,math.cos(P),-math.sin(P))); t=Vector((0,0,.85)); co.location=t-d*10; co.rotation_euler=d.to_track_quat('-Z','Y').to_euler()
sc.render.engine='CYCLES'; sc.cycles.samples=14; sc.cycles.use_denoising=True; sc.cycles.device='CPU'
sc.render.film_transparent=True; sc.render.resolution_x=sc.render.resolution_y=256; sc.view_settings.view_transform='Standard'
acts={a.name:a for a in bpy.data.actions}
def shot(name,clip,fr,yaw):
    a=acts[clip]; arm.animation_data_create(); arm.animation_data.action=a
    try: arm.animation_data.action_slot=a.slots[0]
    except Exception: pass
    piv.rotation_euler=(0,0,math.radians(yaw)); sc.frame_set(int(fr)); sc.render.filepath=f'{out}/{name}.png'; bpy.ops.render.render(write_still=True)


for i in range(25):
    shot(f'a{i:02d}','walk',i,-15); shot(f'b{i:02d}','walk',i,155); shot(f'c{i:02d}','walk',i,128)
for i in range(14):
    shot(f'k{i:02d}','kneel',i*38/13,20); shot(f'l{i:02d}','kneel',i*38/13,155)
