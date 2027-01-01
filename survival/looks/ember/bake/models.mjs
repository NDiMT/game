import * as s from "./sdf.mjs";import {K,mat,gy} from "./mats.mjs";import path from "node:path";import {fileURLToPath} from "node:url";
const {ball,egg,limb,box,drum,ring,tube,bez,plate,spin,all,blend,cut,both,shell,fat,plane,warp,bump,M,mul,put,aim,seg2,poly2,curve2,Body,ss,lin,mixc,smin}=s;
const H=Math.hypot,sin=Math.sin,cos=Math.cos,ab=Math.abs,mx=Math.max,mn=Math.min,PI=Math.PI;
const dir=path.join(path.dirname(fileURLToPath(import.meta.url)),"../mesh");
let seed=7;const rnd=(a=0,b=1)=>{seed=(seed*1664525+1013904223)>>>0;return a+(b-a)*((seed>>>8)%65536)/65536;};const sow=n=>{seed=n*7919+13;for(let i=0;i<4;i++)rnd();};
// a leaf: pointed, hollow, with one crease along the middle; foot at 0, tip at y=L, hollow side to +z
export const leaf=(L,W,t=.03,bend=.25,hollow=.5)=>{const R=(L*L/4+W*W/4)/W,o=R-W/2;return {f:(x,y,z)=>{const v=y/L,q=v*L-L/2;const zz=z-bend*L*(v*v)+hollow*x*x/W*1.4-ab(x)*.18;const a=H(ab(x)+o,q)-R;const th=t*(1-.55*mx(0,mn(1,v)))*mx(.25,1-ab(x)/W*1.3);const b=ab(zz)-th;return (H(mx(a+t*.5,0),mx(b+t*.3,0))+mn(mx(a+t*.5,b+t*.3),0)-t*.3)*.72;},b:[0,L/2,bend*L*.4,L*.5+W*.35+bend*L*.5]};};
const sheaf=(a,b,r0,r1,n,sp,sd=1)=>{sow(sd);const m=aim(a,b),L=H(b[0]-a[0],b[1]-a[1],b[2]-a[2]),l=[];for(let i=0;i<n;i++){const t=i/n*2*PI+rnd(-.2,.2),q=i===0?0:1,e=L*rnd(.82,1.08),p=[cos(t)*r0*.55*q,0,sin(t)*r0*.55*q],c=[cos(t)*sp*q,e,sin(t)*sp*q];l.push(limb([0,1,2].map(j=>a[j]+mul(m,p)[j]),[0,1,2].map(j=>a[j]+mul(m,c)[j]),r0*.5,r1));}return blend(r0*.25,...l);};
const hand=(at,rot,sc,side,curl=.5)=>{const f=[];for(let i=0;i<3;i++){const x=(i-1)*.036;f.push(tube([[x,-.045,0],[x*1.25,-.10,.012+curl*.02],[x*1.3,-.145+curl*.05,.02+curl*.065]],t=>.021-.005*t));}
  return put(blend(.02,egg(0,0,0,.058,.066,.038),...f,tube([[side*.04,.005,.01],[side*.085,-.03,.03],[side*.085,-.07,.05]],t=>.021-.004*t)),at,rot,sc);};
const face=(b,c,r,rot,o={})=>{const P=(x,y,z)=>{const q=mul(M(...rot),[x*r,y*r,z*r]);return [c[0]+q[0],c[1]+q[1],c[2]+q[2]];};const e=o.eye||.13;
  const ink=lin("#1A0E26"),deep=lin("#5B2F78"),sk=lin("#F4CDA0"),co=lin(o.cheek||"#F27C6C"),li=lin("#FFF8EA");
  // the drawn face: smooth pieces laid on the skin after it is thinned
  P.draw=out=>{const S=(at,ru,rv,w)=>s.patch(out,{F:o.skin.f,c,r,rot,at,ru,rv,...w});const sly=o.sly||0,ex=.36,wh=lin("#FFF3DA"),br=lin(o.brow||"#8A4A24");
    for(const k of[-1,1]){S([k*.60,-.20],.20,.13,{rings:4,segs:16,up:.0035,ao:.92,gl:.22,col:q=>[mixc(co,sk,ss(.15,1,q)),.34]});
      const sq=k>0?.86:1.06;                                                     // the one eye narrower than the other
      S([k*ex,.06],e*1.28,e*1.28*(o.lid?.9:1.0)*sq,{rings:4,segs:18,h:.008,up:.004,code:1,gl:.5,ao:.95,warp:(u,v)=>[k*ex+u*e*1.28,.06+mn(v,.42-.10*u*k)*e*1.25*sq],col:()=>[wh,.1]});                          // white, cut off above by a heavy lid
      S([k*ex+.050*(sly||.6),.045],e*.66,e*.74*sq,{rings:3,segs:14,up:.0165,code:1,gl:.6,ao:.95,warp:(u,v)=>[k*ex+.050*(sly||.6)+u*e*.66,.045+mn(v,.50)*e*.80*sq],col:(q,u,v,vv)=>[mixc(ink,deep,ss(.1,-.95,vv)),0]});
      S([k*ex+.050+e*.24,.10],e*.19,e*.19,{rings:1,segs:8,up:.0205,code:4,col:()=>[li,0]});
      S([0,0],.2,.05,{rings:2,segs:14,h:.008,up:.006,ao:.95,gl:.3,warp:(u,v)=>[k*ex+u*e*1.45,.06+e*.58*sq+.030*(1-u*u)-.012+(k>0?.05:.005)+u*k*-.045*(sly?1:-.6)+v*(.030+.014*(1-u*u))],col:()=>[br,.2]});}
    if(o.sly)for(const[x,y]of[[-.16,-.16],[-.25,-.10],[-.30,-.20],[.17,-.17],[.26,-.11],[.33,-.21]])S([x,y],.020,.018,{rings:1,segs:6,up:.005,ao:.95,gl:.2,col:()=>[lin("#C07848"),.2]});
    if(o.mouth)S([0,0],.18,.05,{rings:3,segs:20,up:.005,code:1,ao:.95,gl:.3,warp:(a,b)=>[.05+a*.200,-.43+.075*a+.055*a*a+b*.026*(1.15-a*a)],col:()=>[lin("#6E2A44"),0]});};
  return P;};
