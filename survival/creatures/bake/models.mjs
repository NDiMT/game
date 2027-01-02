// The bodies of all creatures: node creatures/bake/models.mjs [name ...]  -> creatures/mesh/<name>.bin and the bones in creatures/mesh/rigs.json.  +z is forward, y up, metres; x+ is its left.
import * as s from "../../tools/bake/sdf.mjs";import {rig,two,flip} from "./rig.mjs";import {at,sheet,turned,pipe} from "./trim.mjs";import fs from "node:fs";import path from "node:path";import {fileURLToPath} from "node:url";
const {ball,egg,limb,box,drum,ring,tube,bez,plate,all,blend,cut,both,shell,fat,plane,bump,M,mul,put,aim,Body,ss,lin,mixc,poly2,curve2}=s;
const H=Math.hypot,sin=Math.sin,cos=Math.cos,ab=Math.abs,mx=Math.max,mn=Math.min,PI=Math.PI;
const dir=path.join(path.dirname(fileURLToPath(import.meta.url)),"../mesh"),rigs=path.join(dir,"rigs.json");
const m=(c,o={})=>({c:typeof c==="string"?lin(c):c,tr:0,tau:.06,gl:.4,code:0,...o});
const gy=(a,b,y0,y1)=>{a=lin(a);b=lin(b);return (x,y,z)=>mixc(a,b,ss(y0,y1,y));};
const over=(f,...l)=>(x,y,z,n,ao)=>{let c=typeof f==="string"?lin(f):f(x,y,z,n,ao);for(const[g,k]of l)c=mixc(c,lin(k),g(x,y,z,n,ao));return c;};
const hash=(x,y,z)=>{const v=sin(x*127.1+y*311.7+z*74.7)*43758.5453;return v-Math.floor(v);};
const spots=(d,r)=>(x,y,z)=>{let o=0;const X=Math.floor(x/d),Y=Math.floor(y/d),Z=Math.floor(z/d);for(let i=-1;i<2;i++)for(let j=-1;j<2;j++)for(let k=-1;k<2;k++){const a=X+i,b=Y+j,c=Z+k,q=H(x-(a+.5+(hash(a,b,c)-.5)*.7)*d,y-(b+.5+(hash(b,c,a)-.5)*.7)*d,z-(c+.5+(hash(c,a,b)-.5)*.7)*d);o=mx(o,ss(r*1.25,r*.7,q)*(hash(a+9,b,c)>.35?1:0));}return o;};
let seed=7;const rnd=(a=0,b=1)=>{seed=(seed*1664525+1013904223)>>>0;return a+(b-a)*((seed>>>8)%65536)/65536;};const sow=n=>{seed=n*7919+13;for(let i=0;i<4;i++)rnd();};
const leaf=(L,W,t=.03,bend=.25,hollow=.5)=>{const R=(L*L/4+W*W/4)/W,o=R-W/2;return {f:(x,y,z)=>{const v=y/L,zz=z-bend*L*(v*v)+hollow*x*x/W*1.4-ab(x)*.18,a=H(ab(x)+o,y-L/2)-R,th=t*(1-.55*mx(0,mn(1,v)))*mx(.25,1-ab(x)/W*1.3),b=ab(zz)-th;return (H(mx(a+t*.5,0),mx(b+t*.3,0))+mn(mx(a+t*.5,b+t*.3),0)-t*.3)*.72;},b:[0,L/2,bend*L*.4,L*.5+W*.35+bend*L*.5]};};
const WHITE=lin("#FFF6E2"),INK=lin("#1A0E26"),DEEP=lin("#4A2A68"),LIGHT=lin("#FFF8EA");
// an eye laid on the skin after thinning: F the head's shape, at (x,y) on the plane of `rot` through c, size e, lid 0 open .. 1 shut, look [x,y]
const eye=(out,F,c,rot,x,y,e,bone,o={})=>{const{lid=.25,look=[0,0],white=WHITE,ink=INK,deep=DEEP,pupil=.56,slit=0,glow=0,tilt=0,skin=null}=o,cut_=v=>mn(v,1-lid*1.5),T=(u,v)=>[x+u*cos(tilt)-v*sin(tilt),y+u*sin(tilt)+v*cos(tilt)];
  const S=(code,w,B=o.on||bone)=>lay(out,{F,c,rot,at:[x,y],ru:e,from:o.from,...B(code),...w});
  if(skin)S(0,{rings:2,segs:12,h:e*.16,up:.002,gl:.35,ao:.85,warp:(u,v)=>T(u*e*1.28,v*e*1.28),col:()=>[skin,.1]},bone);
  S(glow?4:1,{rings:3,segs:12,h:e*.22,up:e*.10,gl:.75,ao:.95,warp:(u,v)=>T(u*e,cut_(v)*e),col:()=>[white,.1]});
  S(1,{rings:2,segs:10,up:e*.36,gl:.8,ao:.95,warp:(u,v)=>T(look[0]*e+u*e*pupil*(slit?slit:1),look[1]*e+mn(v*pupil,1-lid*1.5-look[1])*e),col:(q,u,v,vv)=>[mixc(ink,deep,ss(.1,-.95,vv)),0]});
  S(4,{rings:1,segs:6,up:e*.42,warp:(u,v)=>T(look[0]*e+e*pupil*.38+u*e*.17,look[1]*e+mn(.24,.8-lid*1.5-look[1])*e+v*e*.17),col:()=>[LIGHT,0]});};
// a flat piece laid on the skin; x, y and sizes in metres; from = how far before the face the search for the skin begins
function lay(out,{at=[0,0],ru,rv=ru,warp,from=.5,...w}){const r=from/1.6;s.patch(out,{...w,r,at:at.map(v=>v/r),ru:ru/r,rv:rv/r,warp:warp&&((u,v)=>warp(u,v).map(q=>q/r))});}
const Z={},cl01=v=>mx(0,mn(1,v));

// ------------------------------------------------ HOPKIN: a pear on one leg, an ear that is a leaf, the face of somebody who has been woken
Z.hopkin=()=>{const b=new Body(),r=rig({body:[null,[0,.34,0],[0,.62,0],.2],top:["body",[.0,.66,.0],[.03,.92,.05],.1],leaf:["top",[.05,1.0,.04],[.12,1.22,-.03],.02],tip:["leaf",[.12,1.24,-.06],[.22,1.50,-.20],.02],leg:["body",[0,.36,0],[0,.10,0],.05],foot:["leg",[0,.10,0],[0,.05,.20],.05],eyes:["top",[.03,.775,.20],[.03,.775,.24],.01]});
  const P=over((x,y,z,n,a)=>mixc(mixc(lin("#E8923A"),lin("#D9C445"),ss(.34,.66,y)),lin("#7FA845"),ss(.70,1.0,y)),[(x,y,z)=>ss(.12,.34,x*.85-z*.25+.05)*ss(.24,.44,y)*ss(.98,.6,y)*.85,"#D84E38"],[(x,y,z)=>ss(.42,.27,y)*.5,"#9A5A34"]);
  const pear=m(P,{tr:.45,tau:.10,gl:.62,th:()=>.20});
  // a pear that has slipped a little: a belly to one side, a brow, a lower lip
  const skin=blend(.19,egg(-.02,.52,-.01,.325,.265,.30),egg(.035,.83,.045,.175,.205,.17),egg(.03,.66,.20,.13,.07,.09)),brow=put(egg(0,0,0,.155,.034,.05),[.035,.845,.200],[-8,0,-7]);r.put(b,skin,pear,"body top",{soft:.16});r.put(b,brow,pear,"top",{k:.055});
  r.put(b,tube(bez([.04,1.0,.045],[.03,1.07,.04],[.055,1.10,.02],[.07,1.13,.0],6),t=>.032-.012*t),m("#6E4638",{gl:.3,code:1}),"leaf");
  r.put(b,tube([[0,.40,0],[.018,.27,.02],[-.010,.17,-.018],[0,.08,.0]],t=>.084-.040*t+.014*sin(t*9)),m(gy("#B87A5E","#D9984E",.08,.36),{tr:.25,tau:.04,gl:.3}),"leg body",{k:.05,soft:.05});
  const toe=m(gy("#8C5450","#C2825E",0,.1),{tr:.2,tau:.04,gl:.3});for(const[a,l]of[[.1,.27],[.85,.20],[-.75,.21],[PI,.14]])r.put(b,tube([[0,.09,0],[sin(a)*l*.5,.080,cos(a)*l*.5],[sin(a)*l,.030,cos(a)*l]],t=>.052-.022*t),toe,"foot leg",{k:.04,soft:.03});
  const trim=o=>{const bone=r.skin("leaf tip",.14),G=lin("#2F8A4E"),Y=lin("#A8D050"),V=lin("#E0F0A0");sheet(o,{L:.60,W:.34,bend:.42,fold:.42,n:8,m:4,place:at([.065,1.10,.0],[-22,-24,-24]),bone,gl:.55,col:(t,u)=>[mixc(mixc(G,Y,t*.8+.15*ab(u)),V,ab(u)<.1?.55:0),.85]});};
  const after=o=>{const F=(x,y,z)=>s.smin(skin.f(x,y,z),brow.f(x,y,z),.055),c=[.03,.72,.04],rot=[-4,0,-4],q=n=>r.code("top",n);eye(o,F,c,rot,.082,.050,.056,q,{on:n=>r.code("eyes",n),lid:.50,look:[.30,-.20],skin:lin("#A8963A")});eye(o,F,c,rot,-.078,.056,.049,q,{on:n=>r.code("eyes",n),lid:.38,look:[.38,-.18],skin:lin("#9CA040")});
    lay(o,{F,c,rot,at:[0,0],ru:.1,rings:2,segs:14,up:.006,...q(1),gl:.3,ao:.9,warp:(a,d)=>[.014+a*.082,-.086-.030*a*a+.012*a+d*.010*(1.25-a*a)],col:()=>[lin("#5A2230"),0]});
    sow(5);for(let i=0;i<14;i++){const a=rnd(0,360),y=rnd(-.28,.16);lay(o,{F:skin.f,c:[0,.60,0],rot:[0,a,0],at:[0,y],ru:.012,rings:1,segs:5,up:.002,...r.code(y>.06?"top":"body"),gl:.3,ao:.9,col:()=>[lin("#8A5A30"),.1]});}};
  return [b,r,{cell:.019,tris:1050,lo:200,ao:.4,trim,after,focus:[[.03,.76,.2,.2,2.5]]}];};

