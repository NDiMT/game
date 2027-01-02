#!/usr/bin/env python3
# writes sdf/king.json: bones and parts of the King. python3 dark/king/sdf/king.py
import json,os,math
B={"hips":["",0,1.45,-.15,0,1.20,-.15],"spine":["hips",0,1.55,-.20,0,2.0,-.30],"chest":["spine",0,2.05,-.30,0,2.85,-.25],
"neck":["chest",0,2.98,-.02,0,3.20,.28],"head":["neck",0,3.28,.36,0,3.60,.42],"jaw":["head",0,3.27,.42,0,3.12,.58],
"ribl":["chest",.62,2.10,-.22,.12,2.10,.60],"ribr":["chest",-.62,2.10,-.22,-.12,2.10,.60],"heart":["chest",0,1.98,-.36,0,2.10,-.36],
"tg1":["chest",0,1.78,-.26,0,1.66,.30],"tg2":["tg1",0,1.66,.30,.02,1.38,.70],"tg3":["tg2",.02,1.38,.70,.02,.80,.82],"mant":["chest",0,2.95,-.35,0,2.55,-.45]}
def arm(s,m):
    j=lambda x,y,z:[round(x*m,4),round(y,4),round(z,4)]
    W=(1.42,1.06,.40)
    B["arm%s1"%s]=["chest"]+j(.92,2.82,-.10)+j(1.30,1.94,-.26);B["arm%s2"%s]=["arm%s1"%s]+j(1.30,1.94,-.26)+j(1.42,1.06,.40)
    B["hand"+s]=["arm%s2"%s]+j(*W)+j(W[0],W[1]-.24,W[2])
    import math
    for i in range(4):
        x=(i-1.5)*.076;Y=-.300-.022*math.cos((i-1.2)*1.1);L=[.37,.43,.40,.31][i]
        B["f%s%da"%(s,i)]=["hand"+s]+j(W[0]+x,W[1]+Y,W[2]+.006)+j(W[0]+x*1.10,W[1]+Y-.44*L,W[2]+.022)
        B["f%s%db"%(s,i)]=["f%s%da"%(s,i)]+j(W[0]+x*1.10,W[1]+Y-.44*L,W[2]+.022)+j(W[0]+x*1.1,W[1]+Y-L-.08,W[2]-.05)
    B["th"+s]=["hand"+s]+j(W[0]-.135,W[1]-.155,W[2]-.012)+j(W[0]-.24,W[1]-.42,W[2]-.07)
    B["leg%s1"%s]=["hips"]+j(.24,1.36,-.12)+j(.36,.80,.16);B["leg%s2"%s]=["leg%s1"%s]+j(.36,.80,.16)+j(.34,.17,-.10);B["foot"+s]=["leg%s2"%s]+j(.34,.17,-.10)+j(.36,.03,.28)
    B["rs%s1"%s]=["chest"]+j(1.12,2.80,-.18)+j(1.34,1.45,-.12);B["rs%s2"%s]=["rs%s1"%s]+j(1.34,1.45,-.12)+j(1.80,.08,.0)