const Z={};
// ------------------------------------------------ the two at the fire
Z.tuck=()=>{const b=new Body();                                                       // kneels; front = +z
  const fold=(x,z)=>cos(Math.atan2(x,z)*7+.6);
  b.add({f:(x,y,z)=>{z+=.05;const t=mx(0,mn(1,y/.56)),r=.40-.27*Math.pow(t,.62)+.028*fold(x,z)*(1-t),q=H(x*.95,z*.86)-r;return (H(mx(q+.02,0),mx(ab(y-.27)-.27+.02,0))+mn(mx(q+.02,ab(y-.27)-.25),0)-.02)*.8;},b:[0,.27,-.05,.56]},K.teal);
  b.add({f:(x,y,z)=>{z+=.05;const t=mx(0,mn(1,y/.56)),r=.408-.27*Math.pow(t,.62)+.028*fold(x,z)*(1-t),q=ab(H(x*.95,z*.86)-r)-.018;return mx(q,ab(y-.045)-.022)*.8;},b:[0,.05,-.05,.5]},K.tape);     // the hem's braid
  for(const k of[-1,1])b.add(put(blend(.05,egg(0,0,0,.085,.07,.15),egg(0,.03,.09,.075,.085,.07)),[k*.15,.08,-.44],[0,k*-14,0]),K.boot);
  b.add(limb([0,.46,-.04],[0,.74,.04],.165,.125),K.teald,{k:.05});
  b.add(put(ring(0,0,0,.115,.032,.028),[0,.80,.055],[14,0,0]),K.straw);sow(3);for(let i=0;i<11;i++){const t=i/11*2*PI,r=rnd(.17,.22);b.add(limb([cos(t)*.10,.80,.055+sin(t)*.10],[cos(t)*r,.76+rnd(-.05,.02),.055+sin(t)*r],.017,.006),K.straw);}
  const hc=[.03,1.055,.11],hr=.245,rot=[6,14,-9];
  const skin=put(blend(.10,egg(0,.0,0,.25,.235,.235),egg(0,-.10,.03,.19,.14,.18)),hc,rot);b.add(skin,K.sack);const P=face(b,hc,hr,rot,{skin,mouth:1,sly:1.1,eye:.125});b.add(blend(.03,limb(P(0,.02,.90),P(.05,-.15,1.42),.030,.040),ball(...P(.05,-.16,1.44),.044)),mat("#EFA98A",{tr:.6,tau:.07,gl:.3,th:()=>.4}),{k:.02});for(const[x,y,z]of[[.34,-.40,1.32],[.44,-.50,1.26]]){b.add(limb(P(.14,-.44,.90),P(x,y,z),.0065,.0055),K.steel);b.add(ball(...P(x,y,z),.018),x>.4?K.brass:K.coral);}
  // hair: a swept comma of four sheaves
  const Hh=(l,r,c=K.straw)=>b.add(tube(bez(...l.map(p=>P(...p)),9),r),c,{k:.03,sway:(x,y,z)=>mx(0,1.1-y)*.02});
  Hh([[.55,.72,.25],[-.2,1.35,.35],[-1.15,.95,.2],[-1.25,-.15,.35]],t=>.105*(1-t)**.7+.012);Hh([[.5,.78,-.1],[-.3,1.45,-.1],[-1.35,.85,-.35],[-1.35,-.55,-.2]],t=>.12*(1-t)**.7+.012,K.strawd);Hh([[.3,.8,-.3],[.1,1.2,-.8],[-.6,.5,-1.25],[-1.0,-.75,-.8]],t=>.13*(1-t)**.6+.012);Hh([[.5,.7,-.2],[1.0,.9,-.5],[.95,.1,-.6],[.9,-.6,-.35]],t=>.11*(1-t)**.6+.012);Hh([[.45,.78,.3],[.8,.85,.5],[1.05,.45,.35],[1.02,.02,.42]],t=>.06*(1-t)**.6+.01,K.strawd);
  // thimble
  const th=P(.30,1.12,-.02),tr=[rot[0]-6,rot[1],rot[2]-24];b.add(put(blend(.01,drum(0,.05,0,.118,.075,.02,.092),ring(0,-.02,0,.118,.018)),th,tr),K.steel);b.add(put(ring(0,.045,0,.109,.012),th,tr),K.coral);
  for(const[a,c]of[[[.62,.62,.62],[.98,.95,1.0]],[[.42,.80,.55],[.62,1.25,.95]]]){b.add(limb(P(...a),P(...c),.007,.006),K.steel);b.add(ball(...P(...c),.021),K.coral);}
  // tape round the neck
  const tp=(pts)=>{const q=bez(...pts,8);for(let i=0;i<8;i++){const A=q[i],B=q[i+1],m=aim(A,B,[0,0,1]),l=H(B[0]-A[0],B[1]-A[1],B[2]-A[2])/2;b.add(put(box(0,0,0,.024,l+.004,.006,.004),[0,1,2].map(j=>(A[j]+B[j])/2),m),K.tape);}};
  tp([[-.10,.83,.15],[-.15,.72,.24],[-.13,.55,.22],[-.19,.36,.30]]);tp([[.10,.83,.15],[.14,.74,.24],[.10,.64,.21],[.11,.50,.24]]);
  // sleeves: bells
  const bell=(a,w,r)=>{const m=aim(a,w),L=H(w[0]-a[0],w[1]-a[1],w[2]-a[2]);const g=(x,y,z)=>{const t=mx(0,mn(1,y/L)),R=.075+r*Math.pow(t,1.7)+.016*cos(Math.atan2(x,z)*5)*t;return mx((H(x,z)-R),mx(-y-.04,y-L));};b.add(put({f:(x,y,z)=>mx(g(x,y,z),-mx(g(x,y-.02,z)+.022,L*.35-y))*.72,b:[0,L/2,0,L*.5+r+.08]},a,m),K.ivoryw,{k:.03});b.add(put({f:(x,y,z)=>{const R=.075+r+.016*cos(Math.atan2(x,z)*5);return H(H(x,z)-R+.006,y-L)-.015;},b:[0,L,0,r+.13]},a,m),K.coral);};
  const wl=[.44,.60,.34],wr=[-.34,.47,.44];bell([.14,.75,.05],wl,.17);bell([-.14,.75,.05],wr,.17);
  b.add(limb([.14,.72,.05],[.50,.575,.39],.05,.04),K.straw);b.add(limb([-.14,.72,.05],[-.37,.43,.49],.05,.04),K.straw);
  b.add(hand([.55,.56,.44],[20,40,70],1.45,1,.6),K.sack);b.add(hand([-.385,.40,.53],[-60,-20,0],1.45,1,.9),K.sack);
  // shears, open, just off the ground
  const sh=new Body();const bl=(k)=>{const a=k*19;sh.add(put({f:(x,y,z)=>{const t=mx(0,mn(1,y/.5)),w=.036*(1-t*.93)+.003;return mx(mx(ab(x-.0)-w,ab(z-k*.008)-.009*(1-.5*t)),mx(-y-.03,y-.5))*.8;},b:[0,.24,0,.28]},[0,0,0],[0,0,a]),K.steel);sh.add(put(blend(.01,limb([0,0,k*.008],[0,-.13,k*.008],.02,.016),put(ring(0,0,0,.062,.0155),[0,-.20,k*.008],[90,0,0])),[0,0,0],[0,0,a]),K.iron);};bl(1);bl(-1);sh.add(put(drum(0,0,0,.02,.022,.006),[0,0,0],[90,0,0]),K.brass);
  for(const p of sh.p){const q=put({f:p.f,b:p.b},[-.40,.34,.60],[118,-28,0],1.25);b.add(q,p.m);}
  // the cut shadow over her left arm: heavy cloth, lit hem
  const c0=[.285,.665,.205],rt=[0,-42,-14];const sheet=(x,y,z)=>{const fy=mx(0,-y);z-=.02*sin(x*16+y*3)*ss(0,.4,fy)+.03*sin(x*9+1)*ss(0,.5,fy);const s_=fy;const R=.165+.05*ss(0,.5,s_)*(1+.5*sin(x*11+2));return y>0?H(y,z)-R:ab(ab(z)-R+0)-0;};
  const ed=(x,y,z)=>{const L=(z>0?.55:.60)+.035*sin(x*13+(z>0?0:2));return mx(ab(x)-(.215+.06*ss(0,-.5,y)),-y-L);};
  const cl=(t)=>({f:(x,y,z)=>{const q=sheet(x,y,z);const d=y>0?ab(q)-t:ab(q)-t;return mx(d,ed(x,y,z))*.72;},b:[0,-.22,0,.56]});
  b.add(put(cl(.014),c0,rt),K.plum,{sway:(x,y,z)=>mx(0,.55-y)*.03});
  // its lit hem: a thread laid round the whole edge after the thinning, so that it stays one clean line
  const at=(x,y,sg)=>{const fy=mx(0,-y),w=.02*sin(x*16+y*3)*ss(0,.4,fy)+.03*sin(x*9+1)*ss(0,.5,fy),R=.165+.05*ss(0,.5,fy)*(1+.5*sin(x*11+2));return [x,y>0?0:y,sg*R+w];};
  const wide=y=>.215+.06*ss(0,-.5,y),len=(x,sg)=>(sg>0?.55:.60)+.035*sin(x*13+(sg>0?0:2));const m0=M(...rt),W=p=>{const q=mul(m0,p);return q.map((v,i)=>v+c0[i]);};
  const line=[];const half=(sg,rev)=>{const l=[];const n=7;for(let i=0;i<=n;i++){const y=-i/n*len(.25,sg)*.97;l.push(at(wide(y),y,sg));}for(let i=1;i<=9;i++){const x=.262-.524*i/9.5;l.push(at(x,-len(x,sg),sg));}for(let i=n;i>=0;i--){const y=-i/n*len(-.25,sg)*.97;l.push(at(-wide(y),y,sg));}return rev?l.reverse():l;};
  const arc=(x,a,b)=>[1,2,3,4].map(i=>{const q=a+(b-a)*i/5;return [x,.165*sin(q),.165*cos(q)];});
  line.push(...half(1),...arc(-.215,0,PI),...half(-1,1),...arc(.215,PI,0));
  const hem=out=>{const L=line.map(W),n=L.length,z0=out.p.length/3,hc=lin("#FFE3A1");for(let i=0;i<n;i++){const A=L[(i+n-1)%n],B=L[(i+1)%n],mm=aim(A,B,[.1,.2,1]);for(let j=0;j<3;j++){const q=j*2*PI/3+.5,N=mul(mm,[cos(q),0,sin(q)]);out.p.push(...L[i].map((v,k)=>v+N[k]*.0125));out.n.push(...N);out.uv.push(1,.3);out.uv2.push(mx(0,.55-L[i][1])*.03,4);out.c.push(...hc.map(v=>Math.round(255*Math.sqrt(v))),0);}}
    for(let i=0;i<n;i++)for(let j=0;j<3;j++){const a=z0+i*3+j,b=z0+i*3+(j+1)%3,c=z0+(i+1)%n*3+j,d=z0+(i+1)%n*3+(j+1)%3;out.I.push(a,c,b,b,c,d);}};
  return [b,{cell:.0085,tris:2900,lo:700,ao:.35,floor:1,after:o=>{P.draw(o);hem(o);},focus:[[.10,1.03,.30,.21,2]]}];};