// ------------------------------------------------ THATCHER: four gate posts, a sad wide mouth, and a roof that was done by a craftsman
Z.thatcher=()=>{const b=new Body(),r=rig({body:[null,[0,.95,-.1],[0,.95,.6],.45],head:["body",[0,.92,.95],[0,.80,1.45],.28],jaw:["head",[0,.72,1.15],[0,.62,1.55],.1],roof:["body",[0,1.5,0],[0,1.5,-.9],.3],fl:["body",[.46,.86,.66],[.50,.05,.70],.14],fr:["body",[-.46,.86,.66],[-.50,.05,.70],.14],bl:["body",[.46,.86,-.80],[.50,.05,-.82],.14],br:["body",[-.46,.86,-.80],[-.50,.05,-.82],.14],tail:["body",[0,1.0,-1.25],[0,.55,-1.55],.08],bird:["roof",[.16,1.80,-.34],[.16,1.95,-.34],.05],fringe:["head",[0,1.16,1.10],[0,1.02,1.62],.1],eyes:["head",[0,.94,1.45],[0,.94,1.5],.01]});
  const hide=m((x,y,z,n,a)=>mixc(mixc(lin("#C98F94"),lin("#8A6C98"),ss(.55,1.0,y)),lin("#5E4A78"),ss(.9,1.25,y)),{tr:.15,tau:.08,gl:.42,th:()=>.08});
  r.put(b,blend(.16,egg(0,.90,.18,.52,.42,.86),egg(0,.92,-.62,.50,.40,.72),box(0,1.1,-.1,.40,.14,1.1,.12)),hide,"body head",{soft:.14});
  // head: a flat trough of a face
  const face=blend(.14,egg(0,.84,1.28,.43,.27,.36),egg(0,.70,1.50,.46,.17,.24),egg(0,.94,1.05,.34,.28,.34));
  const cream=m((x,y,z)=>mixc(mixc(lin("#F0CDB2"),lin("#E2A99E"),ss(1.45,1.2,z)),lin("#8A6C98"),ss(1.28,1.02,z)),{tr:.3,tau:.08,gl:.45,th:()=>.14});r.put(b,face,cream,"head body",{k:.12,soft:.12});
  r.put(b,egg(0,.565,1.47,.34,.085,.20),m("#D98F90",{tr:.3,tau:.05,gl:.5,th:()=>.15}),"jaw",{k:.03});
  for(const k of[-1,1]){r.put(b,ball(k*.13,.80,1.735,.030),m("#7A4A60",{gl:.5}),"head",{k:.03});
    r.put(b,put(leaf(.30,.17,.03,-.2,.4),[k*.40,.94,1.12],[20,k*14,k*-112]),m("#D99A98",{tr:.6,tau:.04,gl:.3}),"head",{k:.02});}
  // posts with iron shoes; the back ones a little crooked
  two((k,e)=>{for(const[n,z,c]of[["f",.68,.02],["b",-.81,-.05]]){const a=n+e;r.put(b,tube([[k*.44,.86,z-.02],[k*(.50+c),.46,z+.02],[k*.49,.13,z]],t=>.155-.030*t+.02*sin(t*5)),hide,a+" body",{k:.09,soft:.10});
    r.put(b,put(drum(0,.085,0,.165,.085,.03,.14),[k*.49,0,z+.01]),m((x,y,z)=>mixc(lin("#4A3A52"),lin("#7C6A80"),ss(0,.17,y)),{gl:.5,code:1}),a);r.put(b,put(ring(0,.175,0,.142,.022),[k*.49,0,z+.01]),m("#E6A43C",{gl:.85,code:2}),a);}});
  // the roof: three courses of straw, each with its edge, sagging a little in the middle
  const ridge=z=>1.66+.10*ss(.2,1.25,ab(z+.05))-.02*sin(z*2),strand=(x,z)=>.010*sin(z*34+sin(x*9)*2)+.007*sin(z*61+x*7);
  const course=(y0,y1,w1,z0,z1,t)=>({f:(x,y,z)=>{const R=ridge(z),X=ab(x),slope=(R-.98)/1.0,top=R-X*slope*.98-.10*ss(.0,.25,.25-X)*0,d=(y-top)*.76+strand(x,z),lo=(top-t-y)*.76,e=X-w1-.02*sin(z*23)-.012*sin(z*47),q=mx(z-z1-.02*sin(x*25),z0-z+.02*sin(x*21));return mx(d,lo,e,q,y0-X)*.82;},b:[0,1.35,(z0+z1)/2,1.75]});
  const straw=(a,c,y0,y1)=>m((x,y,z,n,q)=>{const k=.5+.5*sin(z*34+sin(x*9)*2)+.3*sin(z*61+x*7);return mixc(mixc(lin(a),lin(c),ss(y0,y1,y)),lin("#FFE38A"),.16*mx(0,k));},{tr:.55,tau:.05,gl:.28,th:()=>.16});
  r.put(b,course(-.1,0,1.04,-1.30,1.16,.15),straw("#B4703A","#DB9E3E",.92,1.4),"roof body",{soft:.12});
  r.put(b,{f:(x,y,z)=>course(-.1,0,.74,-1.36,1.20,.16).f(x,y-.075,z),b:[0,1.4,0,1.75]},straw("#CE8A3A","#EDB84A",1.1,1.55),"roof body",{soft:.12});
  r.put(b,{f:(x,y,z)=>course(-.1,0,.42,-1.42,1.24,.16).f(x,y-.145,z),b:[0,1.5,0,1.75]},straw("#E0A03E","#F6CC5E",1.35,1.75),"roof body",{soft:.12});
  r.put(b,tube([-1.46,-1.0,-.5,0,.5,1.0,1.28].map(z=>[.01*sin(z*5),ridge(z)+.115,z]),t=>.088+.012*sin(t*19)),straw("#D89A40","#FFDC74",1.7,1.88),"roof",{k:.03});
  // a fringe over its brow
  sow(4);for(let i=0;i<11;i++){const a=(i-5)/5,x=a*.40;r.put(b,limb([x*.8,1.24-ab(a)*.12,1.06],[x*1.08+rnd(-.03,.03),1.00-ab(a)*.16+rnd(-.05,.03),1.52-ab(a)*.18+rnd(-.05,.06)],.058,.016),straw("#D0903A","#F6CC5E",.85,1.2),"fringe",{k:.025});}
  r.put(b,tube(bez([0,1.02,-1.28],[0,1.0,-1.5],[0,.8,-1.55],[0,.55,-1.58],6),t=>.05-.01*t),hide,"tail body",{k:.05});sow(8);for(let i=0;i<7;i++)r.put(b,limb([0,.60,-1.57],[rnd(-.10,.10),.32,-1.60+rnd(-.1,.1)],.035,.012),straw("#C98A3A","#EDB84A",.3,.6),"tail",{k:.02});
  // what lives up there: two flowers, and a small bird that has an opinion
  const bird=blend(.03,egg(.16,1.93,-.34,.075,.07,.11),ball(.16,2.02,-.27,.058));r.put(b,bird,m((x,y,z)=>mixc(lin("#F7D9C0"),lin("#3F8FB0"),ss(1.90,1.96,y+(z+.3)*-.15)),{tr:.2,gl:.4,th:()=>.1}),"bird");r.put(b,limb([.16,2.02,-.22],[.16,2.01,-.165],.018,.004),m("#F0A030",{gl:.5}),"bird");r.put(b,put(box(0,0,0,.030,.008,.07,.006),[.16,1.94,-.48],[-18,0,0]),m("#2F6F98",{gl:.4}),"bird",{k:.01});
  const trim=(o,lo)=>{if(lo)return;const bone=r.skin("roof"),red=()=>[lin("#C8503C"),.1];for(const z of[-1.06,-.48,.14,.74])for(const d of[0])pipe(o,{pts:[...Array(7)].map((_,i)=>{const a=(i/6-.5)*PI*1.25;return [sin(a)*.118,ridge(z)+.105+cos(a)*.112,z+d+.02*sin(a)];}),r:.026,segs:4,bone,col:red,gl:.3});
    for(const[x,z,h,R,c]of[[-.27,.44,.24,.105,"#FF6A58"],[-.40,.24,.17,.085,"#FF9A88"],[.31,-.84,.22,.10,"#F7E9FF"],[.42,-.62,.15,.08,"#D9B0F0"],[.24,.52,.14,.07,"#FFE070"]]){const y=ridge(z)+.1-ab(x)*.78,C=lin(c),X=x*1.12;pipe(o,{pts:[[x,y-.06,z],[x*1.05,y+h*.5,z+.02],[X,y+h,z]],r:.014,segs:3,bone,col:()=>[lin("#5FA84A"),.5]});for(const q of[-1,1])sheet(o,{L:.13,W:.05,n:2,m:2,bend:.5,place:at([x,y-.02,z],[-50,q*80,0]),bone,col:()=>[lin("#6BAF4E"),.8]});
      for(let i=0;i<5;i++)sheet(o,{L:R,W:R*.95,n:2,m:2,bend:.35,fold:.15,wide:t=>Math.pow(sin(PI*cl01(t*.72+.14)),.8),place:at([X,y+h,z],[68,i*72+20,0]),bone,ao:1,col:t=>[mixc(C,lin("#FFF2C8"),.5-t),.9]});turned(o,{prof:[[R*.3,0],[R*.22,.03],[.001,.045]],segs:6,place:at([X,y+h,z]),bone,col:()=>[lin("#FFC83C"),.3]});}};
  const after=o=>{for(const k of[-1,1]){const c=[0,.88,1.25];eye(o,face.f,c,[-8,k*52,0],k*.02,.055,.084,q=>r.code("head",q),{on:n=>r.code("eyes",n),lid:.56,look:[k*-.10,-.34],skin:lin("#8A5F8C"),tilt:k*-.40});}
    lay(o,{F:face.f,c:[0,.735,1.35],rot:[4,0,0],at:[0,0],ru:.3,rings:2,segs:22,up:.008,...r.code("head",1),gl:.3,ao:.85,warp:(a,d)=>[a*.33,-.01-.07*a*a*a*a-.04*a*a+d*.024*(1.15-a*a)],col:()=>[lin("#6A3450"),0]});
    for(const k of[-1,1])lay(o,{F:bird.f,from:.12,c:[.16,2.03,-.27],rot:[0,k*70,0],at:[0,0],ru:.014,rings:1,segs:6,up:.006,...r.code("bird",1),col:()=>[INK,0]});};
  return [b,r,{cell:.036,tris:1900,lo:380,ao:.7,trim,after,focus:[[0,.75,1.4,.5,2],[.16,1.95,-.3,.2,3]]}];};

