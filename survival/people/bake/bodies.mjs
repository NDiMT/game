// node people/bake/bodies.mjs [odile barnaby ...]      sculpts the people: people/body/<who>.bin (pieces PIECES, each fine and coarse) and people/body/joints.json
// Bind pose: feet on 0, looks to +z, left is +x, arms and legs hang straight down. Bones: kit.mjs BONES.
import * as s from "../../tools/bake/sdf.mjs";import * as k from "./kit.mjs";import {mat} from "../../looks/ember/bake/mats.mjs";import path from "node:path";import fs from "node:fs";import {fileURLToPath} from "node:url";
const {ball,egg,limb,box,drum,ring,tube,bez,blend,both,plane,put,M,mul,Body,ss,lin,mixc}=s,{loft,cap,eye,rig,flip,move,join,sdf}=k;
const H=Math.hypot,sin=Math.sin,cos=Math.cos,ab=Math.abs,mx=Math.max,mn=Math.min,PI=Math.PI;
export const here=path.dirname(fileURLToPath(import.meta.url));
export const PIECES=["body","hat","hands","boots","socks","cape","straps"];                // what can be taken off; "body" always shows; straps: of a pack
export const L=h=>lin(h);
// --- who stands how ------------------------------------------------------------------------
export const J={
 odile:{hip:[0,.79,0],chest:[0,.98,0],head:[0,1.36,.005],sh:[.175,1.25,-.005],ua:.27,fa:.25,th:[.085,.77,0],tl:.34,sl:.31,hand:1.22,big:1.33,top:.56,eye:[.064,.268,.118],mouth:[.006,.142,.11],shut:1.0},
 barnaby:{hip:[0,.62,0],chest:[0,.78,0],head:[0,1.12,.03],sh:[.265,1.02,-.005],ua:.235,fa:.215,th:[.12,.60,0],tl:.255,sl:.225,hand:1.32,big:1.25,top:.50,eye:[.066,.262,.146],mouth:[0,.128,.19],shut:1.0},
 tuva:{hip:[0,.63,0],chest:[0,.79,0],head:[0,1.12,.02],sh:[.30,1.035,-.01],ua:.245,fa:.23,th:[.125,.61,0],tl:.26,sl:.23,hand:1.42,big:1.26,top:.50,eye:[.070,.245,.128],mouth:[.008,.118,.15],shut:1.0},
 lucian:{hip:[0,.84,0],chest:[0,1.02,0],head:[0,1.39,.06],sh:[.17,1.28,.01],ua:.29,fa:.27,th:[.08,.82,0],tl:.37,sl:.34,hand:1.27,big:1.31,top:.51,eye:[.058,.275,.118],mouth:[-.004,.135,.12],shut:1.0}};
for(const j of Object.values(J)){const b=j.big||1;if(j.eye){j.eye=j.eye.map((v,i)=>+(v*b+j.head[i]).toFixed(4));j.mouth=j.mouth.map((v,i)=>+(v*b+j.head[i]).toFixed(4));j.crown=+(j.head[1]+j.top*b).toFixed(4);}}
// --- skins -----------------------------------------------------------------------------------
const soft=(a,b,w)=>w<.02?[a]:w>.98?[b]:[a,b,w];
export const trunk=j=>(x,y)=>soft("hip","chest",ss(j.hip[1]-.02,j.chest[1]+.12,y));
// a skirt: over the hip it belongs to the trunk, below it goes with both thighs, more with the nearer one
export const skirt=(j,rx)=>(x,y,z)=>y>j.hip[1]-.03?trunk(j)(x,y):["thighR","thighL",mx(0,mn(1,.5+.62*x/rx))];
const armSkin=(j,S)=>(x,y)=>{const e=j.sh[1]-j.ua;return soft("farm"+S,"uarm"+S,ss(e-.05,e+.05,y));};
const legSkin=(j,S)=>(x,y)=>{const e=j.th[1]-j.tl;return soft("shin"+S,"thigh"+S,ss(e-.05,e+.05,y));};
// --- common parts -----------------------------------------------------------------------------
// sleeve or bare arm, straight down: r = [shoulder, middle, elbow, middle, wrist]
export function arm(j,r,o={}){const[x,y,z]=j.sh,e=y-j.ua,w=e-j.fa,c=o.col;const rows=[{y:y+r[0]*.95,rx:.012,rz:.012,ao:.9},{y:y+r[0]*.62,rx:r[0]*.80,rz:r[0]*.80},{y:y-.01,rx:r[0],rz:r[0]*1.06},{y:(y*.55+e*.45),rx:r[1],rz:r[1]*1.05},{y:e+.055,rx:r[2]*1.0,rz:r[2]*1.04},{y:e,rx:r[2]*1.03,rz:r[2]*1.06},{y:e-.055,rx:(r[2]+r[3])/2,rz:(r[2]+r[3])/2},{y:(e*.4+w*.6),rx:r[3],rz:r[3]},{y:w+(o.short||0),rx:r[4],rz:r[4]}].map(q=>({...q,x,z}));
  return loft(rows,{segs:o.segs||9,slo:5,col:c,th:o.th,gl:o.gl,code:o.code,fold:o.fold});}
export function both2(j,piece,skin){return join(rig(piece,skin(j,"L")),rig(flip(piece),skin(j,"R")));}
export function leg(j,r,o){const[x,y,z]=j.th,e=y-j.tl,w=e-j.sl;const rows=[{y:y+.05,rx:r[0]*.9,rz:r[0]*.95},{y:y-.10,rx:r[0],rz:r[0]*1.05},{y:e+.055,rx:r[1],rz:r[1]*1.05},{y:e,rx:r[1]*1.02,rz:r[1]*1.08},{y:e-.055,rx:r[1],rz:r[1]},{y:(e+w)/2,rx:r[2],rz:r[2]*1.04},{y:w+(o.short||.02),rx:r[3],rz:r[3]}].map(q=>({...q,x,z}));return loft(o.hid?rows.slice(3):rows,{segs:o.hid?6:8,slo:o.hid?4:5,...o});}
// the hand, hanging: wrist at 0, fingers down, palm to -x (left hand); pieces of it: palm with thumb, fingers that close
export function hand(col,sc,o={}){const m=mat(col,{tr:.5,tau:.05,gl:o.gl||.28,th:()=>o.th??.3}),p=new Body(),f=new Body();
  p.add(blend(.022,limb([0,.02,0],[0,-.02,0],.030,.036),egg(0,-.062,0,.030,.050,.046),tube([[-.004,-.040,.030],[-.022,-.068,.062],[-.042,-.100,.066]],t=>.021-.003*t)),m);
  for(let i=0;i<3;i++){const z=(i-1)*.030,l=i===1?1.06:1;f.add(tube([[.002,-.092,z],[-.006,-.128*l,z*1.08],[-.034,-.152*l,z*1.08],[-.058,-.146*l,z*1.05]],t=>.0185-.003*t),m,{k:.008});}
  const P=sdf(p,{cell:.0062,tris:110,lo:36,ao:.1}),F=sdf(f,{cell:.0058,tris:130,lo:36,ao:.08});return [move(P,[0,0,0],[0,0,0],sc),move(F,[0,0,0],[0,0,0],sc)];}