Z.bram=()=>{const b=new Body();                                                        // leans back on a rope; front = +z, the rope goes up and forward
  const bt=(x,z,r,t=0)=>{const R=[t,r,0];b.add(put(blend(.09,egg(0,.12,.13,.145,.125,.19),egg(0,.13,-.06,.125,.13,.13),limb([0,.16,-.06],[0,.36,-.08],.125,.135)),[x,0,z],R),K.boot);b.add(put(box(0,.032,.05,.15,.034,.275,.03),[x,0,z],R),K.booth);b.add(put(ring(0,.37,-.08,.128,.03),[x,0,z],R),K.sackd);b.add(put(box(0,.25,-.0,.12,.022,.15,.015),[x,0,z],R),K.booth);b.add(put(drum(0,0,0,.032,.014,.008),[x+Math.sign(x)*.0,.285,z+.155],[62,0,0]),K.brass);};
  bt(.18,.50,12,-14);bt(-.18,.22,-12,-8);
  b.add(limb([.18,.40,.38],[.10,.70,-.04],.12,.16),K.blued,{k:.05});b.add(limb([-.18,.40,.12],[-.10,.70,-.06],.12,.16),K.blued,{k:.05});
  // coat: a wide wedge, two big folds
  const lean=aim([0,.60,-.06],[0,1.24,-.40]);const coat=put({f:(x,y,z)=>{const t=mx(0,mn(1,y/.68)),w=.255+.10*Math.sin(t*2.2)+.02*cos(Math.atan2(x,z)*6)*(1-t),d=.235+.055*sin(t*2.6);const q=H(x/w,z/d),r=(q-1)*mn(w,d);return (H(mx(r+.06,0),mx(ab(y-.31)-.39+.06,0))+mn(mx(r+.06,ab(y-.31)-.33),0)-.06)*.8;},b:[0,.31,0,.62]},[0,.60,-.06],lean);
  b.add(coat,K.blue,{k:.03});
  const band=(y0,h,t,m)=>b.add(both(fat(coat,t),put(box(0,y0,0,1,h,1,.004),[0,.60,-.06],lean)),m);band(-.045,.022,.012,K.brass);band(.13,.032,.014,K.booth);
  for(let i=0;i<3;i++){const y=.22+i*.14;const q=mul(lean,[.0,y,.285+.012*sin(y*4)]);b.add(put(egg(0,0,0,.03,.03,.016),[q[0]+.05,.60+q[1],-.06+q[2]],lean),K.brass);}
  // collar, straw ruff
  const nk=[0,1.27,-.42];b.add(put(ring(0,0,0,.15,.045,.04),nk,[-18,0,0]),K.ivoryw);sow(5);for(let i=0;i<12;i++){const t=i/12*2*PI,r=rnd(.21,.27);b.add(limb([cos(t)*.12,nk[1]+.03,nk[2]+sin(t)*.12],[cos(t)*r,nk[1]+rnd(-.03,.05),nk[2]+sin(t)*r],.02,.007),K.straw);}
  // head turned to the one who looks (his right, -x)
  const hc=[0,1.50,-.43],hr=.25,rot=[-4,-72,6];const skin=put(blend(.1,egg(0,0,0,.245,.235,.235),egg(0,-.1,.04,.215,.15,.19)),hc,rot);b.add(skin,K.sack);const P=face(b,hc,hr,rot,{skin,eye:.115,lid:1,nose:.215});
  for(const k of[-1,1])b.add(tube([P(k*.16,.36,.98),P(k*.38,.46,.92),P(k*.58,.33,.84)],t=>.028-.012*t),K.strawd);
  // beard: one big sheaf
  for(const[x,l,r]of[[-.62,.75,.075],[-.32,1.0,.09],[0,1.12,.1],[.32,1.0,.09],[.62,.75,.075]])b.add(tube(bez(P(x,-.34,.72),P(x*1.1,-.6,1.05),P(x*1.05,-.4-l*.6,1.1),P(x*.55,-.35-l,.95),7),t=>r*(1-t)**.75+.01),x===0?K.straw:(ab(x)>.5?K.strawd:K.straw),{k:.03});
  for(const k of[-1,1])b.add(tube(bez(P(k*.05,-.33,1.02),P(k*.3,-.25,1.12),P(k*.55,-.4,1.0),P(k*.72,-.2,.85),6),t=>.05*(1-t)**.6+.008),K.straw,{k:.01});
  for(const k of[-1,1])b.add(tube(bez(P(k*.9,.3,-.1),P(k*1.15,.1,-.1),P(k*1.1,-.3,-.2),P(k*1.2,-.5,-.2),6),t=>.06*(1-t)**.7+.008),K.strawd,{k:.02});
  // cap
  b.add(put(blend(.02,drum(0,.0,0,.235,.05,.02),drum(0,.085,-.02,.275,.045,.035,.25)),P(0,.72,-.05),[rot[0]-8,rot[1],rot[2]-7]),K.blue);b.add(put(drum(0,-.035,0,.241,.022,.008),P(0,.72,-.05),[rot[0]-8,rot[1],rot[2]-7]),K.brass);
  b.add(put(both(egg(0,0,.16,.21,.03,.2),plane(0,0,-1,-.10),.01),P(0,.58,.05),[rot[0]+10,rot[1],rot[2]-7]),K.booth);b.add(put(egg(0,0,0,.05,.05,.016),P(.03,.90,1.02),rot),K.ivory);
  // arms, both on the rope
  const rp=t=>[0,1.10+t*.60,.02+t*.80],h1=rp(.16),h2=rp(-.12);const arm=(x,e,h)=>{b.add(tube([[x,1.16,-.40],e,[h[0]*1+x*.12,h[1]-.01,h[2]-.07]],t=>.105-.022*t),K.blue,{k:.05});const w=[h[0]+x*.12,h[1]-.01,h[2]-.07];b.add(put(ring(0,0,0,.075,.03,.035),w,aim(e,w)),K.ivoryw);b.add(sheaf(w,[w[0],w[1]+.02,w[2]+.07],.05,.012,7,.08,9),K.straw);};
  arm(-.30,[-.37,.95,-.20],h1);arm(.30,[.38,.90,-.22],h2);
  for(const[h,k]of[[h1,-1],[h2,1]])b.add(put(blend(.02,egg(0,0,0,.085,.08,.075),...[-1,0,1].map(i=>tube([[k*.05,i*.045,.05],[-k*.03,i*.047,.085],[-k*.085,i*.045,.045]],.026)),limb([0,.07,.0],[-k*.03,.10,.06],.028,.022)),h,[-37,0,0]),K.sack);
  b.add(limb(rp(-.35),rp(.55),.027),K.rope);b.add(put(ring(0,0,0,.15,.026),[-.52,.03,.42],[0,0,0]),K.rope);b.add(put(ring(0,0,0,.14,.026),[-.50,.075,.43],[5,0,4]),K.rope);
  // satchel, bright red, on the side one sees
  const sp=[-.40,.70,-.10],sr=[-6,90,-10];b.add(put(blend(.02,box(0,0,0,.20,.15,.085,.05)),sp,sr),K.red);b.add(put(both(box(0,.03,.0,.21,.135,.10,.05),plane(0,-1,0,.03)),sp,sr),mat("#F2483F",{tr:.2,tau:.03,gl:.55}));b.add(put(egg(0,0,0,.03,.03,.02),[sp[0]-.10,sp[1]-.01,sp[2]],[0,90,0]),K.brass);
  b.add(put(box(0,0,0,.10,.07,.008,.004),[sp[0]-.02,sp[1]+.17,sp[2]+.02],[10,80,16]),K.ivory);
  b.add(tube([[-.40,.84,-.12],[-.30,1.05,-.14],[-.02,1.22,-.15],[.22,1.28,-.34],[.20,1.12,-.66],[-.15,.86,-.58],[-.39,.82,-.32]],.022),K.red);
  return [b,{cell:.0095,tris:3320,lo:700,ao:.35,floor:1,after:P.draw,focus:[[-.18,1.50,-.35,.18,2.5]]}];};
// ------------------------------------------------ Old Noon
Z.boot=()=>{const b=new Body();                                                         // toe to -x; 5.5 long, 6 high
  const main=blend(.9,egg(-1.55,1.25,0,1.45,1.05,1.22),limb([-.6,1.35,0],[1.25,2.3,0],1.0,1.2),egg(1.55,1.1,0,1.05,1.05,1.08),drum(1.35,3.95,0,1.12,2.0,.15,1.42));
  const up=cut(main,plane(0,1,0,.55),.02);b.add(up,K.iron);
  const so=(x,z,g)=>{const w=x<-.4?1.33:1.33-.24*ss(-.4,.5,x)+.08*ss(.9,1.8,x);const e=mx(ab(x-.0)-2.75+w,0);return H(mx(x<0?-(x+2.75-w):(x-2.75+w),0),z)-w+g;};
  b.add({f:(x,y,z)=>{const d=so(x,z,.06),q=ab(y-.48)-.14;return H(mx(d,0),mx(q,0))+mn(mx(d,q),0)-.05;},b:[0,.48,0,3.1]},K.ironl);                   // welt
  b.add({f:(x,y,z)=>{const d=mx(so(x,z,.13),-(ab(x-.55)-.42)),q=ab(y-.22)-.19;return H(mx(d,0),mx(q,0))+mn(mx(d,q),0)-.03;},b:[0,.22,0,3.1]},K.iron);   // sole and heel
  const band=(r,t,m,k=0)=>b.add(both(fat(up,t),r,.03),m,{k});
  band(put(box(0,0,0,.20,2,2,.02),[-1.35,1.2,0],[0,0,-16]),.10,K.ironl);                                        // edge of the toe cap
  band(put(box(0,0,0,2.2,.24,2,.02),[1.1,2.62,0],[0,0,-30]),.13,K.ironl);band(put(box(0,0,0,2.2,.18,2,.02),[1.35,4.15,0],[0,0,4]),.11,K.booth);band(box(1.35,5.72,0,2,.24,2,.02),.14,K.ironl);band(put(box(0,0,0,.07,3,3,.02),[2.35,3,0],[0,0,0]),.07,K.ironl);
  const bolt=(x,y,z,r,rot)=>b.add(put(blend(.03,drum(0,0,0,r,.10,.05)),[x,y,z],rot),K.brass);
  for(const k of[-1,1]){for(const[x,y]of[[.35,2.95],[1.15,2.55],[1.95,2.12]]){let z=1.0;for(let i=0;i<30;i++)z-=up.f(x,y,k*z)*.9;bolt(x,y,k*(z+.14),.15,[90,0,0]);}for(const[x,y]of[[.75,4.13],[1.9,4.2]]){let z=1.2;for(let i=0;i<30;i++)z-=up.f(x,y,k*z)*.9;bolt(x,y,k*(z+.1),.11,[90,0,0]);}
    for(let i=0;i<6;i++){const x=-2.15+i*.86;let z=1.4;for(let j=0;j<30;j++)z-=so(x,k*z,.06)*.9;b.add(egg(x,.48,k*(z+.06),.12,.12,.09),K.brass);}}
  // buckle
  let z=1.3;for(let i=0;i<30;i++)z-=up.f(.75,2.76,z)*.9;b.add(put(cut(box(0,0,0,.36,.30,.07,.05),box(0,0,0,.2,.15,.3,.02)),[.75,2.78,z+.18],[0,0,-30]),K.brass);
  return [b,{cell:.05,tris:1900,lo:300,ao:1.6,floor:1,crease:32}];};