// ------------------------------------------------ CLINKER: a fist of slate on six thin legs. Shut, it is a stone
Z.clinker=()=>{const legs=[["l1",1,.95],["l2",1,.10],["l3",1,-.80],["r1",-1,.95],["r2",-1,.10],["r3",-1,-.80]],def={body:[null,[0,.42,0],[0,.42,.1],.2],front:["body",[0,.52,.10],[0,.44,.36],.1],back:["body",[0,.54,-.14],[0,.42,-.36],.1],el:["body",[.11,.56,.28],[.15,.82,.36],.02],er:["body",[-.11,.56,.28],[-.14,.76,.38],.02],cl:["body",[.26,.34,.30],[.34,.30,.62],.05],cr:["body",[-.26,.34,.30],[-.34,.30,.62],.05],pl:["cl",[.33,.32,.58],[.27,.33,.82],.03],pr:["cr",[-.33,.32,.58],[-.27,.33,.82],.03]};
  for(const[n,k,a]of legs)def[n]=["body",[k*.27*cos(a*.8),.36,.27*sin(a)],[k*.62*cos(a*.75),.0,.62*sin(a*.95)],.02];const b=new Body(),r=rig(def,.03);
  const edge=(x,y,z,n,a)=>a,slate=(c0,c1)=>m((x,y,z,n,a)=>{const l=.5+.5*sin(y*46+x*9+z*5);return mixc(mixc(mixc(mixc(lin(c0),lin(c1),ss(.25,.68,y)),lin("#C4CCE4"),ss(.55,.95,n[1])*.28),lin("#2C3460"),.22*l),lin("#2A2C58"),ss(.75,.3,a)*.7);},{gl:.62,code:1});
  r.put(b,blend(.05,egg(0,.40,0,.30,.17,.31),box(0,.34,0,.24,.08,.24,.05)),slate("#3A4570","#5E6C94"),"body");
  const slab=(p,q,rx,ry,rz,c=.02)=>put({f:(x,y,z)=>{const w=rx*(1-.22*ss(-rz,rz,z)),d=box(0,0,0,w,ry,rz,c).f(x,y+.10*x*x/rx+.16*z*z/rz-.03,z);return d*.85;},b:[0,0,0,H(rx,ry,rz)+.06]},p,q);
  // four knuckles over the front, two slabs behind, a thumb across
  for(const[i,x,y,z,a,c]of[[0,.215,.50,.17,26,-14],[1,.075,.56,.20,24,-4],[2,-.075,.57,.19,22,5],[3,-.215,.51,.16,25,15]])r.put(b,slab([x,y,z],[a+14,x*40,c*-1.4],.088,.060,.20),slate(i%2?"#46528A":"#3A4678",i%2?"#7F8EBC":"#6676A8"),"front");
  r.put(b,slab([.13,.55,-.16],[-26,180+14,10],.16,.060,.22),slate("#3C4A7C","#7484B4"),"back");r.put(b,slab([-.14,.53,-.17],[-28,180-16,-12],.15,.058,.21),slate("#35426F","#62709F"),"back");
  r.put(b,put(slab([0,0,0],[0,0,0],.085,.055,.24),[.02,.655,-.02],[4,72,-6]),slate("#4E5C90","#93A2CC"),"body");
  const leg=m(gy("#A08AA8","#2E2A58",0,.30),{gl:.5,code:1});for(const[n,k,a]of legs){const h=[k*.25*cos(a*.8),.36,.25*sin(a)],f=[k*.62*cos(a*.75),0,.62*sin(a*.95)],e=[(h[0]+f[0])*.55,.50,(h[2]+f[2])*.55];r.put(b,blend(.012,limb(h,e,.034,.028),limb(e,f,.033,.012),ball(...e,.038)),leg,n);}
  for(const[n,k,y,z]of[["el",1,.82,.36],["er",-1,.755,.38]]){r.put(b,tube(bez([k*.10,.50,.24],[k*.11,.62,.28],[k*.15,.68,.30],[k*.145,y-.05,z-.02],5),.020),m("#6A78A4",{gl:.4}),n);r.put(b,ball(k*.145,y,z,.070),m("#FFE9B0",{gl:.8,code:1}),n);}
  // claws: palm, a fixed finger and one that opens; coral inside
  for(const k of[1,-1]){const c=k>0?"l":"r";r.put(b,limb([k*.24,.34,.26],[k*.33,.31,.50],.040,.052),leg,"c"+c,{k:.02});r.put(b,slab([k*.345,.315,.60],[4,k*-6,0],.070,.058,.13,.03),slate("#46548A","#9AA8D0"),"c"+c,{k:.01});
    r.put(b,tube(bez([k*.375,.30,.66],[k*.42,.30,.76],[k*.40,.31,.84],[k*.335,.31,.90],6),t=>.040-.026*t),slate("#46548A","#8C9AC4"),"c"+c,{k:.02});r.put(b,tube(bez([k*.315,.325,.64],[k*.25,.33,.74],[k*.26,.33,.83],[k*.315,.325,.88],6),t=>.036-.024*t),slate("#5E6CA0","#A6B2D8"),"p"+c,{k:.0});
    r.put(b,egg(k*.345,.325,.72,.030,.045,.07),m("#FF7A50",{tr:.5,gl:.5,code:5}),"c"+c);}
  const trim=(o,lo)=>{if(lo)return;};
  const after=o=>{const F=(x,y,z)=>b.f(x,y,z);for(const[x,z,q,n]of[[-.17,-.16,.060,"back"],[-.08,-.10,.035,"back"],[-.22,-.08,.03,"back"],[.14,-.24,.055,"back"],[.21,-.16,.03,"back"],[.05,.0,.045,"body"],[-.02,.04,.025,"body"],[.22,.12,.035,"front"],[-.21,.13,.03,"front"]])for(const w of[1,.5])lay(o,{F,from:.5,c:[x,.55,z],rot:[-90,0,0],at:[0,0],ru:q*w,rings:w===1?2:1,segs:8,up:w===1?.006:.012,h:w===1?.010:0,...r.code(n),gl:.2,ao:.95,warp:(u,v)=>[u*q*w*(1+.25*sin(Math.atan2(v,u)*3+x*40)),v*q*w*(1+.25*sin(Math.atan2(v,u)*3+x*40))],col:()=>[lin(w===1?"#E4683C":"#FFB45A"),.3]});
    for(const[n,k,y,z]of[["el",1,.82,.36],["er",-1,.755,.38]])eye(o,ball(k*.145,y,z,.070).f,[k*.145,y,z],[-22,k*8,0],0,0,.050,q=>r.code(n,q),{from:.12,white:lin("#FFD98A"),pupil:.62,lid:n==="er"?.30:.12,look:[0,0]});};
  return [b,r,{cell:.019,tris:1750,lo:340,ao:.4,after,crease:30}];};