export const wrist=j=>[j.sh[0],j.sh[1]-j.ua-j.fa,j.sh[2]];
export function hands(j,col,o){const[P,F]=hand(col,j.hand,o),w=wrist(j),a=move(P,w),b=move(F,w);return join(rig(a,"handL"),rig(b,"gripL"),rig(flip(a),"handR"),rig(flip(b),"gripR"));}
export const ankle=j=>[j.th[0],j.th[1]-j.tl-j.sl,j.th[2]];
export function feet(j,piece){const a=ankle(j),q=move(piece,[a[0],0,a[2]]);return join(rig(q,"footL"),rig(flip(q),"footR"));}
// a boot, sole on 0, ankle over 0/0
export function boot(c,o={}){const b=new Body(),w=o.w||1,l=o.l||1,up=mat(c,{gl:o.gl??.55,code:1}),so=mat(o.sole||"#2c1e30",{gl:.4,code:1});b.add(blend(.05,egg(0,.072,.095*l,.068*w,.060,.105*l),egg(0,.08,-.012,.058*w,.070,.068),limb([0,.09,-.012],[0,o.h||.20,-.014],.055*w,.062*w)),up);b.add(both(egg(0,.012,.052*l,.076*w,.034,.150*l),plane(0,-1,0,0),.006),so);if(o.heel)b.add(box(0,.012,-.05,.052*w,.022,.035,.01),so);
  if(o.cuff)b.add(ring(0,(o.h||.20),-.014,.060*w,.016,.02),mat(o.cuff,{gl:.25,tr:.2}));if(o.more)o.more(b,w,l);return sdf(b,{cell:.0085,tris:o.tris||132,lo:42,ao:.2});}
export function sock(c,d){const b=new Body();b.add(blend(.04,egg(0,.052,.075,.050,.044,.088),egg(0,.06,-.012,.045,.055,.052),limb([0,.07,-.012],[0,.19,-.012],.042,.045)),mat((x,y,z)=>z>.11?L(d):L(c),{tr:.3,tau:.05,gl:.15}));return sdf(b,{cell:.0085,tris:110,lo:40,ao:.2});}
// --- the face: eyes with lids, brows, mouth. Everything in the head's own place (neck joint at 0)
export function face(o){const[ex,ey,ez]=o.eye,r=o.r,sk=L(o.skin),dk=L(o.lidc||o.skin),lash=L(o.lash||"#241428"),P=[],B={};
  for(const[S,q]of[["L",1],["R",-1]]){const c=[q*ex,ey,ez],lid=(o.lid||[24,24])[q>0?0:1],roll=(o.roll||0)*q;
    P.push(rig(eye(c,r,{pupil:L("#120a1c"),iris:L(o.iris||"#5a3a6a"),white:L(o.white||"#efe4da"),pr:o.pr||27,ir:o.ir||50}),"eye"+S));
    P.push(rig(cap([c[0]+.30*r,c[1]+.36*r,c[2]+r*.745],r*.18,{a:[-90,90],b:[-90,90],na:2,nb:3,la:1,lb:2,col:L("#fffaf0"),code:4}),"eye"+S));
    P.push(rig(join(cap(c,r*1.10,{a:[lid,125],b:[-86,86],na:3,nb:6,rot:[0,0,roll],col:(i,j)=>mixc(dk,sk,ss(.2,.8,i)),gl:.35}),cap(c,r*1.135,{a:[lid-5,lid+9],b:[-80,80],na:1,nb:6,rot:[0,0,roll],col:lash,gl:.5})),"lid"+S));
    P.push(rig(cap(c,r*1.09,{a:[-120,o.low||-40],b:[-84,84],na:2,nb:5,rot:[0,0,roll*.5],col:(i,j)=>mixc(sk,dk,i),gl:.3}),"head"));
    if(o.brow){const w=o.brow,b=loft([{y:-.5,rx:.25,rz:.3},{y:-.3,rx:.85,rz:.8},{y:.05,rx:1,rz:1},{y:.38,rx:.6,rz:.7},{y:.5,rx:.12,rz:.2}].map(z=>({y:z.y*w.l,rx:z.rx*w.t,rz:z.rz*w.t*.7,x:(.25-z.y*z.y)*w.arch})),{segs:5,slo:3,col:L(w.c),gl:.25,th:.2});P.push(rig(move(b,[q*(ex+w.dx),ey+w.y+(q>0?w.up||0:0),ez+w.z],[0,q*(w.turn||18),90-q*w.tilt]),"brow"+S));}}
  return join(...P);}
// one shape pressed on the skin after it is thinned
export const on=(F,o)=>{const d=k.empty(),l=k.empty();const q={F:F.f,c:[0,0,0],r:1,rot:[0,0,0],...o};s.patch(d,{...q,rings:o.rings||2,segs:o.segs||12});s.patch(l,{...q,rings:1,segs:7});return {fine:k.wind(d),lo:k.wind(l)};};
export const mouth=(F,o)=>{const c=L("#3a1226"),t=L("#a84a58");return rig(on(F,{at:[0,0],ru:o.w,rv:o.w*.5,up:.004,rings:3,segs:16,code:1,gl:.4,ao:.95,warp:(u,v)=>[o.x+u*o.w,o.y+o.w*((o.smirk||0)*u+(o.smile||0)*u*u+v*(o.h||.42)*(1-.55*u*u))],col:(q,u,v,vv)=>[q>.85?L(o.lip||"#8a3a44"):vv<-.25?t:c,.05]}),"mouth");};
// turned things (hats, cuffs, buttons): [[y, radius, colour?], ...], each step an edge of its own
const G="#f0b85a";
export const pot=(rows,c,o={})=>{const R=[];rows.forEach((q,i)=>{const[y,r]=q;const n=rows[i+1];if(!n)return;const cc=n[2]||o.c2||c;R.push([{y,rx:mx(r,.001),rz:mx(r,.001)*(o.oval||1),c:cc},{y:n[0],rx:mx(n[1],.001),rz:mx(n[1],.001)*(o.oval||1),c:cc}]);});return join(...R.map(two=>loft(two,{segs:o.segs||14,slo:o.slo||7,hard:1,gl:two[0].c===G?.8:(o.gl??.45),code:two[0].c===G?2:(o.code||0),th:o.th??.1,col:L(two[0].c)})));};
const pin=(a,b,t)=>mx(0,1-H(a[0]-b[0],a[1]-b[1],a[2]-b[2])/t);
const Z={};
// the trunk of each (rows of a loft, from the neck down): clothes are made over it (gear.mjs)
export const TRUNK={
 odile:[{y:1.385,rx:.050,rz:.052,z:.004,ao:.5},{y:1.335,rx:.062,rz:.060,ao:.6},{y:1.295,rx:.135,rz:.085},{y:1.235,rx:.172,rz:.112},{y:1.14,rx:.164,rz:.122},{y:1.03,rx:.128,rz:.104},{y:.965,rx:.116,rz:.098},{y:.88,rx:.146,rz:.122},{y:.77,rx:.172,rz:.148},{y:.62,rx:.190,rz:.168}],
 barnaby:[{y:1.15,rx:.085,rz:.085,z:.01,ao:.5},{y:1.10,rx:.115,rz:.10,z:.005,ao:.6},{y:1.065,rx:.205,rz:.145},{y:.99,rx:.255,rz:.195,z:.005},{y:.88,rx:.272,rz:.236,z:.015},{y:.76,rx:.288,rz:.268,z:.028},{y:.66,rx:.284,rz:.262,z:.024},{y:.57,rx:.278,rz:.245,z:.010},{y:.47,rx:.292,rz:.258,z:.004}],
 tuva:[{y:1.16,rx:.075,rz:.075,ao:.5},{y:1.115,rx:.105,rz:.09,ao:.65},{y:1.085,rx:.225,rz:.125},{y:1.02,rx:.278,rz:.155},{y:.92,rx:.250,rz:.182,z:.014},{y:.80,rx:.204,rz:.160,z:.008},{y:.71,rx:.222,rz:.176,z:.0},{y:.62,rx:.245,rz:.190,z:-.004},{y:.55,rx:.230,rz:.176},{y:.505,rx:.12,rz:.10,ao:.5}],
 lucian:[{y:1.43,rx:.048,rz:.050,z:.03,ao:.5},{y:1.38,rx:.058,rz:.058,z:.02,ao:.6},{y:1.335,rx:.130,rz:.080},{y:1.27,rx:.165,rz:.100},{y:1.17,rx:.150,rz:.110,z:.004},{y:1.05,rx:.122,rz:.100},{y:.97,rx:.118,rz:.098},{y:.88,rx:.135,rz:.108},{y:.81,rx:.132,rz:.106},{y:.76,rx:.07,rz:.06,ao:.5}]};