Z.leg=()=>{const b=new Body();b.add(tube([[0,-.5,0],[.12,2.5,.1],[-.05,6,.1],[0,10.5,0]],t=>1.12+.5*t),mat("#2C2F62",{gl:.25}));b.add({f:(x,y,z)=>mx(ab(H(x,z)-1.20)-.10,ab(y-1.2+x*.1)-.16)*.8,b:[0,1.2,0,1.5]},K.brass);return [b,{cell:.08,tris:460,lo:60,ao:1.5}];};
Z.noon=()=>{const b=new Body();                                                          // legs and greatcoat, in the place's own metres, origin at x 0, z -31
  const cl=mat(gy("#33224A","#55306E",7,15),{tr:.1,tau:.3,gl:.3});
  const g=(x,y,z)=>{x-=3.9+.16*(y-9);z+=.3;const a=Math.atan2(z,x),t=mx(0,mn(1,(y-8)/9)),f=cos(a*6+.5+.4*sin(a*2));const R=1+.085*f*(1-t*.6)+.03*cos(a*13);return [H(x/(5.9-1.3*t),z/(3.7-.7*t))/R-1,a,t];};
  const hemY=a=>8.9+.55*sin(a*2+2.3)+.35*cos(a*3)+1.9*Math.exp(-(((a-1.9)/.16)**2));
  const co=(w,lo,hi)=>({f:(x,y,z)=>{const[q,a]=g(x,y,z);const d=ab(q*3.6)-w,h=hemY(a);return mx(mx(d,h+lo-y),hi===undefined?y-18:y-h-hi)*.62;},b:[4.3,13,-.3,8.4]});
  b.add(co(.16,0),cl);b.add(co(.24,-.05,.42),mat("#F0A23C",{gl:.35,tr:.3,tau:.2}));
  // a patch, two buttons as big as wheels
  const onc=(a,y)=>{let r=3;for(let i=0;i<60;i++){const X=3.9+.16*(y-9)+cos(a)*r,Zz=-.3+sin(a)*r;r-=g(X,y,Zz)[0]*2.2;}return [3.9+.16*(y-9)+cos(a)*r,y,-.3+sin(a)*r];};
  for(const y of[10.9,13.1]){const p=onc(2.12,y),q=onc(2.05,y);b.add(put(cut(drum(0,0,0,.62,.14,.06),all(...[[.17,.17],[-.17,.17],[.17,-.17],[-.17,-.17]].map(([x,z])=>drum(x,0,z,.085,.4,.01)))),[p[0],p[1],p[2]+.2],[78,-14,0]),K.ivory);}
  return [b,{cell:.07,tris:2000,lo:200,ao:2.2,hi_:[20,16.2,9]}];};
Z.lamp=()=>{const b=new Body();                                                          // the body is 2.4 high, middle at 0; the pole goes up and to the right, out of the picture
  const sec=(y)=>.50+.26*ss(-.75,.75,y);const hexa=(x,z)=>{let d=-1e9;for(let i=0;i<6;i++){const a=i*PI/3+.3;d=mx(d,x*cos(a)+z*sin(a));}return d;};
  b.add({f:(x,y,z)=>mx(hexa(x,z)-sec(y)*.90,ab(y)-.72)*.85,b:[0,0,0,1.2]},mat("#FFE9A8",{code:4}));
  for(let i=0;i<6;i++){const a=i*PI/3+.3+PI/6,r=1/cos(PI/6);b.add(limb([cos(a)*sec(-.75)*r,-.75,sin(a)*sec(-.75)*r],[cos(a)*sec(.75)*r,.75,sin(a)*sec(.75)*r],.055,.06),K.iron);}
  const cap=(x,y,z)=>{const t=(y-.70)/.55;return mx(hexa(x,z)-(.98*Math.pow(mx(0,1-t),.55)+.02),.70-y)*.7;};b.add({f:cap,b:[0,.9,0,1.25]},K.iron);b.add({f:(x,y,z)=>mx(hexa(x,z)-.99,ab(y-.74)-.05),b:[0,.74,0,1.25]},K.brass);
  b.add({f:(x,y,z)=>mx(hexa(x,z)-.66,ab(y+.80)-.08),b:[0,-.8,0,.9]},K.iron);b.add({f:(x,y,z)=>mx(hexa(x,z)-(.60-(-.86-y)*1.1),mx(y+.86,-y-1.14))*.7,b:[0,-1,0,.8]},K.brass);b.add(ball(0,-1.17,0,.10),K.brass);
  sow(4);for(let i=0;i<7;i++){const a=i*.9+.3,l=rnd(.15,.55);b.add(tube([[cos(a)*.64,-.82,sin(a)*.64],[cos(a)*.66,-.9-l*.5,sin(a)*.66],[cos(a)*.65,-.95-l,sin(a)*.65]],t=>.075-.05*t+.045*ss(.7,1,t)),mat("#FFD98A",{code:0,tr:1,tau:.2,gl:.6}),{k:.05});}
  b.add(put(ring(0,0,0,.17,.05),[0,1.36,0],[90,0,0]),K.brass);b.add(put(ring(0,0,0,.17,.045),[0,1.62,0],[90,90,0]),K.iron);
  return [b,{cell:.03,tris:1700,lo:100,ao:.5,crease:30,hi_:[1.3,2,1.3],lo_:[-1.3,-2,-1.3]}];};
Z.pole=()=>{const b=new Body();
  b.add(tube([...bez([0,1.72,0],[-.95,1.8,0],[-.9,2.9,0],[.3,2.95,0],9),...bez([.3,2.95,0],[3,3.1,0],[6.5,4.8,-1],[12,7.6,-3],8).slice(1)],t=>.11+.13*t),mat("#8A4C3E",{gl:.45,code:1}));
  return [b,{cell:.06,tris:360,lo:60,ao:.5,hi_:[9,6.5,1],lo_:[-1.5,1,-2.5]}];};
// ------------------------------------------------ trees, hedge, plants
// a rosebud of leaves: petals wound round a drop, each with one long curve and one hard lip; an open cup of them outside, a closed bud within
const bud=(b,C,R,h,o={})=>{const lx=o.lean||0,n=o.n||5,tw=o.tw??.9,am=o.am||.15,prof=(t,f)=>R*f*Math.pow(mx(0,sin(PI*Math.pow(mx(0,mn(1,t)),.70))),.72)*(1-.25*t);
  const saw=(x,y,z,t,n,ph)=>{let s=Math.atan2(z-C[2],x-C[0]-lx*t*t*h)/(2*PI)*n+tw*t*n/5+ph;s-=Math.floor(s);return s;};const lip=s=>s<.93?Math.pow(s/.93,1.6):(1-s)/.07;
  const bd=[C[0]+lx*h*.3,C[1]+h/2,C[2],h*.62+R*.5];const T=y=>(y-C[1])/h;const [c0,c1,c2]=o.cols.map(q=>lin(q));
  const col=(n,ph,k)=>(x,y,z)=>{const t=mx(0,mn(1,T(y))),s=saw(x,y,z,t,n,ph);return mixc(mixc(c0,c1,ss(.0,.75,t*.75+s*.42-.1+k)),c2,ss(.45,1.0,s)*.60*ss(.05,.6,t));};
  const thn=(n,ph)=>(x,y,z)=>{const t=mx(0,mn(1,T(y))),s=saw(x,y,z,t,n,ph);return .28+.62*ss(.45,.95,s)*ss(0,.35,t)+.35*ss(.7,1,t);};
  const inn=(x,y,z)=>{const t=mx(0,mn(1,T(y)));return mixc(mixc(c0,c1,ss(.2,.8,t)),c2,ss(.75,1,t)*.8);};
  b.add({f:(x,y,z)=>{const t=T(y);return mx(H(x-C[0]-lx*t*t*h,z-C[2])-prof(t,.90),mx(C[1]-y,y-C[1]-h))*.66;},b:bd},mat(inn,{th:(x,y)=>.30+.45*ss(.6,1,T(y)),gl:.55}),{sway:o.sway??.06});
  if(o.cup!==0)b.add({f:(x,y,z)=>{const t=T(y),s=saw(x,y,z,mx(0,mn(1,t)),n,0),r=H(x-C[0]-lx*t*t*h,z-C[2]);const top=(o.cup||.56)+.24*(1-Math.pow(ab(2*s-.95),1.8));const R1=prof(mn(t,.5),1.05)*(1+am*1.15*lip(s))*(1+.22*mx(0,t-.35));return mx(mx(r-R1,(t-top)*h*.8),C[1]-y)*.6;},b:bd},mat(col(n,0,0),{th:thn(n,0),gl:.55}),{sway:o.sway??.06});};