// ------------------------------------------------ FILCH: a landlord. Body like an egg in a tail coat, stilts, two spoons for a bill, hands folded behind it that are wings
Z.filch=()=>{const b=new Body(),r=rig({body:[null,[0,1.02,0],[0,1.08,.10],.2],neck:["body",[0,1.20,.20],[0,1.42,.26],.06],head:["neck",[0,1.46,.26],[0,1.56,.28],.1],bill:["head",[0,1.50,.38],[0,1.42,.86],.03],wl:["body",[.20,1.18,.02],[.10,1.00,-.40],.05],wr:["body",[-.20,1.18,.02],[-.10,1.00,-.40],.05],tail:["body",[0,1.0,-.26],[0,.86,-.60],.06],tl:["body",[.11,.90,-.02],[.12,.50,-.10],.03],sl:["tl",[.12,.50,-.10],[.12,.05,.0],.02],fl:["sl",[.12,.04,.0],[.12,.02,.16],.02],tr:["body",[-.11,.90,-.02],[-.12,.50,-.10],.03],sr:["tr",[-.12,.50,-.10],[-.12,.05,.0],.02],fr:["sr",[-.12,.04,.0],[-.12,.02,.16],.02],crest:["head",[0,1.64,.24],[0,1.80,.10],.02],eyes:["head",[0,1.57,.30],[0,1.57,.33],.01]},.05);
  const coat=m((x,y,z,n,a)=>mixc(mixc(lin("#2E3F78"),lin("#5A3A86"),ss(-.1,.25,z)),lin("#37A0A0"),ss(.25,.9,n[1])*.55),{tr:.12,gl:.62,tau:.05}),bib=m(gy("#F6D9B8","#FFF1DC",.85,1.2),{tr:.35,tau:.07,gl:.35,th:()=>.16}),red=m(gy("#E4563E","#F0885A",0,.9),{tr:.2,tau:.03,gl:.5});
  const trunk=put(egg(0,0,0,.265,.235,.335),[0,1.04,0],[-24,0,0]);r.put(b,trunk,m((x,y,z,n,a)=>{const c=coat.c(x,y,z,n,a);const f=ss(.02,.10,z-ab(x)*.55+.02-(1.10-y)*.10);return mixc(c,bib.c(x,y,z),f);},{tr:.25,tau:.07,gl:.5,th:()=>.1}),"body neck",{soft:.08});
  r.put(b,tube(bez([0,1.14,.20],[0,1.28,.34],[0,1.34,.14],[0,1.50,.26],8),t=>.094-.032*t),m((x,y,z,n)=>mixc(lin("#5A3A86"),lin("#FFF1DC"),ss(1.24,1.16,y)*ss(.1,.26,z)),{tr:.1,gl:.5}),"neck body head",{k:.05,soft:.07});
  const skull=blend(.05,egg(0,1.545,.27,.125,.118,.135),egg(0,1.525,.36,.072,.066,.06));r.put(b,skull,m((x,y,z,n)=>mixc(lin("#6A429A"),lin("#37A0A0"),ss(1.55,1.66,y)*.7),{tr:.1,gl:.6}),"head neck",{k:.03,soft:.05});
  // a cravat, tied by somebody else
  r.put(b,put(egg(0,0,0,.075,.055,.04),[0,1.235,.325],[20,0,0]),m("#F0A93C",{tr:.4,gl:.5}),"neck body",{k:.01});two(k=>r.put(b,put(egg(0,0,0,.075,.038,.026),[k*.075,1.225,.315],[10,k*20,k*24]),m("#E88A34",{tr:.4,gl:.5}),"neck body"));
  // bill: a long handle and a bowl, twice
  const brass=m((x,y,z)=>mixc(lin("#E8962E"),lin("#FFD25A"),ss(.5,.85,z)),{gl:.85,tr:.1,code:1});const spoon=(up)=>blend(.03,limb([0,1.522+up*.012,.38],[0,1.465+up*.012,.68],.030,.021),cut({f:(x,y,z)=>egg(0,1.437+up*.014,.80,.105,.034,.145).f(x,y,z),b:[0,1.43,.8,.16]},egg(0,1.437-up*.030,.80,.088,.034,.125),.006));
  r.put(b,spoon(1),brass,"head",{k:.01});r.put(b,spoon(-1),m((x,y,z)=>mixc(lin("#C9742A"),lin("#F0B040"),ss(.5,.85,z)),{gl:.8,tr:.1,code:1}),"bill");
  // wings folded behind the back, fingertips crossed
  two((k,e)=>{const w="w"+e;const f=[];for(let i=0;i<5;i++)f.push(put(leaf(.50-.055*i,.13,.022,.10,.25),[k*(.235-.012*i),1.16-.035*i,.06-.02*i],[-116-5*i,k*(28-3*i),0]));r.put(b,blend(.015,egg(k*.225,1.10,-.02,.055,.13,.17),...f),m((x,y,z,n,a)=>mixc(mixc(lin("#35488A"),lin("#243060"),ss(-.1,-.45,z)),lin("#37A0A0"),ss(.3,.95,n[1])*.4),{tr:.25,tau:.03,gl:.6}),w+" body",{k:.02,soft:.05});});
  two((k,e)=>{r.put(b,limb([k*.11,.92,-.02],[k*.12,.66,-.07],.088,.030),coat,"t"+e+" body",{k:.04,soft:.05});r.put(b,limb([k*.12,.68,-.065],[k*.12,.50,-.10],.026,.024),red,"t"+e);r.put(b,ball(k*.12,.50,-.10,.040),red,"s"+e+" t"+e,{k:.01});r.put(b,limb([k*.12,.50,-.10],[k*.12,.05,.0],.023,.019),red,"s"+e);
    for(const a of[-.55,0,.55,PI])r.put(b,limb([k*.12,.038,0],[k*.12+sin(a)*(a>3?.09:.17),.014,cos(a)*(a>3?.09:.17)],.022,.010),red,"f"+e,{k:.01});});
  const trim=o=>{const bone=r.skin("crest");for(const[x,l,a]of[[0,.32,2],[.03,.26,-20],[-.03,.27,22],[.0,.20,8]])sheet(o,{L:l,W:.085,bend:-.75,fold:.25,n:4,m:2,place:at([x,1.64,.27-l*.1],[-18,0,a]),bone,gl:.6,col:(q,u)=>[mixc(mixc(lin("#2A8A98"),lin("#F0785A"),ss(.45,1,q)),lin("#FFE0A0"),ab(u)<.1?.4:0),.6]});
    const tb=r.skin("tail body",.05);for(const[k,l]of[[0,.50],[.8,.44],[-.8,.44],[1.6,.36],[-1.6,.36]])sheet(o,{L:l,W:.13,bend:-.10,fold:-.25,n:4,m:2,wide:q=>Math.sqrt(sin(PI*cl01(q*.80+.08))),place:at([k*.045,.985-.01*ab(k),-.24],[-112-4*ab(k),k*-13,0]),bone:tb,gl:.6,col:(q,u)=>[mixc(mixc(lin("#35488A"),lin("#5A3A86"),ab(u)*.5),lin("#FFE8CC"),ss(.72,.86,q)),.4]});};
  const after=o=>{eye(o,skull.f,[0,1.555,.27],[-10,46,0],.0,.012,.056,q=>r.code("head",q),{on:n=>r.code("eyes",n),lid:.42,look:[-.05,-.12],skin:lin("#F0885A")});eye(o,skull.f,[0,1.555,.27],[-10,-46,0],.0,.012,.056,q=>r.code("head",q),{on:n=>r.code("eyes",n),lid:.36,look:[.05,-.10],skin:lin("#F0885A")});};
  return [b,r,{cell:.019,tris:1900,lo:330,ao:.5,trim,after,focus:[[0,1.5,.3,.25,2.5]]}];};

