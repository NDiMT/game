# gives the sixteen older families their second and third cut: what they had alone goes under k0, new parts under k1 and k2 (cuts1.glsl, cuts2.glsl). Safe to run again.
import json
def f(n,src,k0,under,new,bones={},k0at=None):
    p=f"w_{n}.json";d=json.load(open(p))
    for s in ("haft.glsl","plates.glsl",src):
        if s not in d["src"]: d["src"].append(s)
    b={"all":d["bones"]["all"]}
    for k,v in d["bones"].items(): b[k]=v
    order=list(b.items());out={}
    at=k0at or ["all",0,0,0]
    for k,v in order:
        if k in under and "k0" not in out: out["k0"]=at
        if k in under: v=["k0"]+v[1:]
        if k!="k0": out[k]=v
    out.setdefault("k0",at)
    for c in ("k1","k2"): out[c]=at
    for k,v in bones.items(): out[k]=v
    used=set()
    for k in k0: d["parts"][k]["bones"]=["k0"]
    for k,(fn,bone,box,tris,*c) in new.items(): d["parts"][k]={"fn":fn,"bones":bone if isinstance(bone,list) else [bone],"box":box,"tris":tris,"cell":c[0] if c else .0019,"ao":fn}
    for q in d["parts"].values(): used|=set(q["bones"])
    par={v[0] for v in out.values()}
    d["bones"]={k:v for k,v in out.items() if k in used or k in par or k[0]!="k"}
    json.dump(d,open(p,"w"),indent=1)
f("sword","cuts1.glsl",["blade"],["g1","g3"],{"b1":["z_sw1","k1",[-.012,.075,-.100,.012,.915,.03],1300],"w1":["z_bow1","k1",[-.013,-.18,-.14,.013,.105,-.01],380],"b2":["z_sw2","k2",[-.068,.055,-.068,.068,.97,.068],1500,.0021]})
f("mace","cuts1.glsl",["head"],["g1","g2","g3"],{"h1":["z_ma1","k1",[-.10,.34,-.10,.10,.695,.10],1900,.0021],"h2":["z_ma2","k2",[-.050,.35,-.158,.050,.66,.148],1800]})
f("spear","cuts1.glsl",["leaf"],["g2","g3"],{"l1":["z_sp1","k1",[-.028,.94,-.125,.028,1.51,.125],1500],"l2":["z_sp2","k2",[-.028,.94,-.075,.028,1.50,.085],1300]})
f("flail","cuts1.glsl",["ball"],["h2","h3"],{"z1":["z_fl1","k1",[-.095,.595,-.095,.095,.775,.095],1500],"z2":["z_fl2","k2",[-.075,.595,-.075,.075,.755,.080],1600,.0018]},k0at=["ball",0,.675,0])
f("knives","cuts1.glsl",["kn"],["g1","g2","g3"],{"z1":["z_kn1","k1",[-.030,-.120,-.150,.030,.265,.110],2700,.0019],"z2":["z_kn2","k2",[-.030,-.112,-.125,.030,.255,.125],2500,.0018]})
f("wand","cuts1.glsl",["claw","stone"],["g2","g3"],{"z1":["z_wa1","k1",[-.045,.29,-.045,.045,.435,.045],1300,.0015],"z2":["z_wa2","k2",[-.018,.29,-.07,.018,.45,.07],800,.0015]})
f("staff","cuts1.glsl",["crown","orb","moon"],["g2","g3"],{"z1":["z_st1","k1",[-.17,.60,-.135,.17,.975,.06],2100,.0024],"z2":["z_st2","k2",[-.03,.59,-.15,.03,.95,.15],1800,.0022]})
for n,s,L,t,j in (("bow",1.,.5,.125,[0,.2392,0.]),("longbow",1.35,.76,.135,[0,.3744,0.])):
    e=[0,.24*s,-.03];S=1. if n=="bow" else 1.45
    f(n,"cuts2.glsl",[],[],{"z1":["z_"+n[:2]+"1",["k1u","k1d"],[-.02,-.30*s,-.13,.02,.30*s,.004],900],"z2":["z_"+n[:2]+"2",["k2u","k2d"],[-.02,-.335*S,-.075,.02,.335*S,.004],700],
     "t1":["z_"+n[0]+"t1",["k1v","k1w"],[-.013,-L-.035,t-.08,.013,L+.035,t+.015],260],"t2":["z_"+n[0]+"t2",["k2v","k2w"],[-.016,-L-.05,t-.065,.016,L+.05,t+.018],260]},
     {**{f"k{c}u":["limbu",0,.09,-.01]+e for c in "12"},**{f"k{c}d":["limbd",0,-.09,-.01,0,-e[1],e[2]] for c in "12"},**{f"k{c}v":["limbu2"]+j+[0,L-.04,t] for c in "12"},**{f"k{c}w":["limbd2",0,-j[1],0,0,-L+.04,t] for c in "12"}})