// ================================================================ ODILE, undertaker
Z.odile=()=>{const j=J.odile,body=[],hat=[],cape=[];const bl=L("#3d3164"),bl2=L("#57478a"),trim=L("#a683dc"),iv="#f2e6d8";
  const fold=(u,v,y)=>.07*ss(.72,.25,y)*cos(u*2*PI*8+.4);
  const dress=loft([...TRUNK.odile,{y:.45,rx:.212,rz:.194},{y:.30,rx:.236,rz:.222},{y:.205,rx:.256,rz:.244,ao:.8},{y:.20,rx:.20,rz:.19,ao:.3}],{segs:18,slo:9,fold,gl:.45,th:.10,col:(x,y,z,u)=>y<.245?trim:mixc(bl2,bl,ss(.2,.9,y)),ao:(u,v,p)=>1-.35*ss(.16,.0,ab(p[0]))*0});
  body.push(rig(dress,skirt(j,.2)));
  // a row of jet buttons, a silver chain with a folding rule
  const bt=new Body();for(let i=0;i<5;i++)bt.add(ball(0,1.20-i*.062,[.118,.124,.120,.110,.104][i],.0125),mat("#b9c2dc",{gl:.95,code:2}));body.push(rig(sdf(bt,{cell:.0045,tris:40,lo:20}),trunk(j)));
  const ch=new Body();ch.add(tube(bez([-.105,.985,.07],[-.10,.90,.13],[.02,.89,.16],[.09,.975,.085],8),.008),mat("#c9d2e6",{gl:.95,code:2}));ch.add(put(box(0,0,0,.030,.055,.012,.006),[-.135,.90,.085],[6,-50,8]),mat("#f0c860",{gl:.5,tr:.2}));body.push(rig(sdf(ch,{cell:.005,tris:80,lo:24}),"hip"));
  const sl=arm(j,[.066,.054,.048,.046,.064],{col:(x,y)=>y<.755?trim:mixc(bl,bl2,ss(1.1,.8,y)),gl:.4});body.push(both2(j,sl,armSkin));
  const wr=wrist(j),cf=loft([{y:wr[1]+.035,rx:.052,rz:.054},{y:wr[1]-.012,rx:.054,rz:.056},{y:wr[1]-.016,rx:.03,rz:.03,ao:.4}].map(q=>({...q,x:wr[0],z:wr[2]})),{segs:8,slo:5,hard:1,col:L(iv),th:.4});body.push(join(rig(cf,"handL"),rig(flip(cf),"handR")));
  body.push(both2(j,leg(j,[.07,.055,.045,.04],{col:L("#2a2040"),th:.05,hid:1}),legSkin));
  // collar that stands round the neck, white inside
  const nk=loft([{y:1.33,rx:.075,rz:.070},{y:1.385,rx:.082,rz:.078,z:.004},{y:1.395,rx:.066,rz:.062,z:.004,ao:.5}],{segs:10,slo:6,hard:1,col:L(iv),th:.4});body.push(rig(nk,"chest"));
  // the cape: shoulders, open in front; its collar stands up behind the head
  const pu=L("#8340d0"),pl=L("#ab6cf2"),pd=L("#6230a8"),gold=L("#f0b85a"),U0=.205,U1=.795;
  const cp=loft([{y:1.345,rx:.088,rz:.080,ao:.7},{y:1.335,rx:.185,rz:.120},{y:1.285,rx:.268,rz:.160},{y:1.16,rx:.300,rz:.190,z:-.01},{y:.98,rx:.268,rz:.208,z:-.018},{y:.82,rx:.284,rz:.238,z:-.026},{y:.66,rx:.306,rz:.270,z:-.034},{y:.53,rx:.326,rz:.298,z:-.04},{y:.515,rx:.322,rz:.296,z:-.04}],{segs:18,slo:8,u0:U0,u1:U1,gl:.38,th:.34,fold:(u,v,y)=>.06*ss(1.15,.55,y)*cos((u-.5)*2*PI*6.5),col:(x,y,z,u,v)=>{const e=mn(u-U0,U1-u);return v>7.3||e<.012?gold:mixc(pd,mixc(pu,pl,ss(.9,1.3,y)),ss(.45,.95,y));}});
  cape.push(rig(cp,(x,y,z)=>y>1.24?["chest"]:["chest","tail",ss(1.24,.70,y)*.94]));
  const col=loft([{y:1.325,rx:.098,rz:.086},{y:1.40,rx:.135,rz:.118,z:-.012},{y:1.475,rx:.172,rz:.150,z:-.02},{y:1.482,rx:.166,rz:.144,z:-.02}],{segs:12,slo:6,u0:.235,u1:.765,gl:.4,th:.35,fold:(u,v)=>v>1.5?.12*cos((u-.5)*2*PI*1.0)*.5:0,col:(x,y,z,u,v)=>v>2.3?gold:mixc(pd,pl,ss(1.33,1.47,y))});cape.push(rig(col,"chest"));
  const cl=new Body();cl.add(egg(.055,1.305,.100,.024,.024,.014),mat("#f0b85a",{gl:.9,code:2}));cl.add(egg(-.055,1.305,.100,.024,.024,.014),mat("#f0b85a",{gl:.9,code:2}));cl.add(tube([[.05,1.30,.108],[0,1.287,.118],[-.05,1.30,.108]],.007),mat("#f0b85a",{gl:.9,code:2}));cape.push(rig(sdf(cl,{cell:.005,tris:60,lo:24}),"chest"));
  // head
  const sk="#f1d3c6",h=blend(.055,egg(0,.285,-.005,.158,.205,.172),egg(0,.165,.040,.092,.105,.100),egg(0,.105,.062,.050,.045,.048),egg(.080,.215,.098,.046,.036,.040),egg(-.080,.215,.098,.046,.036,.040));
  const nose=blend(.02,limb([0,.305,.150],[0,.215,.232],.021,.027),ball(0,.196,.240,.031));const ear=x=>put(egg(0,0,0,.018,.050,.032),[x*.158,.245,.0],[0,x*20,x*-6]);const skinF=blend(.03,h,nose);
  const co=(x,y,z)=>{let c=L(sk);c=mixc(c,L("#e08a86"),.55*mx(pin([ab(x),y,z],[.085,.205,.14],.07),pin([x,y,z],[0,.19,.26],.05)));c=mixc(c,L("#b98fc0"),.5*pin([ab(x),y,z],[.066,.275,.15],.075));return c;};
  const b=new Body();b.add(skinF,mat(co,{tr:.55,tau:.06,gl:.3,th:()=>.28}));b.add(blend(.0,ear(1),ear(-1)),mat("#eec2b4",{tr:.6,gl:.25}),{k:.012});b.add(limb([0,-.03,-.005],[0,.12,.0],.046,.050),mat(sk,{th:()=>.2}),{k:.03});
  const hd=[];hd.push(rig(sdf(b,{cell:.0085,tris:520,lo:170,ao:.25,focus:[[0,.22,.2,.11,2.2]]}),"head"));
  const fc=face({eye:[.064,.268,.118],r:.047,skin:sk,lidc:"#b58ac0",lid:[30,38],roll:-9,low:-36,iris:"#6a4aa0",brow:{l:.092,t:.0125,c:"#241a3c",y:.070,z:.040,dx:.006,arch:.16,tilt:10,turn:16,up:.026}});
  hd.push(fc);hd.push(mouth(skinF,{x:.006,y:.142,w:.040,smirk:.16,smile:.28,lip:"#a03a5c",h:.6}));
  const hr=new Body(),hc=mat((x,y,z)=>mixc(L("#2c2450"),L("#4d4088"),ss(.3,.5,y)),{tr:.15,gl:.75}),Hh=(pts,r,m=hc)=>hr.add(tube(bez(...pts,8),r),m,{k:.02});
  hr.add(blend(.03,egg(0,.33,-.045,.170,.180,.160)),hc);
  for(const q of[-1,1]){Hh([[q*.02,.47,.13],[q*.12,.44,.14],[q*.175,.34,.07],[q*.165,.22,-.02]],t=>.045-.018*t);}
  hr.sub(egg(0,.255,.145,.140,.165,.120),{k:.01});
  hr.add(blend(.03,egg(0,.20,-.185,.095,.085,.070),ring(0,.20,-.20,.05,.03)),hc,{k:.015});
  Hh([[.01,.475,.120],[.05,.50,.06],[.06,.50,-.06],[.03,.40,-.19]],t=>.018-.004*t,mat("#e8e4f4",{tr:.3,gl:.6}));
  hd.push(rig(sdf(hr,{cell:.0095,tris:330,lo:100,ao:.3}),"head"));
  // hat: a small drum on one side, blue feather
  const hp=[-.045,.470,.02],hro=[-8,0,13];hat.push(rig(move(pot([[-.016,.05],[-.016,.142],[.002,.146],[.004,.092],[.004,.094,G],[.032,.095,G],[.032,.090],[.105,.102],[.112,.094],[.110,0]],"#4a3678"),hp,hro),"hat"));
  const fth=(x,y,z)=>{const t=mx(0,mn(1,y/.36));return H(mx(ab(x+.035*sin(t*6)*.3)-.046*Math.sqrt(mx(0,sin(PI*mn(1,t*.92+.08))))-.004,0),mx(y-.36,-y,0),0)*.8+mx(ab(z-.20*t*t*t+.05*t)-.006,0)*.7-.002;};
  const f2=new Body();f2.add(put({f:fth,b:[0,.18,.06,.30]},[hp[0]-.075,hp[1]+.02,hp[2]-.01],[-38,24,16]),mat((x,y,z)=>mixc(L("#2f7fe0"),L("#7fd0ff"),ss(.50,.80,y)),{tr:.9,tau:.03,gl:.5,th:()=>.6}));
  hat.push(rig(sdf(f2,{cell:.008,tris:120,lo:40,ao:.2}),"hat"));
  const at=q=>move(q,j.head,[0,0,0],j.big);return {body:join(...body,...hd.map(at)),hat:join(...hat.map(at)),cape:join(...cape),hands:hands(j,sk),boots:feet(j,boot("#2c2244",{w:.86,l:.95,h:.17,heel:1})),socks:feet(j,sock("#8a8098","#c9bfd6"))};};