// ------------------------------------------------ SKULK: the legs of a fox, the head of a pike. The mouth opens to the sides, like a book
Z.skulk=()=>{const b=new Body(),r=rig({hips:[null,[0,.70,-.10],[0,.68,-.52],.13],chest:["hips",[0,.72,-.02],[0,.72,.36],.15],head:["chest",[0,.78,.44],[0,.80,.72],.12],jl:["head",[.03,.78,.66],[.06,.74,1.42],.05],jr:["head",[-.03,.78,.66],[-.06,.74,1.42],.05],t1:["hips",[0,.72,-.60],[0,.70,-.95],.06],t2:["t1",[0,.70,-.95],[0,.78,-1.30],.04],fin:["t2",[0,.78,-1.30],[0,.90,-1.66],.03],dors:["hips",[0,.86,-.30],[0,1.10,-.50],.01],
    fal:["chest",[.15,.66,.34],[.17,.36,.28],.05],fbl:["fal",[.17,.36,.28],[.17,.03,.34],.03],far:["chest",[-.15,.66,.34],[-.17,.36,.28],.05],fbr:["far",[-.17,.36,.28],[-.17,.03,.34],.03],hal:["hips",[.15,.68,-.42],[.19,.36,-.60],.07],hbl:["hal",[.19,.36,-.60],[.18,.03,-.46],.03],har:["hips",[-.15,.68,-.42],[-.19,.36,-.60],.07],hbr:["har",[-.19,.36,-.60],[-.18,.03,-.46],.03],eyes:["head",[0,.895,.66],[0,.895,.7],.01]},.07);
  const dots=spots(.105,.026),back=(x,y,z,n,a)=>{const base=mixc(mixc(lin("#4FA0AC"),lin("#2F4A90"),ss(.60,.84,y)),lin("#262E68"),ss(.55,1,n[1])*.6);return mixc(base,lin("#D8E08A"),0);};
  const wet=m(back,{tr:.1,tau:.06,gl:.82,th:()=>.05}),bellyc=(x,y,z,n,a)=>mixc(back(x,y,z,n,a),lin("#CDEFE4"),ss(-.05,-.55,n[1]));
  const trunk=blend(.14,egg(0,.72,.22,.185,.205,.34),egg(0,.71,-.20,.145,.165,.36),egg(0,.72,-.50,.155,.17,.22));r.put(b,trunk,m(bellyc,{tr:.15,tau:.07,gl:.8}),"chest hips",{soft:.13});
  r.put(b,put(egg(0,0,0,.115,.05,.46),[0,.585,-.05],[2,0,0]),m("#BFF6E2",{tr:.6,tau:.07,gl:.9,code:5}),"chest hips",{k:.02,soft:.13});
  const skull=blend(.07,egg(0,.80,.56,.155,.135,.24),egg(0,.765,.42,.14,.145,.2));r.put(b,skull,m(bellyc,{tr:.1,gl:.82}),"head chest",{k:.06,soft:.08});
  // gill covers
  two(k=>r.put(b,put(egg(0,0,0,.03,.11,.115),[k*.145,.765,.50],[0,k*12,k*6]),m((x,y,z,n)=>mixc(lin("#4C86A0"),lin("#F09A6A"),ss(.47,.40,z)*.8),{gl:.85}),"head",{k:.015}));
  // the snout, cut from top to bottom
  const snout=blend(.05,put(egg(0,0,0,.125,.085,.44),[0,.765,1.00],[5,0,0]),put(egg(0,0,0,.105,.050,.20),[0,.735,1.33],[0,0,0]),egg(0,.775,.72,.13,.11,.16));
  const flesh=m((x,y,z)=>mixc(lin("#C8324E"),lin("#FF6A52"),ss(.75,1.3,z)),{tr:.4,tau:.05,gl:.9,code:5}),ivory=m("#FFF4DA",{gl:.75,code:1,tr:.2,tau:.02});
  const jaws=[];two((k,e)=>{const b=new Body();jaws.push({b,cell:.013,tris:230,lo:60});const half=both(snout,plane(-k,0,0,-.006),.006);r.put(b,half,m(bellyc,{tr:.1,gl:.85}),"j"+e);r.put(b,both(fat(snout,-.014),{f:(x,y,z)=>ab(x*k-.009)-.007,b:null}),flesh,"j"+e,{lift:.012});b.p[b.p.length-1].b=[0,.76,1.05,.5];
    for(let i=0;i<8;i++){const z=.80+i*.084,t=i/7,top=.765+.083*Math.sqrt(mx(0,1-((z-1.0)/.47)**2))-.012-.02*t,l=.050-.018*t+.012*(i%2);if((i+(k>0?0:1))%2===0||i>5){r.put(b,limb([k*.030,top+.002,z],[-k*.030,top+.016+l*.25,z+.012],.017,.005),ivory,"j"+e);r.put(b,limb([k*.026,.715,z],[-k*.032,.690,z+.01],.015,.004),ivory,"j"+e);}}});
  // tail, and a fin where the brush should be
  r.put(b,tube(bez([0,.73,-.58],[0,.70,-.85],[0,.68,-1.0],[0,.78,-1.34],9),t=>.110-.068*t),m(bellyc,{tr:.1,gl:.8}),"hips t1 t2",{k:.08,soft:.10});
  // legs in socks
  const sock=(x,y,z,n,a)=>mixc(mixc(lin("#F0A070"),lin("#2A2450"),ss(.06,.16,y)),lin("#3B6090"),ss(.34,.52,y)),lm=m(sock,{gl:.55,tr:.05});
  two((k,e)=>{r.put(b,blend(.03,limb([k*.13,.66,.34],[k*.17,.37,.28],.082,.042)),lm,"fa"+e+" chest",{k:.07,soft:.07});r.put(b,blend(.02,limb([k*.17,.38,.28],[k*.17,.09,.32],.042,.030),egg(k*.17,.045,.37,.050,.045,.085)),lm,"fb"+e+" fa"+e,{k:.02,soft:.05});
    r.put(b,blend(.03,limb([k*.13,.69,-.44],[k*.19,.37,-.58],.115,.045)),lm,"ha"+e+" hips",{k:.08,soft:.07});r.put(b,blend(.02,limb([k*.19,.37,-.59],[k*.18,.09,-.50],.045,.030),egg(k*.18,.045,-.44,.050,.045,.085)),lm,"hb"+e+" ha"+e,{k:.02,soft:.05});});
  const trim=o=>{const fin=(L,W,pos,rot,bone,a,c,x={})=>sheet(o,{L,W,bend:.12,fold:.18,n:5,m:6,notch:.16,wide:q=>Math.pow(sin(PI*cl01(q*.62+.10)),.7)*(.35+.65*ss(0,.5,q)),place:at(pos,rot),bone,gl:.6,col:(q,u)=>[mixc(mixc(lin(a),lin(c),ss(.1,.9,q)),lin("#FFE0B0"),.35*(ab(sin(u*PI*3))<.5?0:1)*(1-q*.5)),.95],...x});
    const tb=r.skin("fin t2",.05);two(k=>{fin(.62,.40,[k*.01,.78,-1.28],[-100,k*-26,k*26],tb,"#D8485A","#FF9A70");});fin(.34,.30,[0,.79,-1.26],[-58,0,0],tb,"#C0405E","#FF8A6A");
    const db=r.skin("dors hips",.03);sheet(o,{L:.36,W:.44,bend:-.55,fold:0,n:4,m:5,notch:.14,wide:q=>1-.55*q,place:at([0,.82,-.30],[0,90,0]),bone:p=>db(p),gl:.6,col:(q,u)=>[mixc(mixc(lin("#4A4AA8"),lin("#F0705E"),ss(.25,.9,q)),lin("#FFE0B0"),.35*(ab(sin(u*PI*2.5))<.5?0:1)*(1-q*.5)),.95]});
    for(const k of[-1,1])fin(.30,.20,[k*.15,.70,.28],[-100,k*-52,k*10],r.skin("chest"),"#4A4AA8","#F0785E",{n:3,m:4});};
  const after=o=>{const F=(x,y,z)=>trunk.f(x,y,z);sow(3);for(const k of[-1,1])for(const[row,y0,n]of[[0,62,7],[1,34,7],[2,8,6]])for(let i=0;i<n;i++){const z=.44-i*.155-row%2*.07;if(z<-.66)continue;const q=rnd(.022,.036);lay(o,{F,from:.45,c:[0,.72,z],rot:[-y0,k*90,0],at:[0,0],ru:q*1.5,rv:q,rings:1,segs:6,up:.003,bone:0,...r.code(z>-.12?"chest":"hips",5),gl:.8,ao:.95,col:()=>[mixc(lin("#D8F0A0"),lin("#6FE8D0"),row/2.4),.2]});}
    for(const k of[-1,1])eye(o,skull.f,[0,.80,.60],[-38,k*50,0],0,.03,.078,q=>r.code("head",q),{on:n=>r.code("eyes",n),white:lin("#FFD84A"),ink:lin("#1A0E26"),lid:.16,pupil:.7,slit:.42,glow:1,skin:lin("#1E2452"),tilt:k*.25});};
  return [b,r,{more:jaws,cell:.021,tris:1350,lo:380,ao:.45,trim,after,focus:[[0,.77,1.0,.55,2.2]]}];};