f("crossbow","cuts2.glsl",["nose"],[],{"z1":["z_cr1","k1",[-.024,-.075,-.71,.024,.026,-.365],700],"z2":["z_cr2","k2",[-.118,-.06,-.53,.118,.062,-.365],1400]},{})
f("tome","cuts2.glsl",[],[],{"z1":["z_to1",["k1r","k1l"],[-.25,.045,-.235,.25,.135,.135],900],"y1":["z_to1b","k1",[-.055,-.14,.11,.055,.085,.17],400],"z2":["z_to2",["k2r","k2l"],[-.215,.05,-.21,.215,.185,.10],1500]},{f"k{c}{s}":[{"r":"right","l":"left"}[s],(.1 if s=="r" else -.1),.075,-.05] for c in "12" for s in "rl"})
f("skulls","cuts2.glsl",[],[],{"z1":["z_sk1",["k1a","k1b"],[-.385,-.045,-.055,.385,.13,.06],1400],"z2":["z_sk2",["k2a","k2b"],[-.345,-.02,-.10,.345,.145,.10],1900]},{f"k{c}{s}":[s,(-.26 if s=="a" else .26),0,0] for c in "012" for s in "ab"})
d=json.load(open("w_skulls.json"));d["parts"]["ca"]["bones"]=["k0a"];d["bones"].pop("k1",0);d["bones"].pop("k2",0);d["bones"].pop("k0",0);d["bones"].pop("k0b",0);d["bones"]["k0a"]=["a",-.26,0,0];d["bones"]["o1b"]=["b",.26,0,0];json.dump(d,open("w_skulls.json","w"),indent=1)
f("censer","cuts2.glsl",["ball"],["h1","h2","h3"],{"z1":["z_ce1","k1",[-.098,.395,-.173,.098,.590,.023],1700],"z2":["z_ce2","k2",[-.066,.395,-.141,.066,.595,-.009],1900,.0018]},k0at=["ball",0,.405,-.075])
f("bell","cuts2.glsl",["bel"],["g1","g2","g3"],{"z1":["z_be1","k1",[-.106,.08,-.106,.106,.318,.106],2000,.0021],"z2":["z_be2","k2",[-.072,.062,-.062,.072,.308,.062],1700,.0021]})
f("candlestick","cuts2.glsl",["arms"],["g2","g3"],{"z1":["z_ca1","k1",[-.13,.585,-.13,.13,.77,.13],2400,.0022],"z2":["z_ca2","k2",[-.088,.55,-.088,.088,.875,.088],1900,.0021]})
f("beads","cuts2.glsl",["c4"],["h2","h3"],{"z1":["z_ba1","k1",[-.032,.205,-.066,.032,.305,-.006],900,.0014],"z2":["z_ba2","k2",[-.055,.205,-.052,.055,.322,-.020],900,.0014]},k0at=["c4",0,.209,-.036])