// ================================================================ BARNABY, postman
Z.barnaby=()=>{const j=J.barnaby,body=[],hat=[],cape=[],hd=[];const bl=L("#2f58b4"),bd=L("#223f8c"),br=G,sk="#e9ab86";
  const coat=loft([...TRUNK.barnaby,{y:.437,rx:.299,rz:.265,z:.004},{y:.430,rx:.300,rz:.266,z:.004},{y:.395,rx:.306,rz:.272,z:.004},{y:.39,rx:.26,rz:.23,ao:.3}],{segs:18,slo:10,gl:.4,th:.1,fold:(u,v,y)=>.035*ss(.62,.42,y)*cos(u*2*PI*6),col:(x,y,z,u)=>y<.433?L("#e2b25a"):ab(x)<.012&&z>0&&y<1.08?bd:mixc(bd,bl,ss(.4,.85,y))});
  body.push(rig(coat,skirt(j,.26)));
  const bt=new Body();for(const q of[-1,1])for(let i=0;i<4;i++){const y=1.0-i*.095;bt.add(ball(q*.075,y,[.188,.232,.262,.272][i],.0165),mat(br,{gl:.95,code:2}));}body.push(rig(sdf(bt,{cell:.0055,tris:96,lo:32}),trunk(j)));
  const belt=loft([{y:.635,rx:.288,rz:.266},{y:.632,rx:.300,rz:.276},{y:.588,rx:.298,rz:.268},{y:.585,rx:.284,rz:.252}].map(q=>({...q,z:.016})),{segs:20,slo:9,hard:1,col:L("#6b3c28"),gl:.5});body.push(rig(belt,"hip"));
  body.push(rig(move(loft([{y:-.008,rx:.030,rz:.034},{y:.010,rx:.030,rz:.034},{y:.012,rx:.020,rz:.024},{y:.011,rx:.001,rz:.001}],{segs:8,slo:5,hard:1,pw:.5,col:L(br),gl:.9,code:2}),[0,.61,.284],[90,0,0]),"hip"));
  body.push(both2(j,arm(j,[.088,.076,.066,.064,.074],{col:(x,y)=>y<.625?bd:mixc(bd,bl,ss(.6,.95,y)),gl:.38}),armSkin));
  const wr=wrist(j),cf=loft([{y:wr[1]+.055,rx:.079,rz:.081},{y:wr[1]-.006,rx:.080,rz:.082},{y:wr[1]-.01,rx:.05,rz:.05,ao:.4}].map(q=>({...q,x:wr[0],z:wr[2]})),{segs:9,slo:5,hard:1,col:(x,y)=>y>wr[1]+.04?L(br):L("#d8452c"),gl:.4});body.push(join(rig(cf,"farmL"),rig(flip(cf),"farmR")));
  body.push(both2(j,leg(j,[.115,.085,.072,.066],{col:L("#1f3268"),th:.06}),legSkin));
  const cl=loft([{y:1.085,rx:.155,rz:.130,z:.0},{y:1.15,rx:.125,rz:.118,z:.005},{y:1.155,rx:.095,rz:.09,z:.005,ao:.4}],{segs:12,slo:6,hard:1,col:L("#d8452c"),th:.2});body.push(rig(cl,"chest"));
  // satchel on a strap
  const rd=L("#cf3f26"),rdd=L("#8e2418");const S=[[.13,1.105,-.06],[.17,1.095,.03],[.09,.98,.212],[-.08,.80,.292],[-.24,.64,.20],[-.30,.56,.02]],S2=[[.13,1.105,-.06],[.02,.98,-.215],[-.16,.78,-.25],[-.29,.60,-.10]];
  const st=new Body();st.add(tube(S,.0165),mat("#8e2418",{gl:.5}));st.add(tube(S2,.0165),mat("#8e2418",{gl:.5}));cape.push(rig(sdf(st,{cell:.009,tris:120,lo:44}),(x,y,z)=>soft("hip","chest",ss(.62,.85,y))));
  const sa=new Body();sa.add(put(box(0,0,0,.060,.115,.150,.030),[-.345,.470,.01],[0,0,-4]),mat((x,y,z)=>mixc(rdd,rd,ss(.36,.55,y)),{gl:.5,tr:.15}));sa.add(put(box(0,0,0,.066,.060,.156,.022),[-.350,.535,.01],[0,0,-4]),mat("#e0553a",{gl:.55,tr:.15}));sa.add(put(box(0,0,0,.010,.022,.026,.006),[-.416,.476,.01],[0,0,-4]),mat(br,{gl:.95,code:2}));
  sa.add(put(box(0,0,0,.008,.075,.050,.004),[-.335,.625,-.03],[16,10,-4]),mat("#f4ead6",{gl:.2,tr:.5,th:()=>.5}));sa.add(put(box(0,0,0,.008,.070,.045,.004),[-.352,.610,.055],[-12,-8,-6]),mat("#a8c8e8",{gl:.2,tr:.5,th:()=>.5}));
  cape.push(rig(sdf(sa,{cell:.009,tris:190,lo:60,ao:.25}),()=>["hip","tail",.42]));
  // head
  const h=blend(.06,egg(0,.285,-.005,.178,.195,.178),egg(0,.185,.030,.168,.130,.150),egg(.095,.200,.108,.058,.046,.046),egg(-.095,.200,.108,.058,.046,.046)),nose=blend(.03,limb([0,.265,.165],[0,.215,.205],.026,.034),egg(0,.196,.228,.052,.046,.046)),ear=x=>put(egg(0,0,0,.022,.052,.040),[x*.182,.240,-.005],[0,x*24,x*-8]),skinF=blend(.02,h,nose);
  const co=(x,y,z)=>{let c=L(sk);c=mixc(c,L("#e0604c"),.75*mx(pin([x,y,z],[0,.19,.25],.075),.75*pin([ab(x),y,z],[.105,.205,.14],.07)));return mixc(c,L("#b27a86"),.55*pin([ab(x),y,z],[.066,.222,.16],.05));};
  const b=new Body();b.add(skinF,mat(co,{tr:.55,tau:.06,gl:.32,th:()=>.28}));b.add(blend(0,ear(1),ear(-1)),mat("#e2906f",{tr:.6,gl:.25}),{k:.012});b.add(limb([0,-.03,-.005],[0,.10,.0],.07,.075),mat(sk),{k:.03});
  hd.push(rig(sdf(b,{cell:.009,tris:390,lo:140,ao:.25,focus:[[0,.22,.2,.12,2.2]]}),"head"));
  hd.push(face({eye:[.066,.262,.146],r:.042,skin:sk,lidc:"#d08a70",lid:[30,30],roll:11,low:-30,iris:"#4a7ab8",brow:{l:.088,t:.021,c:"#b06a2c",y:.058,z:.036,dx:.012,arch:.10,tilt:16,turn:22}}));
  const hc=mat((x,y,z)=>mixc(L("#cc8036"),L("#fac668"),ss(-.10,.22,y)*.8+.2*sin(x*90+y*40)),{tr:.3,tau:.05,gl:.45,th:()=>.25}),bb=new Body(),T=(pts,r,o)=>bb.add(tube(bez(...pts,8),r),hc,{k:.022,...o});
  bb.add(blend(.05,egg(0,.045,.115,.150,.120,.090),egg(.115,.095,.055,.075,.110,.075),egg(-.115,.095,.055,.075,.110,.075),egg(0,-.055,.135,.085,.095,.060)),hc);
  for(const q of[-1,1]){T([[q*.15,.10,.10],[q*.17,-.02,.12],[q*.10,-.10,.13],[q*.05,-.14,.15]],t=>.045-.026*t);bb.add(tube(bez([q*.008,.158,.232],[q*.06,.172,.238],[q*.12,.130,.205],[q*.175,.155,.155],8),t=>.033-.018*t),hc,{k:.006});bb.add(blend(.03,limb([q*.160,.27,.03],[q*.166,.12,.04],.014,.045)),hc,{k:.03});}
  hd.push(rig(sdf(bb,{cell:.0095,tris:330,lo:110,ao:.35}),(x,y,z)=>y<.115?["head","hair",ss(.115,.0,y)*.9]:["head"]));
  const back=new Body();back.add(blend(.03,egg(0,.26,-.055,.186,.16,.150)),hc);back.sub(plane(0,0,-1,.03),{k:.02});hd.push(rig(sdf(back,{cell:.011,tris:100,lo:40}),"head"));
  hd.push(mouth(blend(.05,egg(0,.045,.115,.150,.120,.090),egg(0,.105,.155,.060,.045,.05)),{x:0,y:.112,w:.046,smile:-.1,h:.7,lip:"#a8452e"}));
  // the cap of the post: blue, red band, short peak, brass horn
  const c0=[0,.372,-.018],cr=[-11,0,5];hat.push(rig(move(pot([[0,.180],[.002,.196,"#d8452c"],[.056,.198,"#d8452c"],[.060,.194],[.110,.236],[.128,.232],[.140,.17],[.143,0]],"#2f58b4",{segs:16,slo:8,gl:.42}),c0,cr),"hat"));
  const vis=loft([{y:0,rx:.190,rz:.190},{y:-.022,rx:.205,rz:.275},{y:-.028,rx:.200,rz:.270},{y:-.008,rx:.186,rz:.186}],{segs:12,slo:6,u0:-.215,u1:.215,hard:1,col:L("#1b2350"),gl:.85,code:1});hat.push(rig(move(vis,c0,cr),"hat"));
  const ho=new Body();ho.add(tube([[-.03,.405,.196],[-.005,.412,.206],[.025,.404,.198]],t=>.008+.010*t),mat(br,{gl:.95,code:2}));ho.add(ring(0,0,0,.016,.006),mat(br));hat.push(rig(sdf(ho,{cell:.005,tris:50,lo:20}),"hat"));
  const at=q=>move(q,j.head,[0,0,0],j.big);return {body:join(...body,...hd.map(at)),hat:join(...hat.map(at)),cape:join(...cape),hands:hands(j,sk),boots:feet(j,boot("#6a3a24",{w:1.18,l:1.08,h:.17,heel:1,cuff:"#c9824a"})),socks:feet(j,sock("#d8452c","#f0d9b0"))};};
