import sys;sys.path.insert(0,"/tmp/claude-0/s/024982661861/scratchpad/po")
import kit
from kit import *
def posed(clip,frame,turns,h=1.6,yaw=0,at=(0,0,0),marble=False,tilt=0):
    """hero() with some bones turned after the clip's frame: turns = [(bone's ending, axis 'x|y|z' in her own axes (she faces +x, left +y, up +z), degrees)]"""
    import types
    b=set(bpy.data.objects);bpy.ops.import_scene.gltf(filepath=HERO);new=[o for o in bpy.data.objects if o not in b];arm=next(o for o in new if o.type=='ARMATURE');act=next(a for a in bpy.data.actions if a.name.split('.')[0]==clip);arm.animation_data_create();arm.animation_data.action=act
    try:arm.animation_data.action_slot=act.slots[0]
    except Exception:pass
    bpy.context.scene.frame_set(int(frame));keep={p.name:p.matrix_basis.copy() for p in arm.pose.bones};arm.animation_data_clear()
    for p in arm.pose.bones:p.matrix_basis=keep[p.name]
    bpy.context.view_layer.update();Wi=arm.matrix_world.inverted().to_3x3()
    for bn,ax,dg in turns:
        p=next(p for p in arm.pose.bones if p.name.split(':')[-1].lower()==bn.lower());v=(Wi@Vector({'x':(1,0,0),'y':(0,1,0),'z':(0,0,1)}[ax])).normalized();hd=p.head.copy();p.matrix=Matrix.Translation(hd)@Matrix.Rotation(math.radians(dg),4,v)@Matrix.Translation(-hd)@p.matrix;bpy.context.view_layer.update()
    # from here as hero() does, by lending it this evaluated mesh
    dg=bpy.context.evaluated_depsgraph_get();o=max((o for o in new if o.type=='MESH'),key=lambda o:len(o.data.polygons));ev=o.evaluated_get(dg);d=bpy.data.meshes.new_from_object(ev);d.transform(ev.matrix_world)
    v=np.array([p.co for p in d.vertices]);lo=v.min(0);s=h/.99;hip=arm.matrix_world@next(p for p in arm.pose.bones if p.name.lower().endswith('hips')).head
    d.transform(Matrix.Translation(at)@Matrix.Rotation(math.radians(yaw),4,'Z')@Matrix.Scale(s,4)@Matrix.Translation(-Vector((hip.x,hip.y,lo[2]))))
    q=bpy.data.objects.new('ione',d);bpy.context.scene.collection.objects.link(q)
    # her material, taken from a hero() made and thrown away
    t=kit.hero('idle',0);m=t.data.materials[0];bpy.data.objects.remove(t);d.materials.clear();d.materials.append(m)
    for p in d.polygons:p.use_smooth=True
    for o in new:bpy.data.objects.remove(o)
    return q