arm("l",1);arm("r",-1)
B.update({"bk1":["chest",0,2.80,-.60,0,1.90,-.76],"bk2":["bk1",0,1.90,-.76,0,1.00,-.95],"bk3":["bk2",0,1.00,-.95,0,.12,-1.35],"tr1":["bk3",0,.12,-1.35,0,.08,-2.60],"tr2":["tr1",0,.08,-2.60,0,.06,-3.95],
"tab1":["hips",0,1.22,.22,0,.72,.34],"tab2":["tab1",0,.72,.34,0,.16,.32],
"d1":["rsl2",1.38,1.18,-.02,1.6,1.18,.10],"d2":["rsr2",-1.47,.95,-.04,-1.7,.95,.08],"d3":["bk1",.30,1.62,-.76,.30,1.62,-1.0],"d4":["bk2",-.48,.86,-1.0,-.48,.86,-1.2],
"c1":["hips",1.50,.10,.30,1.6,.05,.6],"c2":["hips",-1.50,.10,.18,-1.66,.05,.5],"skl":["hips",.42,1.28,.02,.72,.16,.22],"skr":["hips",-.42,1.28,.02,-.72,.16,.22]})
lens="const u=(y-2.06)/.94,o=Math.pow(Math.max(0,1-u*u),.42);"
P={
"trunk":dict(fn="k_trunk",box=[-1.16,.98,-.72,1.16,3.40,.72],tris=3100,cell=.0150,ao="k_mouth",paint="k_tpaint",drop="return z<-.36&&y>2.35&&Math.abs(x)<1.",
  mix=lens+"const f=sst(-.34,.16,z)*o;if(f>.01)return [x>0?'ribl':'ribr','chest',f];if(z>.02&&y>2.95)return ['neck','chest',sst(2.95,3.2,y)];return y<1.62?['hips','spine',sst(1.55,1.25,y)]:['chest','spine',sst(1.55,1.95,y)];"),
"teethl":dict(fn="k_teethl",box=[-.42,1.20,.24,.42,3.0,.90],tris=800,cell=.0092,ao="k_mouth",paint="k_zpaint",share=.34,mix=lens+"return ['ribl','chest',o];"),
"teethr":dict(fn="k_teethr",box=[-.42,1.20,.24,.42,3.0,.90],tris=800,cell=.0092,ao="k_mouth",paint="k_zpaint",share=.34,mix=lens+"return ['ribr','chest',o];"),
"gullet":dict(fn="k_gullet",box=[-.54,1.24,-.46,.54,2.72,.10],tris=850,cell=.0105,bones=["chest"],ao="k_gullet",share=.2),
"heart":dict(fn="k_heart",box=[-.17,1.76,-.52,.19,2.20,-.20],tris=170,cell=.0120,bones=["heart"],ao="k_heart",share=.3),
"tongue":dict(fn="k_tongue",box=[-.16,.76,-.38,.18,1.92,.94],tris=520,cell=.0085,bones=["tg1","tg2","tg3"],soft=.22,ao="k_tongue",share=.25),
"head":dict(fn="k_head",box=[-.28,2.96,-.04,.28,3.86,.88],tris=960,cell=.0088,bones=["head","neck"],soft=.1,ao="k_heads",paint="k_hpaint"),
"jaw":dict(fn="k_jaw",box=[-.20,2.70,.20,.20,3.34,.90],tris=420,cell=.0088,bones=["jaw"],ao="k_heads",paint="k_hpaint"),
"collar":dict(fn="k_collar",box=[-.92,2.82,-1.0,.92,3.74,.36],tris=950,cell=.0125,bones=["chest"],ao="k_collar",paint="k_paint",share=.25),
"mantle":dict(fn="k_mantle",box=[-1.56,1.92,-1.05,1.56,3.30,.72],tris=1300,cell=.0125,bones=["chest"],ao="k_body",paint="k_paint",share=.25),
"robe":dict(fn="k_robe",box=[-2.12,0,-1.90,2.12,2.92,.80],tris=3300,cell=.0215,bones=["chest","bk1","bk2","bk3","rsl1","rsl2","rsr1","rsr2"],soft=.75,ao="k_robe",paint="k_paint",share=.50),
"train":dict(fn="k_train",box=[-1.55,-.02,-4.2,1.55,.62,-.98],tris=1000,cell=.0215,bones=["bk3","tr1","tr2"],soft=.7,ao="k_train",paint="k_paint",share=.33,drop="return z>-1.32"),
"legs":dict(fn="k_legs",box=[-.62,-.02,-.36,.62,1.5,.50],tris=740,cell=.0120,bones=["legr1","legr2","footr","legl1","legl2","footl"],soft=.08,ao="k_low",paint="k_paint",share=.36),
"belt":dict(fn="k_belt",box=[-.48,.70,-.52,.48,1.50,.36],tris=540,cell=.0090,bones=["hips"],ao="k_low",paint="k_paint",share=.2),
"skirt":dict(fn="k_skirt",box=[-.95,.06,-.50,.95,1.34,.64],tris=1000,cell=.0135,bones=["hips","skl","skr"],soft=.35,ao="k_low",paint="k_paint",share=.3),
"tabard":dict(fn="k_tabard",box=[-.36,.06,.02,.36,1.24,.46],tris=360,cell=.0100,bones=["tab1","tab2"],soft=.4,ao="k_low",paint="k_bpaint",share=.3)}
for s,x0,x1 in(("l",.62,1.62),("r",-1.62,-.62)):
    P["arm"+s]=dict(fn="k_arm"+s,box=[x0,.86,-.56,x1,3.06,.62],tris=640,cell=.0120,bones=["arm%s1"%s,"arm%s2"%s],soft=.12,ao="k_arm"+s,paint="k_mpaint",share=.55)
    P["band"+s]=dict(fn="k_band"+s,box=[x0,.86,-.40,x1,1.80,.62],tris=210,cell=.0085,bones=["arm%s2"%s],ao="k_band"+s,share=.2)
    hx0,hx1=(1.10,1.70) if s=="l" else (-1.70,-1.10)
    P["hand"+s]=dict(fn="k_hand"+s,box=[hx0,.16,.22,hx1,1.16,.60],tris=1350,cell=.0078,bones=["hand"+s,"th"+s]+["f%s%d%s"%(s,i,c) for i in range(4) for c in "ab"],soft=.035,ao="k_hand"+s,paint="k_mpaint",share=.32)
for n,b in(("d1",[.94,.70,-.50,1.80,1.66,.50]),("d2",[-1.90,.46,-.54,-1.04,1.42,.42]),("d3",[-.20,1.14,-1.04,.80,2.10,-.50]),("d4",[-.98,.38,-1.30,.04,1.34,-.72])):
    o,a={"d1":((1.38,1.18,-.02),-1.05),"d2":((-1.47,.95,-.04),1.05),"d3":((.30,1.62,-.76),math.pi-.3),"d4":((-.48,.86,-1.0),math.pi+.4)}[n]
    P[n]=dict(fn="k_"+n,box=b,tris=260,cell=.0140,bones=[n],ao="k_"+n,share=.0,drop="return (x-(%g))*%.4f+(z-(%g))*(%.4f)<-.07"%(o[0],-math.sin(a),o[2],math.cos(a)))
P["c1"]=dict(fn="k_c1",box=[1.04,-.02,-.50,1.90,.28,.80],tris=230,cell=.0090,bones=["c1"],ao="k_c1",paint="k_paint",share=0)
P["c2"]=dict(fn="k_c2",box=[-2.06,-.02,-.56,-1.0,.28,.66],tris=230,cell=.0090,bones=["c2"],ao="k_c2",paint="k_paint",share=0)
o=os.path.join(os.path.dirname(os.path.abspath(__file__)),"king.json")
open(o,"w").write(json.dumps({"all":{"share":.3},"bones":B,"parts":P},indent=1))
print(len(B),"bones",sum(p["tris"] for p in P.values()),"triangles",sum(p["tris"]*(p.get("share",.3)) for p in P.values()))