// ================================================================ TUVA, smith
Z.tuva=()=>{const j=J.tuva,body=[],hat=[],cape=[],hd=[];const rd=L("#b4402a"),rdd=L("#8a2c20"),cr=L("#f2dcb0"),sk="#d9a07c",soot=L("#4a3a40");
  // shirt above, dungarees with a bib below
  const tr=loft(TRUNK.tuva,{segs:20,slo:10,gl:.35,th:.15,col:(x,y,z)=>{return y<.805?mixc(rdd,rd,ss(.5,.9,y)):cr;}});body.push(rig(tr,trunk(j)));
  body.push(rig(loft([{y:.78,rx:.216,rz:.172,z:.008},{y:.86,rx:.238,rz:.184,z:.012},{y:.94,rx:.266,rz:.191,z:.014},{y:1.045,rx:.286,rz:.163,z:.006},{y:1.055,rx:.276,rz:.150,z:.004}],{segs:10,slo:5,u0:-.115,u1:.115,hard:1,gl:.35,th:.12,col:(x,y)=>y>1.03?L("#93301f"):mixc(rdd,rd,ss(.6,.9,y))}),"chest"));
  body.push(rig(loft([{y:.805,rx:.206,rz:.162,z:.008},{y:.802,rx:.220,rz:.177,z:.008},{y:.748,rx:.226,rz:.182,z:.004},{y:.745,rx:.205,rz:.16,z:.004}],{segs:18,slo:9,hard:1,col:L("#5a3020"),gl:.55}),"hip"));
  const tl=new Body();for(const q of[-1,1]){tl.add(tube([[q*.120,1.045,.165],[q*.150,1.095,.10],[q*.155,1.118,.0],[q*.13,1.08,-.115],[q*.06,.90,-.185]],.019),mat("#93301f",{gl:.35}));tl.add(ball(q*.118,1.035,.172,.021),mat(G,{gl:.95,code:2}));}
  tl.add(put(box(0,0,0,.075,.050,.012,.010),[0,.945,.184],[4,0,0]),mat("#cf5a3a",{gl:.3}));tl.add(limb([.03,.94,.200],[.035,1.02,.190],.009),mat("#c9a070",{gl:.3}));tl.add(put(box(0,0,0,.016,.014,.034,.005),[.036,1.03,.192],[0,70,0]),mat("#9aa4b4",{gl:.9,code:2}));body.push(rig(sdf(tl,{cell:.0075,tris:200,lo:70,ao:.2}),"chest"));
  // neckerchief
  const nk=new Body(),yc=mat((x,y,z)=>L("#ffc52e"),{tr:.4,gl:.35,th:()=>.3});nk.add(blend(.03,put(ring(0,0,0,.100,.030),[0,1.115,.010],[10,0,0]),ball(0,1.085,.118,.030)),yc);nk.add(blend(.015,limb([.0,1.08,.13],[.050,1.005,.165],.020,.030),limb([0,1.08,.13],[-.040,.990,.170],.020,.026)),yc,{k:.01});body.push(rig(sdf(nk,{cell:.0085,tris:170,lo:60,ao:.2}),"chest"));
  // rolled sleeves, bare arms black from the forge
  const ey=j.sh[1]-j.ua;body.push(both2(j,loft([{y:j.sh[1]+.090,rx:.012,rz:.012},{y:j.sh[1]+.060,rx:.080,rz:.082},{y:j.sh[1]-.01,rx:.103,rz:.108},{y:j.sh[1]-.11,rx:.096,rz:.10},{y:ey+.055,rx:.084,rz:.088},{y:ey+.05,rx:.100,rz:.104},{y:ey+.005,rx:.099,rz:.103},{y:ey,rx:.07,rz:.074,ao:.4}].map(q=>({...q,x:j.sh[0],z:j.sh[2]})),{segs:10,slo:5,col:(x,y)=>y<ey+.052?L("#dcbf8a"):cr,gl:.25,th:.25}),armSkin));
  body.push(both2(j,loft([{y:ey+.05,rx:.072,rz:.074},{y:ey,rx:.073,rz:.076},{y:ey-.06,rx:.082,rz:.086},{y:ey-.14,rx:.072,rz:.074},{y:ey-j.fa,rx:.056,rz:.058}].map(q=>({...q,x:j.sh[0],z:j.sh[2]})),{segs:9,slo:5,col:(x,y)=>mixc(mixc(L(sk),L("#b87858"),.25),soot,.75*ss(ey-.07,ey-j.fa,y)),gl:.4,th:.25}),armSkin));
  body.push(both2(j,leg(j,[.125,.100,.092,.098],{col:(x,y)=>y<.155?L("#d3654a"):mixc(rdd,rd,ss(.1,.6,y)),th:.08,short:.03}),legSkin));
  // head: wide jaw, blunt nose
  const h=blend(.06,egg(0,.285,-.005,.172,.185,.172),egg(0,.165,.026,.140,.110,.128),egg(0,.092,.078,.052,.046,.056),egg(.090,.190,.095,.058,.045,.048),egg(-.090,.190,.095,.058,.045,.048)),nose=blend(.025,limb([0,.255,.155],[0,.205,.186],.018,.024),egg(0,.192,.190,.032,.025,.027)),ear=x=>put(egg(0,0,0,.020,.045,.034),[x*.172,.225,-.005],[0,x*22,x*-8]),skinF=blend(.022,h,nose);
  const co=(x,y,z)=>{let c=L(sk);c=mixc(c,L("#d8603e"),.5*mx(pin([ab(x),y,z],[.095,.185,.14],.08),pin([x,y,z],[0,.19,.22],.05)));const s1=mx(pin([x,y,z],[.112,.165,.125],.055),pin([x,y,z],[-.06,.335,.155],.050),.8*pin([x,y,z],[.01,.19,.225],.026));return mixc(c,soot,.95*ss(.1,.6,s1));};
  const b=new Body();b.add(skinF,mat(co,{tr:.5,tau:.06,gl:.34,th:()=>.28}));b.add(blend(0,ear(1),ear(-1)),mat("#c98562",{tr:.6,gl:.25}),{k:.012});b.add(limb([0,-.03,-.005],[0,.10,.0],.066,.070),mat(sk),{k:.03});
  hd.push(rig(sdf(b,{cell:.009,tris:420,lo:150,ao:.25,focus:[[0,.2,.18,.12,2.2]]}),"head"));
  hd.push(face({eye:[.070,.245,.128],r:.050,skin:sk,lidc:"#a8644c",lid:[34,24],roll:-9,low:-36,iris:"#4f93a0",brow:{l:.100,t:.0145,c:"#9a3a14",y:.066,z:.040,dx:.006,arch:.16,tilt:12,turn:20,up:.014}}));
  hd.push(mouth(skinF,{x:.010,y:.120,w:.050,smirk:.30,smile:.75,h:.72,lip:"#b03c34"}));
  // copper hair drawn back, the plait laid round the head like a crown
  const hc=mat((x,y,z)=>mixc(L("#a03c12"),L("#f08a34"),ss(.25,.50,y)),{tr:.25,gl:.65,th:()=>.2}),hr=new Body();hr.add(blend(.03,egg(0,.300,-.025,.192,.186,.182),egg(.150,.190,-.020,.050,.090,.085),egg(-.150,.190,-.020,.050,.090,.085)),hc);hr.sub(egg(0,.190,.165,.152,.205,.150),{k:.010});
  hr.add(tube(bez([.035,.405,.150],[.13,.40,.16],[.185,.30,.11],[.165,.17,.075],8),t=>.034-.020*t),hc,{k:.018});hr.add(tube(bez([.035,.405,.150],[-.07,.42,.16],[-.175,.34,.11],[-.168,.19,.075],8),t=>.034-.020*t),hc,{k:.018});hr.add(tube(bez([-.165,.20,.07],[-.19,.14,.10],[-.165,.08,.09],[-.185,.045,.115],6),t=>.012-.008*t),hc,{k:.01});
  hd.push(rig(sdf(hr,{cell:.0105,tris:250,lo:90,ao:.3}),"head"));
  const pt=new Body();for(let i=0;i<12;i++){const a=i/12*2*PI,u=i%2?1:-1,q=[sin(a)*.178,.405+.030*cos(a)+.016*u,cos(a)*.160-.022];pt.add(put(egg(0,0,0,.070,.036,.042),q,[0,a*180/PI,u*34]),hc);}hat.push(rig(sdf(pt,{cell:.010,tris:420,lo:130,ao:.55}),"head"));
  const at=q=>move(q,j.head,[0,0,0],j.big);return {body:join(...body,...hd.map(at)),hat:join(...hat.map(at)),hands:hands(j,(x,y,z)=>mixc(L(sk),soot,.35+.35*ss(-.06,-.16,y))),boots:feet(j,boot("#4a3038",{w:1.30,l:1.15,h:.19,sole:"#1c141c",cuff:"#8a5a3a",more:(b,w,l)=>b.add(egg(0,.060,.165,.074,.052,.060),mat("#8a94a6",{gl:.9,code:2}),{k:.004})})),socks:feet(j,sock("#e0a83c","#8a3a2a"))};};