// ------------------------------------------------ BYSTANDER: an excellent hat, excellent shoulders, and less and less certainty further down
Z.bystander=()=>{const b=new Body(),r=rig({coat:[null,[0,.1,0],[0,.9,0],.25],chest:["coat",[0,1.0,0],[0,1.42,0],.22],collar:["chest",[0,1.48,0],[0,1.60,0],.1],hat:["collar",[0,1.66,0],[0,1.86,0],.15]},.14);
  const seam=(x,y,z)=>ss(.016,.004,ab(x))*(z<0?1:0)*ss(.3,.6,y),cloth=m(over((x,y,z,n,a)=>mixc(mixc(lin("#3E6C7C"),lin("#C88A52"),ss(-.02,.50,y)),lin("#E7B070"),ss(.5,1.5,y)),[seam,"#8A5636"]),{tr:.15,tau:.05,gl:.3,th:(x,y)=>.5*ss(.35,0,y)});
  const fold=(x,z,y)=>.030*cos(Math.atan2(x,z)*6+y*1.4)*ss(1.0,.1,y);
  const skirt={f:(x,y,z)=>{const t=mx(0,mn(1,y/1.15)),R=.275+.11*Math.pow(1-t,1.6)+.30*Math.pow(mx(0,1-y/.13),2.2)-.035*ss(.55,1.05,y)*ss(1.3,1.05,y),q=H(x*.90,z*1.16)-R-fold(x,z,y);return (H(mx(q+.03,0),mx(ab(y-.60)-.60+.03,0))+mn(mx(q+.03,ab(y-.60)-.57),0)-.03)*.62;},b:[0,.5,0,1.05]};
  r.put(b,skirt,cloth,"coat chest",{soft:.3});
  const torso=blend(.12,egg(0,1.16,.0,.30,.34,.205),egg(0,1.40,-.01,.345,.105,.165),egg(0,1.46,.0,.17,.10,.14));r.put(b,torso,cloth,"chest coat",{k:.08,soft:.2});
  two(k=>{r.put(b,blend(.06,egg(k*.315,1.385,-.005,.125,.10,.13),tube(bez([k*.36,1.36,0],[k*.45,1.15,-.01],[k*.44,.95,.02],[k*.40,.74,.05],7),t=>.100-.022*t)),cloth,"chest",{k:.03});r.put(b,put(ring(0,0,0,.074,.016),[k*.400,.76,.046],[10,0,k*6]),m("#9A5E3C",{gl:.3}),"chest",{k:.01});});
  r.put(b,{f:(x,y,z)=>{const R=.135+.07*ss(1.44,1.64,y),q=ab(H(x,z*1.05)-R)-.016,o=mx(y-1.63+.05*ss(0,.2,z),1.44-y);return mx(q,o,z>.0&&ab(x)<.05?.05-ab(x):-1)*.8;},b:[0,1.54,0,.27]},m(over("#D99A5C",[seam,"#8A5636"]),{tr:.1,gl:.3}),"collar");
  // where a face would be: more hat
  const felt=(a,c)=>m(gy(a,c,1.5,1.95),{tr:.08,gl:.35});r.put(b,drum(0,1.60,.0,.118,.10,.03,.128),felt("#2A2350","#4A3A7A"),"collar");
  const rx=put(blend(.02,egg(0,.01,0,.17,.03,.21),cut({f:(x,y,z)=>{const t=ss(0,.24,y),R=H(x/(.170-.030*t),z/(.215-.035*t))-1;return mx(R*.15,ab(y-.10)-.125)*.75;},b:[0,.1,0,.28]},blend(.03,egg(0,.255,.01,.040,.060,.16),egg(.115,.235,.14,.04,.07,.06),egg(-.115,.235,.14,.04,.07,.06)),.03)),[0,1.705,0],[-5,0,3]);
  r.put(b,rx,felt("#3A2F68","#6A569E"),"hat");
  const H0=at([0,1.705,0],[-5,0,3]),trim=(o,lo)=>{const cb=r.skin("chest coat",.2),hb=r.skin("hat"),L=c=>()=>[lin(c),.05],F=(x,y,z)=>b.f(x,y,z),R=(a,y)=>{let q=.15;for(let i=0;i<30;i++){const d=F(cos(a)*q,y,sin(a)*q);if(d>0)break;q+=mx(-d,.004);}return q;};
    // the brim is one clean bent disc, the band sits on the crown
    for(const[u,v]of[[1,0],[1,-.018]])turned(o,{prof:[[.13,v],[.24,v-.004],[.345,v+(u?0:0)]],segs:lo?10:22,sz:1.12,place:H0,bone:hb,col:(y,a)=>[lin(v?"#2A2350":"#54428A"),.05],lift:(w,q)=>{const e=ss(.16,.345,q);return e*(.035*ab(cos(w))-.060*mx(0,sin(w))+.030*mx(0,-sin(w)));},gl:.3});if(lo)return;
    turned(o,{prof:[[.178,.004],[.172,.070]],segs:18,sz:1.27,place:H0,bone:hb,col:L("#F0705A"),gl:.55});sheet(o,{L:.24,W:.07,bend:-.2,fold:.2,n:4,m:2,place:at([.178,1.745,-.03],[-28,0,-16]),bone:hb,col:(q,u)=>[mixc(lin("#FFF2D8"),lin("#F0B070"),q*q),.7]});
    // half belt and its two buttons, a pleat below, both buttons of the sleeves
    const belt=(a0,a1,y0,y1,c,up)=>{const n=10,I=[];for(let i=0;i<=n;i++){const a=a0+(a1-a0)*i/n;for(const y of[y0,y1]){const q=R(a,y)+up,p=[cos(a)*q,y,sin(a)*q],u=cb(p);o.p.push(...p);o.n.push(cos(a),.1,sin(a));o.uv.push(.95,.4);o.uv2.push(...u);o.c.push(...lin(c).map(v=>Math.round(255*Math.sqrt(v))),20);I.push(o.p.length/3-1);}}for(let i=0;i<n;i++)o.I.push(I[i*2],I[i*2+2],I[i*2+3],I[i*2],I[i*2+3],I[i*2+1]);};belt(-PI*.90,-PI*.10,.955,1.035,"#8A5230",.012);
    for(const k of[-1,1]){const a=-PI/2+k*.34,q=R(a,.995)+.012;turned(o,{prof:[[.030,0],[.030,.012],[.001,.018]],segs:8,place:at([cos(a)*q,.995,sin(a)*q],aim([0,0,0],[cos(a),0,sin(a)])),bone:cb,code:2,gl:.9,col:L("#FFD27A")});}};
  return [b,r,{cell:.021,tris:1500,lo:260,ao:.5,trim,focus:[[0,1.75,0,.42,2.2]]}];};