const LF=[["#A8C23A","#F2DE5A"],["#6FAE46","#D8E24E"],["#4C9A58","#BFD84A"]];
const lf=(a,b,y0,y1,t=.95,tau=.07)=>mat(gy(a,b,y0,y1),{tr:t,tau,gl:.5});
const btree=(o)=>()=>{const b=new Body(),B=o.B,R=.92;
  const tk=mat(gy("#4E2C4C","#A0605E",0,B[1]+1.5),{gl:.35,code:1});
  b.add(tube(bez([0,-.1,0],[o.s*.25,.7,.1],[B[0]-o.s*.5,B[1]-1.9,0],[B[0],B[1]-1.15,-.02],9),t=>.42-.12*t),tk);
  for(const k of[-1,1])b.add(tube(bez([B[0],B[1]-1.25,0],[B[0]+k*1.45,B[1]-1.05,-.05],[B[0]+k*1.45,B[1]+1.0,-.05],[B[0]+o.s*.1,B[1]+1.25,-.05],12),t=>.25-.05*sin(t*PI)+.02*t),tk,{k:.12});
  for(const[C,R]of o.buds)b.add(tube(bez([B[0]+o.s*.1,B[1]+1.0,0],[B[0]+o.s*.15,B[1]+1.5,0],[C[0]*.9,C[1]-.7,C[2]],[C[0],C[1]+.25,C[2]],7),t=>.25-.12*t),tk,{k:.15});
  sow(o.sd);for(let i=0;i<5;i++){const a=i*1.257+.4,l=rnd(.7,1.15);b.add(tube(bez([cos(a)*.15,.45,sin(a)*.15],[cos(a)*.45,.28,sin(a)*.45],[cos(a)*l*.8,.1,sin(a)*l*.8],[cos(a+.3)*l*1.2,-.06,sin(a+.3)*l*1.2],6),t=>.2-.13*t),tk,{k:.16});}
  const bm=mat(o.col,{gl:.75,tr:1,tau:.5,th:()=>.55});b.add(put(cut(blend(.03,drum(0,0,0,R,.10,.04),cut(drum(0,.05,0,R,.10,.05),drum(0,.1,0,R*.78,.2,.02))),all(...[[.2,.2],[-.2,.2],[.2,-.2],[-.2,-.2]].map(([x,z])=>drum(x,0,z,.115,.4,.01))),.02),[B[0],B[1],.06],[80,o.s*12,0]),bm);
  for(const[a,c]of[[[.2,.2],[-.2,-.2]],[[-.2,.2],[.2,-.2]]]){const q=p=>{const m=mul(M(80,o.s*12,0),[p[0],.14,p[1]]);return [B[0]+m[0],B[1]+m[1],.06+m[2]];};b.add(limb(q(a),q(c),.045),K.coral);}
  for(const[C,R,h,lean,cols]of o.buds)bud(b,C,R,h,{lean,cols,sway:.09,n:R>1?6:5});
  return [b,{cell:.042,tris:o.t||3400,lo:600,ao:1.1,floor:1,crease:110,soft:2.2,even:1e-4}];};
Z.treea=btree({B:[.25,2.2,0],buds:[[[-.7,3.7,0],1.5,3.9,-.08,["#1C7A5C","#8CC63E","#FFE36A"]],[[1.15,3.75,.3],.78,2.0,.10,["#2B8F58","#C8D844","#FFD060"]]],s:-1,sd:3,t:3000,col:"#FFEFD6"});
Z.treeb=btree({B:[-.2,2.8,0],buds:[[[.9,4.8,-.2],1.6,5.0,.08,["#1A6E66","#5FB648","#FFE070"]],[[-1.05,4.5,.2],.9,2.6,-.12,["#1F7E5A","#A8D040","#FFD860"]]],s:1,sd:8,t:3000,col:"#FFB08A"});
const hedge=(n)=>()=>{const b=new Body();sow(41);const P=[];for(let i=0;i<13;i++){const x=-1.25+2.5*i/12+rnd(-.08,.08),up=i%2;P.push([x,(up?.66:.30)+rnd(-.06,.10)-.10*x*x,rnd(-.20,.20),(up?.36:.44)+rnd(-.05,.06)]);}
  const body=(x,y,z)=>{let d=1e9;for(const[a,c,e,r]of P)d=smin(d,(H(x-a,(y-c)*1.06,z-e)-r),.11);return d+.022*sin(x*11+z*7)*sin(y*12+x*3)*cos(z*10-y*4);};
  b.add({f:(x,y,z)=>mx(body(x,y,z),-.12-y)*.8,b:[0,.4,0,1.9]},mat((x,y,z,n,a)=>{const u=ss(-.1,1.05,y+.16*(n?n[1]:0));return mixc(mixc(lin("#0F5A55"),lin("#4FAA54"),ss(0,.62,u)),lin("#DDE860"),ss(.62,1.05,u+.10*sin(x*17+z*13)));},{th:(x,y)=>.30+.45*ss(.35,1,y),gl:.35}),{sway:(x,y)=>mx(0,y)*.03});
  return [b,{cell:.045,tris:n,lo:130,ao:.5,floor:1,crease:180,soft:2,even:3e-4}];};
Z.sapling=()=>{const b=new Body();b.add(tube(bez([0,-.1,0],[.12,.5,0],[-.1,1.0,0],[0,1.7,0],6),t=>.16-.06*t),K.bark);bud(b,[0,1.35,0],.85,3.1,{n:4,am:.14,cols:["#1A7560","#7CC248","#FFE36A"],lean:.03,sway:.08});return [b,{cell:.045,tris:520,lo:120,ao:.6,floor:1,crease:110,soft:2.2,even:1e-4}];};
Z.hedge=hedge(900);Z.hedgef=hedge(300);
Z.sprout=()=>{const b=new Body();b.add(egg(0,.06,0,.13,.13,.13),mat(gy("#FFF0DC","#D65A9A",-.02,.16),{tr:.95,tau:.12,gl:.7}));sow(2);for(let i=0;i<6;i++){const a=i*1.05+.3,o=.5+.25*(i%2);b.add(put(leaf(.42+.1*(i%3),.17,.016,.22,.35),[cos(a)*.03,.13,sin(a)*.03],[24+18*(i%2),90-a*180/PI,0]),lf("#2F9A5C",i%2?"#C8E85A":"#9BD860",.1,.5,1,.03),{sway:.03});}return [b,{cell:.011,tris:260,lo:60,ao:.15,floor:1}];};
Z.mush=()=>{const b=new Body();for(const[x,z,h,r]of[[0,0,.34,.17],[.2,.08,.2,.11],[-.14,.14,.14,.085]]){b.add(tube([[x,-.02,z],[x+.02,h*.6,z],[x,h,z]],t=>r*.26*(1-.25*t)),mat("#FFE9D2",{tr:1,tau:.08,gl:.4}));b.add(put(cut(egg(0,0,0,r,r*.72,r),egg(0,-r*.55,0,r*.95,r*.62,r*.95),.01),[x,h,z],[6,0,-7]),mat((X,y)=>mixc(lin("#3FE0B8"),lin("#FF7FA0"),ss(h-.02,h+r*.6,y)),{tr:1,tau:.06,gl:.7}));}return [b,{cell:.011,tris:170,lo:50,ao:.15,floor:1}];};
// broad leaves by hand: three points across, a fold in the middle, one long curve
const leaves=(n,seg,L,W,el,c0,c1,c2,sd,o={})=>{sow(sd);const q={p:[],n:[],uv:[],uv2:[],c:[],I:[]};const A=lin(c0),B=lin(c1),C=lin(c2);for(let i=0;i<n;i++){const k=i/n,a=i*2.39996+rnd(-.2,.2),l=L*rnd(.8,1.1)*(1-.25*k),w=W*(1-.2*k)*.5,e0=el*(1-.35*k),f=q.p.length/3,dx=cos(a),dz=sin(a);let R=.03,Y=.02,e=(90-e0)*PI/180;
   for(let j=0;j<=seg;j++){const v=j/seg,ww=j===seg?0:w*Math.pow(sin(PI*Math.pow(v*.94+.06,.62)),.8)*(j===0?.35:1);const nx=-dx*sin(e),ny=cos(e),nz=-dz*sin(e);const N=[dx*-sin(e)+0,cos(e),dz*-sin(e)];for(const s_ of j===seg?[0]:[-1,0,1]){const up=ab(s_)*ww*(o.cup||.35);q.p.push(dx*R-dz*ww*s_+N[0]*up,Y+N[1]*up,dz*R+dx*ww*s_+N[2]*up);const m=[N[0]+dz*s_*.45,N[1],N[2]-dx*s_*.45],h=H(...m);q.n.push(m[0]/h,m[1]/h,m[2]/h);q.uv.push(.30+.70*ss(0,.5,v)*(s_?1:.75),.6);q.uv2.push((o.sway||.04)*v*v,7.5-7.5);const c=mixc(mixc(A,B,ss(0,.7,v)),C,s_?ss(.35,1,v)*.75:0);q.c.push(...c.map(x=>Math.round(255*Math.sqrt(x))),Math.round(255*(s_?.50:.25)));}
     R+=cos(e)*l/seg;Y+=sin(e)*l/seg;e-=(o.bend||75)*PI/180/seg*(.6+v);}
   for(let j=0;j<seg;j++){const a0=f+j*3;if(j===seg-1)q.I.push(a0,a0+3,a0+1,a0+1,a0+3,a0+2);else q.I.push(a0,a0+3,a0+1,a0+1,a0+3,a0+4,a0+1,a0+4,a0+2,a0+2,a0+4,a0+5);}}return q;};
// grass: no sculpting, blades by hand. seg steps, one gradient from a dark root to a shining tip
const blades=(n,seg,hgt,wid,spread,sd)=>{sow(sd);const o={p:[],n:[],uv:[],uv2:[],c:[],I:[]};for(let i=0;i<n;i++){const a=rnd(0,2*PI),r=Math.sqrt(rnd())*spread,x=cos(a)*r,z=sin(a)*r*.8,L=hgt*rnd(.6,1.1),w=wid*rnd(.8,1.15),t=rnd(-.7,.7)+.35,bx=cos(t),bz=sin(t),k=rnd(.45,.95),fx=rnd(-.6,.6);const sx=cos(fx),sz=sin(fx);const f=o.p.length/3;
   for(let j=0;j<=seg;j++){const v=j/seg,h=L*(v-.22*k*v*v),q=L*k*v*v*.75,W=j===seg?0:w*(seg===1?1:(.26+2.3*v)*(1-v*v*.74));const nx=-bx*.25,ny=.9,nz=.5-bz*.2;const l=H(nx,ny,nz);for(const s_ of j===seg?[0]:[-1,1]){o.p.push(x+bx*q+sx*W*s_,h-.03,z+bz*q+sz*W*s_);o.n.push(nx/l+s_*.28*sx,ny/l,nz/l+s_*.28*sz);o.uv.push(.34+.66*v**.8,.45);o.uv2.push(v*v*L*.22,5);const c=mixc(lin("#14584F"),v<.55?lin("#3F9A5B"):lin("#C4DC4E"),v<.55?v/.55:1).map((q,i)=>q);const c2=mixc(mixc(lin("#1C6A58"),lin("#3F9A5B"),ss(0,.55,v)),lin("#CFE04E"),ss(.4,1,v));o.c.push(...c2.map(q=>Math.round(255*Math.sqrt(q))),Math.round(255*(.25+.75*v)));}}
   for(let j=0;j<seg;j++){const A=f+j*2;if(j===seg-1)o.I.push(A,A+1,A+2);else o.I.push(A,A+1,A+2,A+1,A+3,A+2);}}return o;};
