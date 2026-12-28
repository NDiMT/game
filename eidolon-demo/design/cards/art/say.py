# python3.11 -I bat.py -- out.png W H samples threads
import sys
import os;HERE=os.path.dirname(os.path.abspath(__file__))+'/'
sys.argv=[sys.argv[0],'--']+sys.argv[sys.argv.index('--')+1:]+['{}']
src=open(HERE+'art.py').read(); exec(src[:src.index("for s in C['s']:")])
X=[-1.98,-.66,.66,1.98]; ME=-1.25; TH_=2.0
MT['floor']=dict(r=['1a1730','2a2646','3c3760'],rough=.13,vein='5a5288',veinw=.008)
def simple(n,c,rough=.5,em=0,metal=0):
    m=bpy.data.materials.new(n); m.use_nodes=True; b=m.node_tree.nodes['Principled BSDF']; b.inputs['Base Color'].default_value=(*lin(c),1); b.inputs['Roughness'].default_value=rough; b.inputs['Metallic'].default_value=metal
    if em: b.inputs['Emission Color'].default_value=(*lin(c),1); b.inputs['Emission Strength'].default_value=em
    return m
def box(x0,y0,z0,x1,y1,z1,m,bev=.03,seg=3):
    bpy.ops.mesh.primitive_cube_add(size=1,location=((x0+x1)/2,(y0+y1)/2,(z0+z1)/2)); o=bpy.context.object; o.scale=(x1-x0,y1-y0,z1-z0); bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
    if bev: b=o.modifiers.new('b','BEVEL'); b.width=bev; b.segments=seg
    o.data.materials.append(m); return o
# floor: great slabs of dark polished marble, fading away far off
fl=build('floor',None); nt=fl.node_tree; b=nt.nodes['Principled BSDF']
geo=nt.nodes.new('ShaderNodeNewGeometry'); sx=nt.nodes.new('ShaderNodeSeparateXYZ'); nt.links.new(geo.outputs['Position'],sx.inputs[0]); mr=nt.nodes.new('ShaderNodeMapRange'); mr.inputs['From Min'].default_value=5; mr.inputs['From Max'].default_value=10.5; mr.inputs['To Min'].default_value=1; mr.inputs['To Max'].default_value=0; nt.links.new(sx.outputs[1],mr.inputs[0]); nt.links.new(mr.outputs[0],b.inputs['Alpha'])
import random; R=random.Random(5); S=2.64
for i in range(-4,4):
    for j in range(-3,5):
        z=R.uniform(-.012,.004); box(i*S+.015+S/2,j*S+.015-1.2,-.3,(i+1)*S-.015+S/2,(j+1)*S-.015-1.2,z,fl,.02,2)
slabm=simple('slabm','b9a594',.35); slabt=simple('slabt','4b4668',.35); gold=simple('gold','ff9a1c',.4,2.2); cold=simple('cold','2a5cff',.4,2.6); goldd=simple('goldd','8a6a34',.5); coldd=simple('coldd','34406e',.5)
def slot(x,y,mine,lit=1):
    w,h=.56,.5; box(x-w-.035,y-h-.035,-.02,x+w+.035,y+h+.035,.035,(gold if mine else cold) if lit else (goldd if mine else coldd),.03); box(x-w,y-h,0,x+w,y+h,.075,slabm if mine else slabt,.02)
Z=.075
def st(m,k,h,yaw,x,y,w=0,dx=0,dy=0): return load((Wd if w else D)+m+'.glb',k,h,yaw,(x+dx,y+dy,Z))
slot(X[0],ME,1); slot(X[1],ME,1); slot(X[2],ME,1); slot(X[0],TH_,0); slot(X[1],TH_,0,0); slot(X[2],TH_,0); slot(X[3],TH_,0)
# my empty place, where the first of them will come: only its rim of light
for (x,y,m) in ((X[3],ME,gold),):
    for q in ((x-.6,y-.54,x+.6,y-.5),(x-.6,y+.5,x+.6,y+.54),(x-.6,y-.5,x-.56,y+.5),(x+.56,y-.5,x+.6,y+.5)): box(q[0],q[1],-.02,q[2],q[3],.03,m,.012,2)