// ================================================================ LUCIAN, swindler
Z.lucian=()=>{const j=J.lucian,body=[],hat=[],cape=[],hd=[];const pl=L("#6a2450"),pd=L("#3e1434"),mu=L("#e0a21e"),mud=L("#a86c10"),sk="#e8c49c";
  const tr=loft(TRUNK.lucian,{segs:16,slo:8,gl:.5,th:.12,col:(x,y,z)=>{const open=z>0&&y>1.16&&ab(x)<(y-1.16)*.38;return y<.90?pd:open?L("#f4ecdc"):y>1.345?L("#f4ecdc"):(ab(x)<.008&&z>0)?pd:pl;}});body.push(rig(tr,trunk(j)));
  const bt=new Body();for(let i=0;i<4;i++)bt.add(ball(.018,1.13-i*.055,[.114,.109,.102,.101][i],.011),mat(G,{gl:.95,code:2}));bt.add(tube(bez([.02,1.02,.104],[.04,.97,.13],[.10,.98,.11],[.118,1.03,.05],8),.007),mat(G,{gl:.95,code:2}));body.push(rig(sdf(bt,{cell:.0048,tris:90,lo:30}),"chest"));
  const cv=new Body();cv.add(blend(.02,egg(0,1.300,.088,.036,.030,.026),limb([.0,1.28,.095],[.035,1.215,.115],.018,.030),limb([0,1.28,.095],[-.030,1.205,.116],.018,.026)),mat("#9fd0c0",{tr:.4,gl:.5,th:()=>.3}));cv.add(ball(0,1.298,.114,.012),mat("#e8384a",{gl:.95,code:1}));body.push(rig(sdf(cv,{cell:.006,tris:110,lo:40}),"chest"));
  body.push(both2(j,leg(j,[.078,.058,.046,.042],{col:(x,y)=>mixc(L("#33203a"),L("#4a3050"),ss(.1,.6,y)),th:.05}),legSkin));
  // the long coat, open in front, its plum collar up
  const U0=.085,U1=.915,ct=loft([{y:1.365,rx:.092,rz:.088,z:.012,ao:.7},{y:1.335,rx:.152,rz:.104,z:.004},{y:1.27,rx:.192,rz:.128},{y:1.15,rx:.180,rz:.142,z:-.004},{y:1.02,rx:.150,rz:.126,z:-.004},{y:.95,rx:.150,rz:.126,z:-.004},{y:.84,rx:.178,rz:.154,z:-.006},{y:.64,rx:.208,rz:.188,z:-.014},{y:.42,rx:.240,rz:.226,z:-.022},{y:.215,rx:.276,rz:.262,z:-.03},{y:.20,rx:.270,rz:.256,z:-.03}],{segs:20,slo:9,u0:U0,u1:U1,gl:.35,th:.25,fold:(u,v,y)=>.05*ss(.9,.35,y)*cos((u-.5)*2*PI*6.5),col:(x,y,z,u,v)=>{const e=mn(u-U0,U1-u);return (e<.035&&y>.96)||v>9.2||(e<.014)?pl:mixc(mud,mu,ss(.2,.95,y));}});
  cape.push(rig(ct,(x,y,z)=>y>.86?trunk(j)(x,y):["hip","tail",ss(.86,.3,y)*.75]));
  cape.push(rig(loft([{y:1.335,rx:.108,rz:.102,z:.010},{y:1.395,rx:.130,rz:.118,z:.0},{y:1.465,rx:.156,rz:.138,z:-.008},{y:1.47,rx:.150,rz:.132,z:-.008}],{segs:12,slo:6,u0:.19,u1:.81,gl:.45,th:.3,col:(x,y,z,u,v)=>mixc(pd,pl,ss(1.33,1.46,y))}),"chest"));
  const sl=arm(j,[.078,.062,.056,.054,.072],{col:(x,y)=>y<.80?pl:mixc(mud,mu,ss(.75,1.15,y)),gl:.35});body.push(both2(j,sl,armSkin));
  const wr=wrist(j),cf=loft([{y:wr[1]+.03,rx:.052,rz:.054},{y:wr[1]-.014,rx:.054,rz:.056},{y:wr[1]-.018,rx:.03,rz:.03,ao:.4}].map(q=>({...q,x:wr[0],z:wr[2]})),{segs:8,slo:5,hard:1,col:L("#f4ecdc"),th:.4});body.push(join(rig(cf,"handL"),rig(flip(cf),"handR")));
  // head: long, hollow cheeks, sharp chin, hooked nose
  const h=blend(.05,egg(0,.300,-.010,.146,.190,.165),egg(0,.165,.040,.078,.125,.095),egg(0,.065,.085,.032,.042,.036),egg(.078,.222,.092,.040,.028,.036),egg(-.078,.222,.092,.040,.028,.036)),nose=blend(.018,limb([0,.300,.148],[0,.250,.205],.018,.022),limb([0,.250,.205],[0,.196,.205],.022,.018)),ear=x=>put(egg(0,0,0,.018,.056,.036),[x*.146,.250,-.005],[0,x*30,x*-10]),skinF=blend(.02,h,nose);
  const co=(x,y,z)=>{let c=L(sk);c=mixc(c,L("#d88a68"),.5*mx(pin([ab(x),y,z],[.082,.222,.13],.06),pin([x,y,z],[0,.20,.22],.045)));c=mixc(c,L("#a8785c"),.45*pin([ab(x),y,z],[.085,.150,.085],.06));return mixc(c,L("#8a6a86"),.45*pin([ab(x),y,z],[.060,.245,.135],.055));};
  const b=new Body();b.add(skinF,mat(co,{tr:.5,tau:.06,gl:.36,th:()=>.28}));b.add(blend(0,ear(1),ear(-1)),mat("#deaa80",{tr:.6,gl:.25}),{k:.012});b.add(limb([0,-.05,-.02],[0,.12,.0],.042,.046),mat(sk),{k:.03});
  hd.push(rig(sdf(b,{cell:.0085,tris:460,lo:160,ao:.25,focus:[[0,.2,.18,.11,2.2]]}),"head"));
  hd.push(face({eye:[.058,.275,.118],r:.041,skin:sk,lidc:"#b08a7c",lid:[20,40],roll:-10,low:-30,iris:"#4f8a4a",brow:{l:.090,t:.0115,c:"#1c1420",y:.062,z:.038,dx:.004,arch:.14,tilt:16,turn:18,up:.030}}));
  hd.push(mouth(skinF,{x:-.004,y:.130,w:.040,smirk:-.45,smile:.35,h:.5,lip:"#8c4a40"}));
  const hc=mat((x,y,z)=>mixc(L("#15101e"),L("#3a2c48"),ss(.3,.5,y)),{tr:.15,gl:.9}),hr=new Body();hr.add(blend(.03,egg(0,.335,-.035,.154,.172,.160),egg(0,.24,-.11,.105,.13,.075)),hc);hr.sub(egg(0,.240,.150,.128,.190,.130),{k:.008});
  hr.add(tube(bez([.055,.455,.115],[-.05,.545,.13],[-.13,.48,.05],[-.145,.36,-.04],8),t=>.036-.016*t),hc,{k:.022});hr.add(tube(bez([.055,.455,.115],[.11,.50,.09],[.145,.42,.03],[.148,.30,-.03],8),t=>.026-.010*t),hc,{k:.018});hr.add(tube(bez([-.02,.30,-.17],[-.01,.20,-.20],[0,.12,-.21],[.0,.11,-.25],6),t=>.05-.038*t),hc,{k:.02});
  for(const q of[-1,1])hr.add(limb([q*.143,.29,.045],[q*.120,.185,.085],.014,.006),hc,{k:.01});hd.push(rig(sdf(hr,{cell:.009,tris:330,lo:110,ao:.3}),"head"));
  const ms=new Body();for(const q of[-1,1])ms.add(tube(bez([q*.006,.168,.166],[q*.035,.170,.170],[q*.065,.140,.150],[q*.108,.190,.140],9),t=>.0105-.008*t),hc);hd.push(rig(sdf(ms,{cell:.005,tris:110,lo:40}),"head"));
  const gt=new Body();gt.add(limb([0,.070,.118],[0,-.005,.140],.020,.005),hc);hd.push(rig(sdf(gt,{cell:.006,tris:40,lo:16}),"hair"));
  // monocle with a cord
  const mo=new Body();mo.add(put(ring(0,0,0,.050,.0065),[-.058,.275,.166],[88,0,10]),mat(G,{gl:.95,code:2}));mo.add(tube(bez([-.106,.262,.160],[-.15,.15,.15],[-.11,.02,.13],[-.06,-.06,.10],8),.0042),mat("#2a1a30"));hat.push(rig(sdf(mo,{cell:.0048,tris:170,lo:50}),"head"));
  const at=q=>move(q,j.head,[0,0,0],j.big);return {body:join(...body,...hd.map(at),...hat.map(at)),cape:join(...cape),hands:hands(j,"#c9b4e6",{gl:.5}),boots:feet(j,boot("#1e1626",{w:.80,l:1.12,h:.13,heel:1,more:(b,w,l)=>{b.add(egg(0,.050,.215,.030,.030,.045),mat("#1e1626",{gl:.9,code:1}),{k:.02});b.add(ring(0,.125,-.014,.052,.020,.030),mat("#efe6d2",{gl:.3}));}})),socks:feet(j,sock("#7a9a5a","#e8d8b0"))};};