const flower=()=>{const q={p:[],n:[],uv:[],uv2:[],c:[],I:[]};const V=(p,n,c,th,sw)=>{q.p.push(...p);const l=H(...n);q.n.push(n[0]/l,n[1]/l,n[2]/l);q.uv.push(.9,.4);q.uv2.push(sw,0);q.c.push(...lin(c).map(x=>Math.round(255*Math.sqrt(x))),Math.round(255*th));return q.p.length/3-1;};
  for(const[x,z,h,l,s]of[[0,0,.62,.16,1],[.17,.06,.45,-.12,.8],[-.14,.10,.36,.08,.7]]){const st=[];for(const[v,w]of[[0,.014],[.5,.011],[1,.008]])for(const k of[-1,1])st.push(V([x+l*v*v+k*w,h*v,z],[k*.5,.2,1],"#3F8F5B",.5,v*h*.12));for(const j of[0,2])q.I.push(st[j],st[j+2],st[j+1],st[j+1],st[j+2],st[j+3]);
   const X=x+l,Y=h,sw=h*.12;const c=V([X,Y-.015,z],[0,1,.3],"#FFD27A",1,sw);for(let i=0;i<5;i++){const a=i*1.2566+x*9,u=cos(a),w=sin(a),r=.115*s,b=.045*s;const A=V([X+u*r*.55-w*b,Y+.045*s,z+w*r*.55+u*b],[-u*.6-w*.4,1,-w*.6+u*.4],"#FF8A72",.9,sw),B=V([X+u*r*.55+w*b,Y+.045*s,z+w*r*.55-u*b],[-u*.6+w*.4,1,-w*.6-u*.4],"#FF8A72",.9,sw),D=V([X+u*r,Y+.11*s,z+w*r],[-u,.8,-w],"#FFD0B4",1,sw);q.I.push(c,B,A,A,B,D);}}return q;};
const raw={flower:()=>{const m=flower();return [m,m];},tuft:()=>[blades(8,3,.58,.040,.34,1),blades(5,1,.6,.06,.3,1)],tuftm:()=>[blades(9,2,.66,.044,.55,2),blades(4,1,.6,.1,.5,2)],tuftf:()=>[blades(6,2,.72,.074,.9,5),blades(3,1,.7,.2,1,5)],
 rosette:()=>{const m=leaves(7,3,.34,.17,70,"#176A60","#4FB868","#D8F08A",3,{bend:60});return [m,m];},hosta:()=>{const m=leaves(9,5,.95,.44,30,"#0F4F58","#2F9A5C","#A6D048",8,{bend:95,sway:.10});return [m,m];}};
// ------------------------------------------------ the camp
Z.ring=()=>{const b=new Body();sow(11);for(let i=0;i<9;i++){const a=i/9*2*PI+rnd(-.08,.08),r=.62,q=rnd(.17,.25);const g=put(both(egg(0,0,0,q*1.15,q*.85,q*.9),put(box(0,0,0,q*.95,q*.6,q*.8,.03),[0,.02,0],[rnd(-12,12),rnd(0,90),rnd(-12,12)]),.06),[cos(a)*r,q*.42,sin(a)*r],[0,-a*180/PI+90,rnd(-10,10)]);b.add(g,mat(mixc(lin("#B8A9C6"),lin("#8A7BA6"),rnd()),{gl:.5,code:1}));}
  for(const[a,t]of[[.3,.55],[1.5,.5],[2.7,.6],[4.1,.5],[5.3,.55]]){const A=[cos(a)*.44,.07,sin(a)*.44],B=[cos(a+2.9)*.07,.40*t+.14,sin(a+2.9)*.07];b.add(limb(A,B,.065,.055),K.bark);b.add(put(drum(0,0,0,.05,.012,.005),A,aim(A,B)),K.woodc);}
  b.add(egg(0,.02,0,.45,.07,.45),mat("#FF6A2A",{code:4}));return [b,{cell:.016,tris:1100,lo:160,ao:.3,floor:1}];};
Z.flame=()=>{const b=new Body();const t=(x,z,h,r,l)=>b.add(tube(bez([x,.10,z],[x-l*.5,h*.35,z],[x+l,h*.62,z],[x+l*.25,h,z],9),v=>r*Math.pow(mx(0,1-v),.8)*(.55+1.1*v*(1-v)*1.9)+.006),mat("#FF8A3C",{code:6,tr:1}),{k:.05,sway:(x,y)=>y*y*.35});
  t(0,0,.98,.25,.10);t(.17,.05,.66,.17,-.09);t(-.17,.02,.72,.17,-.1);t(.03,.16,.5,.15,.06);return [b,{cell:.017,tris:700,lo:60,ao:.3}];};
Z.stump=()=>{const b=new Body();const st=(x,y,z)=>{const a=Math.atan2(z,x),t=mx(0,mn(1,y/.72));const R=.52+.16*(1-t)**2.5+(.035+.10*(1-t)**2)*cos(a*5+.6);const q=H(x,z)-R,h=ab(y-.34)-.38;return (H(mx(q+.03,0),mx(h+.03,0))+mn(mx(q+.03,h+.03),0)-.03)*.75;};b.add({f:st,b:[0,.34,0,.95]},K.bark);
  b.add({f:(x,y,z)=>{const a=Math.atan2(z,x);const q=H(x,z)-(.485+.035*cos(a*5+.6));return H(mx(q,0),mx(ab(y-.72)-.02,0))+mn(mx(q,ab(y-.72)-.02),0)-.012;},b:[0,.72,0,.6]},mat((x,y,z)=>{const r=H(x-.05,z+.03);return mixc(lin("#F6CF98"),lin("#D9935E"),.5+.5*sin(r*38));},{tr:.2,tau:.04,gl:.35}));
  b.add(put(box(0,0,0,.055,.055,.10,.02),[.24,.80,.12],[0,35,0]),K.steel);b.add(limb([.24,.795,.12],[.02,.765,-.22],.022,.026),K.wood);                       // hammer
  b.add(limb([-.27,.76,.16],[-.14,.775,.28],.016,.008),K.ironl);b.add(put(drum(0,0,0,.038,.008,.004),[-.28,.765,.155],aim([-.27,.76,.16],[-.14,.775,.28])),K.ironl);
  b.add(egg(-.22,.81,-.14,.12,.075,.10),mat("#FFD27A",{tr:1,tau:.12,gl:.7}));                                                                                      // a lump of lampwax
  b.add(tube(bez([.45,.55,.28],[.62,.5,.4],[.66,.25,.45],[.62,.12,.4],6),t=>.05-.02*t),K.bark,{k:.06});b.add(put(leaf(.3,.14,.012,.25),[.60,.30,.42],[30,40,0]),lf("#3F9A5B","#D6E04A",.3,.6,1,.03),{sway:.02});
  return [b,{cell:.014,tris:1500,lo:160,ao:.3,floor:1}];};
Z.leanto=()=>{const b=new Body();                                                          // a greatcoat thrown over a ridge pole, open to the fire (-x)
  const w=mat(gy("#1E5A78","#3F9AA6",0,1.8),{tr:.6,tau:.06,gl:.3}),inn=K.coral;
  for(const z of[-1.15,1.15]){b.add(limb([-.15,-.1,z-.04],[.02,1.95,z],.055,.045),K.bark);b.add(limb([.28,-.1,z+.1],[-.05,1.92,z],.045,.04),K.bark);}b.add(limb([0,1.78,-1.45],[0,1.84,1.45],.055,.05),K.wood);
  const g=(x,y,z)=>{const t=mx(0,mn(1,(1.86-y)/1.86)),sg=.07*sin(z*2.9+.6)*t+.035*sin(z*6.3)*t;const xr=.03+1.75*Math.pow(t,1.15)*(1-.10*sin(t*PI)),xl=-.06-.52*ss(0,.34,t);return {r:(x-xr-sg),l:-(x-xl+sg*.6),t};};
  const sheet=(th,e=0)=>({f:(x,y,z)=>{const q=g(x,y,z),top=y-1.90+.0;let d=mx(mx(q.r,q.l),top)*.68;const sd=ab(d+th)-th;const ends=ab(z+.10*sin(y*3))-(1.22+.14*q.t)+e;const fl=mx(.03-y,(x<0&&q.l>-.4?(1.30+.07*sin(z*4)-y):-9));return mx(mx(sd,ends),fl)*.9;},b:[.8,.9,0,2.1]});
  b.add(sheet(.028),w,{sway:(x,y,z)=>.02*mx(0,1.6-y)*(x<0?2:.4)});
  b.add(both({...sheet(.036)},{f:(x,y,z)=>mx(ab(ab(z+.10*sin(y*3))-(1.13+.14*mx(0,(1.86-y)/1.86)))-.045,-9),b:null}),mat("#FFC061",{tr:.4,tau:.05,gl:.35}));
  // collar over the ridge, a sleeve that hangs down the side, buttons, a patch
  b.add(tube(bez([-.10,1.86,-.55],[-.30,1.96,-.35],[-.30,1.97,.35],[-.10,1.87,.55],10),t=>.10+.03*sin(t*PI)),mat("#FF9A62",{tr:.4,tau:.07,gl:.3}),{k:.04});
  b.add(blend(.05,tube(bez([.35,1.52,1.28],[.75,1.42,1.60],[.85,.95,1.62],[.98,.42,1.50],9),t=>.20-.02*t)),w,{k:.06,sway:.02});b.add(put(ring(0,0,0,.18,.045,.06),[.99,.40,1.50],[-12,0,16]),mat("#FFC061",{tr:.3,tau:.05,gl:.35}));
  for(const z of[-.6,0,.6]){const t=.5,y=1.86-1.86*t;let x=1;for(let i=0;i<30;i++)x-=g(x,y,z).r*.9;b.add(put(cut(drum(0,0,0,.105,.022,.012),all(drum(.03,0,.03,.016,.1,.002),drum(-.03,0,-.03,.016,.1,.002))),[x+.02,y,z],[0,0,-44]),K.ivory);}
  // bed of straw and a blanket inside
  b.add(egg(.55,.07,0,.75,.16,1.0),K.straw);b.add(blend(.05,egg(.62,.2,.15,.55,.16,.6)),K.teal);b.add(put(egg(0,0,0,.2,.11,.3),[.35,.25,-.62],[0,20,8]),K.ivoryw);
  return [b,{cell:.021,tris:2400,lo:420,ao:.7,floor:1}];};