MT['asleep']=dict(MT['marble'],r=['1c1a2c','343150','5a5678'],sss=0)
st('statue_veiled_bust','alabaster',1.5,14,X[0],ME,1)
st('colossus_head_veiled','rose',1.42,-14,X[1],ME,1)
st('statue_veiled_praying','gold',1.5,10,X[2],ME,1,-.25,.06); st('statue_veiled_praying','gold',1.5,-10,X[2],ME,1,.25,-.06)
st('stat_hand','moss',1.42,180,X[0],TH_)
st('statue_veiled_kneeling','asleep',1.4,-10,X[1],TH_,1,.05)
st('iv_colossus','bronze',2.2,-90,X[2],TH_,0,.1)
st('kit_face5','night',1.5,-10,X[3],TH_,1)
# the Great One
box(-1.0,3.75,-.02,1.0,5.2,.32,slabt,.05); box(-1.06,3.69,-.02,1.06,5.26,.08,cold,.03)
load(D+'statue_guardian.glb','glass',4.3,-90,(0,4.5,.32))
for sgn in(-1,1):
    bpy.ops.mesh.primitive_uv_sphere_add(radius=.042,location=(sgn*.105,4.5-.25,.32+4.3*.9)); bpy.context.object.data.materials.append(simple('eye','ff2a18',.4,30))
cam=bpy.data.objects.new('c',bpy.data.cameras.new('c')); sc.collection.objects.link(cam); sc.camera=cam
el=math.radians(35); T=M.Vector((0,.95,.62)); dist=13; cam.location=T+M.Vector((0,-math.cos(el)*dist,math.sin(el)*dist)); cam.rotation_euler=(math.pi/2-el,0,0); cam.data.sensor_fit='HORIZONTAL'; cam.data.angle=2*math.atan(5.95/2/dist)
def area(loc,to,e,c,size):
    l=bpy.data.objects.new('a',bpy.data.lights.new('a','AREA')); sc.collection.objects.link(l); l.location=loc; l.data.energy=e; l.data.color=lin(c); l.data.size=size; l.rotation_euler=(M.Vector(to)-M.Vector(loc)).to_track_quat('-Z','Y').to_euler()
area((-5,-6,7),(0,0,.6),1500,'ffe6c4',2.2); area((5.5,5.5,5),(0,.6,.8),1500,'ffa890',2.5); area((-5,6,4),(0,1,1),900,'8aa0ff',2.5); area((0,-7,2.2),(0,0,.8),260,'d8ccff',4)
w=bpy.data.worlds.new('w'); sc.world=w; w.use_nodes=True; w.node_tree.nodes['Background'].inputs[0].default_value=(*lin('9a8cc0'),1); w.node_tree.nodes['Background'].inputs[1].default_value=.55
sc.render.film_transparent=True; sc.render.engine='CYCLES'; sc.cycles.samples=SM; sc.cycles.use_denoising=True; sc.cycles.max_bounces=6; sc.cycles.transparent_max_bounces=8; sc.render.threads_mode='FIXED'; sc.render.threads=TH
sc.render.resolution_x=RW; sc.render.resolution_y=RH; sc.view_settings.view_transform='AgX'; sc.view_settings.look='AgX - Medium High Contrast'; sc.render.image_settings.color_mode='RGBA'; sc.render.filepath=out
from bpy_extras.object_utils import world_to_camera_view as wc
def pj(p): v=wc(sc,cam,M.Vector(p)); return [v.x*RW,(1-v.y)*RH]
bpy.context.view_layer.update()
json.dump(dict(me=[pj((x,ME-.5,.04)) for x in X],th=[pj((x,TH_-.5,.04)) for x in X],meh=[pj((x,ME,h)) for x,h in zip(X,(.95,.85,.95,.1))],thh=[pj((x,TH_,h)) for x,h in zip(X,(1,.95,1.35,.85))],great=pj((0,4.5,4.7)),gf=pj((0,3.65,.1))),open(out[:-4]+'.json','w'))
bpy.ops.render.render(write_still=True)
