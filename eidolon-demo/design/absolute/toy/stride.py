import bpy
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath='/home/user/game/eidolon-demo/hero_models/ione4r.glb')
sc=bpy.context.scene; arm=next(o for o in sc.objects if o.type=='ARMATURE')
print('BONES',[b.name for b in arm.pose.bones if 'oot' in b.name or 'oe' in b.name or 'ips' in b.name])
a=bpy.data.actions['walk']; arm.animation_data_create(); arm.animation_data.action=a
try: arm.animation_data.action_slot=a.slots[0]
except Exception: pass
B={k:next(b for b in arm.pose.bones if k in b.name) for k in ('LeftToe','RightToe','Hips')}
for f in range(0,51,2):
    sc.frame_set(f); p={k:arm.matrix_world@b.head for k,b in B.items()}
    print(f,' '.join(f"{k[:6]} {v.x:+.3f} {v.y:+.3f} {v.z:+.3f}" for k,v in p.items()))