Z.posts=()=>{const b=new Body();                                                          // the line's two posts and the rope: origin at the left one
  const r=[4.5,0,-1.5],P=(t)=>[r[0]*t,2.2-.30*4*t*(1-t)*.55,r[2]*t];for(const[o,l]of[[[0,0,0],-1],[r,1]]){b.add(tube([[o[0]+l*.30,-.1,o[2]+.02],[o[0]+l*.1,1.2,o[2]],[o[0]+l*.02,2.42,o[2]]],t=>.07-.02*t),K.bark);b.add(tube([[o[0]+l*.06,1.75,o[2]],[o[0]-l*.1,2.0,o[2]+.03],[o[0]-l*.13,2.3,o[2]+.04]],t=>.04-.012*t),K.bark,{k:.05});b.add(put(ring(0,0,0,.065,.022),[o[0]+l*.03,2.2,o[2]],[0,0,8]),K.rope);b.add(put(ring(0,0,0,.067,.022),[o[0]+l*.035,2.14,o[2]],[0,0,-5]),K.rope);b.add(limb([o[0]+l*.04,2.16,o[2]],[o[0]+l*1.05,-.02,o[2]+.1],.014),K.rope);b.add(limb([o[0]+l*1.02,-.05,o[2]+.1],[o[0]+l*1.12,.22,o[2]+.1],.035,.03),K.wood);}
  const n=14,pt=[];for(let i=0;i<=n;i++)pt.push(P(i/n));b.add(tube(pt,.017),K.rope);
  for(const t of[.10,.30,.385,.52,.60,.86]){const p=P(t);b.add(put(box(0,0,0,.022,.075,.026,.008),[p[0],p[1]-.01,p[2]],[0,18,(t*77%14)-7]),K.coral);}
  b.add(put(drum(0,0,0,.2,.13,.03,.24),[1.1,.13,.35]),K.wood);b.add(ring(1.1,.25,.35,.235,.025),K.woodc);b.add(egg(1.05,.27,.35,.17,.09,.16),mat("#145A7D",{tr:.9,tau:.06,gl:.4}));b.add(egg(1.2,.28,.40,.10,.08,.12),K.plum);   // basket of wet shadows
  return [b,{cell:.015,tris:1300,lo:320,ao:.25,floor:1}];};
Z.bed=()=>{const b=new Body();b.add({f:(x,y,z)=>{const q=box(0,.02,0,1.15,.13,.78,.10).f(x,y,z);return q+.05*cos(z*12.5)*ss(-.05,.1,y)-.02;},b:[0,.02,0,1.5]},mat(gy("#4A2440","#9A5560",.0,.2),{gl:.25}));
  sow(21);const E=[];for(let i=0;i<6;i++)E.push([-1.2+i*.48,.9]);for(let i=0;i<6;i++)E.push([-1.2+i*.48,-.9]);for(let i=0;i<3;i++){E.push([1.32,-.5+i*.5]);E.push([-1.34,-.5+i*.5]);}for(const[x,z]of E){const q=rnd(.13,.19);b.add(put(both(egg(0,0,0,q*1.3,q,q),box(0,0,0,q*1.1,q*.75,q*.85,.03),.05),[x,.06,z],[rnd(-9,9),rnd(0,90),rnd(-9,9)]),mat(mixc(lin("#C6B6CE"),lin("#9A8AB4"),rnd()),{gl:.5,code:1}));}
  return [b,{cell:.022,tris:1000,lo:140,ao:.3,floor:1}];};
Z.boulder=()=>{const b=new Body();const g=blend(.12,both(egg(0,0,0,.82,.62,.70),put(box(0,0,0,.74,.52,.62,.1),[0,.02,0],[8,24,-7]),.18),egg(.42,-.12,.2,.38,.36,.42));b.add(g,mat((x,y,z)=>mixc(lin("#8D80A8"),lin("#C9BBD6"),ss(-.5,.5,y)),{gl:.55,code:1}));
  b.add(both(fat(g,.035),{f:(x,y,z)=>H(x+.25,(y-.5)*1.3,z-.1)-.50-.06*sin(x*13)-.05*sin(z*15),b:null},.05),mat("#7FC26A",{tr:.8,tau:.06,gl:.25}));
  b.add(both(fat(g,.03),put(box(0,0,0,.032,2,2,.01),[.02,0,0],[0,18,6])),K.rope);b.add(both(fat(g,.03),put(box(0,0,0,2,.032,2,.01),[0,-.06,0],[6,0,-8])),K.rope);b.add(blend(.03,ball(-.02,-.60,.10,.07),ball(.04,-.66,.12,.055)),K.rope);
  sow(6);for(let i=0;i<6;i++)b.add(tube([[rnd(-.3,.4),-.45,rnd(-.3,.3)],[rnd(-.3,.4),-.72,rnd(-.25,.25)]],t=>.03-.022*t),K.bark,{k:.05});
  return [b,{cell:.021,tris:1000,lo:160,ao:.5}];};
Z.rope=()=>{const b=new Body();const A=[0,0,0],B=[1.49,1.19,-1.27];b.add(tube(bez(A,[.45,.25,-.38],[1.1,.68,-.94],B,10),.026),K.rope);return [b,{cell:.013,tris:160,lo:60,ao:.2}];};
Z.tea=()=>{const b=new Body();b.add(blend(.03,egg(0,.19,0,.20,.17,.20),drum(0,.05,0,.12,.03,.015)),mat(gy("#1F8A93","#7FD6C8",.05,.34),{gl:.85,code:1}));b.add(tube(bez([.16,.14,0],[.30,.16,0],[.26,.32,0],[.36,.34,0],7),t=>.045-.018*t),K.teal,{k:.03});b.add(put(ring(0,0,0,.10,.022),[-.22,.21,0],[90,0,0]),K.woodc);b.add(egg(0,.35,0,.12,.035,.12),K.ivory);b.add(ball(0,.40,0,.032),K.coral);
  for(const[x,z]of[[.46,.25],[-.30,.38]]){b.add(cut(drum(x,.085,z,.075,.08,.012,.09),drum(x,.13,z,.062,.08,.01,.074)),K.ivory);b.add(put(ring(0,0,0,.04,.013),[x+.095,.09,z],[90,20,0]),K.ivory);b.add(drum(x,.115,z,.07,.01,.004),mat("#D9742E",{gl:1,code:1}));}return [b,{cell:.011,tris:900,lo:140,ao:.15,floor:1}];};