// ------------------------------------------------ NIB: a thumb of moss with too many feet. One of its ends opens; one never knows which
Z.nib=()=>{const b=new Body(),r=rig({body:[null,[0,.18,0],[0,.18,-.12],.1],lid:["body",[0,.20,-.02],[0,.30,.14],.06],fa:["body",[0,.10,0],[0,.02,0],.1],fb:["body",[0,.10,0],[0,.02,0],.1]},.05);
  const fur=(x,y,z)=>-.016*(sin(x*58+sin(z*31))*sin(z*52)*sin(y*55+x*20))-.008*sin(y*90+z*40),moss=m((x,y,z,n,a)=>mixc(mixc(mixc(lin("#3E4C50"),lin("#7E9A68"),ss(.05,.30,y)),lin("#C8D890"),ss(.5,1,n[1])*.35),lin("#2E3C40"),ss(.8,.35,a)*.8),{tr:.2,tau:.04,gl:.10,th:()=>.06});
  const hull=bump(blend(.06,egg(0,.18,-.05,.155,.145,.17),egg(0,.20,.08,.14,.13,.13)),fur,.02),mouth={f:(x,y,z)=>mx(ab(y-.205-(z-.0)*.10)-.010,-z+.0),b:null};
  const up=both(hull,{f:(x,y,z)=>-(y-.207-(z)*.10)+(z<-.02?-.3*(z+.02)*-10:0),b:null},.01),lo=both(hull,{f:(x,y,z)=>y-.203-z*.10-(z<-.02?(-.02-z)*6:0),b:null},.01);
  const top=new Body();r.put(b,lo,moss,"body");r.put(top,up,moss,"lid");
  r.put(b,both(fat(hull,-.030),{f:(x,y,z)=>ab(y-.192-z*.10)-.010,b:null}),m("#FF7A6A",{tr:.5,gl:.6,code:5}),"body",{lift:.01});b.p[b.p.length-1].b=[0,.2,.04,.2];r.put(top,both(fat(hull,-.030),{f:(x,y,z)=>ab(y-.219-z*.10)-.008,b:null}),m("#D8505E",{tr:.5,gl:.6,code:5}),"lid",{lift:.01});top.p[top.p.length-1].b=[0,.2,.04,.2];
  for(let i=0;i<7;i++){const a=(i-3)/3*1.15,x=sin(a)*.118,z=.075+cos(a)*.105;r.put(b,limb([x,.204+z*.1,z],[x,.240+z*.1,z],.013,.004),m("#FFF4DA",{gl:.6,code:1}),"body");}
  for(let i=0;i<12;i++){const a=i/12*2*PI,x=cos(a),z=sin(a);r.put(b,limb([x*.10,.10,z*.13],[x*.185,.014,z*.235],.022,.015),m("#6E5A70",{gl:.4}),i%2?"fa":"fb",{k:.01});}
  return [b,r,{cell:.0135,tris:800,lo:110,ao:.25,more:[{b:top,cell:.0135,tris:260,lo:50}]}];};

