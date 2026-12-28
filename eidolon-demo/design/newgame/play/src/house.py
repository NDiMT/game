import sys;sys.path.insert(0,'/tmp/claude-0/s/024982661861/scratchpad/po')
from kit import *
from pose import *
TIP=[('Spine','y',14),('LeftArm','y',-55),('RightArm','y',38),('LeftForeArm','y',-45),('RightForeArm','y',-40)]
FRZ=[('Spine','y',8),('LeftArm','x',30),('LeftForeArm','y',-70),('RightArm','x',-52),('RightForeArm','x',-20),('RightHand','x',-35)]

COL=R+'eidolon-reflection/world/kit/col.glb'
class H:pass
def stuffs():
    H.M=mat('marble','ddd4d6',.42,noise=.08,sss=.06);H.F1=mat('f1','d3cacf',.22,noise=.07);H.F2=mat('f2','8c7f96',.22,noise=.1);H.W=mat('wall','c0aeb4',.85,noise=.08);H.RD=mat('red','96402c',.7,noise=.12);H.CL=mat('cloak','2b3560',.85,noise=.2);H.BR=mat('bronze','8a5f34',.35,.9,noise=.2);H.WD=mat('wood','6a452c',.7,noise=.25);H.GD=mat('gold','d9a441',.3,1,noise=.1)
def floor(x0,x1,y0,y1,z=0):
    for i in range(x0,x1):
        for j in range(y0,y1):box((i+.5,j+.5,z-.1),(.985,.985,.1),H.F1 if (i+j)%2 else H.F2,.012)
def meander(m,x0,x1,y,z,s,axis='x'):
    """a running key of square bars, one unit 4 cells wide"""
    t=s*.17;n=int((x1-x0)/(s*1.0))
    for k in range(n):
        a=x0+(x1-x0)*k/n;w=(x1-x0)/n
        for p,q in(((0,0),(0,1)),((0,1),(.72,1)),((.72,1),(.72,.34)),((.72,.34),(.36,.34)),((.36,.34),(.36,.67)),((0,0),(1,0))):
            u0,v0=p;u1,v1=q;cx=a+w*(u0+u1)/2;cz=z+s*(v0+v1)/2;sx=abs(u1-u0)*w+t;sz=abs(v1-v0)*s+t
            if axis=='x':box((cx,y,cz-sz/2),(sx,.03,sz),m,0)
            else:box((y,cx,cz-sz/2),(.03,sx,sz),m,0)
def wallx(x0,x1,y,h,doors=()):
    """a back wall along x with doorways [(centre,width,height)], a red dado, a marble rail and a meander over it"""
    e=[x0]
    for c,w,hh in doors:e+=[c-w/2,c+w/2]
    e.append(x1)
    for i in range(0,len(e),2):
        a,b=e[i],e[i+1]
        if b-a<.05:continue
        box(((a+b)/2,y,0),(b-a,.3,h),H.W,0);box(((a+b)/2,y-.17,0),(b-a,.05,.75),H.RD,0);box(((a+b)/2,y-.19,.75),(b-a,.09,.07),H.M,.01)
        if b-a>.8:meander(H.RD,a+.12,b-.12,y-.155,2.62,.3)
    for c,w,hh in doors:
        box((c,y,hh),(w,.3,h-hh),H.W,0)
        for s in(-1,1):box((c+s*(w/2+.1),y-.18,0),(.24,.2,hh),H.M,.02)
        box((c,y-.2,hh),(w+.7,.26,.3),H.M,.02);box((c,y-.22,hh+.3),(w+.86,.34,.08),H.M,.015)
def plinth(x,y,h=.55,s=.95):
    box((x,y,0),(s+.16,s+.16,.09),H.M,.015);box((x,y,.09),(s,s,h-.16),H.M,.012);box((x,y,h-.07),(s+.12,s+.12,.07),H.M,.015)
def watch(x,y,yaw,reach=(.62,1.62),h=1.95,e=55,lift=0):
    """the night watchman: a hooded cloak to the floor, his lantern held out before him; faces +x at yaw 0"""
    put('observer_veiled',H.CL,h,yaw,(x,y,0));c,s=math.cos(math.radians(yaw)),math.sin(math.radians(yaw));r,z=reach
    f=lambda a,b,zz:(x+c*a-s*b,y+s*a+c*b,zz)
    cyl(f(.3,-.03,1.08),f(r,-.03,z),.018,H.BR);lantern(f(r,-.03,z+.02),e,1.)
def mistcard(y,z,half,col,a=1.,w=2000,x=0):
    """a soft band of haze standing across the view at y, thickest at height z, gone by +-half"""
    bpy.ops.mesh.primitive_plane_add(size=1,location=(x,y,z),rotation=(math.pi/2,0,0));o=bpy.context.object;o.scale=(w,2*half,1);m=bpy.data.materials.new('mist');m.use_nodes=True;nt=m.node_tree;N=nt.nodes;L=nt.links;N.clear();u=N.new('ShaderNodeOutputMaterial');e=N.new('ShaderNodeEmission');e.inputs[0].default_value=(*lin(col),1);t=N.new('ShaderNodeBsdfTransparent');mx=N.new('ShaderNodeMixShader');g=N.new('ShaderNodeNewGeometry');s=N.new('ShaderNodeSeparateXYZ');L.new(g.outputs['Position'],s.inputs[0]);d=N.new('ShaderNodeMath');d.operation='SUBTRACT';d.inputs[1].default_value=z;L.new(s.outputs[2],d.inputs[0]);ab=N.new('ShaderNodeMath');ab.operation='ABSOLUTE';L.new(d.outputs[0],ab.inputs[0]);mr=N.new('ShaderNodeMapRange');mr.interpolation_type='SMOOTHERSTEP';mr.inputs[1].default_value=0;mr.inputs[2].default_value=half;mr.inputs[3].default_value=a;mr.inputs[4].default_value=0;L.new(ab.outputs[0],mr.inputs[0]);L.new(mr.outputs[0],mx.inputs[0]);L.new(t.outputs[0],mx.inputs[1]);L.new(e.outputs[0],mx.inputs[2]);L.new(mx.outputs[0],u.inputs[0]);o.data.materials.append(m);o.visible_shadow=False;o.visible_glossy=False;o.visible_diffuse=False;return o