Z.sheafs=()=>{const b=new Body();b.add(sheaf([0,.45,0],[.05,1.12,0],.17,.022,19,.42,2),mat(gy("#C98A34","#FFDC70",.3,1),{tr:.95,tau:.05,gl:.3}));b.add(sheaf([.02,.58,0],[-.02,-.02,0],.17,.028,13,.30,5),K.strawd,{k:.03});b.add(put(ring(0,0,0,.17,.05,.06),[.03,.52,0],[4,0,6]),K.coral);return [b,{cell:.016,tris:700,lo:150,ao:.3,floor:1}];};
Z.nail=()=>{const b=new Body();b.add(tube([[0,-.1,0],[.08,.55,.05]],.075),K.ironl);b.add(put(blend(.02,drum(0,0,0,.20,.05,.03)),[.09,.58,.055],[6,0,-8]),K.ironl);return [b,{cell:.016,tris:220,lo:60,ao:.3,floor:1}];};
Z.stones=()=>{const b=new Body();for(const[x,z,q,r]of[[0,0,.42,10],[.62,.22,.24,50],[-.42,.34,.16,80]])b.add(put(both(egg(0,0,0,q*1.25,q*.8,q),put(box(0,0,0,q*1.0,q*.62,q*.85,.05),[0,.0,0],[7,20,-8]),.10),[x,q*.32,z],[0,r,0]),mat(gy("#7B7296","#C3B6D2",0,.5),{gl:.5,code:1}));b.add(egg(.02,.33,-.02,.3,.07,.25),mat("#63B97A",{tr:.8,tau:.05,gl:.2}),{k:.05});return [b,{cell:.02,tris:220,lo:70,ao:.35,floor:1}];};
Z.fence=()=>{const b=new Body();for(const[x,h,l]of[[-1.3,1.25,.08],[0,1.4,-.06],[1.3,1.2,.12]])b.add(tube([[x,-.1,0],[x+l,h,0]],t=>.11-.03*t),K.bark);b.add(tube([[-1.75,.95,.10],[0,1.02,.12],[1.8,.86,.1]],.062),K.wood);b.add(tube([[-1.6,.50,.11],[.2,.44,.13],[1.75,.58,.1]],.058),K.wood);return [b,{cell:.03,tris:280,lo:100,ao:.4,floor:1}];};
// ------------------------------------------------ Halfway
const house=(o)=>()=>{const b=new Body(),W=o.w,D=o.d,T=o.h,top=T+o.r;const lx=(y)=>o.lean*y*y*.028;const wr=(f)=>(x,y,z)=>f(x-lx(y),y,z);const wall=mat((x,y,z)=>mixc(lin("#E9CFC6"),lin("#FFF8EA"),ss(0,T,y)),{gl:.45,code:1});
  const arch=(x,y)=>{const u=ab(x)/(W+.55);return (y-(T+o.r*(1-Math.pow(mn(u,1.25),o.p))-.55))*(.50+.35*(1-mn(1,u)));};                       // the loaf
  const body_={f:wr((x,y,z)=>{const t=y/T,w=W*(.94+.10*sin(mn(t,1.3)*2.4)),d=D*(.95+.08*sin(mn(t,1.3)*2.4));const p=ab(x)-w+.28,q=ab(z)-d+.28;return mx(mx(H(mx(p,0),mx(q,0))+mn(mx(p,q),0)-.28,-y-.3),arch(x,y))*.9;}),b:[lx(T),top*.5,0,H(W,top*.55,D)+.3]};
  b.add(body_,wall);const rb=[lx(T)+.15,T+o.r*.35,0,H(W+.6,o.r*.8,D+.6)+.2];
  const roof={f:wr((x,y,z)=>{const a=arch(x,y);const u=ab(x)/(W+.55);const e=mx(ab(x)-W-.58,ab(z)-D-.46-.10*(1-mn(1,u)));return -smin(-mx(a-.36-.10*(1-mn(1,u)),-a-.06),-e,.10);}),b:rb};b.add(roof,mat((x,y,z)=>mixc(lin("#C23E55"),lin("#FF8D6C"),ss(T-.6,top+.2,y)),{tr:.1,tau:.2,gl:.5,code:1}));
  b.add({f:wr((x,y,z)=>mx(ab(arch(x,y)+.03)-.085,mx(ab(x)-W-.56,ab(ab(z)-D-.50)-.07))),b:[rb[0],rb[1],rb[2],rb[3]+.2]},mat("#FFE2B4",{gl:.5,code:1}));
  const ch=[W*.42+lx(top),top*.86,-D*.35];b.add(tube([[ch[0],ch[1]-.6,ch[2]],[ch[0]+.08,ch[1]+.55,ch[2]],[ch[0]+.30*Math.sign(o.lean),ch[1]+1.25,ch[2]]],t=>.30-.05*t),wall);b.add(put(ring(0,0,0,.25,.10,.13),[ch[0]+.32*Math.sign(o.lean),ch[1]+1.25,ch[2]],[0,0,-16*Math.sign(o.lean)]),K.coral);
  const open=(x,y,z,w,h,ry,door)=>{const R=[0,ry,0],at=[x+lx(y),y,z];const sh=(e,d)=>put({f:(a,c,f)=>{const q=c>h-w?H(a,c-h+w)-w-e:mx(ab(a)-w-e,-c-h-e);return mx(q,ab(f)-d);},b:[0,0,0,H(w,h)+.5]},at,R);b.add(cut(sh(.13,.30),sh(0,.6)),door?mat("#FFD9A0",{gl:.5,code:1}):K.ivory);b.sub(sh(0,.5));b.add(put({f:(a,c,f)=>{const q=c>h-w?H(a,c-h+w)-w-.02:mx(ab(a)-w-.02,-c-h);return mx(q,ab(f)-.05);},b:[0,0,0,H(w,h)+.2]},at,R),door?mat("#C93A4E",{gl:.6,code:1}):mat("#FFC060",{code:4}),{lift:.9});
    if(!door)b.add(put(all(box(0,0,.07,.045,h,.05,.01),box(0,0,.07,w,.045,.05,.01)),at,R),K.ivory,{lift:1.2});else{b.add(put(ball(w*.55,-.1,.12,.08),at,R),K.brass,{lift:1.2});b.add(put(box(0,-h-.06,.35,w+.25,.10,.35,.04),at,R),K.stone);}};
  for(const q of o.op)open(...q);
  // frost: black glass that grows in tongues from the side away from the lamp
  const hull=all(body_,roof),A=o.away,tri=(v)=>{v=ab(v-Math.floor(v)-.5)*2;return v*v*(3-2*v);};
  b.add({f:(x,y,z)=>{const d=mn(body_.f(x,y,z),roof.f(x,y,z));if(d>.5)return d-.3;const a=x*A[0]+z*A[1],s_=-x*A[1]+z*A[0];const fr=a-(o.fr-.95*Math.pow(tri(y*.62+s_*.12),2)-.35*Math.pow(tri(y*1.5+.3),2)+.10*y);const cr=.10+.10*Math.pow(tri(y*.62+s_*.12),2);return -smin(-(d-cr),-(-fr*.62),.06)*.62;},b:[lx(T),T*.6,0,H(W,top*.7,D)+1]},K.frost);
  sow(o.sd);for(let i=0;i<8;i++){const u=rnd(-1,1),r=rnd(.6,1.5),p=[A[0]*(W*.98)-A[1]*u*W*.8,0,A[1]*(D+.3)+A[0]*u*D*.8];b.add(put({f:(x,y,z)=>{const t=y/r;let d=-1e9;for(let i=0;i<5;i++){const a=i*1.257;d=mx(d,x*cos(a)+z*sin(a));}return mx(d-.22*mn(1,(1.02-t)*1.8)*r*.8,-y-.2)*.7;},b:[0,r*.4,0,r]},p,[rnd(0,30),rnd(0,90),rnd(-26,4)]),K.frost);}
  return [b,{cell:.055,tris:2200,lo:260,ao:1.3,floor:1,crease:34}];};
Z.housea=house({w:1.9,d:2.0,h:2.9,r:2.5,p:2.3,lean:1,away:[.94,.34],fr:.75,sd:4,op:[[-.85,1.02,2.0,.50,1.02,0,1],[.0,3.4,2.0,.40,.50,0],[-1.90,1.55,.55,.46,.62,-90],[-1.90,1.55,-.85,.40,.55,-90]]});
Z.houseb=house({w:1.7,d:1.8,h:3.6,r:2.6,p:1.9,lean:-1,away:[.94,.34],fr:.6,sd:9,op:[[-.6,1.0,1.8,.46,.98,0,1],[-1.72,2.2,.2,.46,.68,-90],[-.2,3.3,1.82,.44,.60,0]]});
Z.frost=()=>{const b=new Body();                                                           // in the place's own metres: a finger of ice from Halfway to (8,0,-6): two knuckles and a nail, for who looks twice
  const C=[[17.5,0,-14.6],[14.6,0,-12.0],[12.9,0,-9.6],[11.2,0,-8.0],[9.6,0,-7.1],[8,0,-6.1]],R=[2.1,1.35,1.02,.98,.66,.34];const tri=(v)=>ab(v-Math.floor(v)-.5)*2;
  b.add({f:(x,y,z)=>{let d=1e9;for(let i=0;i<5;i++){const a=C[i],c=C[i+1],dx=c[0]-a[0],dz=c[2]-a[2],t=mx(0,mn(1,((x-a[0])*dx+(z-a[2])*dz)/(dx*dx+dz*dz))),r=R[i]+(R[i+1]-R[i])*t;d=smin(d,H(x-a[0]-dx*t,z-a[2]-dz*t)-r,.5);}
    const s_=x*.6+z*.8,u=x*.8-z*.6;d+=.20*tri(u*1.1+s_*.25)+.10*tri(u*2.7)-.1;const h=.05+.24*ss(0,-.9,d)+.07*tri(s_*1.3+u*.5)*ss(0,-.3,d)+.05*tri(u*1.7);const q=y-h,w=d*.75;return (H(mx(q+.03,0),mx(w+.03,0))+mn(mx(q+.03,w+.03),0)-.03)*.7;},b:[12.7,0,-10.3,7.6]},K.frost);
  sow(31);for(let i=0;i<22;i++){const k=mn(4,Math.floor(rnd(0,4.3))),t=rnd(),a=C[k],c=C[k+1],r=R[k]+(R[k+1]-R[k])*t,l=H(c[0]-a[0],c[2]-a[2]),sd=i%2?1:-1,nx=-(c[2]-a[2])/l*sd,nz=(c[0]-a[0])/l*sd,h=rnd(.22,.62)*(.45+r*.45);
    b.add(put({f:(x,y,z)=>{const t=y/h;let d=-1e9;for(let i=0;i<5;i++){const a=i*1.257;d=mx(d,x*cos(a)+z*sin(a));}return mx(d-h*.26*mn(1,(1.02-t)*2),-y-.15)*.7;},b:[0,h*.4,0,h]},[a[0]+(c[0]-a[0])*t+nx*r*.9,.0,a[2]+(c[2]-a[2])*t+nz*r*.9],[nz*35,0,-nx*35]),K.frost);}
  return [b,{cell:.045,tris:1500,lo:200,ao:.6,lo_:[0,-.05,-30]}];};
// --- run
const want=process.argv.slice(2);for(const n of Object.keys(Z))if(!want.length||want.includes(n)){try{const[b,o]=Z[n]();s.bake(n,b,o,dir);}catch(e){console.log("FAIL",n,e.stack.slice(0,400));}}
for(const n of Object.keys(raw))if(!want.length||want.includes(n)||want.includes("grass")){const m=raw[n]();s.save(dir+"/"+n+".bin",m);console.log(n,m.map(x=>x.I.length/3));}