// ------------------------------------------------ THE ATTENDANT
Z.attendant=()=>{const def={hips:[null,[0,1.10,0],[0,1.3,0],.3],chest:["hips",[0,1.55,-.02],[0,2.35,.05],.38],rack:["chest",[0,2.66,.16],[0,3.2,.28],.06],bell:["chest",[0,2.32,.30],[0,2.05,.32],.12],coatl:["chest",[.36,2.42,-.30],[.46,1.45,-.46],.14],coatm:["chest",[0,2.50,-.38],[0,1.45,-.56],.14],coatr:["chest",[-.36,2.42,-.30],[-.46,1.45,-.46],.14],shl:["hips",[.24,.45,.02],[.24,.05,.14],.1],shr:["hips",[-.24,.45,.02],[-.24,.05,.14],.1]};
  const A={};two((k,e)=>{for(const[q,y,z,o]of[["u",2.42,.05,0],["d",2.02,.10,-.06]]){const sh=[k*.42,y,z],el=[k*(.92+o),y-.52,z+.16],wr=[k*(.86+o),y-.98+(q==="d"?.06:0),z+.72],n=q+e;A[n]=[sh,el,wr,k];def["a"+n]=["chest",sh,el,.09];def["f"+n]=["a"+n,el,wr,.07];def["h"+n]=["f"+n,wr,[wr[0],wr[1]-.02,wr[2]+.22],.06];def["g"+n]=["h"+n,[wr[0],wr[1]-.02,wr[2]+.20],[wr[0]-k*.02,wr[1]-.06,wr[2]+.52],.04];}});
  const b=new Body(),r=rig(def,.10);const wine=(x,y,z,n,a)=>mixc(mixc(lin("#4A1F4E"),lin("#9C2F48"),ss(.1,1.3,y)),lin("#C8434A"),ss(1.3,2.6,y)*.8),cloth=m(wine,{tr:.08,gl:.4,tau:.06}),brass=m("#F0B04A",{gl:.9,code:2}),glove=m((x,y,z,n)=>mixc(lin("#FFF0D8"),lin("#E8C0B0"),ss(.2,-.8,n[1])),{tr:.35,tau:.05,gl:.35,th:()=>.18});
  // a long uniform coat down to the floor, shoulders like a wardrobe
  const skirt={f:(x,y,z)=>{const t=mx(0,mn(1,(y-.14)/1.5)),R=.34+.20*Math.pow(1-t,1.5)+.030*cos(Math.atan2(x,z)*9)*(1-t),q=H(x*.92,z*1.12)-R;return mx(q,ab(y-.90)-.78,z>0?.055*(1-t)-ab(x)+.0:-1)*.7;},b:[0,.9,0,1.05]};r.put(b,skirt,cloth,"hips chest",{soft:.35});
  const torso=blend(.18,egg(0,1.78,-.02,.43,.50,.34),egg(0,2.34,.0,.50,.30,.34),put(box(0,0,0,.46,.10,.22,.09),[0,2.50,.0],[10,0,0]));const hole=blend(.03,egg(0,2.22,.34,.235,.22,.26),box(0,2.04,.34,.205,.12,.20,.03));r.put(b,cut(torso,hole,.03),cloth,"chest hips",{k:.06,soft:.25});
  r.put(b,both(torso,fat(hole,.035),.01),m("#8A3A3C",{gl:.3,tr:.3}),"chest",{lift:-.02});
  two((k,e)=>{r.put(b,blend(.05,egg(k*.24,.12,.16,.145,.12,k>0?.30:.24),egg(k*.24,.24,.02,.12,.14,.14)),m("#3A2444",{gl:.75,code:1}),"sh"+e,{k:.02});});
  // arms: sleeves with cuffs, gloves with patient fingers
  for(const n in A){const[sh,el,wr,k]=A[n];r.put(b,limb(sh,el,.140,.094),cloth,"a"+n+" chest",{k:.08,soft:.10});r.put(b,limb(el,[wr[0],wr[1]+.03,wr[2]-.06],.094,.074),cloth,"f"+n+" a"+n,{k:.03,soft:.09});const mt=aim(el,wr);r.put(b,put(drum(0,0,0,.098,.060,.02),[wr[0],wr[1]+.03,wr[2]-.07],mt),m("#FFD27A",{tr:.1,gl:.4}),"f"+n,{k:.01});
    r.put(b,blend(.04,egg(wr[0],wr[1]-.005,wr[2]+.10,.090,.048,.13)),glove,"h"+n,{k:.03});r.put(b,tube([[wr[0]-k*.06,wr[1],wr[2]+.06],[wr[0]-k*.16,wr[1]+.02,wr[2]+.15],[wr[0]-k*.18,wr[1]+.02,wr[2]+.26]],t=>.034-.010*t),glove,"h"+n,{k:.03});
    for(let i=0;i<4;i++){const x=wr[0]+(i-1.5)*.050,l=[.32,.38,.37,.29][k>0?i:3-i];r.put(b,tube([[x,wr[1]-.005,wr[2]+.18],[x+(i-1.5)*.014,wr[1]-.000,wr[2]+.18+l*.5],[x+(i-1.5)*.020,wr[1]-.050,wr[2]+.18+l]],t=>.032-.011*t),glove,"g"+n+" h"+n,{k:.012,soft:.04});}}
  // instead of a head: a hat rack
  const wood=m((x,y,z)=>mixc(lin("#7B4A4A"),lin("#C98250"),.5+.5*sin(y*40+x*20)),{gl:.55,tr:.05});r.put(b,tube(bez([0,2.52,.06],[0,2.72,.10],[0,2.90,.24],[0,3.22,.28],8),t=>.066-.020*t),wood,"rack chest",{k:.04,soft:.08});r.put(b,ball(0,3.25,.28,.062),brass,"rack",{k:.01});
  // the coats on its back, wet through
  const wetcoat=(x0,z0,rx,c,d,n,y0,k)=>{const g=(x,y,z)=>{const t=mx(0,mn(1,(y0-y)/1.15)),W=.10+.15*ss(0,.22,t)+.07*t,f=.026*cos(x*26+k)*ss(.15,.7,t),q=H(mx(ab(x-x0-k*.06*t)-W,0),z-z0+.16*t+.05*sin(t*3)+f)-.060;return mx(q,ab(y-(y0-.575))-.60-.02*sin(x*18))*.68;};r.put(b,{f:g,b:[x0,y0-.6,z0-.06,.78]},m(gy(c,d,y0-1.2,y0),{tr:.15,gl:.85,tau:.05}),n,{k:.015});};
  wetcoat(.34,-.34,0,"#16566A","#2F8C94","coatl",2.52,1);wetcoat(-.34,-.34,0,"#5A4A2A","#C0954A","coatr",2.50,-1);wetcoat(0,-.42,0,"#2A2A5E","#5A5AA8","coatm",2.58,0);
  const trim=(o,lo)=>{const C=(c,th=.05)=>()=>[lin(c),th],cb=r.skin("chest"),rb=r.skin("rack"),bb=r.skin("bell"),B={col:C("#F0B04A"),code:2,gl:.92},F=(x,y,z)=>torso.f(x,y,z);
    // the bell where a heart would be, and its window
    turned(o,{prof:[[.205,0],[.170,.035],[.128,.13],[.108,.22],[.06,.265],[.001,.275]],segs:lo?8:16,place:at([0,1.975,.25],[0,0,0],1.16),bone:bb,...B,col:C("#FFC050")});if(!lo){turned(o,{prof:[[.190,.0],[.001,.09]],segs:12,place:at([0,1.98,.25],[0,0,0],1.16),bone:bb,col:C("#C87A30"),gl:.5});turned(o,{prof:[[.001,-.05],[.045,-.02],[.045,.02],[.001,.05]],segs:8,place:at([0,1.965,.25],[0,0,0],1.16),bone:bb,code:5,gl:.8,col:C("#FFD890")});
      const a=[];for(let i=0;i<=20;i++){const q=i/20*2*PI,x=Math.sign(sin(q))*Math.pow(ab(sin(q)),.62)*.245,y=cos(q)>0?2.20+cos(q)*.24:2.20-Math.pow(-cos(q),.45)*.285;let z=.7;for(let n=0;n<40;n++){const d=F(x,y,z);if(d<.002)break;z-=d*.8;}a.push([x,y,z+.005]);}pipe(o,{pts:a,r:.030,segs:5,bone:cb,...B});
      for(let i=0;i<5;i++)for(const k of[-1,1]){const y=1.72-i*.17,x=k*(.13+.008*i);let z=.9;for(let n=0;n<50;n++){const d=b.f(x,y,z);if(d<.002)break;z-=d*.8;}turned(o,{prof:[[.040,0],[.036,.018],[.001,.028]],segs:7,place:at([x,y,z],[90,0,0]),bone:r.skin("chest hips",.25),...B});}}
    for(const k of[-1,1]){turned(o,{prof:[[.001,.035],[.15,.02],[.17,-.015],[.16,-.03]],segs:lo?6:12,sz:.85,place:at([k*.45,2.64,.02],[6,0,k*-16]),bone:cb,...B});if(!lo)for(let i=0;i<9;i++){const a=-PI*.5+i/8*PI,x=k*(.45+cos(a)*.16),z=.02+sin(a)*.14,y=2.60-cos(a)*.05;pipe(o,{pts:[[x,y,z],[x+k*.03*cos(a),y-.15,z+.02*sin(a)]],r:.016,segs:4,bone:cb,...B,col:C("#FFD27A")});}}
    // pegs of the rack, and what hangs on them
    const pegs=[[1,.15,2.98,.42],[-1,.10,3.04,.42],[1,2.3,3.16,.30],[-1,-1.0,2.90,.34]];for(const[k,a,y,l]of pegs){const dx=k*cos(a),dz=sin(a),e=[dx*l*1.05,y+.13,.27+dz*l*1.05];pipe(o,{pts:bez([0,y,.27],[dx*l*.5,y-.06,.27+dz*l*.5],[dx*l,y-.05,.27+dz*l],e,lo?2:5),r:.022,segs:lo?3:5,bone:rb,...B});if(!lo)turned(o,{prof:[[.001,-.035],[.035,0],[.001,.035]],segs:6,place:at(e),bone:rb,...B});}
    const hat=(p,q,c,band,h,R,S,top=S*.9,dome=.03)=>{const P=at(p,q);turned(o,{prof:[[S*.8,0],[R,0],[R,0],[R,.016],[R,.016],[S,.022],[S,.022],[top,h],[top*.8,h+dome],[.001,h+dome*1.25]],segs:lo?7:14,place:P,bone:rb,col:C(c),gl:.4});if(!lo)turned(o,{prof:[[S+.008,.024],[S+.006,.024+.06]],segs:14,place:P,bone:rb,col:C(band),gl:.55});};
    hat([.44,3.10,.33],[8,0,-16],"#2F58B4","#FFD23C",.13,.19,.165,.185,.01);hat([-.44,3.16,.31],[-4,0,14],"#F0CFA0","#E8603E",.11,.30,.16,.15,.03);hat([-.19,3.28,.48],[14,0,8],"#8A4FB8","#F6EBD8",.27,.21,.145,.155,.008);hat([.17,3.00,-.02],[-14,0,-8],"#3A3450","#E89A4A",.12,.20,.15,.12,.06);
    if(!lo){pipe(o,{pts:[[-.58,2.60,-.34],[.58,2.60,-.34]],r:.024,segs:5,bone:cb,...B});for(const x of[-.34,0,.34])pipe(o,{pts:[[x,2.60,-.34],[x,2.69,-.38],[x,2.66,-.45],[x,2.56,-.46]],r:.017,segs:4,bone:cb,...B});}};
  return [b,r,{cell:.034,tris:3900,lo:700,ao:.8,trim,focus:[[0,3.05,.2,.5,2],[0,2.1,.3,.3,1.6]]}];};

const want=process.argv.slice(2),all_=fs.existsSync(rigs)?JSON.parse(fs.readFileSync(rigs,"utf8")):{};
// o: cell (m), tris (sculpted part), lo (coarse twin for shadows), trim(out, coarse) crisp pieces for both, after(out) drawn faces for the fine one only
// pieces that open against each other (o.more: [{b: Body, cell, tris, lo}]) are made one by one, else a skin hangs between them
function join(d,e){const n=d.p.length/3;for(const k of Object.keys(d))if(k!=="I"&&d[k]&&typeof d[k]==="object"&&d[k].length!==undefined&&e[k])d[k]=Array.from(d[k]).concat(Array.from(e[k]));d.I=Array.from(d.I).concat(Array.from(e.I,i=>i+n));}
function bake(n,b,o){const t=Date.now(),[l,h]=b.box(),g=s.nets((x,y,z)=>b.f(x,y,z),l,h,o.cell),A=s.thin(g.P,g.T,o.tris,o.even,o.focus),d=s.dress(b,A,o),B=s.thin(A.P,A.T,o.lo),lo=s.dress(b,B,o);for(const q of o.more||[]){const[bl,bh]=q.b.box(),G=s.nets((x,y,z)=>q.b.f(x,y,z),bl,bh,q.cell),F=s.thin(G.P,G.T,q.tris),L=s.thin(F.P,F.T,q.lo);join(d,s.dress(q.b,F,o));join(lo,s.dress(q.b,L,o));}
  if(o.trim){o.trim(d,false);o.trim(lo,true);}if(o.after)o.after(d);s.save(dir+"/"+n+".bin",[d,lo]);
  const bb=[[1e9,1e9,1e9],[-1e9,-1e9,-1e9]];for(let i=0;i<d.p.length;i++){if(!Number.isFinite(d.p[i])||Math.abs(d.p[i])>9)throw Error("a corner flew away: "+(i/3|0)+" of "+d.p.length/3);bb[0][i%3]=mn(bb[0][i%3],d.p[i]);bb[1][i%3]=mx(bb[1][i%3],d.p[i]);}
  console.log(n.padEnd(10),d.I.length/3,"tris",d.p.length/3,"corners, coarse",lo.I.length/3,"| box",bb.map(b=>b.map(v=>v.toFixed(2)).join(" ")).join(" / "),"|",Date.now()-t,"ms");}
for(const n of Object.keys(Z))if(!want.length||want.includes(n)){try{const[b,r,o]=Z[n]();bake(n,b,o);all_[n]=r.list;}catch(e){console.log("FAIL",n,e.stack.slice(0,500));}}
fs.writeFileSync(rigs,JSON.stringify(all_)+"\n");