// --------------------------------------------------------------------------------------------
const back_=who=>(x,y,f)=>{const R=TRUNK[who];let i=0;while(i<R.length-2&&R[i+1].y>y)i++;const a=R[i],b=R[i+1],t=mx(0,mn(1,(a.y-y)/(a.y-b.y))),g=k=>(a[k]||0)+((b[k]||0)-(a[k]||0))*t;return g('z')+f*g('rz')*Math.sqrt(mx(.05,1-(x/g('rx'))**2));};
for(const who of Object.keys(J)){const j=J[who],at=back_(who),yy=j.sh[1];const pz=at(0,yy-.16,-1),hk={odile:[.40,.190,0],barnaby:[.385,.186,-.01],tuva:[.385,.198,-.015],lucian:[.415,.160,-.02]}[who];j.fit={head:[[0,+(j.head[1]+hk[0]*j.big).toFixed(4),+(j.head[2]+hk[2]*j.big).toFixed(4),+(hk[1]*j.big/.19).toFixed(4)]],hands:[1,-1].map(e=>[e*j.sh[0],+wrist(j)[1].toFixed(4),j.sh[2],j.hand]),feet:[1,-1].map(e=>[e*j.th[0],0,0,{odile:.95,barnaby:1.14,tuva:1.22,lucian:1}[who]]),pack:[[0,yy-.16,+(pz-(who==='odile'||who==='lucian'?.055:.015)).toFixed(4),{odile:.92,barnaby:1,tuva:1.05,lucian:.9}[who]]]};}
export function make(who){const t=Date.now(),z=Z[who](),j=J[who];
  const at=back_(who),sb=new Body(),yy=j.sh[1],q=j.sh[0]*.62;for(const e of[-1,1]){const p=[[yy-.30,-1],[yy-.10,-1],[yy+.02,-1]].map(([y,f])=>[e*q,y,at(q,y,f)-.022]);p.push([e*q,yy+.068,.0]);for(const[y,d]of[[yy+.01,0],[yy-.10,0],[yy-.20,0]])p.push([e*(q+.02*d),y,at(q,y,1)+.022]);p.push([e*(j.sh[0]-.02),yy-.28,.03]);sb.add(tube(p,.019),mat('#7a4a2c',{gl:.45}));}
  z.straps=rig(sdf(sb,{cell:.010,tris:130,lo:50}),'chest');
  k.write(path.join(here,"../body/"+who+".bin"),PIECES.map(p=>z[p]||{fine:k.empty(),lo:k.empty()}));console.log(who,PIECES.map(p=>p+" "+(z[p]?k.tris(z[p]):"-")).join("  "),Date.now()-t,"ms");return z;}
if(process.argv[1]===fileURLToPath(import.meta.url)){const l=process.argv.slice(2);for(const w of l.length?l:Object.keys(Z))make(w);fs.writeFileSync(path.join(here,"../body/joints.json"),JSON.stringify({bones:k.BONES,pieces:PIECES,who:J}));}
